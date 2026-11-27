from typing import Literal, Optional

from pydantic import BaseModel, ConfigDict, Field, StrictFloat, StrictInt

from app.schemas.prediction import PredictionRequest


PrototypeStatus = Literal["not_started", "in_development", "testable", "prototype_ready", "tested_with_users"]
CustomerValidationStatus = Literal["none", "planned", "interviews", "surveys", "preorders"]
MarketingStatus = Literal["not_started", "planned", "in_progress", "ready"]
ManufacturingStatus = Literal["no_plan", "planned", "in_progress", "ready"]
FulfillmentStatus = Literal["unknown", "not_started", "planned", "in_progress", "ready"]
AudienceStatus = Literal["none", "small", "growing", "established"]


class ProductProfile(BaseModel):
    model_config = ConfigDict(extra="forbid")

    product_description: Optional[str] = Field(default=None, max_length=2000)
    target_audience: Optional[str] = Field(default=None, max_length=1000)
    problem_solved: Optional[str] = Field(default=None, max_length=1000)
    prototype_status: Optional[PrototypeStatus] = None
    customer_validation_status: Optional[CustomerValidationStatus] = None
    marketing_preparation_status: Optional[MarketingStatus] = None
    manufacturing_readiness_status: Optional[ManufacturingStatus] = None
    estimated_production_cost: Optional[StrictInt | StrictFloat] = Field(
        default=None,
        ge=0,
        description="Estimated total production cost for the proposed campaign, not unit cost. Currently used only for a documented USD feasibility check.",
    )
    estimated_production_cost_currency: Optional[Literal["USD"]] = Field(
        default=None,
        description="Currency of the estimated total production cost. USD is currently the only supported currency.",
    )
    shipping_fulfillment_status: Optional[FulfillmentStatus] = None
    existing_audience_status: Optional[AudienceStatus] = None

    # Optional fields reserved for a future complete financial assessment.
    # They are not used in current calculations and must not be inferred.
    estimated_quantity: Optional[StrictInt] = Field(default=None, ge=0)
    estimated_unit_cost: Optional[StrictInt | StrictFloat] = Field(default=None, ge=0)
    estimated_packaging_cost: Optional[StrictInt | StrictFloat] = Field(default=None, ge=0)
    estimated_shipping_cost: Optional[StrictInt | StrictFloat] = Field(default=None, ge=0)
    estimated_platform_fees: Optional[StrictInt | StrictFloat] = Field(default=None, ge=0)
    estimated_taxes: Optional[StrictInt | StrictFloat] = Field(default=None, ge=0)
    estimated_contingency: Optional[StrictInt | StrictFloat] = Field(default=None, ge=0)


class InsightsRequest(PredictionRequest):
    product_profile: Optional[ProductProfile] = None


class ReadinessRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")

    product_profile: Optional[ProductProfile] = None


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


class InsightsData(BaseModel):
    overall_assessment: Literal["Needs Improvement", "Needs More Information", "Preparing for Launch"]
    identified_gaps: list[InsightGap]
    recommendations: list[Recommendation]
    action_plan: list[ActionItem]
    mentor_needs: list[str]
    missing_information: list[str]
    limitations: list[str]
    model_finding: Optional[ModelFinding] = None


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
