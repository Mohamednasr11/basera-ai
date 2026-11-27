from fastapi import APIRouter, HTTPException

from app.ml.model_loader import ModelLoadError
from app.schemas.insights import InsightsRequest, InsightsResponse, ReadinessRequest, ReadinessResponse
from app.services.insights_service import InsightsService
from app.services.prediction_service import PredictionError

router = APIRouter(prefix="/api/v1", tags=["insights"])


def insights_router(service: InsightsService) -> APIRouter:
    @router.post("/insights", response_model=InsightsResponse)
    def insights(request: InsightsRequest):
        try:
            return service.build_insights(request)
        except ModelLoadError:
            raise HTTPException(status_code=503, detail="The prediction model is unavailable")
        except PredictionError:
            raise HTTPException(status_code=422, detail="The model could not produce a prediction")

    @router.post("/readiness", response_model=ReadinessResponse)
    def readiness(request: ReadinessRequest):
        return {"success": True, "data": service.build_readiness(request)}

    return router
