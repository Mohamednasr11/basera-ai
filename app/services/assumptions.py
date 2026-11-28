from datetime import datetime

PREDICTION_BASIS = {
    "ar": "يستخدم النموذج فقط فئة المنتج، الدولة، شهر الإطلاق، هدف التمويل والمدة. تم تدريبه على بيانات Kickstarter وهو مؤشر مرجعي غير معاير وليس ضمانًا للنجاح.",
    "en": "The model uses only category, country, launch month, funding goal and duration. It is trained on Kickstarter data and is a reference indicator, not a guarantee.",
}

FIELD_GOAL_BASE_EGP = {
    "supplements": 150000,
    "sportswear": 200000,
    "gym_equipment": 300000,
    "fitness_accessories": 100000,
    "fitness_store": 250000,
    "new_idea": 150000,
}


def derive_placeholder_goal(profile: dict | object | None = None, egp_per_usd: float = 49.0) -> tuple[float, str, str]:
    profile = profile or {}
    if isinstance(profile, dict):
        field_id = profile.get("field_id") or "new_idea"
        budget = float(profile.get("marketing_budget") or profile.get("marketing_budget_monthly") or 0)
        currency = profile.get("currency") or profile.get("price_currency") or "EGP"
    else:
        field_id = getattr(profile, "field_id", None) or "new_idea"
        budget = float(getattr(profile, "marketing_budget", None) or getattr(profile, "marketing_budget_monthly", None) or 0)
        currency = getattr(profile, "currency", None) or getattr(profile, "price_currency", None) or "EGP"
    base = FIELD_GOAL_BASE_EGP.get(field_id, 150000)
    if currency == "USD":
        return round((base / egp_per_usd) + (budget * 10), 2), "USD", "field base / fx + 10x marketing budget placeholder"
    return round(base + (budget * 10), 2), "EGP", "field base + 10x marketing budget placeholder"


def build_assumptions(goal_assumed: bool, goal_usd: float | None, country: str = "EG", duration_days: int = 30, launch_month: int | None = None) -> dict:
    return {
        "goal_assumed": goal_assumed,
        "goal_usd": round(goal_usd, 6) if goal_usd is not None else None,
        "country": country,
        "duration_days": duration_days,
        "launch_month": launch_month or datetime.now().month,
    }
