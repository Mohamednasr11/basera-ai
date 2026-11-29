import math
from datetime import datetime
from typing import Optional

import pandas as pd

from app.ml.model_loader import ModelLoader
from app.ml.category_mapper import CategoryMapper
from app.schemas.insights import (
    InsightsRequest,
    MentorMatchRequest,
    ProductProfile,
    ReadinessRequest,
)
from app.services.prediction_service import PredictionService
from app.services.financial_converter import FinancialConverter
from app.services.data_quality_engine import DataQualityEngine
from app.services.decision_metrics import DecisionMetrics
from app.core.config import settings


class InsightsService:
    def __init__(self, model_loader: ModelLoader, prediction_service: PredictionService):
        self.model_loader = model_loader
        self.prediction_service = prediction_service

    def recommendations_for_profile(self, profile: Optional[ProductProfile], usd_goal: Optional[float] = None) -> tuple[list[dict], list[str], list[str], list[str], str]:
        recommendations: list[dict] = []
        gaps: list[str] = []
        missing: list[str] = []
        mentor_needs: set[str] = set()

        if profile is None:
            missing = [
                "field_id", "product_name", "product_description", "unique_value",
                "target_audience", "problem_solved", "prototype_status",
                "customer_validation_status", "selling_price", "unit_cost",
                "demand_level", "competitor_prices", "data_confidence",
            ]
            return recommendations, gaps, missing, [], "Needs More Information"

        if profile.field_id is None: missing.append("field_id")
        if profile.product_name is None: missing.append("product_name")
        if not profile.product_description: missing.append("product_description")
        if not profile.unique_value: missing.append("unique_value")
        if not profile.target_audience: missing.append("target_audience")
        if not profile.problem_solved: missing.append("problem_solved")
        if profile.prototype_status is None: missing.append("prototype_status")
        if profile.customer_validation_status is None: missing.append("customer_validation_status")
        if profile.selling_price is None: missing.append("selling_price")
        if profile.unit_cost is None: missing.append("unit_cost")
        if profile.demand_level is None: missing.append("demand_level")
        if not profile.competitor_prices: missing.append("competitor_prices")
        if profile.data_confidence is None: missing.append("data_confidence")

        if profile.prototype_status in ("not_started", "in_development", "testable"):
            prototype_evidence = {
                "not_started": "The prototype status is explicitly reported as not started.",
                "in_development": "The prototype is explicitly reported as in development.",
                "testable": "A testable prototype is reported, but completed user testing is not confirmed.",
            }[profile.prototype_status]
            prototype_priority = "high" if profile.prototype_status != "testable" else "medium"
            gaps.append("Prototype or product development readiness is not confirmed")
            mentor_needs.add("product_development")
            recommendations.append({
                "issue_title": "Clarify and strengthen product readiness",
                "category": "Product Readiness",
                "why_it_matters": "A clear and testable solution helps potential backers understand the product's value.",
                "evidence_or_reason": prototype_evidence,
                "suggested_solution": "Document the value proposition and complete a testable prototype before launch.",
                "actionable_steps": [
                    "Write a one-sentence explanation of the problem and user value",
                    "Complete or improve the prototype",
                    "Test usability and build quality with representative users",
                    "Record unresolved product risks and their planned fixes",
                ],
                "priority": prototype_priority,
                "estimated_effort": "Medium",
                "expected_outcome": "A clearer, testable product story and fewer known preparation gaps",
                "related_resources": [],
            })

        if profile.customer_validation_status in ("none", "planned"):
            customer_priority = "critical" if profile.customer_validation_status == "none" else "high"
            gaps.append("Real customer demand evidence is not confirmed")
            mentor_needs.update(("marketing", "crowdfunding"))
            recommendations.append({
                "issue_title": "Collect evidence of customer demand",
                "category": "Market Validation",
                "why_it_matters": "Direct evidence helps assess demand before committing to a campaign.",
                "evidence_or_reason": "The customer-validation status is explicitly \"none\" or \"planned\"; no completed interviews, surveys, or preorder evidence was supplied.",
                "suggested_solution": "Run low-cost validation activities with the intended audience.",
                "actionable_steps": [
                    "Interview 10–20 representative users about the problem",
                    "Prepare a short survey covering urgency and willingness to consider the product",
                    "Create a landing page that measures meaningful interest",
                    "Document feedback and repeat problem areas before campaign planning",
                ],
                "priority": customer_priority,
                "estimated_effort": "Medium",
                "expected_outcome": "Documented demand signals and clearer campaign positioning",
                "related_resources": [],
            })

        if profile.marketing_preparation_status in ("not_started", "planned"):
            gaps.append("Marketing preparation is incomplete")
            mentor_needs.add("marketing")
            recommendations.append({
                "issue_title": "Prepare a pre-launch marketing plan",
                "category": "Marketing Strategy",
                "why_it_matters": "Early audience and campaign assets help communicate the product clearly.",
                "evidence_or_reason": "Marketing work is missing or limited to planning only.",
                "suggested_solution": "Define the audience, channel plan, and pre-launch content calendar.",
                "actionable_steps": [
                    "Define one primary target audience and its communication channels",
                    "Prepare product photography and a short demonstration video",
                    "Build a permission-based email or social audience",
                    "Schedule a small test of campaign messaging before the public launch",
                ],
                "priority": "high",
                "estimated_effort": "Medium",
                "expected_outcome": "A repeatable outreach plan and clearer campaign communications",
                "related_resources": [],
            })

        if profile.manufacturing_readiness_status in ("no_plan", "planned"):
            gaps.append("Manufacturing and cost planning are incomplete")
            mentor_needs.update(("manufacturing", "financial_advisory"))
            recommendations.append({
                "issue_title": "Review manufacturing feasibility and costs",
                "category": "Financial Planning",
                "why_it_matters": "Campaign funding must be compared with all known production and operating assumptions.",
                "evidence_or_reason": "Manufacturing readiness is explicitly \"no_plan\" or \"planned\"; supplier and cost feasibility are not yet confirmed.",
                "suggested_solution": "Obtain supplier estimates and create a complete cost and timeline worksheet.",
                "actionable_steps": [
                    "Estimate unit manufacturing and tooling costs",
                    "Include packaging, shipping, platform fees and expected operational expenses",
                    "Ask suppliers for availability and realistic lead times",
                    "Compare the existing goal with the worksheet and document assumptions",
                ],
                "priority": "high",
                "estimated_effort": "Medium",
                "expected_outcome": "A documented funding and delivery feasibility review",
                "related_resources": [],
            })

        if (profile.estimated_production_cost is not None
                and profile.estimated_production_cost_currency == "USD"
                and usd_goal is not None):
            cost = float(profile.estimated_production_cost)
            if cost > usd_goal:
                recommendations.append({
                    "issue_title": "Assess whether known production costs fit the stated goal",
                    "category": "Financial Planning",
                    "why_it_matters": "The supplied production-cost estimate alone is higher than the campaign goal.",
                    "evidence_or_reason": f"Estimated production cost is {cost:g} USD and the funding goal is {usd_goal:g} USD; the cost estimate exceeds the goal, so the figures require review.",
                    "suggested_solution": "Recalculate all costs and validate the goal before presenting it publicly.",
                    "actionable_steps": [
                        "Confirm whether production-cost estimates include all units and tooling",
                        "Add packaging, shipping, taxes, fees and contingency",
                        "Discuss the funding assumptions with a qualified financial or crowdfunding advisor",
                    ],
                    "priority": "high",
                    "estimated_effort": "Medium",
                    "expected_outcome": "A documented basis for accepting or revising the funding goal",
                    "related_resources": [],
                })
                gaps.append("Known production costs require review against the campaign goal")

        if profile.shipping_fulfillment_status in ("unknown", "not_started", "planned"):
            gaps.append("Shipping and fulfillment planning is incomplete")
            mentor_needs.add("manufacturing")
            recommendations.append({
                "issue_title": "Create a fulfillment readiness plan",
                "category": "Production & Fulfillment",
                "why_it_matters": "Backer delivery is sensitive to supplier, inventory and shipping assumptions.",
                "evidence_or_reason": "Shipping/fulfillment status is explicitly unknown, not started, or planned; supplier and delivery readiness are not confirmed.",
                "suggested_solution": "Prepare an operational timeline with suppliers and shipping alternatives.",
                "actionable_steps": [
                    "Identify primary and backup suppliers",
                    "Estimate manufacturing and delivery lead times",
                    "Map packaging and shipping steps",
                    "Add contingency time and budget for delays",
                ],
                "priority": "high",
                "estimated_effort": "Medium",
                "expected_outcome": "A documented delivery plan and clearer backer commitments",
                "related_resources": [],
            })

        if profile.existing_audience_status in ("none", "small"):
            gaps.append("Existing audience size is limited or unknown")
            mentor_needs.add("marketing")
            recommendations.append({
                "issue_title": "Build or activate a pre-launch audience",
                "category": "Marketing Strategy",
                "why_it_matters": "An owner-provided audience can support initial awareness and feedback.",
                "evidence_or_reason": "The existing-audience status is explicitly none or small.",
                "suggested_solution": "Develop an ethical permission-based audience from the target customer's channels.",
                "actionable_steps": [
                    "Set up a landing page or email signup",
                    "Share useful project updates rather than repeated promotional messages",
                    "Partner with relevant communities where promotion is allowed",
                    "Track qualified signups and qualified feedback",
                ],
                "priority": "medium",
                "estimated_effort": "Medium",
                "expected_outcome": "A measurable early-awareness audience",
                "related_resources": [],
            })

        if missing:
            assessment = "Needs More Information"
        elif recommendations:
            assessment = "Needs Improvement"
        else:
            assessment = "Preparing for Launch"

        return recommendations, gaps, missing, sorted(mentor_needs), assessment

    def _missing_profile_recommendation(self, category: str, evidence: str, missing_field: str, mentor_area: str) -> dict:
        return {
            "issue_title": f"Complete the {category.lower()} assessment",
            "category": category,
            "why_it_matters": "This area affects preparation, but no project-specific conclusion can be made until the owner provides information.",
            "evidence_or_reason": evidence + ".",
            "suggested_solution": f"Complete the `{missing_field}` section of the product profile and support it with available evidence.",
            "actionable_steps": ["Complete the relevant readiness question", "Attach or record supporting evidence", "Review the result with a qualified expert if needed"],
            "priority": "high",
            "estimated_effort": "15–60 minutes for the initial assessment",
            "expected_outcome": "A traceable project-specific readiness assessment",
            "related_resources": [],
        }

    def _normalize_recommendations(self, recommendations: list[dict]) -> list[dict]:
        trigger_map = {
            "Market Validation": ["customer_validation_status"],
            "Product Readiness": ["prototype_status", "problem_solved"],
            "Marketing Strategy": ["marketing_preparation_status", "existing_audience_status", "target_audience"],
            "Financial Planning": ["estimated_production_cost", "estimated_production_cost_currency", "manufacturing_readiness_status"],
            "Production & Fulfillment": ["shipping_fulfillment_status", "manufacturing_readiness_status"],
        }
        normalized = []
        priority_rank = {"critical": 0, "high": 1, "medium": 2, "low": 3}
        for index, item in enumerate(sorted(recommendations, key=lambda value: priority_rank[value["priority"]]), start=1):
            slug = "-".join(item["issue_title"].lower().replace("&", "and").split())
            stable_id = f"rec-{slug}"
            normalized_item = dict(item)
            normalized_item.update({
                "id": stable_id,
                "source": "user_input",
                "triggered_by": trigger_map.get(item["category"], []),
                "evidence_value": item["evidence_or_reason"],
                "estimated_effort": {"critical": "Small", "high": "Medium", "medium": "Small", "low": "Small"}[item["priority"]],
            })
            normalized.append(normalized_item)
        return normalized

    def _normalize_gaps(self, gaps: list[str]) -> list[dict]:
        normalized = []
        for index, title in enumerate(gaps, start=1):
            if "Prototype" in title:
                category, trigger = "Product Readiness", ["prototype_status"]
            elif "demand" in title:
                category, trigger = "Market Validation", ["customer_validation_status"]
            elif "Marketing" in title or "audience" in title:
                category, trigger = "Marketing Strategy", ["marketing_preparation_status", "existing_audience_status"]
            elif "production costs" in title or "Manufacturing" in title:
                category, trigger = "Financial Planning", ["manufacturing_readiness_status", "estimated_production_cost"]
            elif "fulfillment" in title or "Shipping" in title:
                category, trigger = "Production & Fulfillment", ["shipping_fulfillment_status"]
            else:
                category, trigger = "General Launch Readiness", []
            normalized.append({
                "id": f"gap-{index:03d}-{category.lower().replace(' ', '-')}",
                "title": title,
                "category": category,
                "source": "user_input",
                "triggered_by": trigger,
                "evidence": title,
            })
        return normalized

    def _build_action_plan(self, recommendations: list[dict]) -> list[dict]:
        action_plan = []
        order = 1
        for recommendation in recommendations:
            for step_index, step in enumerate(recommendation["actionable_steps"][:2], start=1):
                action_plan.append({
                    "id": f"action-{recommendation['id']}-{step_index}",
                    "recommendation_id": recommendation["id"],
                    "task": step,
                    "reason": recommendation["why_it_matters"],
                    "priority": recommendation["priority"],
                    "order": order,
                    "completion_condition": f"Document evidence that: {step}",
                    "source": recommendation["source"],
                })
                order += 1
        return action_plan

    def _decision_path(self, request: InsightsRequest) -> list[dict]:
        model = self.model_loader.load()
        converter = FinancialConverter(settings.EGP_PER_USD)
        goal_used, _ = converter.derive_goal_usd(request.goal_amount, request.goal_currency, request.usd_goal, request.unit_cost, request.estimated_quantity, request.goal_currency)
        row = pd.DataFrame([{
            "main_category": CategoryMapper.map(request.main_category or "new_idea") if request.product_profile is None else CategoryMapper.map(request.product_profile.field_id or request.main_category or "new_idea"),
            "country": request.country.upper(),
            "launch_month": request.launch_month or datetime.now().month,
            "log_goal_usd": math.log1p(goal_used or 0.000001),
            "duration_days": request.duration_days or 30,
        }])
        prep = model.named_steps["prep"]
        classifier = model.named_steps["clf"]
        transformed = prep.transform(row)
        node_indices = classifier.decision_path(transformed).indices
        names = list(prep.get_feature_names_out())
        steps = []
        for node_id in node_indices:
            if not classifier.tree_.children_left[node_id] == classifier.tree_.children_right[node_id]:
                feature_index = int(classifier.tree_.feature[node_id])
                threshold = float(classifier.tree_.threshold[node_id])
                value = float(transformed.toarray()[0, feature_index]) if hasattr(transformed, "toarray") else float(transformed[0, feature_index])
                left = int(classifier.tree_.children_left[node_id])
                right = int(classifier.tree_.children_right[node_id])
                branch = "left" if value <= threshold else "right"
                split_condition = f"{names[feature_index]} <= {threshold:.6f}" if branch == "left" else f"{names[feature_index]} > {threshold:.6f}"
                steps.append({
                    "node_id": int(node_id),
                    "feature": names[feature_index],
                    "threshold": threshold,
                    "operator": "less_than_or_equal" if branch == "left" else "greater_than",
                    "observed_transformed_value": value,
                    "split_condition": split_condition,
                    "branch_taken": branch,
                })
                if len(steps) >= 6:
                    break
        return steps

    def _final_leaf_prediction(self, request: InsightsRequest) -> dict[str, float]:
        model = self.model_loader.load()
        converter = FinancialConverter(settings.EGP_PER_USD)
        goal_used, _ = converter.derive_goal_usd(request.goal_amount, request.goal_currency, request.usd_goal, request.unit_cost, request.estimated_quantity, request.goal_currency)
        row = pd.DataFrame([{
            "main_category": CategoryMapper.map(request.product_profile.field_id if request.product_profile and request.product_profile.field_id else request.main_category or "new_idea"),
            "country": request.country.upper(),
            "launch_month": request.launch_month or datetime.now().month,
            "log_goal_usd": math.log1p(goal_used or 0.000001),
            "duration_days": request.duration_days or 30,
        }])
        prep = model.named_steps["prep"]
        classifier = model.named_steps["clf"]
        transformed = prep.transform(row)
        leaf_id = int(classifier.apply(transformed)[0])
        leaf_value = classifier.tree_.value[leaf_id][0]
        total = float(leaf_value.sum())
        failed = float(leaf_value[0] / total) if total else 0.0
        successful = float(leaf_value[1] / total) if total else 0.0
        return {
            "leaf_node_id": float(leaf_id),
            "failed": round(failed, 6),
            "successful": round(successful, 6),
        }

    def build_readiness(self, request: ReadinessRequest) -> dict:
        recommendations, gaps, missing, mentor_needs, assessment = self.recommendations_for_profile(request.product_profile)
        recommendations = self._normalize_recommendations(recommendations)
        identified_gaps = self._normalize_gaps(gaps)
        action_plan = self._build_action_plan(recommendations)
        data_quality = DataQualityEngine().calculate(request.product_profile)
        decision_metrics = DecisionMetrics(settings.EGP_PER_USD, settings.FX_DATE, settings.PRICE_BAND_THRESHOLD).calculate(
            request.product_profile,
            goal_amount=request.goal_amount,
            goal_currency=request.goal_currency,
            usd_goal=request.usd_goal,
        )
        return {
            "overall_assessment": assessment,
            "identified_gaps": identified_gaps,
            "recommendations": recommendations,
            "action_plan": action_plan,
            "mentor_needs": mentor_needs,
            "missing_information": missing,
            "limitations": [
                "Business guidance is based on the supplied profile and general launch-preparation practice.",
                "No recommendation guarantees campaign success.",
                "Missing information is reported rather than inferred.",
            ],
            "data_quality": data_quality,
            "decision_metrics": decision_metrics,
        }

    def build_insights(self, request: InsightsRequest) -> dict:
        prediction = self.prediction_service.predict(request)
        prediction_data = prediction["data"]
        profile_result = self.recommendations_for_profile(request.product_profile, prediction_data.get("goal_used_usd"))
        recommendations, gaps, missing, mentor_needs, profile_assessment = profile_result

        model_score = prediction_data["model_score"]
        label = prediction_data["prediction"]
        if profile_assessment == "Needs More Information":
            overall = "Needs More Information"
        elif profile_assessment == "Needs Improvement" or label == "Unlikely to Succeed":
            overall = "Needs Improvement"
        else:
            overall = "Preparing for Launch"

        recommendations = self._normalize_recommendations(recommendations)
        identified_gaps = self._normalize_gaps(gaps)
        action_plan = self._build_action_plan(recommendations)

        derived_findings = []
        profile = request.product_profile
        converter = FinancialConverter(settings.EGP_PER_USD)
        if profile is not None:
            currency = profile.price_currency
            if profile.selling_price is not None and profile.unit_cost is not None:
                selling = converter.to_usd(profile.selling_price, currency)
                unit = converter.to_usd(profile.unit_cost, currency)
                if selling > 0:
                    gross_margin = round((selling - unit) / selling * 100, 2)
                    derived_findings.append({"id": "gross_margin", "gross_margin_percent": gross_margin, "evidence": "Calculated from the supplied selling_price and unit_cost."})
                    if profile.selling_price <= profile.unit_cost:
                        recommendations.append({"id": "critical-price-cost", "source": "user_input", "triggered_by": ["selling_price", "unit_cost"], "evidence_value": f"selling_price={profile.selling_price}, unit_cost={profile.unit_cost}", "issue_title": "Selling price does not cover unit cost", "category": "Pricing", "why_it_matters": "A selling price at or below unit cost leaves no direct gross margin.", "evidence_or_reason": "The supplied selling price is less than or equal to the supplied unit cost.", "suggested_solution": "Recalculate pricing, costs and expected volume before launch.", "actionable_steps": ["Confirm the unit-cost basis", "Set a selling price above unit cost", "Document the revised margin assumption"], "priority": "critical", "estimated_effort": "Low", "expected_outcome": "A positive gross-margin assumption", "related_resources": []})
            if profile.competitor_prices:
                competitors = [converter.to_usd(price, currency) for price in profile.competitor_prices]
                average = sum(competitors) / len(competitors)
                position = "unknown"
                if profile.selling_price is not None:
                    selling_usd = converter.to_usd(profile.selling_price, currency)
                    position = "below" if selling_usd < average else ("above" if selling_usd > average else "within")
                derived_findings.append({"id": "competitor_price_position", "position": position, "average_competitor_price_usd": round(average, 6), "evidence": "Calculated from competitor_prices and price_currency."})
            if profile.competitor_prices is not None and len(profile.competitor_prices) < 3:
                derived_findings.append({"id": "competitor_sample_note", "note": "Fewer than 3 competitor prices were supplied; the comparison is limited."})

        recommendations = self._normalize_recommendations(recommendations)
        action_plan = self._build_action_plan(recommendations)
        data_quality = DataQualityEngine().calculate(profile)
        decision_metrics = DecisionMetrics(settings.EGP_PER_USD, settings.FX_DATE, settings.PRICE_BAND_THRESHOLD).calculate(
            profile,
            goal_amount=request.goal_amount,
            goal_currency=request.goal_currency,
            usd_goal=request.usd_goal,
            estimated_quantity=request.estimated_quantity,
        )

        model_finding = None
        if prediction_data["model_skipped_reason"] is None:
            model_finding = {
                "source": "saved_ml_model",
                "prediction": label,
                "model_score": model_score,
                "score_type": "uncalibrated_score",
                "feature_importance": self._aggregate_feature_importance(),
                "decision_path": self._decision_path(request),
                "final_leaf_prediction": self._final_leaf_prediction(request),
                "interpretation": "This label and score are produced by the existing saved pipeline; they describe historical pattern ranking, not causal feature effects or guaranteed outcomes.",
            }

        data = {
            "overall_assessment": overall,
            "identified_gaps": identified_gaps,
            "recommendations": recommendations,
            "action_plan": action_plan,
            "mentor_needs": mentor_needs,
            "missing_information": missing,
            "limitations": [
                "The saved model predicts campaign-outcome patterns; it does not diagnose product quality or management quality.",
                "The model score is uncalibrated and is not a guaranteed probability.",
                "Business findings come only from supplied profile answers and clearly identified general guidance.",
            ],
            "model_finding": model_finding,
            "model_skipped_reason": prediction_data["model_skipped_reason"],
            "data_quality": data_quality,
            "derived_findings": derived_findings,
            "warnings": prediction_data["warnings"],
            "defaults_applied": prediction_data["defaults_applied"],
            "goal_used_usd": prediction_data["goal_used_usd"],
            "fx_rate": prediction_data["fx_rate"],
            "fx_date": prediction_data["fx_date"],
            "goal_source": prediction_data["goal_source"],
            "model_version": prediction_data["model_version"],
            "disclaimer": prediction_data["disclaimer"],
            "lang": prediction_data["lang"],
            "decision_metrics": decision_metrics,
            "assumptions": prediction_data.get("assumptions"),
            "prediction_basis": prediction_data.get("prediction_basis"),
        }
        return {"success": True, "data": data}

    def _aggregate_feature_importance(self) -> dict[str, float]:
        model = self.model_loader.load()
        names = list(model.named_steps["prep"].get_feature_names_out())
        importances = model.named_steps["clf"].feature_importances_
        aggregate = {"main_category": 0.0, "country": 0.0, "launch_month": 0.0, "log_goal_usd": 0.0, "duration_days": 0.0}
        for name, value in zip(names, importances):
            if name.startswith("cat__main_category_"):
                aggregate["main_category"] += float(value)
            elif name.startswith("cat__country_"):
                aggregate["country"] += float(value)
            elif name.startswith("cat__launch_month_"):
                aggregate["launch_month"] += float(value)
            elif name == "num__log_goal_usd":
                aggregate["log_goal_usd"] += float(value)
            elif name == "num__duration_days":
                aggregate["duration_days"] += float(value)
        return {key: round(value, 6) for key, value in aggregate.items()}

    def mentor_directory(self) -> dict:
        return {
            "success": True,
            "data": {
                "profiles": [],
                "data_status": "no_data_source_configured",
                "directory_status": "verified_data_source_required",
                "message": "No real mentor profiles are available until a verified professional directory or partner data source is configured.",
            },
        }

    def match_mentors(self, request: MentorMatchRequest) -> dict:
        profiles: list[dict] = []
        return {
            "success": True,
            "data": {
                "matched_profiles": profiles,
                "identified_needs": request.identified_needs,
                "match_status": "no_data_source_configured",
                "directory_status": "verified_data_source_required",
                "message": "Mentor matching is prepared, but no verified profiles or credentials are available yet.",
            },
        }
