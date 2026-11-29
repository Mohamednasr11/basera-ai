from typing import Literal, Optional

from pydantic import BaseModel, ConfigDict, Field, StrictBool, StrictFloat, StrictInt, field_validator, model_validator

from app.schemas.prediction import PredictionRequest
from app.core.field_catalog import normalize_field_id
from app.core.audience_constants import derive_audience_status


PrototypeStatus = Literal["not_started", "in_development", "testable", "prototype_ready", "tested_with_users"]
CustomerValidationStatus = Literal["none", "planned", "interviews", "surveys", "preorders"]
MarketingStatus = Literal["not_started", "planned", "in_progress", "ready"]
ManufacturingStatus = Literal["no_plan", "planned", "in_progress", "ready"]
FulfillmentStatus = Literal["unknown", "not_started", "planned", "in_progress", "ready"]
AudienceStatus = Literal["none", "small", "growing", "established"]


class ProductProfile(BaseModel):
    model_config = ConfigDict(extra="forbid", strict=True)

    field_id: Optional[Literal["supplements_nutrition", "sportswear", "gym_equipment", "fitness_accessories", "fitness_store", "new_idea"]] = None
    product_name: Optional[str] = Field(default=None, max_length=200)
    product_description: Optional[str] = Field(default=None, max_length=2000)
    target_audience: Optional[str] = Field(default=None, max_length=1000)
    problem_solved: Optional[str] = Field(default=None, max_length=1000)
    unique_value: Optional[str] = Field(default=None, max_length=500)
    demand_level: Optional[Literal["weak", "medium", "strong", "unknown"]] = None
    selling_price: Optional[StrictInt | StrictFloat] = Field(default=None, gt=0)
    unit_cost: Optional[StrictInt | StrictFloat] = Field(default=None, ge=0)
    marketing_budget_monthly: Optional[StrictInt | StrictFloat] = Field(default=None, ge=0)
    marketing_budget: Optional[StrictInt | StrictFloat] = Field(default=None, ge=0)
    price_currency: Literal["EGP", "USD"] = "EGP"
    competitor_prices: Optional[list[StrictInt | StrictFloat]] = None
    online_sales: Optional[StrictBool] = None
    followers_count: Optional[StrictInt] = Field(default=None, ge=0)
    data_confidence: Optional[Literal["high", "medium", "low"]] = None
    customer_confidence_score: Optional[StrictFloat] = Field(default=None, ge=0, le=100, deprecated="Use data_confidence; legacy numeric alias means a 0-100 self-reported confidence score.")
    prototype_status: Optional[PrototypeStatus] = None
    customer_validation_status: Optional[CustomerValidationStatus] = None
    existing_audience_status: Optional[AudienceStatus] = None
    estimated_quantity: Optional[StrictInt] = Field(default=None, ge=0)

    # Legacy fields are accepted if supplied, but are neither expected nor scored.
    marketing_preparation_status: Optional[MarketingStatus] = None
    manufacturing_readiness_status: Optional[ManufacturingStatus] = None
    shipping_fulfillment_status: Optional[FulfillmentStatus] = None
    estimated_production_cost: Optional[StrictInt | StrictFloat] = Field(default=None, ge=0)
    estimated_production_cost_currency: Optional[Literal["USD", "EGP"]] = None
    estimated_unit_cost: Optional[StrictInt | StrictFloat] = Field(default=None, ge=0)
    estimated_packaging_cost: Optional[StrictInt | StrictFloat] = Field(default=None, ge=0)
    estimated_shipping_cost: Optional[StrictInt | StrictFloat] = Field(default=None, ge=0)
    estimated_platform_fees: Optional[StrictInt | StrictFloat] = Field(default=None, ge=0)
    estimated_taxes: Optional[StrictInt | StrictFloat] = Field(default=None, ge=0)
    estimated_contingency: Optional[StrictInt | StrictFloat] = Field(default=None, ge=0)
    interviews_count: Optional[StrictInt] = Field(default=None, ge=0)
    surveys_count: Optional[StrictInt] = Field(default=None, ge=0)
    preorders_count: Optional[StrictInt] = Field(default=None, ge=0)
    market_research_status: Optional[Literal["none", "planned", "basic", "completed"]] = None

    @field_validator("field_id", mode="before")
    @classmethod
    def normalize_field_id(cls, value):
        normalized = normalize_field_id(value)
        if normalized not in ("supplements_nutrition", "sportswear", "gym_equipment", "fitness_accessories", "fitness_store", "new_idea"):
            raise ValueError("unsupported field_id or Arabic field label")
        return normalized

    @field_validator("competitor_prices")
    @classmethod
    def validate_competitors(cls, value):
        if value is not None:
            for price in value:
                if not price > 0:
                    raise ValueError("competitor_prices must contain positive numbers")
        return value

    @model_validator(mode="after")
    def derive_audience(self):
        if self.existing_audience_status is None:
            self.existing_audience_status = derive_audience_status(self.followers_count)
        return self


class InsightsRequest(PredictionRequest):
    product_profile: Optional[ProductProfile] = None


