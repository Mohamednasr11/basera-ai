import math
from datetime import datetime
from app.ml.category_mapper import CategoryMapper

FIELD_GOAL_BASE_EGP = {
    "supplements": 150000,
    "sportswear": 200000,
    "gym_equipment": 300000,
    "fitness_accessories": 100000,
    "fitness_store": 250000,
    "new_idea": 150000,
}


def derive_goal(profile: dict) -> dict:
    field = profile.get("field_id") or "new_idea"
    base = FIELD_GOAL_BASE_EGP[field]
    budget = profile.get("marketing_budget")
    currency = profile.get("currency") or "EGP"
    if currency == "EGP":
        marketing = float(budget or 0)
        goal = base + marketing * 10
        goal_currency = "EGP"
    else:
        base_usd = base / 49.0
        marketing = float(budget or 0)
        goal = base_usd + marketing * 10
        goal_currency = "USD"
    return {"goal_amount": round(goal, 2), "goal_currency": goal_currency, "assumed": True,
            "reason": "field-based default plus 10x marketing budget"}


def confidence_to_data_confidence(profile: dict) -> str:
    return {"confident": "high", "close_estimate": "medium", "guess": "low"}.get(profile.get("confidence"), "low")


def map_profile_to_model_features(profile: dict) -> dict:
    field = profile.get("field_id") or "new_idea"
    category = CategoryMapper.map(field)
    country = "EG"
    launch_month = datetime.now().month
    goal = derive_goal(profile)
    goal_usd = goal["goal_amount"] if goal["goal_currency"] == "USD" else goal["goal_amount"] / 49.0
    return {
        "main_category": category,
        "country": country,
        "launch_month": launch_month,
        "log_goal_usd": math.log1p(max(goal_usd, 0.000001)),
        "duration_days": 30,
    }


def limited_estimate(profile: dict) -> dict:
    low = confidence_to_data_confidence(profile) == "low" or profile.get("numbers_unknown") is True
    return {"limited_estimate": low,
            "reason_ar": "التقدير محدود لأن الأرقام غير مؤكدة أو أن الثقة منخفضة" if low else "الأرقام متوفرة بثقة مقبولة"}
