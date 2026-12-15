import os
import pytest
from fastapi.testclient import TestClient
from app.main import app

client = TestClient(app)

TEST_HEADERS = {
    "Authorization": "Bearer test-token-uid-12345",
    "Content-Type": "application/json",
}


def test_predict_rejects_negative_goal_amount():
    """Predict API must reject negative goal_amount (HTTP 422)."""
    response = client.post(
        "/api/v1/predict",
        json={
            "main_category": "Technology",
            "country": "EG",
            "goal_amount": -50000,
            "goal_currency": "EGP",
            "duration_days": 30,
        },
    )
    assert response.status_code == 422


def test_predict_rejects_negative_usd_goal():
    """Predict API must reject negative usd_goal (HTTP 422)."""
    response = client.post(
        "/api/v1/predict",
        json={
            "main_category": "Technology",
            "country": "US",
            "usd_goal": -1000,
            "duration_days": 30,
        },
    )
    assert response.status_code == 422


def test_predict_rejects_invalid_country_code():
    """Predict API must reject non-2-letter ISO country codes (HTTP 422)."""
    response = client.post(
        "/api/v1/predict",
        json={
            "main_category": "Technology",
            "country": "EGYPT",
            "goal_amount": 50000,
            "goal_currency": "EGP",
        },
    )
    assert response.status_code == 422


def test_predict_rejects_conflicting_goals():
    """Predict API must reject sending both goal_amount and usd_goal (HTTP 422)."""
    response = client.post(
        "/api/v1/predict",
        json={
            "main_category": "Technology",
            "country": "EG",
            "goal_amount": 50000,
            "usd_goal": 1000,
        },
    )
    assert response.status_code == 422


def test_unit_cost_exceeding_selling_price_generates_warning():
    """Project patch generates unit_cost_not_below_selling_price warning badge when unit_cost >= selling_price."""
    # 1. Create project
    created = client.post(
        "/api/v1/projects",
        json={"field_id": "sportswear", "goals": ["new_product_evaluation"]},
        headers=TEST_HEADERS,
    )
    assert created.status_code == 201
    pid = created.json()["data"]["id"]

    # 2. Patch finance step with unit_cost (500) > selling_price (200)
    patched = client.patch(
        f"/api/v1/projects/{pid}",
        json={
            "step": 4,
            "profile": {
                "selling_price": 200,
                "unit_cost": 500,
                "numbers_unknown": False,
                "currency": "EGP",
            },
        },
        headers=TEST_HEADERS,
    )
    assert patched.status_code == 200
    warnings = patched.json()["data"]["warnings"]
    assert any(w["code"] == "unit_cost_not_below_selling_price" for w in warnings)


def test_unauthenticated_requests_are_rejected():
    """Protected endpoints reject requests without Authorization header (HTTP 401)."""
    response = client.post(
        "/api/v1/projects",
        json={"field_id": "gym_equipment"},
    )
    assert response.status_code == 401
