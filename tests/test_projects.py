import pytest
from fastapi.testclient import TestClient

from app.main import app

client = TestClient(app)


def test_create_patch_null_and_zero():
    created = client.post("/api/v1/projects", json={"field_id":"sportswear","goals":["market_opportunity"]}, headers={"X-Guest-ID":"test-user"})
    assert created.status_code == 201
    pid = created.json()["data"]["id"]
    patched = client.patch(f"/api/v1/projects/{pid}", json={"step":4,"profile":{"selling_price":None,"unit_cost":None,"marketing_budget":0,"numbers_unknown":False}}, headers={"X-Guest-ID":"test-user"})
    assert patched.status_code == 200


def test_patch_rejects_unknown_step_field():
    created = client.post("/api/v1/projects", json={}, headers={"X-Guest-ID":"test-user-2"})
    pid = created.json()["data"]["id"]
    response = client.patch(f"/api/v1/projects/{pid}", json={"step":1,"profile":{"selling_price":100}}, headers={"X-Guest-ID":"test-user-2"})
    assert response.status_code == 422


def test_analyze_and_pdf():
    created = client.post("/api/v1/projects", json={"field_id":"sportswear","data_mode":"collecting"}, headers={"X-Guest-ID":"test-pdf"})
    pid = created.json()["data"]["id"]
    client.patch(f"/api/v1/projects/{pid}", json={"step":1,"profile":{"project_name":"خطة ملابس","stage":"idea","audience_segments":["beginners"]}}, headers={"X-Guest-ID":"test-pdf"})
    analyzed = client.post(f"/api/v1/projects/{pid}/analyze", headers={"X-Guest-ID":"test-pdf"})
    assert analyzed.status_code == 200
    assert analyzed.json()["data"]["goal"]["assumed"] is True
    pdf = client.get(f"/api/v1/projects/{pid}/report.pdf?lang=ar", headers={"X-Guest-ID":"test-pdf"})
    assert pdf.status_code == 503
    assert pdf.json()["detail"]["error"] == "pdf_unavailable"


@pytest.mark.parametrize("goals", [
    ["new_product_evaluation", "competitor_analysis", "market_opportunity", "improve_existing_product", "full_business_plan"],
    [],
])
def test_analyze_accepts_all_goals_or_empty(goals):
    created = client.post("/api/v1/projects", json={"field_id":"sportswear","goals":goals,"data_mode":"collecting"}, headers={"X-Guest-ID":"goal-regression"})
    assert created.status_code == 201
    pid = created.json()["data"]["id"]
    response = client.post(f"/api/v1/projects/{pid}/analyze", headers={"X-Guest-ID":"goal-regression"})
    assert response.status_code == 200


@pytest.mark.parametrize("pain", ["high_price", "takes_space", "hard_to_use", "low_quality", "no_warranty", "not_for_beginners", "other"])
def test_patch_step2_accepts_each_pain_value(pain):
    created = client.post("/api/v1/projects", json={"field_id":"sportswear"}, headers={"X-Guest-ID":"pain-regression"})
    pid = created.json()["data"]["id"]
    response = client.patch(f"/api/v1/projects/{pid}", json={"step":2,"profile":{"pain_points":[pain]}}, headers={"X-Guest-ID":"pain-regression"})
    assert response.status_code == 200
    assert response.json()["data"]["profile"]["pain_points"] == [pain]


def test_selling_price_rejects_zero_but_accepts_null():
    created = client.post("/api/v1/projects", json={}, headers={"X-Guest-ID":"selling-price-test"})
    pid = created.json()["data"]["id"]
    zero = client.patch(f"/api/v1/projects/{pid}", json={"step":4,"profile":{"selling_price":0}}, headers={"X-Guest-ID":"selling-price-test"})
    assert zero.status_code == 422
    null = client.patch(f"/api/v1/projects/{pid}", json={"step":4,"profile":{"selling_price":None}}, headers={"X-Guest-ID":"selling-price-test"})
    assert null.status_code == 200
    assert null.json()["data"]["profile"]["selling_price"] is None


def test_insights_rejects_selling_price_zero():
    response = client.post("/api/v1/insights", json={"product_profile":{"field_id":"sportswear","selling_price":0}}, headers={"X-Guest-ID":"insights-zero-price"})
    assert response.status_code == 422
