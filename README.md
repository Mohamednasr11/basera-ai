# Bassera — AI-Powered Product Launch Decision Assistant API

## Overview

This backend serves the existing Kickstarter product-success model to a Flutter application. The saved joblib artifact is a complete scikit-learn Pipeline, so no preprocessing is recreated or refitted.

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
- `app/api/routes/`: root health and prediction routes
- `app/schemas/prediction.py`: strict Pydantic contract
- `app/services/prediction_service.py`: exact `log1p` transformation and model invocation
- `app/ml/model_loader.py`: cached, thread-safe joblib loading
- `app/core/config.py`: environment configuration
- `model/model.joblib`: copied trained artifact
- `tests/test_prediction.py`: pytest integration tests
- `app/ml/category_mapper.py`: maps Arabic/English UI categories to saved-model categories
- `app/services/financial_converter.py`: converts EGP to USD and derives an initial funding goal
- `app/services/data_quality_engine.py`: computes overall and subcategory data-quality scores
- `app/db/models.py`: SQLAlchemy project and analysis persistence
- `app/services/feature_mapper.py`: exact model feature mapping and assumed goal derivation
- `app/services/pdf_report.py`: HTML/Jinja2 and WeasyPrint PDF export

## Project workflow API

Create a draft with `POST /api/v1/projects`, then save one section at a time with `PATCH /api/v1/projects/{id}` using `step` 0–5. Guest isolation uses `X-Guest-ID`. SQLite is the default; set `DATABASE_URL` for PostgreSQL.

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

## Flutter integration notes

- Send `null` (not `0`) when a numeric field is empty or unknown.
- Send `X-Guest-ID` on every API request.
- Read wizard chips and labels from `data.project_enums` in `GET /api/v1/meta`; `data.enums` contains legacy labels and may remain out of sync.

## Environment variables

Copy `.env.example` and set:

- `APP_NAME`
- `APP_VERSION`
- `ENVIRONMENT`
- `MODEL_PATH`, normally `./model/model.joblib`
- `CORS_ORIGINS`, comma-separated, for example `https://app.example.com,http://localhost`
- `EGP_PER_USD`, default `49.0`, used to convert UI amounts from EGP to USD

Do not use `*` for production if credentials or a restricted Flutter/web origin policy are needed.

## Exact API contract

### GET /

```json
{"success":true,"name":"Bassera — AI-Powered Product Launch Decision Assistant","version":"1.0.0","status":"running","docs":"/docs"}
```

### GET /health

```json
{"success":true,"status":"ok","api_available":true,"model_loaded":true,"model_ready":true,"environment":"development"}
```

### POST /api/v1/predict

Request:

```json
{"main_category":"Technology","country":"US","launch_month":6,"usd_goal":10000,"duration_days":30}
```

Valid categories: `Technology`, `Design`, `Food`, `Fashion`, `Games`, `Crafts`, `Publishing`.

Country must contain exactly two letters; lowercase is normalized to uppercase. Launch month is 1–12. Goal must be positive and finite. Duration is 1–100 days.

Success response:

```json
{"success":true,"data":{"prediction":"Likely to Succeed","model_score":0.676,"score_type":"uncalibrated_score","insights":[],"message":"The model predicts that this campaign may reach its funding goal."}}
```

The other valid prediction label is `Unlikely to Succeed`.

Validation error (HTTP 422):

```json
{"success":false,"error":"validation_error","detail":[{"type":"greater_than_equal","location":["body","launch_month"],"message":"Input should be greater than or equal to 1","input":0}]}
```

A missing model returns HTTP 503; an internal model prediction failure returns HTTP 422.

## UI-aligned contract and data quality

The API accepts the UI field catalog through `product_profile.field_id`; Arabic labels are normalized and mapped to the existing model categories through `app/core/field_catalog.py`. Mappings are approximate and are documented in `docs/ui-api-mapping.md`.

Funding can be sent as `goal_amount` plus `goal_currency` (EGP or USD). `usd_goal` is deprecated and means USD only. EGP conversion uses `EGP_PER_USD` and `FX_DATE` from environment/configuration. A request with no goal skips the model and returns `model_skipped_reason="goal_not_provided"`.

