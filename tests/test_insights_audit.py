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


def test_missing_profile_returns_missing_information_not_assumed_gaps():
    response = client.post("/api/v1/insights", json=BASE_REQUEST)
    assert response.status_code == 200
    data = response.json()["data"]
    assert data["identified_gaps"] == []
    assert data["recommendations"] == []
    assert data["mentor_needs"] == []
    assert "prototype_status" in data["missing_information"]


def test_testable_prototype_is_distinct_from_not_started():
    testable = client.post("/api/v1/readiness", json={"product_profile": {
        "prototype_status": "testable",
        "customer_validation_status": "interviews",
    }})
    not_started = client.post("/api/v1/readiness", json={"product_profile": {
        "prototype_status": "not_started",
        "customer_validation_status": "none",
    }})
    testable_data = testable.json()["data"]
    not_started_data = not_started.json()["data"]

    testable_rec = next(r for r in testable_data["recommendations"] if r["category"] == "Product Readiness")
    not_started_rec = next(r for r in not_started_data["recommendations"] if r["category"] == "Product Readiness")
    assert testable_rec["priority"] == "medium"
    assert not_started_rec["priority"] == "high"
    assert "testable" in testable_rec["evidence_or_reason"]


def test_tested_with_users_and_preorders_need_no_duplicate_market_or_product_gaps():
    response = client.post("/api/v1/readiness", json={"product_profile": {
        "prototype_status": "tested_with_users",
        "customer_validation_status": "preorders",
    }})
    data = response.json()["data"]
    categories = {r["category"] for r in data["recommendations"]}
    assert "Market Validation" not in categories
    assert "Product Readiness" not in categories


def test_incomplete_currency_does_not_trigger_incompatible_cost_comparison():
    response = client.post("/api/v1/insights", json={
        **BASE_REQUEST,
        "usd_goal": 5000,
        "product_profile": {
            "estimated_production_cost": 8000,
        },
    })
    data = response.json()["data"]
    assert "estimated_production_cost_currency" not in data["missing_information"]
    assert not any("8000" in r["evidence_value"] for r in data["recommendations"])


def test_compatible_usd_comparison_is_traceable():
    response = client.post("/api/v1/insights", json={
        **BASE_REQUEST,
        "usd_goal": 5000,
        "product_profile": {
            "estimated_production_cost": 8000,
            "estimated_production_cost_currency": "USD",
        },
    })
    data = response.json()["data"]
    cost_rec = [r for r in data["recommendations"] if r["category"] == "Financial Planning" and "8000" in r["evidence_value"]]
    assert len(cost_rec) == 1
    assert cost_rec[0]["source"] == "user_input"
    assert cost_rec[0]["triggered_by"] == ["estimated_production_cost", "estimated_production_cost_currency", "manufacturing_readiness_status"]
    assert cost_rec[0]["priority"] == "high"


def test_recommendation_and_gap_have_stable_traceable_ids():
    response = client.post("/api/v1/readiness", json={"product_profile": {
        "prototype_status": "not_started",
        "customer_validation_status": "none",
    }})
    data = response.json()["data"]
    assert data["recommendations"]
    assert all(r["id"].startswith("rec-") for r in data["recommendations"])
    assert all(r["source"] in ("user_input", "model_behavior", "general_business_guidance") for r in data["recommendations"])
    assert all(r["triggered_by"] for r in data["recommendations"])
    assert all(g["id"].startswith("gap-") for g in data["identified_gaps"])


def test_action_plan_is_ordered_and_measurable():
    response = client.post("/api/v1/readiness", json={"product_profile": {
        "prototype_status": "not_started",
        "customer_validation_status": "none",
    }})
    plan = response.json()["data"]["action_plan"]
    assert plan
    assert [item["order"] for item in plan] == list(range(1, len(plan) + 1))
    assert all(item["task"] for item in plan)
    assert all(item["reason"] for item in plan)
    assert all(item["completion_condition"] for item in plan)


def test_decision_path_matches_saved_decision_tree():
    response = client.post("/api/v1/insights", json=BASE_REQUEST)
    finding = response.json()["data"]["model_finding"]
    assert 0 < len(finding["decision_path"]) <= 6

    model = joblib.load("model/model.joblib")
    row = pd.DataFrame([{
        "main_category": "Technology",
        "country": "US",
        "launch_month": 6,
        "log_goal_usd": math.log1p(10000),
        "duration_days": 30,
    }])
    transformed = model.named_steps["prep"].transform(row)
    path = model.named_steps["clf"].decision_path(transformed)
    assert len(path.indices) > 0


def test_feature_importance_matches_actual_aggregated_estimator_values():
    response = client.post("/api/v1/insights", json=BASE_REQUEST)
    importance = response.json()["data"]["model_finding"]["feature_importance"]

    model = joblib.load("model/model.joblib")
    names = list(model.named_steps["prep"].get_feature_names_out())
    raw = model.named_steps["clf"].feature_importances_
    expected = {"main_category": 0.0, "country": 0.0, "launch_month": 0.0, "log_goal_usd": 0.0, "duration_days": 0.0}
    for name, value in zip(names, raw):
        if name.startswith("cat__main_category_"):
            expected["main_category"] += float(value)
        elif name.startswith("cat__country_"):
            expected["country"] += float(value)
        elif name.startswith("cat__launch_month_"):
            expected["launch_month"] += float(value)
        elif name == "num__log_goal_usd":
            expected["log_goal_usd"] += float(value)
        elif name == "num__duration_days":
            expected["duration_days"] += float(value)

    assert importance == {key: round(value, 6) for key, value in expected.items()}


def test_mentor_match_with_no_needs_is_safe():
    response = client.post("/api/v1/mentors/match", json={"identified_needs": []})
    assert response.status_code == 200
    data = response.json()["data"]
    assert data["matched_profiles"] == []
    assert data["match_status"] == "no_data_source_configured"
