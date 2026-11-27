import math

import pandas as pd

from app.ml.model_loader import ModelLoader
from app.schemas.prediction import PredictionRequest


class PredictionError(RuntimeError):
    pass


class PredictionService:
    def __init__(self, model_loader: ModelLoader):
        self.model_loader = model_loader

    def predict(self, request: PredictionRequest) -> dict:
        try:
            model = self.model_loader.load()
        except Exception:
            raise

        row = pd.DataFrame([{
            "main_category": request.main_category,
            "country": request.country.upper(),
            "launch_month": request.launch_month,
            "log_goal_usd": math.log1p(request.usd_goal),
            "duration_days": request.duration_days,
        }])

        try:
            score = float(model.predict_proba(row)[0, 1])
            label = "Likely to Succeed" if score >= 0.5 else "Unlikely to Succeed"
        except Exception as exc:
            raise PredictionError("The model could not produce a prediction") from exc

        message = (
            "The model predicts that this campaign may reach its funding goal."
            if score >= 0.5
            else "The model predicts that this campaign may not reach its funding goal."
        )

        return {
            "success": True,
            "data": {
                "prediction": label,
                "model_score": round(score, 3),
                "score_type": "uncalibrated_score",
                "insights": [],
                "message": message,
            },
        }
