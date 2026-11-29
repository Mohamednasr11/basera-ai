import math

import joblib
import pandas as pd
from fastapi.testclient import TestClient

from app.main import app


client = TestClient(app)

BASE_REQUEST = {
    "main_category": "Technology",
    "country": "US",
    "launch_month": 6,
    "usd_goal": 10000,
    "duration_days": 30,
}

COMPLETE_PROFILE = {
    "product_name": "Water Monitor",
    "product_description": "A compact reusable water-monitoring sensor",
    "target_audience": "Small urban households",
    "problem_solved": "Helps users detect unusual water use",
    "prototype_status": "prototype_ready",
    "customer_validation_status": "preorders",
    "marketing_preparation_status": "ready",
    "manufacturing_readiness_status": "ready",
    "estimated_production_cost": 6000,
    "estimated_production_cost_currency": "USD",
    "shipping_fulfillment_status": "ready",
    "existing_audience_status": "established",
}


def test_insights_missing_profile_explains_missing_information():
    response = client.post("/api/v1/insights", json=BASE_REQUEST)
    assert response.status_code == 200
    data = response.json()["data"]
    assert data["overall_assessment"] == "Needs More Information"
    assert "product_name" in data["missing_information"]
    assert "prototype_status" in data["missing_information"]
    assert "customer_validation_status" in data["missing_information"]
    assert data["model_finding"]["source"] == "saved_ml_model"
    assert data["model_finding"]["score_type"] == "uncalibrated_score"
    assert all("guarantee" not in recommendation["expected_outcome"].lower() for recommendation in data["recommendations"])


def test_readiness_complete_profile_has_no_missing_information():
    response = client.post("/api/v1/readiness", json={"product_profile": COMPLETE_PROFILE})
    assert response.status_code == 200
    data = response.json()["data"]
    assert data["missing_information"]
    assert data["recommendations"] == []


def test_readiness_incomplete_profile_has_relevant_recommendations():
    profile = {
        "prototype_status": "not_started",
        "customer_validation_status": "none",
        "marketing_preparation_status": "not_started",
        "manufacturing_readiness_status": "no_plan",
        "shipping_fulfillment_status": "unknown",
        "existing_audience_status": "none",
    }
    response = client.post("/api/v1/readiness", json={"product_profile": profile})
    assert response.status_code == 200
    data = response.json()["data"]
    assert data["overall_assessment"] == "Needs More Information"
    categories = {item["category"] for item in data["recommendations"]}
    assert {"Market Validation", "Product Readiness", "Marketing Strategy", "Financial Planning", "Production & Fulfillment"}.issubset(categories)
    priorities = [item["priority"] for item in data["recommendations"]]
    priority_rank = {"critical": 0, "high": 1, "medium": 2, "low": 3}
    assert priorities == sorted(priorities, key=priority_rank.get)


def test_recommendation_fields_are_complete_and_no_causation_claim():
    response = client.post("/api/v1/readiness", json={"product_profile": {
        "prototype_status": "not_started",
        "customer_validation_status": "none",
    }})
    assert response.status_code == 200
    recommendations = response.json()["data"]["recommendations"]
    required = {
        "id", "source", "triggered_by", "evidence_value",
        "issue_title", "category", "why_it_matters", "evidence_or_reason",
        "suggested_solution", "actionable_steps", "priority", "estimated_effort",
        "expected_outcome", "related_resources",
    }
    assert recommendations
    assert all(set(item) == required for item in recommendations)


def test_cost_above_goal_produces_traceable_financial_review():
    request = {**BASE_REQUEST, "usd_goal": 5000, "product_profile": {
        **COMPLETE_PROFILE,
        "estimated_production_cost": 8000,
    }}
    response = client.post("/api/v1/insights", json=request)
    assert response.status_code == 200
    recommendations = response.json()["data"]["recommendations"]
    cost_items = [item for item in recommendations if "8000" in item["evidence_or_reason"]]
    assert len(cost_items) == 1
    assert "8000" in cost_items[0]["evidence_or_reason"]
    assert cost_items[0]["priority"] == "high"


def test_insights_for_different_categories_use_real_prediction():
    for category in ("Technology", "Design", "Food", "Fashion", "Games", "Crafts", "Publishing"):
        response = client.post("/api/v1/insights", json={**BASE_REQUEST, "main_category": category})
        assert response.status_code == 200
        finding = response.json()["data"]["model_finding"]
        assert finding["prediction"] in ("Likely to Succeed", "Unlikely to Succeed")
        assert 0 <= finding["model_score"] <= 1


def test_insights_model_score_matches_direct_saved_pipeline():
    direct_model = joblib.load("model/model.joblib")
    row = pd.DataFrame([{
        "main_category": "Technology",
        "country": "US",
        "launch_month": 6,
        "log_goal_usd": math.log1p(10000),
        "duration_days": 30,
    }])
    raw_score = float(direct_model.predict_proba(row)[0, 1])

    response = client.post("/api/v1/insights", json=BASE_REQUEST)
    assert response.status_code == 200
    finding = response.json()["data"]["model_finding"]
    assert finding["model_score"] == round(raw_score, 6)


def test_existing_prediction_endpoint_remains_backward_compatible():
    response = client.post("/api/v1/predict", json=BASE_REQUEST)
    assert response.status_code == 200
    data = response.json()["data"]
    assert {"prediction", "model_score", "score_type", "insights", "message"}.issubset(data)
    assert data["insights"] == []


def test_mentor_directory_is_empty_and_not_claimed_verified():
    response = client.get("/api/v1/mentors")
    assert response.status_code == 200
    data = response.json()["data"]
    assert data["profiles"] == []
    assert data["directory_status"] == "verified_data_source_required"
    assert data["data_status"] == "no_data_source_configured"


def test_mentor_match_returns_no_fabricated_profiles():
    response = client.post("/api/v1/mentors/match", json={
        "identified_needs": ["marketing", "crowdfunding"],
        "country": "US",
        "languages": ["English"],
    })
    assert response.status_code == 200
    data = response.json()["data"]
    assert data["matched_profiles"] == []
    assert data["identified_needs"] == ["marketing", "crowdfunding"]
    assert data["match_status"] == "no_data_source_configured"


def test_mentor_match_rejects_unknown_need():
    response = client.post("/api/v1/mentors/match", json={
        "identified_needs": ["random-expert"],
    })
    assert response.status_code == 422


def test_readiness_request_rejects_ui_extra_fields():
    response = client.post("/api/v1/readiness", json={
        "product_profile": {},
        "unexpected": True,
    })
    assert response.status_code == 422


def test_profile_rejects_unknown_status():
    response = client.post("/api/v1/readiness", json={
        "product_profile": {"prototype_status": "perfect"},
    })
    assert response.status_code == 422
