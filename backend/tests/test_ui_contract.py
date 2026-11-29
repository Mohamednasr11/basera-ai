from datetime import datetime

from fastapi.testclient import TestClient

from app.main import app
from app.ml.category_mapper import CategoryMapper
from app.services.financial_converter import FinancialConverter


client = TestClient(app)


def test_arabic_field_alias_normalizes():
    assert CategoryMapper.map("  المكمّلات والتغذية  ") == "Food"


def test_goal_currency_conversion_and_derivation():
    converter = FinancialConverter(49.0)
    assert converter.to_usd(4900, "EGP") == 100
    assert converter.derive_goal_usd(None, None, None, 2450, 10, "EGP") == (500.0, "derived_from_unit_cost")


def test_defaults_and_goal_conflict():
    response = client.post("/api/v1/predict", json={"goal_amount": 4900, "goal_currency": "EGP"})
    assert response.status_code == 200
    data = response.json()["data"]
    assert set(data["defaults_applied"]) == {"launch_month", "duration_days"}
    assert data["goal_used_usd"] == 100

    conflict = client.post("/api/v1/predict", json={"goal_amount": 4900, "usd_goal": 100})
    assert conflict.status_code == 422


def test_missing_goal_now_assumes_placeholder():
    response = client.post("/api/v1/predict", json={})
    assert response.status_code == 200
    data = response.json()["data"]
    assert data["assumptions"]["goal_assumed"] is True
    assert data["assumptions"]["goal_usd"] is not None
    assert data["prediction_basis"]["ar"]


def test_data_quality_formula_and_arabic_meta():
    response = client.post("/api/v1/data-quality", json={"product_profile": {"field_id": "sportswear", "selling_price": 100, "unit_cost": 60, "competitor_prices": [90, 110], "online_sales": False}})
    assert response.status_code == 200
    data = response.json()["data"]
    assert set(data["sections"]) == {"product", "pricing", "market_research", "validation"}

    meta = client.get("/api/v1/meta")
    assert meta.status_code == 200
    assert any(field["arabic_label"] == "الملابس الرياضية" for field in meta.json()["data"]["fields"])


def test_currency_validation_and_forbidden_extra():
    bad_currency = client.post("/api/v1/predict", json={"goal_amount": 100, "goal_currency": "EUR"})
    assert bad_currency.status_code == 422

    extra = client.post("/api/v1/predict", json={"goal_amount": 100, "goal_currency": "USD", "unknown": True})
    assert extra.status_code == 422
