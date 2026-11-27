from pathlib import Path

import pytest
from fastapi.testclient import TestClient

from app.main import app, model_loader
from app.ml.model_loader import ModelLoader


client = TestClient(app)
VALID_REQUEST = {
    "main_category": "Technology",
    "country": "US",
    "launch_month": 6,
    "usd_goal": 10000,
    "duration_days": 30,
}


def test_root():
    response = client.get("/")
    assert response.status_code == 200
    assert response.json()["success"] is True


def test_health():
    response = client.get("/health")
    assert response.status_code == 200
    body = response.json()
    assert body["api_available"] is True
    assert body["model_ready"] is True


def test_valid_prediction():
    response = client.post("/api/v1/predict", json=VALID_REQUEST)
    assert response.status_code == 200
    body = response.json()
    assert body["success"] is True
    assert body["data"]["prediction"] in ("Likely to Succeed", "Unlikely to Succeed")
    assert 0 <= body["data"]["model_score"] <= 1
    assert body["data"]["score_type"] == "uncalibrated_score"
    assert isinstance(body["data"]["insights"], list)


def test_missing_optional_duration_uses_default():
    payload = dict(VALID_REQUEST)
    del payload["duration_days"]
    response = client.post("/api/v1/predict", json=payload)
    assert response.status_code == 200
    assert response.json()["success"] is True


@pytest.mark.parametrize("month", [0, 13])
def test_invalid_month(month):
    payload = {**VALID_REQUEST, "launch_month": month}
    response = client.post("/api/v1/predict", json=payload)
    assert response.status_code == 422


@pytest.mark.parametrize("goal", [0, -1])
def test_invalid_funding_goal(goal):
    payload = {**VALID_REQUEST, "usd_goal": goal}
    response = client.post("/api/v1/predict", json=payload)
    assert response.status_code == 422


@pytest.mark.parametrize("duration", [0, 101])
def test_invalid_duration(duration):
    payload = {**VALID_REQUEST, "duration_days": duration}
    response = client.post("/api/v1/predict", json=payload)
    assert response.status_code == 422


@pytest.mark.parametrize("field,value", [
    ("launch_month", "6"),
    ("usd_goal", "10000"),
])
def test_ui_numeric_strings_are_rejected(field, value):
    payload = {**VALID_REQUEST, field: value}
    response = client.post("/api/v1/predict", json=payload)
    assert response.status_code == 422


def test_country_format():
    response = client.post("/api/v1/predict", json={**VALID_REQUEST, "country": "USA"})
    assert response.status_code == 422


def test_unknown_category_maps_to_supported_fallback():
    response = client.post("/api/v1/predict", json={**VALID_REQUEST, "main_category": "Unknown"})
    assert response.status_code == 200


def test_model_loading_failure():
    missing_loader = ModelLoader(Path("missing-model.joblib"))
    assert missing_loader.is_ready() is False


def test_prediction_response_schema():
    response = client.post("/api/v1/predict", json=VALID_REQUEST)
    assert set(response.json().keys()) == {"success", "data"}
    data = response.json()["data"]
    assert {"prediction", "model_score", "score_type", "insights", "message"}.issubset(data)
    assert "warnings" in data
    assert "defaults_applied" in data
