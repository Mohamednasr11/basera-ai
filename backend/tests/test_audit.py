import json
import os
import subprocess
import sys
from pathlib import Path

from fastapi.testclient import TestClient

from app.main import app, model_loader


client = TestClient(app)
VALID_REQUEST = {
    "main_category": "Technology",
    "country": "US",
    "launch_month": 6,
    "usd_goal": 10000,
    "duration_days": 30,
}


def test_application_import_and_real_model_load():
    assert app.title == "Bassera — AI-Powered Product Launch Decision Assistant"
    assert model_loader.load() is not None


def test_real_prediction_for_all_supported_categories():
    for category in ("Technology", "Design", "Food", "Fashion", "Games", "Crafts", "Publishing"):
        response = client.post("/api/v1/predict", json={**VALID_REQUEST, "main_category": category})
        assert response.status_code == 200
        body = response.json()
        assert body["success"] is True
        assert {"prediction", "model_score", "score_type", "insights", "message"}.issubset(body["data"])
        assert 0 <= body["data"]["model_score"] <= 1


def test_lowercase_country_is_accepted_and_normalized():
    response = client.post("/api/v1/predict", json={**VALID_REQUEST, "country": "us"})
    assert response.status_code == 200


def test_unknown_country_uses_pipeline_unknown_category_handling():
    response = client.post("/api/v1/predict", json={**VALID_REQUEST, "country": "ZZ"})
    assert response.status_code == 200


def test_ui_extra_request_field_is_rejected():
    response = client.post("/api/v1/predict", json={**VALID_REQUEST, "unexpected": "value", "followers_count": 100})
    assert response.status_code == 422


def test_boolean_values_are_rejected_for_numeric_fields():
    for field in ("launch_month", "usd_goal", "duration_days"):
        response = client.post("/api/v1/predict", json={**VALID_REQUEST, field: True})
        assert response.status_code == 422


def test_null_optional_goal_uses_ui_fallback():
    response = client.post("/api/v1/predict", json={**VALID_REQUEST, "usd_goal": None})
    assert response.status_code == 200


def test_missing_model_endpoint_returns_503(monkeypatch):
    monkeypatch.setattr(model_loader, "_model", None)
    monkeypatch.setattr(model_loader, "model_path", Path("missing-model-audit.joblib"))

    health = client.get("/health")
    assert health.status_code == 200
    assert health.json()["status"] == "degraded"
    assert health.json()["model_ready"] is False

    prediction = client.post("/api/v1/predict", json=VALID_REQUEST)
    assert prediction.status_code == 503
    assert prediction.json()["detail"] == "The prediction model is unavailable"


def test_internal_predict_proba_failure_returns_safe_422(monkeypatch):
    class BrokenModel:
        def predict_proba(self, row):
            raise RuntimeError("private model implementation detail")

    monkeypatch.setattr(model_loader, "_model", BrokenModel())

    response = client.post("/api/v1/predict", json=VALID_REQUEST)
    assert response.status_code == 422
    assert response.json() == {
        "detail": "The model could not produce a prediction"
    }


def test_unhandled_service_error_returns_safe_500(monkeypatch):
    from app.main import prediction_service

    def broken_predict(request):
        raise RuntimeError("sensitive internal traceback")

    monkeypatch.setattr(prediction_service, "predict", broken_predict)
    isolated_client = TestClient(app, raise_server_exceptions=False)

    response = isolated_client.post("/api/v1/predict", json=VALID_REQUEST)
    assert response.status_code == 500
    assert response.json() == {
        "success": False,
        "error": "internal_error",
        "detail": "An unexpected error occurred",
    }


def test_cors_preflight_for_configured_origin():
    response = client.options(
        "/api/v1/predict",
        headers={
            "Origin": "https://flutter.example",
            "Access-Control-Request-Method": "POST",
        },
    )
    assert response.status_code == 200
    assert response.headers.get("access-control-allow-origin") in (
        "https://flutter.example",
        "*",
    )


def test_cors_actual_request_exposes_configured_origin():
    response = client.get("/", headers={"Origin": "https://flutter.example"})
    assert response.status_code == 200
    assert response.headers.get("access-control-allow-origin") in (
        "https://flutter.example",
        "*",
    )


def test_environment_variables_override_defaults():
    env = os.environ.copy()
    env.update({
        "APP_NAME": "QA API",
        "APP_VERSION": "9.9.9",
        "ENVIRONMENT": "qa",
        "CORS_ORIGINS": "https://one.example, https://two.example",
        "MODEL_PATH": "C:/qa/model.joblib",
    })
    code = (
        "from app.core.config import settings; "
        "print(json.dumps({"
        "'name':settings.APP_NAME,'version':settings.APP_VERSION,"
        "'environment':settings.ENVIRONMENT,'cors':settings.CORS_ORIGINS,"
        "'model_path':str(settings.MODEL_PATH)}))"
    )
    completed = subprocess.run(
        [sys.executable, "-c", "import json; " + code],
        cwd=Path(__file__).resolve().parents[1],
        env=env,
        capture_output=True,
        text=True,
        check=True,
    )
    result = json.loads(completed.stdout.strip())
    assert result == {
        "name": "QA API",
        "version": "9.9.9",
        "environment": "qa",
        "cors": ["https://one.example", "https://two.example"],
        "model_path": str(Path("C:/qa/model.joblib")),
    }
