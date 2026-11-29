from typing import Literal, Optional
from pydantic import BaseModel, ConfigDict, Field, StrictInt, StrictFloat, StrictBool, model_validator

FieldId = Literal["supplements", "sportswear", "gym_equipment", "fitness_accessories", "fitness_store", "new_idea"]
Goal = Literal["new_product_evaluation", "competitor_analysis", "market_opportunity", "improve_existing_product", "full_business_plan"]
Stage = Literal["idea", "in_development", "prototype", "launched"]
Audience = Literal["beginners", "fitness_enthusiasts", "pro_athletes", "trainers", "business_owners"]
Pain = Literal["high_price", "takes_space", "low_quality", "hard_to_use", "no_warranty", "not_for_beginners", "other"]
Demand = Literal["weak", "medium", "strong", "unsure"]
TestStatus = Literal["not_yet", "interviews", "pilot", "sales"]
Confidence = Literal["confident", "close_estimate", "guess"]


class Competitor(BaseModel):
    model_config = ConfigDict(extra="forbid", strict=True)
    name: str = Field(min_length=1, max_length=200)
    price: StrictInt | StrictFloat = Field(gt=0)
    url: Optional[str] = Field(default=None, max_length=1000)
    notes: Optional[str] = Field(default=None, max_length=1000)


class ProjectProfile(BaseModel):
    model_config = ConfigDict(extra="forbid", strict=True)
    field_id: Optional[FieldId] = None
    goals: Optional[list[Goal]] = None
    data_mode: Optional[Literal["have_data", "collecting"]] = None
    project_name: Optional[str] = Field(default=None, max_length=200)
    stage: Optional[Stage] = None
    audience_segments: Optional[list[Audience]] = None
    audience_description: Optional[str] = Field(default=None, max_length=2000)
    name: Optional[str] = Field(default=None, max_length=200)
    description: Optional[str] = Field(default=None, max_length=2000)
    differentiator: Optional[str] = Field(default=None, max_length=1000)
    pain_points: Optional[list[Pain]] = None
    pain_story: Optional[str] = Field(default=None, max_length=2000)
    demand_strength: Optional[Demand] = None
    competitors: Optional[list[Competitor]] = None
    selling_price: Optional[StrictInt | StrictFloat] = Field(default=None, gt=0)
    unit_cost: Optional[StrictInt | StrictFloat] = Field(default=None, ge=0)
    marketing_budget: Optional[StrictInt | StrictFloat] = Field(default=None, ge=0)
    numbers_unknown: Optional[StrictBool] = None
    currency: Literal["EGP", "USD"] = "EGP"
    tested_with_customers: Optional[TestStatus] = None
    online_only: Optional[Literal["yes", "no", "unsure"]] = None
    warranty_months: Optional[StrictInt] = Field(default=None, ge=0)
    followers: Optional[StrictInt] = Field(default=None, ge=0)
    confidence: Optional[Confidence] = None

    @model_validator(mode="after")
    def price_warning_only(self):
        # This method intentionally does not reject unit_cost >= selling_price.
        return self


class ProjectCreate(BaseModel):
    model_config = ConfigDict(extra="forbid", strict=True)
    field_id: Optional[FieldId] = None
    goals: Optional[list[Goal]] = None
    data_mode: Optional[Literal["have_data", "collecting"]] = None


class ProjectPatch(BaseModel):
    model_config = ConfigDict(extra="forbid", strict=True)
    step: int = Field(ge=0, le=5)
    profile: dict = Field(default_factory=dict)
