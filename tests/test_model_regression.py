import hashlib
import math

import joblib
import pandas as pd
from fastapi.testclient import TestClient

from app.main import app


client = TestClient(app)

FIXED_CASES = [
    ("Technology", "US", 6, 10000, 30, "Likely to Succeed", 0.676121),
    ("Design", "GB", 3, 5000, 45, "Likely to Succeed", 0.688122),
    ("Food", "FR", 12, 25000, 60, "Unlikely to Succeed", 0.159261),
    ("Games", "JP", 7, 7500, 20, "Likely to Succeed", 0.812210),
    ("Crafts", "MX", 9, 1500, 15, "Unlikely to Succeed", 0.463869),
    ("Publishing", "US", 1, 30000, 100, "Unlikely to Succeed", 0.102923),
]


def test_fixed_saved_model_regression_scores():
    model = joblib.load("model/model.joblib")

    rows = pd.DataFrame([{
        "main_category": category,
        "country": country,
        "launch_month": month,
        "log_goal_usd": math.log1p(goal),
        "duration_days": duration,
    } for category, country, month, goal, duration, _, _ in FIXED_CASES])

    scores = model.predict_proba(rows)[:, 1]

    for index, (_, _, _, _, _, expected_label, expected_score) in enumerate(FIXED_CASES):
        actual_score = round(float(scores[index]), 6)
        actual_label = "Likely to Succeed" if actual_score >= 0.5 else "Unlikely to Succeed"
        assert actual_score == expected_score
        assert actual_label == expected_label


def test_fixed_api_prediction_regression_scores():
    for category, country, month, goal, duration, expected_label, expected_score in FIXED_CASES:
        response = client.post("/api/v1/predict", json={
            "main_category": category,
            "country": country,
            "launch_month": month,
            "usd_goal": goal,
            "duration_days": duration,
        })
        assert response.status_code == 200
        data = response.json()["data"]
        assert data["prediction"] == expected_label
        assert data["model_score"] == round(expected_score, 3)


def test_saved_model_artifact_hash_is_unchanged():
    with open("model/model.joblib", "rb") as model_file:
        digest = hashlib.sha256(model_file.read()).hexdigest()

    assert digest == "6adfdeb1a505a64ee32df8fdbcf1128f4c5fea34e7dfa2579877eb3bf9d3deb9"
