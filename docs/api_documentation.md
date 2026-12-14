# 🔌 Bassera AI — REST API Documentation

## Base URL & Environment

- **Local Base URL:** `http://127.0.0.1:8000`
- **Docker Base URL:** `http://127.0.0.1:7860` or `http://localhost:8000`
- **Interactive OpenAPI Documentation:** `http://127.0.0.1:8000/docs`
- **ReDoc Documentation:** `http://127.0.0.1:8000/redoc`

---

## Authentication & Headers

| Header | Description |
| :--- | :--- |
| `Authorization` | `Bearer <FIREBASE_ID_TOKEN>` (Required for authenticated user endpoints) |
| `X-Guest-ID` | Unique guest ID string for unauthenticated guest mode sandbox isolation |
| `X-Lang` | Language header (`ar` or `en`) |
| `Content-Type` | `application/json` |

---

## Core API Endpoints

### 1. Root & Health Check

#### `GET /`
Returns API metadata and documentation link.

**Response (200 OK):**
```json
{
  "success": true,
  "name": "Bassera — AI-Powered Product Launch Decision Assistant",
  "version": "2.0.0",
  "status": "running",
  "docs": "/docs"
}
```

#### `GET /health`
Returns system, database, and ML model readiness.

**Response (200 OK):**
```json
{
  "success": true,
  "status": "ok",
  "api_available": true,
  "model_loaded": true,
  "model_ready": true,
  "environment": "development"
}
```

---

### 2. Meta Catalog

#### `GET /api/v1/meta`
Returns field labels, project enums, input constraints, currency options, ML model metadata, and limitations.

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "fields": [...],
    "project_enums": {...},
    "input_limits": {"duration_days": [1, 100], "launch_month": [1, 12]},
    "currencies": ["EGP", "USD"],
    "model": {
      "name": "logistic_regression",
      "version": "2.0.0",
      "metrics": null
    },
    "limitations": [
      "The score is uncalibrated.",
      "The saved model is not a guarantee of campaign success."
    ],
    "disclaimer": {
      "ar": "درجة النموذج غير معايرة وليست نسبة نجاح مؤكدة.",
      "en": "The model score is uncalibrated and is not a guaranteed success percentage."
    }
  }
}
```

---

### 3. Machine Learning Prediction & Insights

#### `POST /api/v1/predict`
Predicts product launch outcome using the Scikit-Learn Logistic Regression v2.0.0 model.

> **Note:** Send either `goal_amount` + `goal_currency` or `usd_goal`. Do **not** send both `goal_amount` and `usd_goal` in the same request.

**Request Body:**
```json
{
  "main_category": "Technology",
  "country": "US",
  "launch_month": 6,
  "goal_amount": 10000,
  "goal_currency": "USD",
  "duration_days": 30,
  "lang": "ar"
}
```

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "prediction": "Likely to Succeed",
    "model_score": 0.576631,
    "score_type": "uncalibrated_score",
    "insights": [],
    "message": "النموذج أعطى مؤشراً غير معاير؛ لا يضمن النجاح ولا الفشل.",
    "warnings": [],
    "defaults_applied": [],
    "goal_used_usd": 10000.0,
    "fx_rate": 49.0,
    "fx_date": "2026-01-01",
    "goal_source": "entered",
    "model_version": "2.0.0",
    "disclaimer": {
      "ar": "درجة النموذج غير معايرة وليست نسبة نجاح مؤكدة.",
      "en": "The model score is uncalibrated and is not a guaranteed success percentage."
    },
    "lang": "ar",
    "model_finding": {
      "prediction": "Likely to Succeed",
      "model_score": 0.576631,
      "score_type": "uncalibrated_score"
    },
    "assumptions": {
      "goal_assumed": false,
      "goal_usd": 10000.0,
      "country": "US",
      "duration_days": 30,
      "launch_month": 6
    }
  }
}
```

---

### 4. Project Feasibility CRUD & Analysis Workflow

#### `POST /api/v1/projects`
Creates a new draft project feasibility profile.

**Request Body:**
```json
{
  "field_id": "gym_equipment",
  "goals": ["new_product_evaluation"],
  "data_mode": "collecting"
}
```

#### `PATCH /api/v1/projects/{id}`
Updates a step (0–5) in the project profile.

#### `POST /api/v1/projects/{id}/data-quality`
Computes deterministic data quality score (0–100%) and section breakdown.

#### `POST /api/v1/projects/{id}/analyze`
Runs full ML prediction, data quality scoring, mentor matching, and persists the analysis snapshot.

#### `GET /api/v1/projects/{id}/report.pdf?lang=ar`
Generates and streams an official Arabic PDF feasibility report document (`application/pdf`).

---

## Postman Collection

The official single Postman collection is committed at:
`Basera_API.postman_collection.json`
