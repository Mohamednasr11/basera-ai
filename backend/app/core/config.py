import os
from pathlib import Path

from dotenv import load_dotenv


load_dotenv()
BASE_DIR = Path(__file__).resolve().parents[2]


class Settings:
    APP_NAME = os.getenv("APP_NAME", "Bassera — AI-Powered Product Launch Decision Assistant")
    APP_VERSION = os.getenv("APP_VERSION", "2.0.0")
    ENVIRONMENT = os.getenv("ENVIRONMENT", "development")
    MODEL_PATH = Path(os.getenv("MODEL_PATH", str(BASE_DIR / "model" / "model.joblib")))
    EGP_PER_USD = float(os.getenv("EGP_PER_USD", "49.0"))
    FX_DATE = os.getenv("FX_DATE", "2026-01-01")
    PRICE_BAND_THRESHOLD = float(os.getenv("PRICE_BAND_THRESHOLD", "0.10"))
    CORS_ORIGINS = [
        origin.strip()
        for origin in os.getenv("CORS_ORIGINS", "*").split(",")
        if origin.strip()
    ]


settings = Settings()