`POST /api/v1/data-quality` computes deterministic section and overall scores. `/insights` and `/readiness` also return `decision_metrics` in EGP using `EGP_PER_USD` and `FX_DATE`. These include unit margin, margin percentage, competitor price position, units needed for the goal, required conversion, monthly marketing units, and ±10% sensitivity. `PRICE_BAND_THRESHOLD` controls the below/within/above heuristic (default 10%). The verdict and blocker list are deterministic and never presented as ML facts. `GET /api/v1/meta` exports field labels, enums, limits, currencies, model metadata and limitations. `docs/openapi.json` is the committed OpenAPI export and `Basera_API.postman_collection.json` is the single Postman collection.

## Flutter Dio example

```dart
import 'package:dio/dio.dart';

Future<Map<String, dynamic>> predictCampaign(Dio dio) async {
  final response = await dio.post(
    'https://your-domain.example/api/v1/predict',
    data: {
      'main_category': 'Technology',
      'country': 'US',
      'launch_month': 6,
      'usd_goal': 10000,
      'duration_days': 30,
    },
  );
  return response.data as Map<String, dynamic>;
}
```

Use `data.prediction`, `data.model_score`, `data.score_type`, `data.insights`, and `data.message`. Do not display `model_score` as a calibrated probability or guarantee.

## Tests

```powershell
python -m pytest -q
```

The tests use the real saved model and cover root, health, valid prediction, missing fields, month, goal, duration, data types, categories, country format, loading failure, and response schema.

## Docker

```powershell
docker build -t product-success-api .
docker run --rm -p 8000:8000 -e PORT=8000 -e CORS_ORIGINS='*' product-success-api
```

## Render or Railway

1. Push the backend directory to GitHub.
2. Create a Web Service.
3. Build command: `pip install -r requirements.txt`.
4. Start command: `uvicorn app.main:app --host 0.0.0.0 --port $PORT`.
5. Set `ENVIRONMENT=production`, `MODEL_PATH=./model/model.joblib`, and explicit production `CORS_ORIGINS`.
6. Verify `/health` and `/api/v1/predict` after deployment.

The model file is included at `model/model.joblib`. No live URL was deployed or verified in this session.

## AI Insights and Product Improvement System

### Architecture

The insights system is deterministic and evidence-based. It does not call a generative AI service or invent project-specific facts.

- `app/schemas/insights.py` defines the optional product profile, recommendations, readiness, model findings and mentor schemas.
- `app/services/insights_service.py` generates recommendations only from supplied profile answers and the existing saved model prediction.
- `app/api/routes/insights.py` exposes insights and readiness endpoints.
- `app/api/routes/mentors.py` exposes integration-ready mentor directory and matching endpoints.

### Product profile

`POST /api/v1/readiness` accepts an optional `product_profile` containing:

- `product_name`
- `product_description`
- `target_audience`
- `problem_solved`
- `prototype_status`
- `customer_validation_status`
- `marketing_preparation_status`
- `manufacturing_readiness_status`
- `estimated_production_cost`
- `estimated_production_cost_currency` (`USD` only)
- Future assessment fields: `estimated_quantity`, `estimated_unit_cost`, `estimated_packaging_cost`, `estimated_shipping_cost`, `estimated_platform_fees`, `estimated_taxes`, and `estimated_contingency`

`estimated_production_cost` means **total estimated production cost**, not unit cost. It is not a complete campaign budget. A complete financial assessment will require quantity, unit cost, packaging, shipping, platform fees, taxes and contingency. Missing or unsupported currencies are reported rather than converted automatically.
- `shipping_fulfillment_status`
- `existing_audience_status`

Allowed readiness values are validated by Pydantic. Missing answers are returned in `missing_information`; they are never inferred as project failures.

### Insights endpoint

`POST /api/v1/insights` combines the backward-compatible prediction fields with an optional `product_profile`:

