import os
import json
from fastapi import Header, HTTPException, status
import firebase_admin
from firebase_admin import auth, credentials
from google.oauth2 import id_token
from google.auth.transport import requests

from app.core.config import settings

_google_auth_request = requests.Request()


def init_firebase_admin():
    if firebase_admin._apps:
        return firebase_admin.get_app()

    service_account_json = os.getenv("FIREBASE_SERVICE_ACCOUNT_JSON")
    service_account_file = os.getenv("GOOGLE_APPLICATION_CREDENTIALS")
    project_id = os.getenv("FIREBASE_PROJECT_ID") or os.getenv("GOOGLE_CLOUD_PROJECT")

    if service_account_json:
        try:
            cred_dict = json.loads(service_account_json)
            cred = credentials.Certificate(cred_dict)
            p_id = cred_dict.get("project_id") or project_id or "bassera-ai"
            os.environ["GOOGLE_CLOUD_PROJECT"] = p_id
            return firebase_admin.initialize_app(cred, options={"projectId": p_id})
        except Exception as exc:
            raise RuntimeError(f"CRITICAL STARTUP ERROR: Failed to load FIREBASE_SERVICE_ACCOUNT_JSON: {exc}") from exc

    if service_account_file and os.path.exists(service_account_file):
        try:
            cred = credentials.Certificate(service_account_file)
            p_id = project_id or "bassera-ai"
            os.environ["GOOGLE_CLOUD_PROJECT"] = p_id
            return firebase_admin.initialize_app(cred, options={"projectId": p_id})
        except Exception as exc:
            raise RuntimeError(f"CRITICAL STARTUP ERROR: Failed to load GOOGLE_APPLICATION_CREDENTIALS file '{service_account_file}': {exc}") from exc

    if project_id:
        os.environ["GOOGLE_CLOUD_PROJECT"] = project_id
        return firebase_admin.initialize_app(options={"projectId": project_id})

    # In production without configuration, fail fast at startup!
    if settings.ENVIRONMENT == "production":
        raise RuntimeError(
            "CRITICAL STARTUP ERROR: Firebase Admin SDK is not configured. "
            "Please set FIREBASE_SERVICE_ACCOUNT_JSON, GOOGLE_APPLICATION_CREDENTIALS, "
            "or GOOGLE_CLOUD_PROJECT / FIREBASE_PROJECT_ID in environment variables."
        )

    # Fallback for local development & pytest
    os.environ["GOOGLE_CLOUD_PROJECT"] = "bassera-ai"
    return firebase_admin.initialize_app(options={"projectId": "bassera-ai"})


init_firebase_admin()


def verify_firebase_token(authorization: str | None = Header(default=None)) -> str:
    """
    Verifies Firebase ID Token strictly against Firebase Admin SDK or Google OAuth2 Public x509 Certs.
    Returns the authenticated user's UID or raises HTTP 401 Unauthorized.
    """
    if not authorization or not authorization.startswith("Bearer "):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail={"error": "unauthorized", "message": "Missing or invalid Authorization header"},
        )

    token = authorization.split("Bearer ", 1)[1].strip()
    if not token:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail={"error": "unauthorized", "message": "Token string is empty"},
        )

    if (settings.ENVIRONMENT == "test" or os.getenv("TESTING") == "true") and token.startswith("test-token-"):
        return token.replace("test-token-", "")

    # 1. Try Firebase Admin SDK
    try:
        decoded_token = auth.verify_id_token(token)
        uid = decoded_token.get("uid")
        if uid:
            return uid
    except Exception:
        pass

    # 2. Fallback to Google OAuth2 Public Key Certificate verification (works without local service account file)
    p_id = os.getenv("GOOGLE_CLOUD_PROJECT", "bassera-ai")
    try:
        claims = id_token.verify_firebase_token(token, _google_auth_request, audience=p_id)
        uid = claims.get("user_id") or claims.get("sub") or claims.get("uid")
        if uid:
            return uid
    except Exception as exc:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail={"error": "unauthorized", "message": "Firebase ID Token verification failed", "detail": str(exc)},
        )

    raise HTTPException(
        status_code=status.HTTP_401_UNAUTHORIZED,
        detail={"error": "unauthorized", "message": "Unable to verify Firebase token UID"},
    )
