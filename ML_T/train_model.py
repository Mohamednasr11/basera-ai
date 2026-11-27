"""
Product Success Prediction - training script

Dataset : Kaggle "Kickstarter Projects" (ks-projects-201801.csv)
Task    : binary classification -> will a proposed product succeed (1) or fail (0)?

Design rules this script follows
  1. Dataset quality + justification : a data audit and a cleaning log are written
     into the report (rows removed at every step, missing values, class balance).
  2. No data leakage:
       - post-launch columns (pledged, backers, usd pledged ...) are never used
       - the train/test split happens BEFORE anything is fitted
       - scalers / encoders live inside a Pipeline, so they are fitted on training
         data only (and only on the training folds during cross-validation)
       - hyper-parameters and the final model are chosen with cross-validation on
         the TRAINING set only; the test set is used once, for the final report
       - an extra time-based check (train on old years, test on newer years)
  3. Baselines : majority class, random guess by class frequency, and a
     "goal-only" logistic regression, compared with the real models.
  4. Metrics : accuracy, balanced accuracy, precision, recall, F1, ROC AUC,
     PR AUC, confusion matrix, plus an automatic written interpretation.

Usage
    python train_model.py --data ks-projects-201801.csv
    python train_model.py --data ks-projects-201801.csv --all-categories

Outputs (folder --out, default model_output/)
    model.joblib        chosen model (preprocessing + classifier in one pipeline)
    report.md           full report: dataset, audit, preprocessing, results, interpretation
    metrics.json        every number in machine-readable form
    roc_curves.png, confusion_matrix.png, feature_importance.png
"""
import argparse
import json
import os

import joblib
import numpy as np
import pandas as pd
from sklearn.base import clone
from sklearn.compose import ColumnTransformer
from sklearn.dummy import DummyClassifier
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import (accuracy_score, average_precision_score,
                             balanced_accuracy_score, confusion_matrix,
                             f1_score, precision_score, recall_score,
                             roc_auc_score)
from sklearn.model_selection import GridSearchCV, StratifiedKFold, train_test_split
from sklearn.pipeline import Pipeline
from sklearn.preprocessing import OneHotEncoder, StandardScaler
from sklearn.tree import DecisionTreeClassifier

SEED = 42

# Main categories that look like "products" (used unless --all-categories)
PRODUCT_CATEGORIES = ["Technology", "Design", "Food", "Fashion", "Games",
                      "Crafts", "Publishing"]

# Only information a user can know BEFORE launching a product.
CAT_FEATURES = ["main_category", "country", "launch_month"]   # month = categorical
NUM_FEATURES = ["log_goal_usd", "duration_days"]
FEATURES = CAT_FEATURES + NUM_FEATURES

# Columns that exist only AFTER a campaign runs -> would leak the outcome
LEAKY_COLUMNS = ["pledged", "usd pledged", "usd_pledged_real", "backers"]


