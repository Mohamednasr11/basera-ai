import os
import json
from fastapi import Header, HTTPException, status

PROJECT_ID = os.getenv("FIREBASE_PROJECT_ID", "bassera-ai")
os.environ["GOOGLE_CLOUD_PROJECT"] = PROJECT_ID

import firebase_admin
from firebase_admin import auth, credentials

from app.core.config import settings

# Initialize Firebase Admin SDK with explicit project ID
if not firebase_admin._apps:
    service_account_json = os.getenv("FIREBASE_SERVICE_ACCOUNT_JSON")
    service_account_file = os.getenv("GOOGLE_APPLICATION_CREDENTIALS")

    if service_account_json:
        try:
            cred_dict = json.loads(service_account_json)
            cred = credentials.Certificate(cred_dict)
            firebase_admin.initialize_app(cred, options={"projectId": PROJECT_ID})
        except Exception as exc:
            print(f"Warning: Failed to load FIREBASE_SERVICE_ACCOUNT_JSON: {exc}")
    elif service_account_file and os.path.exists(service_account_file):
        try:
            cred = credentials.Certificate(service_account_file)
            firebase_admin.initialize_app(cred, options={"projectId": PROJECT_ID})
        except Exception as exc:
            print(f"Warning: Failed to load GOOGLE_APPLICATION_CREDENTIALS: {exc}")
    else:
        try:
            firebase_admin.initialize_app(options={"projectId": PROJECT_ID})
        except Exception as exc:
            print(f"Warning: Default firebase_admin init: {exc}")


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
            detail={"error": "unauthorized", "message": "Token string is empty"},
        )

    # Test mode / Mock token support for pytest / isolated test suites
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
