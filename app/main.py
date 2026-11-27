from fastapi import FastAPI, Request
from fastapi.exceptions import RequestValidationError
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse

from app.api.routes.health import health_router
from app.api.routes.insights import insights_router
from app.api.routes.mentors import mentors_router
from app.api.routes.prediction import prediction_router
from app.api.routes.data_quality import router as data_quality_router
from app.api.routes.meta import router as meta_router
from app.core.config import settings
from app.ml.model_loader import ModelLoader
from app.services.prediction_service import PredictionService
from app.services.insights_service import InsightsService

app = FastAPI(title=settings.APP_NAME, version=settings.APP_VERSION)

app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.CORS_ORIGINS,
    allow_credentials=True,
    allow_methods=["GET", "POST", "OPTIONS"],
    allow_headers=["*"],
)

model_loader = ModelLoader(settings.MODEL_PATH)
prediction_service = PredictionService(model_loader)
insights_service = InsightsService(model_loader, prediction_service)


@app.exception_handler(RequestValidationError)
async def validation_exception_handler(request: Request, exc: RequestValidationError):
    detail = []
    for error in exc.errors():
        detail.append({
            "type": error.get("type"),
            "location": error.get("loc"),
            "message": error.get("msg"),
            "input": error.get("input"),
        })
    return JSONResponse(
        status_code=422,
        content={
            "success": False,
            "error": "validation_error",
            "detail": detail,
        },
    )


@app.exception_handler(Exception)
async def unhandled_exception_handler(request: Request, exc: Exception):
    return JSONResponse(
        status_code=500,
        content={
            "success": False,
            "error": "internal_error",
            "detail": "An unexpected error occurred",
        },
    )


@app.get("/", tags=["root"])
def root():
    return {
        "success": True,
        "name": settings.APP_NAME,
        "version": settings.APP_VERSION,
        "status": "running",
        "docs": "/docs",
    }


app.include_router(health_router(model_loader))
app.include_router(prediction_router(prediction_service))
app.include_router(insights_router(insights_service))
app.include_router(mentors_router(insights_service))
app.include_router(meta_router)
app.include_router(data_quality_router)