```json
{
  "main_category": "Technology",
  "country": "US",
  "launch_month": 6,
  "usd_goal": 10000,
  "duration_days": 30,
  "product_profile": {
    "product_name": "Water Monitor",
    "product_description": "A reusable water-monitoring sensor",
    "target_audience": "Small urban households",
    "problem_solved": "Helps detect unusual water use",
    "prototype_status": "prototype_ready",
    "customer_validation_status": "interviews",
    "marketing_preparation_status": "in_progress",
    "manufacturing_readiness_status": "planned",
    "estimated_production_cost": 6000,
    "estimated_production_cost_currency": "USD",
    "shipping_fulfillment_status": "planned",
    "existing_audience_status": "small"
  }
}
```

The response separates three sources:

1. **Model finding:** label and uncalibrated score from the existing Decision Tree Pipeline.
2. **Readiness findings:** traceable conclusions from supplied readiness answers.
3. **General guidance:** clearly identified launch-preparation advice, not a causal claim or success guarantee.

Example structure:

```json
{
  "success": true,
  "data": {
    "overall_assessment": "Needs Improvement",
    "identified_gaps": ["Marketing preparation is incomplete"],
    "recommendations": [],
    "action_plan": [],
    "mentor_needs": ["marketing"],
    "missing_information": [],
    "limitations": [],
    "model_finding": {
      "source": "saved_ml_model",
      "prediction": "Likely to Succeed",
      "model_score": 0.676,
      "score_type": "uncalibrated_score",
      "feature_importance": {
        "main_category": 0.235716,
        "country": 0.017193,
        "launch_month": 0.008736,
        "log_goal_usd": 0.439866,
        "duration_days": 0.298489
      },
      "interpretation": "Historical pattern ranking, not causal evidence or a guaranteed outcome."
    }
  }
}
```

### Recommendation generation

Recommendations are prioritized using the supplied profile:

- `critical`: missing or conflicting customer-demand evidence and known cost risks.
- `high`: product, marketing, cost or fulfillment gaps.
- `medium`: opportunities such as building an audience.
- `low`: reserved for future lower-priority guidance.

Every recommendation contains issue title, category, evidence, solution, steps, priority, effort, outcome and resources. The engine does not infer answers that the user did not provide.

### Mentor discovery

Mentor endpoints are integration-ready but intentionally contain no real profiles:

- `GET /api/v1/mentors` — returns an empty profile directory with `data_status=no_data_source_configured` and `directory_status=verified_data_source_required`.
- `POST /api/v1/mentors/match` — returns the identified needs with `match_status=no_data_source_configured` and never fabricates names, credentials or URLs.

Verified mentor data must come from a future trusted directory or partner platform before profiles can be returned.

## Insights and Readiness Tests

```powershell
python -m pytest -q
python -m pytest -q --cov=app --cov-report=term-missing
```

The suite verifies complete and incomplete profiles, category differences, real model scores, prioritization, relevant recommendations, mentor safety, schema validation and backward compatibility of `POST /api/v1/predict`.

## Audited traceability and action-plan contract

Recommendations and gaps now expose stable IDs and sources:

- `source`: `user_input`, `model_behavior`, or `general_business_guidance`
- `triggered_by`: profile fields that triggered the recommendation
- `evidence_value`: the traceable evidence or reason supplied by the system
- `id`: stable recommendation or gap identifier

The action plan is structured rather than a list of strings:

```json
{
  "id": "action-rec-collect-evidence-1",
  "recommendation_id": "rec-collect-evidence",
  "task": "Interview representative users about the problem",
  "reason": "Direct evidence helps assess demand before committing to a campaign.",
  "priority": "critical",
  "order": 1,
  "completion_condition": "Document evidence that: Interview representative users about the problem",
  "source": "user_input"
}
```

Production-cost comparisons are performed only when `estimated_production_cost_currency` is `USD`, because `usd_goal` is expressed in USD. A missing or unsupported currency is reported as missing information and is never guessed. The system also does not claim that a goal is too high or too low based on production cost alone.

Model explanations include:

- Actual aggregate feature importance from the fitted Decision Tree Pipeline.
- An actual limited Decision Tree decision path for the prediction request.
- Explicit text stating that the output is not causal and the score is uncalibrated.

Mentor directory responses distinguish `no_data_source_configured`, `no_verified_profiles`, and `verified_profiles_available`. Mentor matching currently reports `no_data_source_configured`; no invented people or credentials are returned.
