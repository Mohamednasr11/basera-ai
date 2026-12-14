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
- **Pipeline:** one-hot encoding and standard scaling are inside a scikit-learn Pipeline, so they are fitted on training data only (and on the training folds only during cross-validation).
- **Tuning without peeking:** the regularisation strength C is chosen with 5-fold cross-validation on the training set. The test set is used once, at the end, for the reported numbers.
- **Time-based robustness check:** a second experiment trains on projects launched up to 2015 and tests on later projects, to see whether the model survives time.

## 4. Models
- **Baseline: majority class.** Always predicts the most common outcome ("fail"). Any useful model must beat it.
- **Logistic Regression** (class-weight balanced): chosen parameters {'C': 0.1}. Chosen because it is simple, fast, and its coefficients can be explained to users.

## 5. Results (held-out test set, positive class = successful)
| Model | Accuracy | Balanced acc. | Precision | Recall | F1 | ROC AUC | PR AUC |
|---|---|---|---|---|---|---|---|
| Baseline: majority class | 0.665 | 0.500 | 0.000 | 0.000 | 0.000 | 0.500 | 0.335 |
| Logistic Regression | 0.612 | 0.613 | 0.443 | 0.616 | 0.515 | 0.662 | 0.491 |

Cross-validation on the training set (ROC AUC): 0.661 +/- 0.001.

Confusion matrix of Logistic Regression: TN 13,467, FP 8,607, FN 4,271, TP 6,845. Figures: `roc_curves.png`, `confusion_matrix.png`, `feature_effects.png`.

Time-based check (train up to 2015, test on later years):

| Model | Accuracy | Balanced acc. | Precision | Recall | F1 | ROC AUC | PR AUC |
|---|---|---|---|---|---|---|---|
| Baseline: majority class | 0.640 | 0.500 | 0.000 | 0.000 | 0.000 | 0.500 | 0.360 |
| Logistic Regression | 0.630 | 0.620 | 0.488 | 0.587 | 0.533 | 0.668 | 0.523 |

## 6. Interpretation
- **Model:** Logistic Regression. Its regularisation strength was chosen by 5-fold cross-validation ROC AUC on the training set (0.661 +/- 0.001). The test set played no part in that choice.
- **Versus the baseline:** accuracy 0.612 vs 0.665. The baseline's accuracy only reflects class imbalance: it always predicts 'fail', so it never finds a success (recall 0, ROC AUC 0.5). Balanced accuracy (0.613 vs 0.500), F1 (0.515 vs 0.000) and ROC AUC (0.662 vs 0.500) are the fairer comparison.
- **Ranking quality:** ROC AUC 0.662 is modest. It is the chance that a random successful product gets a higher score than a random failed one (0.5 = coin flip, 1.0 = perfect).
- **Precision 0.443:** when the app says 'Likely to Succeed' it is right about 44% of the time (the share of successes in the data is 33%). **Recall 0.616:** it finds about 62% of the products that really succeeded.
- **Costly error:** 8,607 failed products were labelled 'Likely to Succeed' (false positives), which could encourage a bad launch decision; 4,271 successful products were labelled 'Unlikely' (false negatives), which could discourage a good one.
- **Overfitting check:** training ROC AUC 0.662 vs test ROC AUC 0.662 (gap -0.000). A small gap means the model generalises rather than memorises.
- **Time-based check:** trained on projects launched up to 2015 and tested on later ones, ROC AUC is 0.668 (random split: 0.662). A similar value means the patterns hold over time; a clear drop means the market changes and the model needs fresh data.
- **What the model learned:** doubling the funding goal multiplies the odds of success by 0.83, and +10 campaign days by 0.87 (other inputs fixed). Most favourable levels: country_HK (x1.75), main_category_Design (x1.68), main_category_Games (x1.64); least favourable: main_category_Crafts (x0.55), country_MX (x0.55), country_IT (x0.60). Levels with few projects (small countries) are less reliable.
- **Probability note:** class weights are used to handle imbalance, so the predicted probability is a ranking score, not a calibrated chance of success.

## 7. Limitations
- "Success" means reaching a funding goal on a crowdfunding platform, not sales or profit.
- The data ends in 2018 and is dominated by US projects, so patterns may have shifted.
- Only setup information is used. Product quality, team, marketing and trends are not captured, so the prediction is an early estimate, not a guarantee.
- Only projects that were actually launched are in the data (selection bias).
- Logistic Regression is a linear model, so it cannot capture interactions such as a goal size that works for one category but not another.
