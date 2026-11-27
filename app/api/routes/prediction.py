from fastapi import APIRouter, HTTPException

from app.ml.model_loader import ModelLoadError
from app.schemas.prediction import PredictionRequest, PredictionResponse
from app.services.prediction_service import PredictionError, PredictionService

router = APIRouter(prefix="/api/v1", tags=["prediction"])


def prediction_router(service: PredictionService) -> APIRouter:
    @router.post("/predict", response_model=PredictionResponse)
    def predict(request: PredictionRequest):
        try:
            return service.predict(request)
        except ModelLoadError as exc:
            raise HTTPException(status_code=503, detail="The prediction model is unavailable") from exc
        except PredictionError as exc:
            raise HTTPException(status_code=422, detail="The model could not produce a prediction") from exc

    return router
