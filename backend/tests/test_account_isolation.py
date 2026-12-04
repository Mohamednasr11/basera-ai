import pytest
from fastapi.testclient import TestClient
from app.main import app

client = TestClient(app)

USER_A_HEADERS = {
    "Content-Type": "application/json",
    "Authorization": "Bearer test-token-user-a",
}

USER_B_HEADERS = {
    "Content-Type": "application/json",
    "Authorization": "Bearer test-token-user-b",
}


def test_missing_or_invalid_token_returns_401():
    # 1. No Authorization header
    res_no_token = client.get("/api/v1/projects")
    assert res_no_token.status_code == 401

    # 2. Invalid Authorization header
    res_invalid = client.get("/api/v1/projects", headers={"Authorization": "InvalidHeaderFormat"})
    assert res_invalid.status_code == 401


def test_user_b_cannot_access_or_delete_user_a_projects():
    # 1. User A creates a project
    create_res = client.post(
        "/api/v1/projects",
        json={"field_id": "gym_equipment", "goals": ["competitor_analysis"]},
        headers=USER_A_HEADERS,
    )
    assert create_res.status_code == 201
    project_id = create_res.json()["data"]["id"]

    # 2. User B tries to GET User A's project -> 404
    get_res = client.get(f"/api/v1/projects/{project_id}", headers=USER_B_HEADERS)
    assert get_res.status_code == 404

    # 3. User B tries to PATCH User A's project -> 404
    patch_res = client.patch(
        f"/api/v1/projects/{project_id}",
        json={"step": 1, "profile": {"project_name": "Hacked"}},
        headers=USER_B_HEADERS,
    )
    assert patch_res.status_code == 404

    # 4. User B tries to DATA-QUALITY User A's project -> 404
    dq_res = client.post(f"/api/v1/projects/{project_id}/data-quality", headers=USER_B_HEADERS)
    assert dq_res.status_code == 404

    # 5. User B tries to ANALYZE User A's project -> 404
    analyze_res = client.post(f"/api/v1/projects/{project_id}/analyze", headers=USER_B_HEADERS)
    assert analyze_res.status_code == 404

    # 6. User B tries to GET REPORT User A's project -> 404
    report_res = client.get(f"/api/v1/projects/{project_id}/report", headers=USER_B_HEADERS)
    assert report_res.status_code == 404

    # 7. User B tries to GET REPORT PDF User A's project -> 404
    pdf_res = client.get(f"/api/v1/projects/{project_id}/report.pdf", headers=USER_B_HEADERS)
    assert pdf_res.status_code == 404

    # 8. User B tries to DELETE User A's project -> 404
    delete_res = client.delete(f"/api/v1/projects/{project_id}", headers=USER_B_HEADERS)
    assert delete_res.status_code == 404

    # 9. Confirm User A can still GET and DELETE their own project
    user_a_get = client.get(f"/api/v1/projects/{project_id}", headers=USER_A_HEADERS)
    assert user_a_get.status_code == 200

    user_a_delete = client.delete(f"/api/v1/projects/{project_id}", headers=USER_A_HEADERS)
    assert user_a_delete.status_code == 204
