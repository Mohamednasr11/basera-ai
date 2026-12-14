# Bassera AI — Python FastAPI Backend Service (v2.0.0)

## Overview

This backend serves the **Bassera AI Product Launch Feasibility Model** to the Flutter application and external REST clients. The saved `model/model.joblib` artifact is a complete Scikit-learn Pipeline incorporating preprocessing (`OneHotEncoder`, `StandardScaler`) and a tuned `LogisticRegression` classifier (v2.0.0).

---

## 🚀 Quickstart & Local Setup

```powershell
# 1. Create and activate virtual environment
python -m venv .venv
.\.venv\Scripts\Activate.ps1

# 2. Install dependencies
pip install -r requirements.txt

# 3. Run FastAPI server
python -m uvicorn app.main:app --host 127.0.0.1 --port 8000
```

🌐 **Interactive API Documentation:**
- Swagger UI: `http://127.0.0.1:8000/docs`
- ReDoc: `http://127.0.0.1:8000/redoc`

---

## 🐳 Docker Setup

```powershell
# Build Docker image
docker build -t bassera-backend .

# Run Docker container
docker run -p 8000:8000 -e PORT=8000 bassera-backend
```

Or using **Docker Compose**:
```powershell
docker compose up --build
```

---

## 🤖 Machine Learning Model Specs (v2.0.0)

- **Algorithm:** `LogisticRegression(class_weight="balanced", max_iter=2000)`
- **Pipeline Preprocessing:**
  - `OneHotEncoder(handle_unknown="ignore")` for `main_category`, `country`, `launch_month`
  - `StandardScaler()` for `log_goal_usd` and `duration_days`
- **Features (5 Pre-launch Inputs):**
  1. `main_category` (Technology, Design, Food, Fashion, Games, Crafts, Publishing)
  2. `country` (Two-letter ISO code)
  3. `launch_month` (1–12)
  4. `log_goal_usd` (`log1p(goal_usd)`)
  5. `duration_days` (1–100)
- **Score Output:** `uncalibrated_score` (`Likely to Succeed` or `Unlikely to Succeed`).

---

## 🧪 Automated Testing

```powershell
$env:TESTING="true"; python -m pytest -v
```

The test suite covers:
- System & health check endpoints (`GET /`, `GET /health`)
- Meta catalog endpoint (`GET /api/v1/meta`)
- ML prediction endpoints (`POST /api/v1/predict`, `POST /api/v1/insights`)
- Projects CRUD & multi-step wizard saving
- Data quality scoring engine
- Firebase Auth ID token verification and guest account isolation
- ReportLab Arabic PDF generation