# ----------------------------------------------------------------------------
# 1. Loading, auditing and cleaning
# ----------------------------------------------------------------------------
def load_and_clean(path, products_only=True):
    raw = pd.read_csv(path)
    used_raw = [c for c in ["category", "main_category", "country", "goal",
                            "usd_goal_real", "launched", "deadline", "state"]
                if c in raw.columns]
    audit = {
        "raw_rows": int(len(raw)),
        "raw_columns": int(raw.shape[1]),
        "state_counts": {k: int(v) for k, v in raw["state"].value_counts().items()},
        "missing_used_columns": {k: int(v) for k, v in raw[used_raw].isna().sum().items()},
        "duplicate_ids": int(raw["ID"].duplicated().sum()) if "ID" in raw.columns else None,
    }

    log = []          # (step, rows removed, rows left)
    df = raw

    def step(name, new_df):
        nonlocal df
        log.append((name, int(len(df) - len(new_df)), int(len(new_df))))
        df = new_df

    step("Keep only finished campaigns (successful / failed)",
         df[df["state"].isin(["successful", "failed"])].copy())
    if "ID" in df.columns:
        step("Remove duplicate project IDs", df.drop_duplicates(subset="ID").copy())

    df["launched"] = pd.to_datetime(df["launched"], errors="coerce")
    df["deadline"] = pd.to_datetime(df["deadline"], errors="coerce")
    step("Remove unreadable dates or launch year before 2009 (1970 placeholder dates)",
         df[df["launched"].notna() & df["deadline"].notna()
            & (df["launched"].dt.year >= 2009)].copy())

    df["duration_days"] = (df["deadline"] - df["launched"]).dt.days
    step("Remove impossible durations (<= 0 or > 100 days)",
         df[(df["duration_days"] > 0) & (df["duration_days"] <= 100)].copy())

    step("Remove goals <= 0", df[df["usd_goal_real"] > 0].copy())
    step("Remove broken country codes (keep 2-letter codes only)",
         df[df["country"].astype(str).str.fullmatch(r"[A-Z]{2}")].copy())

    if products_only:
        step("Keep product-like main categories only",
             df[df["main_category"].isin(PRODUCT_CATEGORIES)].copy())

    df["launch_month"] = df["launched"].dt.month
    df["launch_year"] = df["launched"].dt.year
    df["log_goal_usd"] = np.log1p(df["usd_goal_real"])   # row-wise, no global stats
    df["success"] = (df["state"] == "successful").astype(int)
    step("Remove rows with missing feature values", df.dropna(subset=FEATURES).copy())

    audit["cleaning_log"] = log
    audit["final_rows"] = int(len(df))
    audit["final_success_rate"] = float(df["success"].mean())
    audit["final_class_counts"] = {"failed": int((df["success"] == 0).sum()),
                                   "successful": int((df["success"] == 1).sum())}
    audit["years"] = [int(df["launch_year"].min()), int(df["launch_year"].max())]
    g = df["usd_goal_real"]
    audit["goal_usd_summary"] = {"median": float(g.median()),
                                 "p90": float(g.quantile(0.90)),
                                 "p99": float(g.quantile(0.99)),
                                 "max": float(g.max())}
    audit["rows_per_category"] = {k: int(v) for k, v in
                                  df["main_category"].value_counts().items()}
    audit["success_rate_per_category"] = {
        k: float(v) for k, v in df.groupby("main_category")["success"].mean().round(4).items()}
    return df, audit


# ----------------------------------------------------------------------------
# 2. Pipelines (all preprocessing is fitted inside the pipeline -> no leakage)
# ----------------------------------------------------------------------------
def build_pipeline(classifier):
    pre = ColumnTransformer([
        ("cat", OneHotEncoder(handle_unknown="ignore"), CAT_FEATURES),
        ("num", StandardScaler(), NUM_FEATURES),
    ])
    return Pipeline([("prep", pre), ("clf", classifier)])


def goal_only_pipeline():
    pre = ColumnTransformer([("num", StandardScaler(), ["log_goal_usd"])])
    return Pipeline([("prep", pre),
                     ("clf", LogisticRegression(max_iter=1000, class_weight="balanced"))])


# ----------------------------------------------------------------------------
# 3. Evaluation
# ----------------------------------------------------------------------------
def evaluate(name, model, X, y):
    pred = model.predict(X)
    proba = model.predict_proba(X)[:, 1]
    tn, fp, fn, tp = confusion_matrix(y, pred, labels=[0, 1]).ravel()
    return {
        "model": name,
        "accuracy": float(accuracy_score(y, pred)),
        "balanced_accuracy": float(balanced_accuracy_score(y, pred)),
        "precision": float(precision_score(y, pred, zero_division=0)),
        "recall": float(recall_score(y, pred, zero_division=0)),
        "f1": float(f1_score(y, pred, zero_division=0)),
        "roc_auc": float(roc_auc_score(y, proba)),
        "pr_auc": float(average_precision_score(y, proba)),
        "tn": int(tn), "fp": int(fp), "fn": int(fn), "tp": int(tp),
    }, proba


