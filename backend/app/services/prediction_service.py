import math
from datetime import datetime

import pandas as pd

from app.core.config import settings
from app.ml.category_mapper import CategoryMapper
from app.ml.model_loader import ModelLoader
from app.schemas.prediction import PredictionRequest
from app.services.financial_converter import FinancialConverter
from app.services.assumptions import build_assumptions, PREDICTION_BASIS


class PredictionError(RuntimeError):
    pass


class PredictionService:
    def __init__(self, model_loader: ModelLoader):
        self.model_loader = model_loader

    def _base_response(self, request: PredictionRequest, warnings: list[str], defaults: list[str], goal_used: float | None, goal_source: str | None, converter: FinancialConverter) -> dict:
        return {
            "success": True,
            "data": {
                "prediction": None,
                "model_score": None,
                "score_type": None,
                "insights": [],
                "message": "The ML model was skipped because no campaign goal was provided.",
                "warnings": warnings,
                "defaults_applied": defaults,
                "goal_used_usd": goal_used,
                "fx_rate": converter.egp_per_usd,
                "fx_date": settings.FX_DATE,
                "goal_source": goal_source,
                "model_version": settings.APP_VERSION,
                "disclaimer": {
                    "ar": "درجة النموذج غير معايرة وليست نسبة نجاح مؤكدة.",
                    "en": "The model score is uncalibrated and is not a guaranteed success percentage.",
                },
                "lang": request.lang,
                "model_finding": None,
                "model_skipped_reason": "goal_not_provided",
                "assumptions": build_assumptions(False, None, request.country, 30, request.launch_month),
                "prediction_basis": PREDICTION_BASIS,
            },
        }

    def predict(self, request: PredictionRequest) -> dict:
        converter = FinancialConverter(settings.EGP_PER_USD)
        defaults = []
        if request.launch_month is None:
            defaults.append("launch_month")
        if request.duration_days is None:
            defaults.append("duration_days")
        launch_month = request.launch_month or datetime.now().month
        duration_days = request.duration_days or 30

        goal_assumed = request.goal_amount is None and request.usd_goal is None
        if goal_assumed:
            profile = getattr(request, "product_profile", None) or {}
            from app.services.assumptions import derive_placeholder_goal
            assumed_amount, assumed_currency, _ = derive_placeholder_goal(profile, converter.egp_per_usd)
            request.goal_amount = assumed_amount
            request.goal_currency = assumed_currency

        goal_used, goal_source = converter.derive_goal_usd(
            request.goal_amount,
            request.goal_currency,
            request.usd_goal,
            request.unit_cost,
            request.estimated_quantity,
            request.goal_currency,
        )
        if goal_used is None:
            warnings = ["country_not_in_training_data"] if request.country == "EG" else []
            return self._base_response(request, warnings, defaults, None, None, converter)

        model = self.model_loader.load()
        trained_countries = self.model_loader.trained_country_values()
        warnings = [] if not trained_countries or request.country in trained_countries else ["country_not_in_training_data"]
        profile = getattr(request, "product_profile", None)
        if isinstance(profile, dict):
            category_source = profile.get("field_id") or request.main_category or "new_idea"
        else:
            category_source = (profile.field_id if profile is not None and profile.field_id is not None else request.main_category or "new_idea")
        category = CategoryMapper.map(category_source)
        row = pd.DataFrame([{
            "main_category": category,
            "country": request.country,
            "launch_month": launch_month,
            "log_goal_usd": math.log1p(max(goal_used, 0.000001)),
            "duration_days": duration_days,
        }])
        try:
            score = float(model.predict_proba(row)[0, 1])
            prediction = "Likely to Succeed" if score >= 0.5 else "Unlikely to Succeed"
        except Exception as exc:
            raise PredictionError("The model could not produce a prediction") from exc

        if request.lang == "ar":
            message = "النموذج أعطى مؤشراً غير معاير؛ لا يضمن النجاح ولا الفشل."
        else:
            message = "The model returned an uncalibrated score; it does not guarantee success or failure."

        return {
            "success": True,
            "data": {
                "prediction": prediction,
                "model_score": round(score, 6),
                "score_type": "uncalibrated_score",
                "insights": [],
                "message": message,
                "warnings": warnings,
                "defaults_applied": defaults,
                "goal_used_usd": round(goal_used, 6),
                "fx_rate": converter.egp_per_usd,
                "fx_date": settings.FX_DATE,
                "goal_source": goal_source,
                "model_version": settings.APP_VERSION,
                "disclaimer": {
                    "ar": "درجة النموذج غير معايرة وليست نسبة نجاح مؤكدة.",
                    "en": "The model score is uncalibrated and is not a guaranteed success percentage.",
                },
                "lang": request.lang,
                "model_finding": {
                    "prediction": prediction,
                    "model_score": round(score, 6),
                    "score_type": "uncalibrated_score",
                },
                "model_skipped_reason": None,
                "assumptions": build_assumptions(goal_assumed, goal_used, request.country, duration_days, launch_month),
                "prediction_basis": PREDICTION_BASIS,
            },
        }
