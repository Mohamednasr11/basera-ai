# Bassera — AI-Powered Product Launch Decision Assistant API

## Overview

This backend serves the existing Kickstarter product-success model to a Flutter application. The saved joblib artifact is a complete scikit-learn Pipeline, so no preprocessing is recreated or refitted.

## Environment Variables & Firebase Security Setup

Set the following environment variables before starting the backend:

- `FIREBASE_SERVICE_ACCOUNT_JSON`: (Recommended for Render/HuggingFace deployment) The raw JSON string of your Firebase Service Account Private Key file.
- `GOOGLE_APPLICATION_CREDENTIALS`: File path to your Firebase Service Account JSON file (e.g. `D:\secrets\bassera-service-account.json`).
- `FIREBASE_PROJECT_ID` or `GOOGLE_CLOUD_PROJECT`: Your Firebase Project ID string (default: `bassera-ai`).

> **Security Note**: Never commit service account JSON files to git. Keep them in `.gitignore` or pass them as environment secrets in deployment.

### Development Start Command

```powershell
$env:GOOGLE_CLOUD_PROJECT = "bassera-ai"
python -m uvicorn app.main:app --host 127.0.0.1 --port 8000
```

## ML discovery

- Problem: binary classification of whether a crowdfunding campaign reached its funding goal.
- Dataset: `ks-projects-201801.csv`, 378,661 raw rows. The product-category subset used for training contained 165,948 projects from 2009–2017.
- Pre-launch features: `main_category`, `country`, `launch_month`, `usd_goal_real`, and `duration_days`.
- Funding goal is transformed as `log_goal_usd = log1p(usd_goal)`.
- Launch month is categorical. The saved pipeline applies one-hot encoding to categorical fields and standard scaling to `log_goal_usd` and `duration_days`.
- Actual saved model: `DecisionTreeClassifier`, selected in the complete training script as the model with the best cross-validation ROC AUC. It uses `class_weight="balanced"`, max depth 12, minimum leaf size 200, and the Pipeline's fitted preprocessing.
- Held-out test metrics: accuracy 0.629, balanced accuracy 0.637, precision 0.462, recall 0.662, F1 0.545, ROC AUC 0.694.
- `model_score` is an uncalibrated positive-class score, not a true probability or guaranteed success percentage.
- Limitations: the data ends in 2018, is US-heavy, omits product quality, team, marketing and trends, and defines success only as reaching a crowdfunding funding goal.

## Architecture

- `app/main.py`: application setup, CORS and exception handlers
- `app/core/auth_verification.py`: Firebase ID Token verification via `firebase_admin`
- `app/api/routes/`: root health, projects CRUD, data quality, prediction and report routes
- `app/schemas/prediction.py`: strict Pydantic contract
- `app/services/prediction_service.py`: exact `log1p` transformation and model invocation
- `app/ml/model_loader.py`: cached, thread-safe joblib loading
- `app/core/config.py`: environment configuration
- `model/model.joblib`: copied trained artifact
- `tests/test_account_isolation.py`: pytest account isolation and token verification tests
- `app/ml/category_mapper.py`: maps Arabic/English UI categories to saved-model categories
- `app/services/financial_converter.py`: converts EGP to USD and derives an initial funding goal
- `app/services/data_quality_engine.py`: computes overall and subcategory data-quality scores
- `app/db/models.py`: SQLAlchemy project and analysis persistence
- `app/services/feature_mapper.py`: exact model feature mapping and assumed goal derivation
- `app/services/pdf_report.py`: HTML/Jinja2 and WeasyPrint PDF export

## Project workflow API

Create a draft with `POST /api/v1/projects`, then save one section at a time with `PATCH /api/v1/projects/{id}` using `step` 0–5. Every project is strictly isolated by the authenticated Firebase user token UID (`Authorization: Bearer <token>`).

- `POST /api/v1/projects`
- `PATCH /api/v1/projects/{id}`
- `GET /api/v1/projects/{id}`
- `GET /api/v1/projects`
- `DELETE /api/v1/projects/{id}`
- `POST /api/v1/projects/{id}/analyze`
- `GET /api/v1/projects/{id}/report`
- `GET /api/v1/projects/{id}/report.pdf?lang=ar`

Missing goals are derived from field defaults plus 10× marketing budget and returned with `assumed=true`. See `docs/field_mapping.md` for model features and field usage.

## Install and run

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
python -m uvicorn app.main:app --host 127.0.0.1 --port 8000
```

Swagger is at `http://127.0.0.1:8000/docs`; ReDoc is at `/redoc`.

## Tests

```powershell
python -m pytest -q
```

The tests cover root, health, valid prediction, missing fields, month, goal, duration, account isolation, 401 unauthorized tokens, 404 cross-account access, and response schema.
