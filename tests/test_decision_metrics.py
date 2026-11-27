from fastapi.testclient import TestClient

from app.main import app


client = TestClient(app)


def call(profile=None, goal_amount=None, goal_currency="EGP", usd_goal=None):
    payload = {"lang": "ar"}
    if profile is not None:
        payload["product_profile"] = profile
    if goal_amount is not None:
        payload["goal_amount"] = goal_amount
        payload["goal_currency"] = goal_currency
    if usd_goal is not None:
        payload["usd_goal"] = usd_goal
    return client.post("/api/v1/insights", json=payload)


def test_egyptian_gym_equipment_healthy_margin():
    response = call({"field_id": "gym_equipment", "selling_price": 15000, "unit_cost": 9000, "price_currency": "EGP", "competitor_prices": [14000, 16000, 18000], "marketing_budget_monthly": 30000, "followers_count": 10000, "estimated_production_cost": 300000, "estimated_production_cost_currency": "EGP"}, 400000)
    assert response.status_code == 200
    dm = response.json()["data"]["decision_metrics"]
    assert dm["currency"] == "EGP"
    assert dm["metrics"]["unit_margin"]["value"] == 6000
    assert dm["metrics"]["margin_pct"]["value"] == 0.4
    assert dm["metrics"]["units_to_recover_goal"]["value"] == 67
    assert dm["metrics"]["required_conversion_pct"]["value"] == 0.0067
    assert dm["metrics"]["monthly_units_to_cover_marketing"]["value"] == 5
    assert dm["verdict"]["status"] == "ready"


def test_egyptian_supplement_negative_margin():
    response = call({"field_id": "supplements_nutrition", "selling_price": 300, "unit_cost": 350, "price_currency": "EGP", "competitor_prices": [280, 300, 320], "followers_count": 5000}, 50000)
    assert response.status_code == 200
    dm = response.json()["data"]["decision_metrics"]
    assert dm["metrics"]["unit_margin"]["value"] == -50
    assert dm["metrics"]["units_to_recover_goal"]["value"] is None
    assert dm["verdict"]["status"] == "not_ready"
    assert dm["verdict"]["blockers"][0]["id"] == "non_positive_unit_margin"


def test_funding_goal_below_production_cost():
    profile = {"field_id": "sportswear", "selling_price": 1200, "unit_cost": 500, "price_currency": "EGP", "estimated_production_cost": 80000, "estimated_production_cost_currency": "EGP", "followers_count": 800}
    response = call(profile, 50000)
    dm = response.json()["data"]["decision_metrics"]
    assert dm["verdict"]["status"] == "ready_with_conditions"
    assert dm["verdict"]["blockers"][0]["id"] == "goal_below_production_cost"


def test_missing_inputs_are_reported_not_fabricated():
    response = call({"field_id": "fitness_store", "followers_count": 0})
    assert response.status_code == 200
    dm = response.json()["data"]["decision_metrics"]
    assert dm["metrics"]["unit_margin"]["value"] is None
    assert "selling_price" in dm["metrics"]["unit_margin"]["missing_inputs"]
    assert "unit_cost" in dm["metrics"]["unit_margin"]["missing_inputs"]
    assert dm["verdict"]["status"] == "ready_with_conditions"


def test_price_position_and_sensitivity_for_fitness_accessories():
    profile = {"field_id": "fitness_accessories", "selling_price": 800, "unit_cost": 400, "price_currency": "EGP", "competitor_prices": [600, 650, 1000], "followers_count": 2000}
    response = call(profile, 60000)
    dm = response.json()["data"]["decision_metrics"]
    price = dm["metrics"]["price_position"]["value"]
    assert price["min"] == 600
    assert price["avg"] == 750
    assert price["max"] == 1000
    assert price["band"] == "within"
    sensitivity = dm["metrics"]["sensitivity"]["value"]
    assert sensitivity["sell_minus_10_cost_plus_10"]["margin_pct"] == 0.388889
    assert dm["metrics"]["required_conversion_pct"]["value"] == 0.075


def test_readiness_includes_decision_metrics():
    response = client.post("/api/v1/readiness", json={"goal_amount": 49000, "goal_currency": "EGP", "product_profile": {"field_id": "sportswear", "selling_price": 900, "unit_cost": 500}})
    assert response.status_code == 200
    data = response.json()["data"]
    assert "decision_metrics" in data
    assert data["decision_metrics"]["metrics"]["units_to_recover_goal"]["value"] == 123
