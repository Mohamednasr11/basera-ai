"""
Prediction helper - this is the function your backend API will call.

Command line example:
    python predict.py --category Technology --country US --goal 15000 --days 30 --month 3
"""
import argparse
import math

import joblib
import pandas as pd

_MODEL = None


def load_model(path="model_output/model.joblib"):
    global _MODEL
    if _MODEL is None:
        _MODEL = joblib.load(path)
    return _MODEL


def predict_product(main_category, country, goal_usd, duration_days, launch_month,
                    model_path="model_output/model.joblib"):
    """Return a dict ready to send back as JSON to the Flutter app."""
    if goal_usd <= 0:
        raise ValueError("goal_usd must be greater than 0")
    if not 1 <= duration_days <= 100:
        raise ValueError("duration_days must be between 1 and 100")
    if not 1 <= launch_month <= 12:
        raise ValueError("launch_month must be between 1 and 12")

    row = pd.DataFrame([{
        "main_category": main_category,
        "country": country.upper(),
        "log_goal_usd": math.log1p(goal_usd),
        "duration_days": duration_days,
        "launch_month": launch_month,
    }])
    model = load_model(model_path)
    prob = float(model.predict_proba(row)[0, 1])
    label = "Likely to Succeed" if prob >= 0.5 else "Unlikely to Succeed"
    return {"prediction": label, "success_probability": round(prob, 3)}


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--category", required=True)
    ap.add_argument("--country", default="US")
    ap.add_argument("--goal", type=float, required=True, help="funding goal in USD")
    ap.add_argument("--days", type=int, required=True)
    ap.add_argument("--month", type=int, required=True)
    ap.add_argument("--model", default="model_output/model.joblib")
    a = ap.parse_args()
    print(predict_product(a.category, a.country, a.goal, a.days, a.month, a.model))
