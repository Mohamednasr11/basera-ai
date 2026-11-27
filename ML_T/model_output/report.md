# Product Success Prediction - ML Report

## 1. Dataset and justification
- **Source:** Kaggle "Kickstarter Projects" (`ks-projects-201801.csv`), 378,661 projects, 15 columns, launched 2009 to early 2018.
- **Why it fits the project:** each row is a product or project launched by a creator, with a known final outcome (successful / failed). That is exactly the pattern of the app: describe a proposed product, get a likely outcome.
- **Why it is reasonable quality:** large (over 300,000 finished campaigns), public and widely used, real outcomes (not simulated), and it contains inputs a user can type in before launch (category, country, goal, duration, launch month).
- **Scope used:** product-like categories only (Technology, Design, Food, Fashion, Games, Crafts, Publishing), 165,948 rows after cleaning, launch years 2009 to 2017.
- **Target:** `success` = 1 if the campaign reached its funding goal, 0 if it failed. Canceled, live, suspended and undefined campaigns are excluded because their outcome is unknown or not comparable.

## 2. Data quality audit
Outcome values in the raw file: failed 197,719, successful 133,956, canceled 38,779, undefined 3,562, live 2,799, suspended 1,846.
Duplicate project IDs in the raw file: 0.

Missing values in the columns we rely on (raw file):

| Column | Missing |
|---|---|
| category | 0 |
| main_category | 0 |
| country | 0 |
| goal | 0 |
| usd_goal_real | 0 |
| launched | 0 |
| deadline | 0 |
| state | 0 |

Cleaning log:

| Step | Rows removed | Rows left |
|---|---|---|
| Keep only finished campaigns (successful / failed) | 46,986 | 331,675 |
| Remove duplicate project IDs | 0 | 331,675 |
| Remove unreadable dates or launch year before 2009 (1970 placeholder dates) | 0 | 331,675 |
| Remove impossible durations (<= 0 or > 100 days) | 92 | 331,583 |
| Remove goals <= 0 | 0 | 331,583 |
| Remove broken country codes (keep 2-letter codes only) | 210 | 331,373 |
| Keep product-like main categories only | 165,425 | 165,948 |
| Remove rows with missing feature values | 0 | 165,948 |

Final data: 55,580 successful and 110,368 failed projects (success rate 33.5%). The classes are moderately imbalanced, so class weights are used and balanced accuracy, F1 and AUC are reported, not accuracy alone.

Funding goal (USD): median 7,500, 90th percentile 50,000, 99th percentile 328,138, maximum 166,361,391. The goal is extremely skewed, so the model uses `log(1 + goal)`. No outliers are removed using global statistics.

By category:

| Main category | Rows | Success rate |
|---|---|---|
| Publishing | 35,402 | 34.7% |
| Games | 28,514 | 43.9% |
| Technology | 27,040 | 23.8% |
| Design | 25,357 | 41.6% |
| Food | 22,050 | 27.6% |
| Fashion | 19,768 | 28.3% |
| Crafts | 7,817 | 27.1% |

## 3. Preprocessing and leakage prevention
- **Leaky columns excluded:** pledged, usd pledged, usd_pledged_real, backers. They only exist after a campaign runs and would reveal the outcome.
- **Features (all known before launch):** categorical = main_category, country, launch_month; numeric = log_goal_usd, duration_days. Launch month is categorical because December and January are neighbours on the calendar.
- **Split before fitting:** stratified 80/20 train/test split (132,758 / 33,190) happens first, with a fixed random seed.
- **Pipelines:** one-hot encoding and standard scaling are inside a scikit-learn Pipeline, so they are fitted on training data only (and on the training folds only during cross-validation).
- **Tuning without peeking:** hyper-parameters and the final model are chosen with 5-fold cross-validation on the training set. The test set is used once, at the end, for the reported numbers.
- **Time-based robustness check:** a second experiment trains on projects launched up to 2015 and tests on later projects, to see whether the model survives time.

## 4. Models
- **Baseline 1:** always predict the majority class.
- **Baseline 2:** random guess following the class frequencies.
- **Baseline 3:** logistic regression using only the funding goal (a simple, meaningful reference).
- **Logistic Regression** (class-weight balanced): chosen parameters {'C': 0.1}.
- **Decision Tree** (class-weight balanced): chosen parameters {'max_depth': 12, 'min_samples_leaf': 200}.

