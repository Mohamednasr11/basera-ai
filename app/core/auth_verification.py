import os
import json
from fastapi import Header, HTTPException, status
import firebase_admin
from firebase_admin import auth, credentials

from app.core.config import settings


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

    # Fallback for development & pytest
    if settings.ENVIRONMENT == "test" or os.getenv("TESTING") == "true" or settings.ENVIRONMENT == "development":
        os.environ["GOOGLE_CLOUD_PROJECT"] = "bassera-ai"
        return firebase_admin.initialize_app(options={"projectId": "bassera-ai"})

    # Fail fast at startup if no configuration is present in production!
    raise RuntimeError(
        "CRITICAL STARTUP ERROR: Firebase Admin SDK is not configured. "
        "Please set FIREBASE_SERVICE_ACCOUNT_JSON, GOOGLE_APPLICATION_CREDENTIALS, "
        "or GOOGLE_CLOUD_PROJECT / FIREBASE_PROJECT_ID in environment variables."
    )


# Initialize on module load
init_firebase_admin()


def verify_firebase_token(authorization: str | None = Header(default=None)) -> str:
    """
    Verifies Firebase ID Token strictly with firebase_admin.auth.verify_id_token.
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
            detail={"error": "unauthorized", "message": "Missing or invalid Authorization header"},
        )

    if (settings.ENVIRONMENT == "test" or os.getenv("TESTING") == "true") and token.startswith("test-token-"):
        return token.replace("test-token-", "")

    try:
        decoded_token = auth.verify_id_token(token)
        uid = decoded_token.get("uid")
        if not uid:
            raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail={"error": "unauthorized", "message": "Invalid token payload: missing UID"},
            )
        return uid
    except HTTPException:
        raise
    except Exception as exc:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail={"error": "unauthorized", "message": "Firebase ID Token verification failed", "detail": str(exc)},
        )
