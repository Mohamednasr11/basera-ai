import json
from pathlib import Path

from fastapi import APIRouter

from app.core.config import settings
from app.core.field_catalog import FIELD_CATALOG


router = APIRouter(prefix="/api/v1", tags=["meta"])


@router.get("/meta")
def meta():
    metrics_path = Path(__file__).resolve().parents[3] / "metrics.json"
    metrics = None
    if metrics_path.is_file():
        try:
            metrics = json.loads(metrics_path.read_text(encoding="utf-8"))
        except (json.JSONDecodeError, OSError):
            metrics = None

    fields = []
    for field_id, item in FIELD_CATALOG.items():
        fields.append({
            "id": field_id,
            "arabic_label": item["ar"],
            "mapped_category": item["category"],
            "mapping_note": item["note"],
        })

    return {
        "success": True,
        "data": {
            "fields": fields,
            "project_enums": {
                "field_id": {
                    "supplements": {"label": "المكملات والتغذية", "provisional": False},
                    "sportswear": {"label": "الملابس الرياضية", "provisional": False},
                    "gym_equipment": {"label": "معدات الجيم", "provisional": False},
                    "fitness_accessories": {"label": "إكسسوارات اللياقة", "provisional": False},
                    "fitness_store": {"label": "متجر لياقة بدنية", "provisional": False},
                    "new_idea": {"label": "فكرة مشروع جديد", "provisional": False},
                },
                "goals": {
                    "new_product_evaluation": {"label": "تقييم منتج جديد", "provisional": False},
                    "competitor_analysis": {"label": "تحليل المنافسين", "provisional": False},
                    "market_opportunity": {"label": "اكتشاف فرص السوق", "provisional": False},
                    "improve_existing_product": {"label": "تطوير منتج حالي", "provisional": False},
                    "full_business_plan": {"label": "بناء خطة عمل متكاملة", "provisional": False},
                },
                "data_mode": {
                    "have_data": {"label": "عندي بيانات جاهزة", "provisional": False},
                    "collecting": {"label": "لسه بجمع المعلومات", "provisional": False},
                },
                "stage": {
                    "idea": {"label": "فكرة قيد الدراسة", "provisional": False},
                    "in_development": {"label": "منتج قيد التطوير", "provisional": False},
                    "prototype": {"provisional": True},
                    "launched": {"provisional": True},
                },
                "audience_segments": {
                    "beginners": {"label": "المبتدئين", "provisional": False},
                    "fitness_enthusiasts": {"label": "المهتمين باللياقة", "provisional": False},
                    "pro_athletes": {"label": "الرياضيين المحترفين", "provisional": False},
                    "trainers": {"label": "المدربين", "provisional": False},
                    "business_owners": {"label": "أصحاب الأعمال", "provisional": False},
                },
                "pain_points": {
                    "high_price": {"label": "السعر مرتفع", "provisional": False},
                    "takes_space": {"label": "المنتج ياخد مساحة كبيرة", "provisional": False},
                    "hard_to_use": {"label": "صعب الاستخدام", "provisional": False},
                    "low_quality": {"label": "الجودة ضعيفة", "provisional": False},
                    "no_warranty": {"label": "مفيش ضمان كويس", "provisional": False},
                    "not_for_beginners": {"label": "مفيش منتج مناسب للمبتدئين", "provisional": False},
                    "other": {"label": "مشكلة أخرى", "provisional": False},
                },
                "demand_strength": {
                    "weak": {"label": "ضعيف", "provisional": False},
                    "medium": {"label": "متوسط", "provisional": False},
                    "strong": {"label": "قوي", "provisional": False},
                    "unsure": {"label": "مش متأكد", "provisional": False},
                },
                "confidence": {
                    "confident": {"label": "متأكد", "provisional": False},
                    "close_estimate": {"label": "تقدير قريب", "provisional": False},
                    "guess": {"label": "مجرد تخمين", "provisional": False},
                },
                "tested_with_customers": {
                    "not_yet": {"label": "لم أختبر الفكرة بعد", "provisional": False},
                    "interviews": {"provisional": True},
                    "pilot": {"provisional": True},
                    "sales": {"provisional": True},
                },
                "online_only": {
                    "yes": {"provisional": True},
                    "no": {"provisional": True},
                    "unsure": {"label": "غير متأكد", "provisional": False},
                },
            },
            "enums": {
                "demand_level": {"weak": "ضعيف", "medium": "متوسط", "strong": "قوي", "unknown": "غير متأكد"},
                "prototype_status": {"not_started": "لم يبدأ", "in_development": "قيد التطوير", "testable": "قابل للاختبار", "prototype_ready": "النموذج الأولي جاهز", "tested_with_users": "تم الاختبار مع المستخدمين"},
                "customer_validation_status": {"none": "لا يوجد", "planned": "مخطط", "interviews": "مقابلات", "surveys": "استبيانات", "preorders": "طلبات مسبقة"},
                "data_confidence": {"high": "عالية", "medium": "متوسطة", "low": "منخفضة"},
                "pain_points": {"high_price": "السعر مرتفع", "takes_space": "المنتج ياخد مساحة كبيرة", "hard_to_use": "صعب الاستخدام", "low_quality": "الجودة ضعيفة", "no_warranty": "مفيش ضمان كويس", "not_for_beginners": "مفيش منتج مناسب للمبتدئين", "other": "مشكلة أخرى"},
            },
            "input_limits": {"product_description": 2000, "target_audience": 1000, "problem_solved": 1000, "unique_value": 500, "duration_days": [1, 100], "launch_month": [1, 12], "competitor_prices_max": 100},
            "currencies": ["EGP", "USD"],
            "model": {"name": "logistic_regression", "version": settings.APP_VERSION, "metrics": metrics},
            "limitations": ["The score is uncalibrated.", "The saved model is not a guarantee of campaign success.", "The UI product fields do not alter the ML model directly."],
            "disclaimer": {"ar": "درجة النموذج غير معايرة وليست نسبة نجاح مؤكدة.", "en": "The model score is uncalibrated and is not a guaranteed success percentage."},
        },
    }
