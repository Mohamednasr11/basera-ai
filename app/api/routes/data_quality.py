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
    result = DataQualityEngine().calculate_sections(request.product_profile)
    return {"success": True, "data": result}
