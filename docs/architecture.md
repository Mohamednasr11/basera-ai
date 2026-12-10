# 🏗️ Bassera AI — System Architecture Specification

## Overview

**Bassera AI (بصيرة)** is an AI-powered product launch decision assistant and feasibility study system. It combines a cross-platform Flutter mobile application with a high-performance Python FastAPI backend, a machine learning prediction pipeline (Scikit-Learn `logistic_regression` v2.0.0), a deterministic Data Quality engine, unit-economics calculators, and dynamic Arabic PDF report generation.

---

## High-Level Architecture Diagram

```mermaid
graph TD
    A[📱 Flutter Mobile App] -->|HTTPS / REST API| B[⚡ FastAPI Backend]
    A -->|Auth State| C[🔐 Firebase Authentication]
    B -->|ID Token Verification| C
    B -->|Predict Request| D[🤖 Scikit-Learn Pipeline]
    D -->|Cached Artifact| E[(model/model.joblib)]
    B -->|ORM & Persistence| F[(SQLite / PostgreSQL Database)]
    B -->|Generate PDF Report| G[📄 ReportLab / WeasyPrint Engine]
    G -->|Streaming PDF Response| A
```

---

## Architectural Layers & Components

### 1. 📱 Mobile Frontend (Flutter)
- **Framework:** Flutter 3.x / Dart (Null Safety)
- **Architecture Pattern:** Clean Architecture + BLoC/Cubit Pattern
- **Key Modules:**
  - `core/`: Network client (Dio with auto-retry & Firebase Auth token interceptor), Themes (Light & Dynamic Dark Mode), Localization, Utility Helpers, and Reusable UI Components.
  - `features/authentication/`: Firebase Email/Password Authentication & Guest Mode fallback.
  - `features/dashboard/`: Home Tab, Tools Grid, Quick Activity Banner, and Pull-Cord Lamp Theme Toggle.
  - `features/planYourProject/`: Guided 6-Step Feasibility Wizard (Basics, Product, Market, Financials, Validation, Review).
  - `features/dataQuality/`: Deterministic Data Quality scoring ring (0–100%) and section completeness breakdown.
  - `features/analysis/`: Analysis Results, Executive Summary, Feature Importance visualization, and localized PDF downloading.
  - `features/saved_projects/`: Local and cloud saved project drafts management.

### 2. ⚡ Backend API Service (FastAPI)
- **Framework:** FastAPI 0.165.0 (Python 3.14 / 3.11 Docker container)
- **Key Services:**
  - `PredictionService`: Handles requests to the machine learning pipeline, converts currencies (EGP to USD), and computes `log1p(goal_usd)`.
  - `DataQualityEngine`: Computes deterministic section scores (`product`, `pricing`, `market_research`, `validation`) and improvement suggestions.
  - `FinancialConverter`: Converts prices between EGP and USD using `EGP_PER_USD = 49.0` and derives initial campaign goals.
  - `PdfReportService`: Generates localized Arabic PDF reports using ReportLab and Jinja2 HTML/CSS templates.

### 3. 🤖 Machine Learning Model (v2.0.0)
- **Algorithm:** `LogisticRegression` inside a Scikit-learn `Pipeline` (with `OneHotEncoder` and `StandardScaler`).
- **Trained Dataset:** Kaggle "Kickstarter Projects" dataset (165,948 product-like campaigns).
- **Pre-Launch Features (5 Input Features):**
  1. `main_category` (Technology, Design, Food, Fashion, Games, Crafts, Publishing - mapped from UI `field_id`)
  2. `country` (Two-letter ISO code, e.g. US, GB, EG, FR, JP, MX)
  3. `launch_month` (1–12, defaults to current month if absent)
  4. `log_goal_usd` (`log1p(usd_goal)`)
  5. `duration_days` (1–100 days, defaults to 30 if absent)
- **Output:**
  - `prediction`: `"Likely to Succeed"` or `"Unlikely to Succeed"`
  - `model_score`: Uncalibrated score value
  - `score_type`: `"uncalibrated_score"`

### 4. 🗄️ Persistence & Database
- **ORM:** SQLAlchemy
- **Database Engine:** SQLite (default for local development & testing) / PostgreSQL (for production).
- **Models:**
  - `Project`: Stores owner ID, status (`draft` / `analyzed`), step index, and JSON profile.
  - `Analysis`: Stores project snapshot, generated timestamp, model version, and analysis JSON result.

### 5. 🔐 Authentication & Guest Mode Security
- **Firebase Auth:** Users sign up/login via Firebase.
- **Token Verification:** FastAPI verifies Firebase ID Tokens or falls back to Google OAuth2 x509 Public Key Certificate verification.
- **Guest Isolation:** Unauthenticated users are assigned guest tokens (`X-Guest-ID`) ensuring isolated sandbox storage.

---

## Data Flow Architecture

```
User Input (Wizard Steps) 
   ──> Data Quality Check (0-100%) 
   ──> POST /api/v1/projects/{id}/analyze 
   ──> Feature Mapping & Goal Derivation 
   ──> Logistic Regression Pipeline (v2.0.0) 
   ──> Persist Analysis Record 
   ──> Return Prediction, Insights & Unit Economics 
   ──> Export Arabic PDF Report
```
