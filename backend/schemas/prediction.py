import math
import re

from typing import Union

from pydantic import BaseModel, ConfigDict, Field, StrictFloat, StrictInt, field_validator


SUPPORTED_CATEGORIES = (
    "Technology",
    "Design",
    "Food",
    "Fashion",
    "Games",
    "Crafts",
    "Publishing",
)


class PredictionRequest(BaseModel):
    model_config = ConfigDict(extra="forbid", strict=True)

    main_category: str = Field(..., min_length=1)
    country: str = Field(..., min_length=2, max_length=2)
    launch_month: StrictInt = Field(..., ge=1, le=12)
    usd_goal: Union[StrictInt, StrictFloat] = Field(..., gt=0)
    duration_days: StrictInt = Field(..., ge=1, le=100)

    @field_validator("usd_goal")
    @classmethod
    def validate_finite_goal(cls, value: Union[int, float]) -> Union[int, float]:
        if not math.isfinite(float(value)):
            raise ValueError("usd_goal must be a finite number")
        return value

    @field_validator("main_category")
    @classmethod
    def validate_category(cls, value: str) -> str:
        if value not in SUPPORTED_CATEGORIES:
            allowed = ", ".join(SUPPORTED_CATEGORIES)
            raise ValueError(f"Unsupported main_category. Allowed values: {allowed}")
        return value

    @field_validator("country")
    @classmethod
    def validate_country(cls, value: str) -> str:
        value = value.upper()
        if not re.fullmatch(r"[A-Z]{2}", value):
            raise ValueError("country must be a two-letter uppercase or lowercase ISO-style code")
        return value


class PredictionData(BaseModel):
    prediction: str
    model_score: float
    score_type: str
    insights: list[str]
    message: str


class PredictionResponse(BaseModel):
    success: bool = True
    data: PredictionData