def aggregate_tree_importance(pipe):
    names = pipe.named_steps["prep"].get_feature_names_out()
    imp = pipe.named_steps["clf"].feature_importances_
    out = {}
    for feat in FEATURES:
        prefix = f"cat__{feat}_" if feat in CAT_FEATURES else f"num__{feat}"
        out[feat] = float(sum(i for n, i in zip(names, imp) if n.startswith(prefix)))
    return dict(sorted(out.items(), key=lambda kv: -kv[1]))


def logistic_effects(pipe):
    """Readable effects of the logistic regression (odds ratios)."""
    prep, clf = pipe.named_steps["prep"], pipe.named_steps["clf"]
    names = list(prep.get_feature_names_out())
    coef = dict(zip(names, clf.coef_[0]))
    scaler = prep.named_transformers_["num"]
    std = dict(zip(NUM_FEATURES, scaler.scale_))
    effects = {
        "double_goal_odds_ratio": float(np.exp(coef["num__log_goal_usd"]
                                               / std["log_goal_usd"] * np.log(2))),
        "plus_10_days_odds_ratio": float(np.exp(coef["num__duration_days"]
                                                / std["duration_days"] * 10)),
    }
    cats = sorted(((n.replace("cat__", ""), float(np.exp(c)))
                   for n, c in coef.items() if n.startswith("cat__")),
                  key=lambda kv: -kv[1])
    effects["top_positive_levels"] = cats[:5]
    effects["top_negative_levels"] = cats[-5:][::-1]
    return effects


def auc_word(a):
    if a < 0.60: return "very weak"
    if a < 0.70: return "modest"
    if a < 0.80: return "moderate"
    if a < 0.90: return "good"
    return "strong"


# ----------------------------------------------------------------------------
# 4. Report helpers
# ----------------------------------------------------------------------------
def md_table(headers, rows):
    out = ["| " + " | ".join(headers) + " |",
           "|" + "|".join(["---"] * len(headers)) + "|"]
    out += ["| " + " | ".join(str(c) for c in r) + " |" for r in rows]
    return "\n".join(out)


def metric_rows(results):
    return [[r["model"], f"{r['accuracy']:.3f}", f"{r['balanced_accuracy']:.3f}",
             f"{r['precision']:.3f}", f"{r['recall']:.3f}", f"{r['f1']:.3f}",
             f"{r['roc_auc']:.3f}", f"{r['pr_auc']:.3f}"] for r in results]


METRIC_HEADERS = ["Model", "Accuracy", "Balanced acc.", "Precision", "Recall",
                  "F1", "ROC AUC", "PR AUC"]


def make_plots(out_dir, y_test, probas, best_result, tree_importance):
    try:
        import matplotlib
        matplotlib.use("Agg")
        import matplotlib.pyplot as plt
        from sklearn.metrics import roc_curve
    except ImportError:
        print("matplotlib not installed -> skipping plots")
        return

    fig, ax = plt.subplots(figsize=(6, 5))
    for name, p in probas.items():
        fpr, tpr, _ = roc_curve(y_test, p)
        ax.plot(fpr, tpr, label=name)
    ax.plot([0, 1], [0, 1], "k--", label="Random guess")
    ax.set_xlabel("False positive rate")
    ax.set_ylabel("True positive rate")
    ax.set_title("ROC curves (test set)")
    ax.legend(fontsize=7)
    fig.tight_layout()
    fig.savefig(os.path.join(out_dir, "roc_curves.png"), dpi=150)
    plt.close(fig)

    r = best_result
    cm = np.array([[r["tn"], r["fp"]], [r["fn"], r["tp"]]])
    fig, ax = plt.subplots(figsize=(4.5, 4))
    ax.imshow(cm, cmap="Blues")
    for i in range(2):
        for j in range(2):
            ax.text(j, i, f"{cm[i, j]:,}", ha="center", va="center", fontsize=12)
    ax.set_xticks([0, 1], ["Unlikely", "Likely"])
    ax.set_yticks([0, 1], ["Failed", "Successful"])
    ax.set_xlabel("Predicted")
    ax.set_ylabel("Actual")
    ax.set_title(f"Confusion matrix: {r['model']}")
    fig.tight_layout()
    fig.savefig(os.path.join(out_dir, "confusion_matrix.png"), dpi=150)
    plt.close(fig)

    fig, ax = plt.subplots(figsize=(6, 3.5))
    items = list(tree_importance.items())[::-1]
    ax.barh([k for k, _ in items], [v for _, v in items])
    ax.set_xlabel("Importance")
    ax.set_title("Decision Tree: feature importance")
    fig.tight_layout()
    fig.savefig(os.path.join(out_dir, "feature_importance.png"), dpi=150)
    plt.close(fig)


