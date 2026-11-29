from fastapi import FastAPI, Request
from fastapi.exceptions import RequestValidationError
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from fastapi.encoders import jsonable_encoder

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
    allow_methods=["GET", "POST", "PATCH", "DELETE", "OPTIONS"],
    allow_headers=["*"],
)

model_loader = ModelLoader(settings.MODEL_PATH)
prediction_service = PredictionService(model_loader)
insights_service = InsightsService(model_loader, prediction_service)


@app.exception_handler(RequestValidationError)
async def validation_exception_handler(request: Request, exc: RequestValidationError):
    if request.url.path.startswith("/api/v1/projects"):
        lang_ar = request.query_params.get("lang") == "ar" or request.headers.get("accept-language", "").lower().startswith("ar") or request.headers.get("x-lang") == "ar"
        translations = {
            "greater_than_equal": "القيمة يجب ألا تكون أقل من الصفر",
            "greater_than": "القيمة يجب أن تكون أكبر من الصفر",
            "literal_error": "القيمة غير مسموح بها؛ استخدم أحد الخيارات المتاحة",
            "missing": "هذا الحقل مطلوب",
            "string_too_short": "النص قصير جدًا",
            "string_too_long": "النص طويل جدًا",
            "int_parsing": "القيمة يجب أن تكون رقمًا صحيحًا",
            "float_parsing": "القيمة يجب أن تكون رقمًا",
        }
        detail = []
        for error in exc.errors():
            message = translations.get(error.get("type"), "قيمة الحقل غير صالحة") if lang_ar else error.get("msg")
            detail.append({
                "type": error.get("type"),
                "location": error.get("loc"),
                "message": message,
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
    return JSONResponse(
        status_code=422,
        content={
            "detail": {
                "error": "validation_error",
                "detail": jsonable_encoder(exc.errors()),
            }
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

from app.db.database import engine
from app.db.models import Base
from app.api.routes.projects import router as projects_router
from app.api.routes.project_analysis import project_analysis_router

Base.metadata.create_all(bind=engine)
app.include_router(projects_router)
app.include_router(project_analysis_router(prediction_service, insights_service))