class ReadinessRequest(BaseModel):
    model_config = ConfigDict(extra="forbid", strict=True)

    product_profile: Optional[ProductProfile] = None
    goal_amount: Optional[StrictInt | StrictFloat] = Field(default=None, gt=0)
    goal_currency: Optional[Literal["EGP", "USD"]] = None
    usd_goal: Optional[StrictInt | StrictFloat] = Field(default=None, gt=0)

    @model_validator(mode="after")
    def validate_goals(self):
        if self.goal_amount is not None and self.usd_goal is not None:
            raise ValueError("Send only one of goal_amount or usd_goal")
        if self.goal_amount is not None and self.goal_currency is None:
            self.goal_currency = "EGP"
        return self


InsightSource = Literal["user_input", "model_behavior", "general_business_guidance"]


class InsightGap(BaseModel):
    id: str
    title: str
    category: str
    source: InsightSource
    triggered_by: list[str]
    evidence: Optional[str] = None


class Recommendation(BaseModel):
    id: str
    source: InsightSource
    triggered_by: list[str]
    evidence_value: Optional[str] = None
    issue_title: str
    category: str
    why_it_matters: str
    evidence_or_reason: str
    suggested_solution: str
    actionable_steps: list[str]
    priority: Literal["critical", "high", "medium", "low"]
    estimated_effort: str
    expected_outcome: str
    related_resources: list[str] = []


class DecisionPathStep(BaseModel):
    node_id: int
    feature: str
    threshold: float
    operator: Literal["less_than_or_equal", "greater_than"]
    observed_transformed_value: float
    split_condition: str
    branch_taken: Literal["left", "right"]


class ModelFinding(BaseModel):
    source: Literal["saved_ml_model"]
    prediction: str
    model_score: float
    score_type: Literal["uncalibrated_score"]
    feature_importance: dict[str, float] = {}
    decision_path: list[DecisionPathStep] = []
    final_leaf_prediction: dict[str, float] = {}
    interpretation: str


class ActionItem(BaseModel):
    id: str
    recommendation_id: str
    task: str
    reason: str
    priority: Literal["critical", "high", "medium", "low"]
    order: int
    completion_condition: str
    source: InsightSource


class DataQualitySection(BaseModel):
    score: int
    answered_fields: list[str]
    missing_fields: list[str]
    improvement_tip: str


class DataQualityScore(BaseModel):
    data_quality_score: int
    product_data_quality: int
    pricing_cost_quality: int
    market_research_quality: int
    customer_validation_quality: int


class InsightsData(BaseModel):
    overall_assessment: Literal["Needs Improvement", "Needs More Information", "Preparing for Launch"]
    identified_gaps: list[InsightGap]
    recommendations: list[Recommendation]
    action_plan: list[ActionItem]
    mentor_needs: list[str]
    missing_information: list[str]
    limitations: list[str]
    model_finding: Optional[dict] = None
    model_skipped_reason: Optional[Literal["goal_not_provided"]] = None
    data_quality: dict
    derived_findings: list[dict] = []
    warnings: list[str] = []
    defaults_applied: list[str] = []
    goal_used_usd: Optional[float] = None
    fx_rate: Optional[float] = None
    fx_date: Optional[str] = None
    goal_source: Optional[Literal["entered", "derived_from_unit_cost"]] = None
    model_version: str
    disclaimer: dict[str, str]
    lang: Literal["ar", "en"]
    decision_metrics: dict


class InsightsResponse(BaseModel):
    success: bool = True
    data: InsightsData


class ReadinessData(BaseModel):
    overall_assessment: Literal["Needs Improvement", "Needs More Information", "Preparing for Launch"]
    identified_gaps: list[InsightGap]
    recommendations: list[Recommendation]
    action_plan: list[ActionItem]
    mentor_needs: list[str]
    missing_information: list[str]
    limitations: list[str]
    data_quality: dict
    decision_metrics: dict


class ReadinessResponse(BaseModel):
    success: bool = True
    data: ReadinessData


MentorArea = Literal[
    "marketing",
    "product_development",
    "manufacturing",
    "financial_advisory",
    "ecommerce",
    "crowdfunding",
]


class MentorProfile(BaseModel):
    full_name: str
    professional_title: str
    area_of_expertise: list[MentorArea]
    experience_summary: str
    relevant_projects_or_credentials: list[str]
    country_or_service_region: str
    languages: list[str]
    consultation_method: str
    availability: str
    verified_status: bool
    profile_url: Optional[str] = None
    contact_or_booking_url: Optional[str] = None


class MentorDirectoryData(BaseModel):
    profiles: list[MentorProfile]
    data_status: Literal["no_data_source_configured", "no_verified_profiles", "verified_profiles_available"]
    directory_status: str
    message: str


class MentorDirectoryResponse(BaseModel):
    success: bool = True
    data: MentorDirectoryData


class MentorMatchData(BaseModel):
    matched_profiles: list[MentorProfile]
    match_status: Literal["no_data_source_configured", "no_matching_mentors", "matching_available"]
    identified_needs: list[MentorArea]
    directory_status: str
    message: str


class MentorMatchResponse(BaseModel):
    success: bool = True
    data: MentorMatchData


class MentorMatchRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")

    identified_needs: list[MentorArea] = Field(default_factory=list)
    country: Optional[str] = Field(default=None, min_length=2, max_length=2)
    languages: list[str] = Field(default_factory=list)
