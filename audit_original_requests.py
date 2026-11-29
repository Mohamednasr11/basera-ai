from fastapi.testclient import TestClient
from app.main import app
import json

client = TestClient(app)
cases = [
    ("Root", "get", "/", None),
    ("Health", "get", "/health", None),
    ("Meta", "get", "/api/v1/meta", None),
    ("Predict", "post", "/api/v1/predict", {"goal_amount": 490000, "goal_currency": "EGP", "country": "EG", "lang": "ar"}),
    ("Readiness", "post", "/api/v1/readiness", {"product_profile": {"field_id": "sportswear", "prototype_status": "testable", "customer_validation_status": "interviews"}}),
    ("Insights", "post", "/api/v1/insights", {"goal_amount": 490000, "goal_currency": "EGP", "product_profile": {"field_id": "sportswear", "selling_price": 100, "unit_cost": 60, "competitor_prices": [90, 110, 120], "data_confidence": "medium"}, "lang": "ar"}),
    ("Data Quality", "post", "/api/v1/data-quality", {"product_profile": {"field_id": "sportswear", "selling_price": 100, "unit_cost": 60, "competitor_prices": [90, 110]}}),
    ("Mentors", "get", "/api/v1/mentors", None),
    ("Mentor Match", "post", "/api/v1/mentors/match", {"identified_needs": ["marketing", "crowdfunding"]}),
]

out = []
for name, method, path, body in cases:
    response = getattr(client, method)(path, json=body) if body is not None else getattr(client, method)(path)
    payload = response.json()
    out.append({
        "name": name,
        "status": response.status_code,
        "top_keys": sorted(payload.keys()) if isinstance(payload, dict) else None,
        "data_keys": sorted(payload["data"].keys()) if isinstance(payload, dict) and isinstance(payload.get("data"), dict) else None,
    })
print(json.dumps(out, ensure_ascii=False, indent=2))