# ----------------------------------------------------------------------------
# 5. Main
# ----------------------------------------------------------------------------
def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--data", required=True, help="path to ks-projects-201801.csv")
    ap.add_argument("--out", default="model_output")
    ap.add_argument("--all-categories", action="store_true",
                    help="use every main category, not just product-like ones")
    ap.add_argument("--temporal-cutoff", type=int, default=2015,
                    help="time check: train on launch year <= cutoff, test on later years")
    args = ap.parse_args()
    os.makedirs(args.out, exist_ok=True)

    df, audit = load_and_clean(args.data, products_only=not args.all_categories)
    print(f"Raw rows {audit['raw_rows']:,} -> usable rows {audit['final_rows']:,}  "
          f"(success rate {audit['final_success_rate']:.1%})")

    X, y = df[FEATURES], df["success"]

    # Split FIRST. Nothing below is fitted on X_test.
    X_train, X_test, y_train, y_test = train_test_split(
        X, y, test_size=0.2, stratify=y, random_state=SEED)
    print(f"Train {len(X_train):,} | Test {len(X_test):,}")

    # ---- baselines (fitted on training data only)
    baselines = {
        "Baseline 1: majority class": DummyClassifier(strategy="most_frequent"),
        "Baseline 2: random by class frequency": DummyClassifier(
            strategy="stratified", random_state=SEED),
        "Baseline 3: goal-only logistic regression": goal_only_pipeline(),
    }

    # ---- real models, tuned with cross-validation on the TRAINING set only
    cv = StratifiedKFold(n_splits=5, shuffle=True, random_state=SEED)
    searches = {
        "Logistic Regression": GridSearchCV(
            build_pipeline(LogisticRegression(max_iter=2000, class_weight="balanced")),
            {"clf__C": [0.01, 0.1, 1, 10]},
            scoring="roc_auc", cv=cv, n_jobs=-1),
        "Decision Tree": GridSearchCV(
            build_pipeline(DecisionTreeClassifier(class_weight="balanced",
                                                  random_state=SEED)),
            {"clf__max_depth": [4, 6, 8, 10, 12], "clf__min_samples_leaf": [50, 200]},
            scoring="roc_auc", cv=cv, n_jobs=-1),
    }

    fitted, cv_info = {}, {}
    for name, model in baselines.items():
        model.fit(X_train, y_train)
        fitted[name] = model
    for name, search in searches.items():
        search.fit(X_train, y_train)
        fitted[name] = search.best_estimator_
        i = search.best_index_
        cv_info[name] = {"best_params": {k.replace("clf__", ""): v
                                         for k, v in search.best_params_.items()},
                         "cv_roc_auc_mean": float(search.cv_results_["mean_test_score"][i]),
                         "cv_roc_auc_std": float(search.cv_results_["std_test_score"][i])}
        print(f"Tuned {name}: {cv_info[name]}")

    # ---- final test-set evaluation (test set touched once, after all choices)
    results, probas = [], {}
    for name, model in fitted.items():
        res, proba = evaluate(name, model, X_test, y_test)
        results.append(res)
        probas[name] = proba

    # model choice uses CROSS-VALIDATION on training data, never the test set
    best_name = max(searches, key=lambda n: cv_info[n]["cv_roc_auc_mean"])
    best_model = fitted[best_name]
    best_result = next(r for r in results if r["model"] == best_name)
    train_auc = float(roc_auc_score(y_train, best_model.predict_proba(X_train)[:, 1]))
    joblib.dump(best_model, os.path.join(args.out, "model.joblib"))

    # ---- extra check: time-based split (older projects -> newer projects)
    temporal = []
    tr_mask = df["launch_year"] <= args.temporal_cutoff
    te_mask = ~tr_mask
    if tr_mask.sum() > 200 and te_mask.sum() > 200 and \
            df.loc[tr_mask, "success"].nunique() == 2 and df.loc[te_mask, "success"].nunique() == 2:
        Xt_tr, yt_tr = X[tr_mask], y[tr_mask]
        Xt_te, yt_te = X[te_mask], y[te_mask]
        temporal_models = {"Baseline 1: majority class": clone(baselines["Baseline 1: majority class"]),
                           "Baseline 3: goal-only logistic regression": goal_only_pipeline()}
        for n in searches:
            temporal_models[n] = clone(fitted[n])      # same tuned settings, refit on old years
        for n, m in temporal_models.items():
            m.fit(Xt_tr, yt_tr)
            temporal.append(evaluate(n, m, Xt_te, yt_te)[0])

    # ---- interpretation inputs
    tree_pipe = fitted["Decision Tree"]
    tree_importance = aggregate_tree_importance(tree_pipe)
    lr_effects = logistic_effects(fitted["Logistic Regression"])
    make_plots(args.out, y_test, probas, best_result, tree_importance)

    base_major = next(r for r in results if r["model"].startswith("Baseline 1"))
    base_goal = next(r for r in results if r["model"].startswith("Baseline 3"))
    b = best_result
    notes = [
        f"**Chosen model: {best_name}**, selected by 5-fold cross-validation ROC AUC on the "
        f"training set ({cv_info[best_name]['cv_roc_auc_mean']:.3f} "
        f"+/- {cv_info[best_name]['cv_roc_auc_std']:.3f}). The test set played no part in the choice.",
        f"**Versus the majority-class baseline:** accuracy {b['accuracy']:.3f} vs "
        f"{base_major['accuracy']:.3f}. The majority baseline's accuracy only reflects class "
        f"imbalance, and it never predicts a success (recall 0, ROC AUC 0.5), so ROC AUC, "
        f"F1 and balanced accuracy are the fairer comparison.",
        f"**Versus the goal-only baseline:** ROC AUC {b['roc_auc']:.3f} vs {base_goal['roc_auc']:.3f} "
        f"(difference {b['roc_auc'] - base_goal['roc_auc']:+.3f}). "
        + ("Category, country, launch month and duration add almost nothing beyond the funding goal."
           if b['roc_auc'] - base_goal['roc_auc'] < 0.01 else
           "Category, country, launch month and duration add real predictive value beyond the funding goal."),
        f"**Ranking quality:** ROC AUC {b['roc_auc']:.3f} is {auc_word(b['roc_auc'])}. It is the "
        f"chance that a random successful product gets a higher score than a random failed one "
        f"(0.5 = coin flip, 1.0 = perfect).",
        f"**Precision {b['precision']:.3f}:** when the app says 'Likely to Succeed' it is right "
        f"about {b['precision']:.0%} of the time. **Recall {b['recall']:.3f}:** it finds about "
        f"{b['recall']:.0%} of the products that really succeeded.",
        f"**Costly error:** {b['fp']:,} failed products were labelled 'Likely to Succeed' (false "
        f"positives), which could encourage a bad launch decision; {b['fn']:,} successful products "
        f"were labelled 'Unlikely' (false negatives), which could discourage a good one.",
        f"**Overfitting check:** training ROC AUC {train_auc:.3f} vs test ROC AUC "
        f"{b['roc_auc']:.3f} (gap {train_auc - b['roc_auc']:+.3f}). A small gap means the model "
        f"generalises rather than memorises.",
    ]
    if temporal:
        tb = next(r for r in temporal if r["model"] == best_name)
        notes.append(
            f"**Time-based check:** trained on projects launched up to {args.temporal_cutoff} and "
            f"tested on later ones, {best_name} reaches ROC AUC {tb['roc_auc']:.3f} "
            f"(random split: {b['roc_auc']:.3f}). A similar value means the patterns hold over time; "
            f"a clear drop means the market changes and the model needs fresh data.")
    gd = lr_effects["double_goal_odds_ratio"]
    notes.append(
        f"**What the logistic regression learned:** doubling the funding goal multiplies the odds "
        f"of success by {gd:.2f}; {lr_effects['plus_10_days_odds_ratio']:.2f} for +10 campaign days "
        f"(other inputs fixed). Most favourable levels: "
        + ", ".join(f"{n} (x{v:.2f})" for n, v in lr_effects["top_positive_levels"][:3])
        + "; least favourable: "
        + ", ".join(f"{n} (x{v:.2f})" for n, v in lr_effects["top_negative_levels"][:3]) + ".")
    notes.append("**Decision Tree feature importance:** "
                 + ", ".join(f"{k} {v:.2f}" for k, v in tree_importance.items()) + ".")

    # ---- report.md
    cl_rows = [[s, f"{r:,}", f"{left:,}"] for s, r, left in audit["cleaning_log"]]
    miss_rows = [[k, v] for k, v in audit["missing_used_columns"].items()]
    cat_rows = [[k, f"{audit['rows_per_category'][k]:,}",
                 f"{audit['success_rate_per_category'][k]:.1%}"]
                for k in audit["rows_per_category"]]
    gs = audit["goal_usd_summary"]
    rep = f"""# Product Success Prediction - ML Report

## 1. Dataset and justification
- **Source:** Kaggle "Kickstarter Projects" (`ks-projects-201801.csv`), {audit['raw_rows']:,} projects, {audit['raw_columns']} columns, launched 2009 to early 2018.
- **Why it fits the project:** each row is a product or project launched by a creator, with a known final outcome (successful / failed). That is exactly the pattern of the app: describe a proposed product, get a likely outcome.
- **Why it is reasonable quality:** large (over 300,000 finished campaigns), public and widely used, real outcomes (not simulated), and it contains inputs a user can type in before launch (category, country, goal, duration, launch month).
- **Scope used:** {'product-like categories only (' + ', '.join(PRODUCT_CATEGORIES) + ')' if not args.all_categories else 'all main categories'}, {audit['final_rows']:,} rows after cleaning, launch years {audit['years'][0]} to {audit['years'][1]}.
- **Target:** `success` = 1 if the campaign reached its funding goal, 0 if it failed. Canceled, live, suspended and undefined campaigns are excluded because their outcome is unknown or not comparable.

## 2. Data quality audit
Outcome values in the raw file: {', '.join(f'{k} {v:,}' for k, v in audit['state_counts'].items())}.
Duplicate project IDs in the raw file: {audit['duplicate_ids']}.

Missing values in the columns we rely on (raw file):

{md_table(['Column', 'Missing'], miss_rows)}

Cleaning log:

{md_table(['Step', 'Rows removed', 'Rows left'], cl_rows)}

Final data: {audit['final_class_counts']['successful']:,} successful and {audit['final_class_counts']['failed']:,} failed projects (success rate {audit['final_success_rate']:.1%}). The classes are moderately imbalanced, so class weights are used and balanced accuracy, F1 and AUC are reported, not accuracy alone.

Funding goal (USD): median {gs['median']:,.0f}, 90th percentile {gs['p90']:,.0f}, 99th percentile {gs['p99']:,.0f}, maximum {gs['max']:,.0f}. The goal is extremely skewed, so the model uses `log(1 + goal)`. No outliers are removed using global statistics.

By category:

{md_table(['Main category', 'Rows', 'Success rate'], cat_rows)}

## 3. Preprocessing and leakage prevention
- **Leaky columns excluded:** {', '.join(LEAKY_COLUMNS)}. They only exist after a campaign runs and would reveal the outcome.
- **Features (all known before launch):** categorical = {', '.join(CAT_FEATURES)}; numeric = {', '.join(NUM_FEATURES)}. Launch month is categorical because December and January are neighbours on the calendar.
- **Split before fitting:** stratified 80/20 train/test split ({len(X_train):,} / {len(X_test):,}) happens first, with a fixed random seed.
- **Pipelines:** one-hot encoding and standard scaling are inside a scikit-learn Pipeline, so they are fitted on training data only (and on the training folds only during cross-validation).
- **Tuning without peeking:** hyper-parameters and the final model are chosen with 5-fold cross-validation on the training set. The test set is used once, at the end, for the reported numbers.
- **Time-based robustness check:** a second experiment trains on projects launched up to {args.temporal_cutoff} and tests on later projects, to see whether the model survives time.

## 4. Models
- **Baseline 1:** always predict the majority class.
- **Baseline 2:** random guess following the class frequencies.
- **Baseline 3:** logistic regression using only the funding goal (a simple, meaningful reference).
- **Logistic Regression** (class-weight balanced): chosen parameters {cv_info['Logistic Regression']['best_params']}.
- **Decision Tree** (class-weight balanced): chosen parameters {cv_info['Decision Tree']['best_params']}.

## 5. Results (held-out test set, positive class = successful)
{md_table(METRIC_HEADERS, metric_rows(results))}

Cross-validation on the training set (ROC AUC): {'; '.join(f"{n} {v['cv_roc_auc_mean']:.3f} +/- {v['cv_roc_auc_std']:.3f}" for n, v in cv_info.items())}.

Confusion matrix of the chosen model: TN {b['tn']:,}, FP {b['fp']:,}, FN {b['fn']:,}, TP {b['tp']:,}. Figures: `roc_curves.png`, `confusion_matrix.png`, `feature_importance.png`.
""" + (f"""
Time-based check (train up to {args.temporal_cutoff}, test on later years):

{md_table(METRIC_HEADERS, metric_rows(temporal))}
""" if temporal else "") + f"""
## 6. Interpretation
""" + "\n".join(f"- {n}" for n in notes) + f"""

## 7. Limitations
- "Success" means reaching a funding goal on a crowdfunding platform, not sales or profit.
- The data ends in 2018 and is dominated by US projects, so patterns may have shifted.
- Only setup information is used. Product quality, team, marketing and trends are not captured, so the prediction is an early estimate, not a guarantee.
- Only projects that were actually launched are in the data (selection bias).
"""
    with open(os.path.join(args.out, "report.md"), "w", encoding="utf-8") as f:
        f.write(rep)
    with open(os.path.join(args.out, "metrics.json"), "w") as f:
        json.dump({"test_results": results, "temporal_results": temporal,
                   "cv": cv_info, "chosen_model": best_name,
                   "train_roc_auc_chosen": train_auc, "audit": audit,
                   "tree_importance": tree_importance,
                   "logistic_effects": lr_effects}, f, indent=2, default=str)

    print("\n" + md_table(METRIC_HEADERS, metric_rows(results)))
    print(f"\nChosen model: {best_name}")
    print(f"Saved to {args.out}/ : model.joblib, report.md, metrics.json, plots")


if __name__ == "__main__":
    main()
