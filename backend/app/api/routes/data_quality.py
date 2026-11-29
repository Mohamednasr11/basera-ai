from fastapi import APIRouter
from pydantic import BaseModel, ConfigDict

from app.schemas.insights import ProductProfile
from app.services.data_quality_engine import DataQualityEngine


class DataQualityRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")
    product_profile: ProductProfile


router = APIRouter(prefix="/api/v1", tags=["data-quality"])


@router.post("/data-quality")
def data_quality(request: DataQualityRequest):
    legacy = DataQualityEngine().calculate_sections(request.product_profile)
    sections = legacy["sections"]
    action_meta = {
        "product": ("complete_product_profile", "أكمل وصف المنتج ونقاط الألم"),
        "pricing_costs": ("add_pricing_numbers", "أدخل سعر البيع والتكلفة والميزانية"),
        "market_research": ("add_competitors", "أضف مستوى الطلب والمنافسين"),
        "customer_validation": ("add_customer_validation", "أضف نتائج التحقق وثقة الأرقام"),
    }
    result = {
        "score": legacy["overall"],
        "sections": {
            "product": sections["product"]["score"],
            "pricing": sections["pricing_costs"]["score"],
            "market_research": sections["market_research"]["score"],
            "validation": sections["customer_validation"]["score"],
        },
        "suggestions": [
            {
                "section": section_name,
                "action": action_meta[legacy_name][0],
                "message_ar": action_meta[legacy_name][1],
            }
            for legacy_name, section_name in (
                ("product", "product"),
                ("pricing_costs", "pricing"),
                ("market_research", "market_research"),
                ("customer_validation", "validation"),
            )
            if sections[legacy_name]["score"] < 100
        ],
        "legacy": legacy,
    }
    return {"success": True, "data": result}
