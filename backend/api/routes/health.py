from fastapi import APIRouter

from app.core.config import settings
from app.ml.model_loader import ModelLoader

router = APIRouter(tags=["health"])


def health_router(model_loader: ModelLoader) -> APIRouter:
    @router.get("/health")
    def health():
        ready = model_loader.is_ready()
        return {
            "success": True,
            "status": "ok" if ready else "degraded",
            "api_available": True,
            "model_loaded": ready,
            "model_ready": ready,
            "environment": settings.ENVIRONMENT,
        }

    return router
