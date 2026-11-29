import math
import re
from datetime import datetime
from typing import Literal, Optional, Union

from pydantic import BaseModel, ConfigDict, Field, StrictFloat, StrictInt, field_validator, model_validator

from app.ml.category_mapper import CategoryMapper


class PredictionRequest(BaseModel):
    model_config = ConfigDict(extra="forbid", strict=True)

    main_category: Optional[str] = Field(default=None, min_length=1)
    country: str = Field(default="EG", min_length=2, max_length=2)
    launch_month: Optional[StrictInt] = Field(default=None, ge=1, le=12)
    duration_days: Optional[StrictInt] = Field(default=None, ge=1, le=100)

    goal_amount: Optional[Union[StrictInt, StrictFloat]] = Field(default=None, gt=0)
    goal_currency: Optional[Literal["EGP", "USD"]] = None
    usd_goal: Optional[Union[StrictInt, StrictFloat]] = Field(default=None, gt=0)
    estimated_quantity: Optional[StrictInt] = Field(default=None, ge=0)
    unit_cost: Optional[Union[StrictInt, StrictFloat]] = Field(default=None, ge=0)
    lang: Literal["ar", "en"] = "ar"
    product_profile: Optional[dict] = None

    @field_validator("goal_amount", "usd_goal", "unit_cost")
    @classmethod
    def validate_finite_numbers(cls, value):
        if value is not None and not math.isfinite(float(value)):
            raise ValueError("financial values must be finite numbers")
        return value

    @field_validator("country")
    @classmethod
    def validate_country(cls, value: str) -> str:
        value = value.strip().upper()
        if not re.fullmatch(r"[A-Z]{2}", value):
            raise ValueError("country must be a two-letter ISO-style code")
        return value

    @model_validator(mode="after")
    def validate_goals_and_defaults(self):
        if self.goal_amount is not None and self.usd_goal is not None:
            raise ValueError("Send only one of goal_amount or usd_goal")
        if self.goal_amount is not None and self.goal_currency is None:
            self.goal_currency = "EGP"
        if self.main_category is not None:
            self.main_category = CategoryMapper.map(self.main_category)
        return self


class PredictionData(BaseModel):
    prediction: Optional[str]
    model_score: Optional[float]
    score_type: Optional[str]
    insights: list[str]
    message: str
    warnings: list[str] = []
    defaults_applied: list[str] = []
    goal_used_usd: Optional[float] = None
    fx_rate: Optional[float] = None
    fx_date: Optional[str] = None
    goal_source: Optional[Literal["entered", "derived_from_unit_cost"]] = None
    model_version: str
    disclaimer: dict[str, str]
    lang: Literal["ar", "en"]
    model_finding: Optional[dict] = None
    model_skipped_reason: Optional[Literal["goal_not_provided"]] = None
    assumptions: dict = {}
    prediction_basis: dict = {}


class PredictionResponse(BaseModel):
    success: bool = True
    data: PredictionData
