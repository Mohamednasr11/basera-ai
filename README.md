# 🎯 بصيرة • BASSERA AI
### AI-Powered Product Feasibility & Launch Decision Assistant

![Python](https://img.shields.io/badge/Python-3.14-3776AB?style=for-the-badge&logo=python&logoColor=white)
![FastAPI](https://img.shields.io/badge/FastAPI-0.165-009688?style=for-the-badge&logo=fastapi&logoColor=white)
![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-Auth-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)
![Machine Learning](https://img.shields.io/badge/ML-Scikit--Learn-F7931E?style=for-the-badge&logo=scikit-learn&logoColor=white)
![Tests](https://img.shields.io/badge/Tests-96%2F96%20Passed-brightgreen?style=for-the-badge&logo=pytest&logoColor=white)

---

## 📖 Overview | عن المشروع

**بصيرة (Bassera AI)** هو نظام متكامل ومساعد ذكي لاتخاذ قرارات إطلاق المنتجات الجديدة وتقييم الجدوى الاقتصادية والفنية للمشاريع الناشئة قبل استثمار الأموال أو الموارد.

يساعد المنصة ريادي الأعمال وصناع المنتجات على تقييم أفكارهم من خلال نموذج تعلّم آلي (Machine Learning) مدرّب على أكثر من **165,000+ مشروع إطلاق حقيقي**، بالإضافة إلى محرك لقياس جودة البيانات، وتحليل الهوامش المالية وحساب نقطة التعادل، وصولاً إلى استخراج تقرير PDF تفصيلي باللغة العربية جاهز للمشاركة.

> **Bassera AI** is a comprehensive decision support system and feasibility assistant for startups and new product launches. It evaluates product viability using a Machine Learning pipeline trained on 165,000+ real campaign outcomes, combined with a deterministic Data Quality Engine, unit economics analysis, and localized Arabic PDF report exports.

---

## ⚡ Key Features | المميزات الرئيسية

| الميزة / Feature | الوصف / Description |
| :--- | :--- |
| 📋 **معالج التقييم التفاعلي (6-Step Wizard)** | خطوات منظمة لبناء ملف المشروع: المعلومات الأساسية، تفاصيل المنتج، تحليل السوق والمنافسين، الماليات، والتجربة الميدانية. |
| 📊 **محرك جودة البيانات (Data Quality Engine)** | تقييم فوري لمدى اكتمال وجودة البيانات المدخلة (0-100%) مع تقديم توصيات واضحة لإكمال النواقص. |
| 🤖 **التنبؤ الذكي بنجاح المشروع (ML Success Predictor)** | استخدام خط إنتاج تعلم آلي (Scikit-Learn Pipeline) مدرّب على بيانات واقعية للتنبؤ باحتمالية نجاح الإطلاق. |
| 💰 **التحليل المالي وهامش الربحية (Unit Economics & Margins)** | حساب هامش الربح، نسبة التكلفة للسعر، عدد الوحدات المطلوبة لتحقيق الهدف، وتحليل الحساسية المالية (±10%). |
| 📄 **توليد تقارير PDF احترافية (Arabic PDF Generation)** | تصميم وتوليد تقارير جدوى رسمية متكاملة باللغة العربية بلمسة واحدة باستخدام مكتبة ReportLab. |
| 🔒 **أمان وعزل بيانات المستخدمين (Auth & Multi-Tenancy)** | مصادقة آمنة عبر Firebase Authentication، وتأمين البيانات لكل مستخدم مع دعم وضع الزائر (Guest Mode). |

---

## 📱 Mobile App Screenshots | صور التطبيق

<div align="center">

| الشاشة الرئيسية وإدخال البيانات | خطوات إكمال الملف | التقييم والنتائج |
| :---: | :---: | :---: |
| <img src="App-ScreenShots/mobile/Shot%20(7).png" width="240" alt="Home Screen"/> | <img src="App-ScreenShots/mobile/Shot%20(8).png" width="240" alt="Wizard Step 1"/> | <img src="App-ScreenShots/mobile/Shot%20(9).png" width="240" alt="Wizard Step 2"/> |

| التحليل المالي والجدوى | جودة البيانات والتوصيات | التقرير والتفاصيل |
| :---: | :---: | :---: |
| <img src="App-ScreenShots/mobile/Shot%20(10).png" width="240" alt="Financial Analysis"/> | <img src="App-ScreenShots/mobile/Shot%20(11).png" width="240" alt="Data Quality"/> | <img src="App-ScreenShots/mobile/Shot%20(12).png" width="240" alt="Report & Insights"/> |

</div>

---

## 🏗️ System Architecture | البنية البرمجية

```mermaid
graph TD
    A[📱 Flutter Mobile App] -->|HTTP / Dio Client| B[⚡ FastAPI Backend]
    B -->|Firebase Token Verification| C[🔐 Firebase Admin / Auth]
    B -->|Predict Request| D[🤖 Scikit-Learn Pipeline]
    D -->|Cached Model| E[(model.joblib)]
    B -->|ORM & Persistence| F[(SQLite / PostgreSQL DB)]
    B -->|Generate PDF Report| G[📄 ReportLab PDF Generator]
    G -->|Streaming Response| A
```

---

## 🧠 Machine Learning Model | نموذج الذكاء الاصطناعي

- **إعداد البيانات (Dataset):** أكثر من **378,661 مشروعاً**، تم تدريب النموذج على مجموعة فرعية تحتوي على **165,948 مشروعاً** في قطاعات المنتجات المختلفة.
- **خوارزمية النموذج (Model Architecture):** `DecisionTreeClassifier` داخل `Pipeline` يشتمل على:
  - `OneHotEncoder` للمتغيرات الفئوية (`main_category`, `country`, `launch_month`).
  - `StandardScaler` للمتغيرات الرقمية (`log_goal_usd`, `duration_days`).
- **معايير التقييم (Test Metrics):**
  - **ROC AUC:** `0.694`
  - **Recall:** `0.662`
  - **Balanced Accuracy:** `0.637`

---

## 📂 Repository Structure | هيكل المشروعي

```text
bassera_ai/
├── backend/                       # 🐍 Python FastAPI Backend
│   ├── app/
│   │   ├── api/routes/            # REST API Endpoints (projects, predict, analyze, etc.)
│   │   ├── core/                  # Configuration & Auth Verification
│   │   ├── db/                    # SQLAlchemy Database Models & Sessions
│   │   ├── ml/                    # ML Model Loader & Category Mapping
│   │   ├── services/              # Data Quality, Financial Converter & PDF Engine
│   │   └── main.py                # FastAPI App Entrypoint
│   ├── model/                     # Trained ML Model (model.joblib)
│   ├── tests/                     # Pytest Suite (96 Tests)
│   └── requirements.txt           # Python Dependencies
│
├── lib/                           # 📱 Flutter Cross-Platform Mobile App
│   ├── core/                      # Constants, Themes, Utilities & Networking
│   ├── data/                      # Repositories & Data Providers
│   ├── features/                  # UI Screens & Logic (Onboarding, Wizard, Analysis, Dashboard)
│   └── main.dart                  # Flutter App Entrypoint
│
├── App-ScreenShots/               # 📷 UI Screenshots & Demos
│   └── mobile/
│
└── requirements.txt               # Root Dependencies Link
```

---

## 🚀 How to Run & Test | طريقة التشغيل والتجربة

### 1️⃣ تشغيل الباكإند (Backend Setup)

#### المقتضيات (Prerequisites):
- Python 3.10+ (تم التطوير والتجربة على Python 3.14)

#### الخطوات (Steps):

```powershell
# 1. الانتقال لمجلد الباكإند
cd backend

# 2. إنشاء وتفعيل البيئة الافتراضية
python -m venv .venv
.\.venv\Scripts\Activate.ps1

# 3. تثبيت المكتبات المطلوبة
pip install -r requirements.txt

# 4. تشغيل السيرفر
python -m uvicorn app.main:app --reload --host 127.0.0.1 --port 8000
```

🌐 **روابط التوثيق التفاعلي (Interactive API Docs):**
- Swagger UI: [http://127.0.0.1:8000/docs](http://127.0.0.1:8000/docs)
- ReDoc: [http://127.0.0.1:8000/redoc](http://127.0.0.1:8000/redoc)

---

### 2️⃣ تشغيل تطبيق الفلاتر (Flutter App Setup)

#### المقتضيات (Prerequisites):
- Flutter SDK (3.x or higher)
- Android Studio / Emulator or Physical Device

#### الخطوات (Steps):

```powershell
# 1. تثبيت حزم الفلاتر
flutter pub get

# 2. تشغيل التطبيق على المحاكي أو الجهاز
flutter run
```

---

### 3️⃣ تشغيل الاختبارات تلقائياً (Running Automated Tests)

لاختبار الباكإند والتأكد من سلامة كود الـ API والـ PDF والنموذج:

```powershell
cd backend
$env:TESTING="true"; python -m pytest -v
```

---

## 🛠️ Tech Stack | التقنيات المستخدمة

- **Backend Framework:** FastAPI (Python)
- **Database:** SQLite / PostgreSQL (SQLAlchemy ORM)
- **Authentication:** Firebase Admin SDK & Google OAuth2 Public Certs
- **Machine Learning:** Scikit-Learn, Pandas, NumPy, Joblib
- **PDF Generation:** ReportLab, Jinja2, Arabic-Reshaper, Python-Bidi
- **Mobile Frontend:** Flutter, Dart, Dio, Material Design 3
- **Testing:** Pytest, Pytest-Cov

---

## 📄 License

هذا المشروع متاح للاستخدام الأكاديمي والمهني برخصة مفتوحة المصدر.  
Developed with ❤️ by the **Bassera AI Team** 99% ME.
