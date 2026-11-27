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
            "enums": {
                "demand_level": {"weak": "ضعيف", "medium": "متوسط", "strong": "قوي", "unknown": "غير متأكد"},
                "prototype_status": {"not_started": "لم يبدأ", "in_development": "قيد التطوير", "testable": "قابل للاختبار", "prototype_ready": "النموذج الأولي جاهز", "tested_with_users": "تم الاختبار مع المستخدمين"},
                "customer_validation_status": {"none": "لا يوجد", "planned": "مخطط", "interviews": "مقابلات", "surveys": "استبيانات", "preorders": "طلبات مسبقة"},
                "data_confidence": {"high": "عالية", "medium": "متوسطة", "low": "منخفضة"},
            },
            "input_limits": {"product_description": 2000, "target_audience": 1000, "problem_solved": 1000, "unique_value": 500, "duration_days": [1, 100], "launch_month": [1, 12], "competitor_prices_max": 100},
            "currencies": ["EGP", "USD"],
            "model": {"name": "saved_ml_pipeline", "version": settings.APP_VERSION, "metrics": metrics},
            "limitations": ["The score is uncalibrated.", "The saved model is not a guarantee of campaign success.", "The UI product fields do not alter the ML model directly."],
            "disclaimer": {"ar": "درجة النموذج غير معايرة وليست نسبة نجاح مؤكدة.", "en": "The model score is uncalibrated and is not a guaranteed success percentage."},
        },
    }