## 5. Results (held-out test set, positive class = successful)
| Model | Accuracy | Balanced acc. | Precision | Recall | F1 | ROC AUC | PR AUC |
|---|---|---|---|---|---|---|---|
| Baseline 1: majority class | 0.665 | 0.500 | 0.000 | 0.000 | 0.000 | 0.500 | 0.335 |
| Baseline 2: random by class frequency | 0.556 | 0.501 | 0.337 | 0.335 | 0.336 | 0.501 | 0.336 |
| Baseline 3: goal-only logistic regression | 0.580 | 0.577 | 0.408 | 0.570 | 0.476 | 0.619 | 0.438 |
| Logistic Regression | 0.612 | 0.613 | 0.443 | 0.616 | 0.515 | 0.662 | 0.491 |
| Decision Tree | 0.629 | 0.637 | 0.462 | 0.662 | 0.545 | 0.694 | 0.523 |

Cross-validation on the training set (ROC AUC): Logistic Regression 0.661 +/- 0.001; Decision Tree 0.688 +/- 0.001.

Confusion matrix of the chosen model: TN 13,509, FP 8,565, FN 3,753, TP 7,363. Figures: `roc_curves.png`, `confusion_matrix.png`, `feature_importance.png`.

Time-based check (train up to 2015, test on later years):

| Model | Accuracy | Balanced acc. | Precision | Recall | F1 | ROC AUC | PR AUC |
|---|---|---|---|---|---|---|---|
| Baseline 1: majority class | 0.640 | 0.500 | 0.000 | 0.000 | 0.000 | 0.500 | 0.360 |
| Baseline 3: goal-only logistic regression | 0.588 | 0.576 | 0.440 | 0.534 | 0.483 | 0.623 | 0.476 |
| Logistic Regression | 0.630 | 0.620 | 0.488 | 0.587 | 0.533 | 0.668 | 0.523 |
| Decision Tree | 0.631 | 0.643 | 0.491 | 0.686 | 0.573 | 0.700 | 0.551 |

## 6. Interpretation
- **Chosen model: Decision Tree**, selected by 5-fold cross-validation ROC AUC on the training set (0.688 +/- 0.001). The test set played no part in the choice.
- **Versus the majority-class baseline:** accuracy 0.629 vs 0.665. The majority baseline's accuracy only reflects class imbalance, and it never predicts a success (recall 0, ROC AUC 0.5), so ROC AUC, F1 and balanced accuracy are the fairer comparison.
- **Versus the goal-only baseline:** ROC AUC 0.694 vs 0.619 (difference +0.075). Category, country, launch month and duration add real predictive value beyond the funding goal.
- **Ranking quality:** ROC AUC 0.694 is modest. It is the chance that a random successful product gets a higher score than a random failed one (0.5 = coin flip, 1.0 = perfect).
- **Precision 0.462:** when the app says 'Likely to Succeed' it is right about 46% of the time. **Recall 0.662:** it finds about 66% of the products that really succeeded.
- **Costly error:** 8,565 failed products were labelled 'Likely to Succeed' (false positives), which could encourage a bad launch decision; 3,753 successful products were labelled 'Unlikely' (false negatives), which could discourage a good one.
- **Overfitting check:** training ROC AUC 0.700 vs test ROC AUC 0.694 (gap +0.006). A small gap means the model generalises rather than memorises.
- **Time-based check:** trained on projects launched up to 2015 and tested on later ones, Decision Tree reaches ROC AUC 0.700 (random split: 0.694). A similar value means the patterns hold over time; a clear drop means the market changes and the model needs fresh data.
- **What the logistic regression learned:** doubling the funding goal multiplies the odds of success by 0.83; 0.87 for +10 campaign days (other inputs fixed). Most favourable levels: country_HK (x1.75), main_category_Design (x1.68), main_category_Games (x1.64); least favourable: main_category_Crafts (x0.55), country_MX (x0.55), country_IT (x0.60).
- **Decision Tree feature importance:** log_goal_usd 0.44, duration_days 0.30, main_category 0.24, country 0.02, launch_month 0.01.

## 7. Limitations
- "Success" means reaching a funding goal on a crowdfunding platform, not sales or profit.
- The data ends in 2018 and is dominated by US projects, so patterns may have shifted.
- Only setup information is used. Product quality, team, marketing and trends are not captured, so the prediction is an early estimate, not a guarantee.
- Only projects that were actually launched are in the data (selection bias).
