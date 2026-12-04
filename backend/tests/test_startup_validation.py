import os
import pytest
import firebase_admin

from app.core.config import settings
from app.core.auth_verification import init_firebase_admin


def test_startup_fails_fast_when_firebase_not_configured(monkeypatch):
    monkeypatch.delenv("FIREBASE_SERVICE_ACCOUNT_JSON", raising=False)
    monkeypatch.delenv("GOOGLE_APPLICATION_CREDENTIALS", raising=False)
    monkeypatch.delenv("FIREBASE_PROJECT_ID", raising=False)
    monkeypatch.delenv("GOOGLE_CLOUD_PROJECT", raising=False)
    monkeypatch.delenv("TESTING", raising=False)
    monkeypatch.delenv("ENVIRONMENT", raising=False)

    monkeypatch.setattr(settings, "ENVIRONMENT", "production")

    old_apps = list(firebase_admin._apps.values())
    firebase_admin._apps.clear()

    try:
        with pytest.raises(RuntimeError) as exc_info:
            init_firebase_admin()

        assert "CRITICAL STARTUP ERROR: Firebase Admin SDK is not configured" in str(exc_info.value)
    finally:
        for app in old_apps:
            firebase_admin._apps[app.name] = app
