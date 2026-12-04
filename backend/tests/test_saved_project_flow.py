import pytest
from fastapi.testclient import TestClient
from app.main import app

client = TestClient(app)
TEST_HEADERS = {"Content-Type": "application/json", "Authorization": "Bearer test-token-user-123"}


def test_item1_no_goal_assumed():
    # Create project with no goal entered
    create_res = client.post("/api/v1/projects", json={"field_id": "gym_equipment", "goals": ["new_product_evaluation"]}, headers=TEST_HEADERS)
    assert create_res.status_code == 201
    project_id = create_res.json()["data"]["id"]

    # Analyze
    analyze_res = client.post(f"/api/v1/projects/{project_id}/analyze", headers=TEST_HEADERS)
    assert analyze_res.status_code == 200
    data = analyze_res.json()["data"]

    assert data["goal"]["assumed"] is True
    assert data["prediction"]["goal_source"] == "assumed"
    assert data["assumptions"]["goal_assumed"] is True

    # Report
    report_res = client.get(f"/api/v1/projects/{project_id}/report", headers=TEST_HEADERS)
    assert report_res.status_code == 200
    rep_data = report_res.json()["data"]
    assert rep_data["goal"]["assumed"] is True
    assert rep_data["prediction"]["goal_source"] == "assumed"
    assert rep_data["assumptions"]["goal_assumed"] is True


def test_item2_patch_resets_analyzed_status_and_report_returns_409():
    # Create and analyze project
    create_res = client.post("/api/v1/projects", json={"field_id": "gym_equipment", "goals": ["new_product_evaluation"]}, headers=TEST_HEADERS)
    assert create_res.status_code == 201
    project_id = create_res.json()["data"]["id"]

    analyze_res = client.post(f"/api/v1/projects/{project_id}/analyze", headers=TEST_HEADERS)
    assert analyze_res.status_code == 200

    # Verify report works initially
    rep_res = client.get(f"/api/v1/projects/{project_id}/report", headers=TEST_HEADERS)
    assert rep_res.status_code == 200

    # PATCH project (step 1 is basics)
    patch_res = client.patch(f"/api/v1/projects/{project_id}", json={"step": 1, "profile": {"project_name": "Updated Name"}}, headers=TEST_HEADERS)
    assert patch_res.status_code == 200
    assert patch_res.json()["data"]["status"] == "draft"

    # GET /report should now return 409
    stale_rep_res = client.get(f"/api/v1/projects/{project_id}/report?lang=ar", headers=TEST_HEADERS)
    assert stale_rep_res.status_code == 409
    assert stale_rep_res.json()["detail"]["success"] is False
    assert stale_rep_res.json()["detail"]["error"] == "analysis_stale"
    assert "تحليل المشروع" in stale_rep_res.json()["detail"]["message"]

    # Re-run /analyze
    re_analyze_res = client.post(f"/api/v1/projects/{project_id}/analyze", headers=TEST_HEADERS)
    assert re_analyze_res.status_code == 200

    # GET /report should work again
    ok_rep_res = client.get(f"/api/v1/projects/{project_id}/report", headers=TEST_HEADERS)
    assert ok_rep_res.status_code == 200


def test_original_endpoint_422_shape():
    # Test POST /api/v1/insights with selling_price=0
    res = client.post("/api/v1/insights", json={"product_profile": {"field_id": "sportswear", "selling_price": 0}})
    assert res.status_code == 422
    data = res.json()
    assert "detail" in data


def test_saved_project_422_shape():
    # Send invalid 422 payload to saved-project endpoint with X-Lang: ar
    create_res = client.post("/api/v1/projects", json={"field_id": "gym_equipment", "goals": ["new_product_evaluation"]}, headers=TEST_HEADERS)
    project_id = create_res.json()["data"]["id"]

    headers = {"X-Lang": "ar", **TEST_HEADERS}
    res = client.patch(f"/api/v1/projects/{project_id}", json={"step": 4, "profile": {"selling_price": -1}}, headers=headers)
    assert res.status_code == 422
    data = res.json()
    assert data["success"] is False
    assert data["error"] == "validation_error"


def test_item4_data_quality_suggestion_shape():
    # Test POST /api/v1/projects/{id}/data-quality
    create_res = client.post("/api/v1/projects", json={"field_id": "gym_equipment", "goals": ["new_product_evaluation"]}, headers=TEST_HEADERS)
    assert create_res.status_code == 201
    project_id = create_res.json()["data"]["id"]

    dq_res = client.post(f"/api/v1/projects/{project_id}/data-quality", headers=TEST_HEADERS)
    assert dq_res.status_code == 200
    suggestions = dq_res.json()["data"]["suggestions"]
    for sugg in suggestions:
        assert "section" in sugg
        assert "action" in sugg

    # Test POST /api/v1/data-quality
    dq_global_res = client.post("/api/v1/data-quality", json={"product_profile": {}})
    assert dq_global_res.status_code == 200
    global_data = dq_global_res.json()["data"]
    assert "legacy" in global_data


def test_item5_insights_next_actions_ready_wording():
    # POST /api/v1/insights with selling_price, unit_cost and goal present
    res = client.post("/api/v1/insights", json={
        "main_category": "Technology",
        "usd_goal": 5000,
        "product_profile": {
            "selling_price": 500,
            "unit_cost": 200,
            "price_currency": "EGP"
        }
    })
    assert res.status_code == 200
    data = res.json()["data"]
    metrics = data.get("decision_metrics") or {}
    verdict = metrics.get("verdict") or {}
    assert verdict["status"] == "ready"
