from fastapi.testclient import TestClient

from app.main import app
from app.ml.category_mapper import CategoryMapper
from app.services.financial_converter import FinancialConverter
from app.services.data_quality_engine import DataQualityEngine


client = TestClient(app)


def test_arabic_gym_categories_map_to_supported_ml_categories():
    assert CategoryMapper.map("معدات الجيم") == "Fashion"
    assert CategoryMapper.map("المكملات والتغذية") == "Food"
    assert CategoryMapper.map("الملابس الرياضية") == "Fashion"
    assert CategoryMapper.map("إكسسوارات اللياقة") == "Fashion"
    assert CategoryMapper.map("متجر لياقة بدنية") == "Fashion"


def test_financial_converter_supports_egp_and_unit_cost_goal():
    converter = FinancialConverter(egp_per_usd=49.0)
    assert converter.to_usd(4900, "EGP") == 100
    assert converter.initial_goal_usd(None, "EGP", None, 2450, 10) == 500


def test_missing_campaign_fields_use_defaults_and_return_200():
    response = client.post("/api/v1/predict", json={
        "main_category": "معدات الجيم",
        "country": "eg",
        "goal_currency": "EGP",
        "usd_goal": 4900,
    })
    assert response.status_code == 200
    body = response.json()
    assert body["success"] is True
    assert body["data"]["score_type"] == "uncalibrated_score"


def test_ui_profile_extra_fields_are_accepted():
    response = client.post("/api/v1/readiness", json={
        "product_profile": {
            "product_name": "حزام تمارين",
            "competitor_prices": [20, 25, 30],
            "followers_count": 1200,
            "online_sales": True,
            "customer_confidence_score": 72,
            "preorders_count": 15,
            "market_research_status": "completed",
        }
    })
    assert response.status_code == 200


def test_insights_returns_complete_data_quality_sections():
    response = client.post("/api/v1/insights", json={
        "main_category": "متجر لياقة بدنية",
        "country": "EG",
        "goal_currency": "EGP",
        "usd_goal": 49000,
        "product_profile": {
            "product_name": "حزام تمارين",
            "product_description": "وسيلة لتتبع التدريب",
            "prototype_status": "testable",
            "customer_validation_status": "interviews",
            "estimated_production_cost": 98000,
            "estimated_production_cost_currency": "EGP",
            "competitor_prices": [500, 650],
            "followers_count": 500,
        },
    })
    assert response.status_code == 200
    quality = response.json()["data"]["data_quality"]
    assert set(quality) == {
        "data_quality_score",
        "product_data_quality",
        "pricing_cost_quality",
        "market_research_quality",
        "customer_validation_quality",
    }
    assert all(0 <= value <= 100 for value in quality.values())


def test_data_quality_engine_returns_bounded_percentages():
    quality = DataQualityEngine().calculate(None)
    assert quality["data_quality_score"] == 0
    assert all(0 <= value <= 100 for value in quality.values())
