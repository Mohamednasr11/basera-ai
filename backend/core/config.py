import os
from pathlib import Path

from dotenv import load_dotenv


load_dotenv()
BASE_DIR = Path(__file__).resolve().parents[2]


class Settings:
    APP_NAME = os.getenv("APP_NAME", "Product Success Prediction API")
    APP_VERSION = os.getenv("APP_VERSION", "1.0.0")
    ENVIRONMENT = os.getenv("ENVIRONMENT", "development")
    MODEL_PATH = Path(os.getenv("MODEL_PATH", str(BASE_DIR / "model" / "model.joblib")))
    CORS_ORIGINS = [
        origin.strip()
        for origin in os.getenv("CORS_ORIGINS", "*").split(",")
        if origin.strip()
    ]


settings = Settings()
