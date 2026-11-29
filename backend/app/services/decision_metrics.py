import math
from typing import Optional

from app.core.config import settings


class DecisionMetrics:
    def __init__(self, egp_per_usd: float, fx_date: str, price_band_threshold: float = 0.10):
        if egp_per_usd <= 0:
            raise ValueError("EGP_PER_USD must be positive")
        self.egp_per_usd = float(egp_per_usd)
        self.fx_date = fx_date
        self.price_band_threshold = price_band_threshold

    def _metric(self, value, inputs_used, missing_inputs, meaning_ar, meaning_en, rule_of_thumb=False):
        return {
            "value": value,
            "inputs_used": inputs_used,
            "missing_inputs": missing_inputs,
            "meaning": {"ar": meaning_ar, "en": meaning_en},
            "rule_of_thumb": rule_of_thumb,
        }

    def calculate(self, profile: Optional[object], goal_amount: float | int | None = None,
                  goal_currency: str | None = None, usd_goal: float | int | None = None,
                  estimated_quantity: int | None = None) -> dict:
        selling = unit_cost = goal_egp = cost_egp = marketing = followers = None

        if profile is not None:
            currency = getattr(profile, "price_currency", "EGP") or "EGP"
            selling = self._to_egp(getattr(profile, "selling_price", None), currency)
            unit_cost = self._to_egp(getattr(profile, "unit_cost", None), currency)
            marketing = self._to_egp(getattr(profile, "marketing_budget_monthly", None), currency)
            followers = getattr(profile, "followers_count", None)

            legacy_cost = getattr(profile, "estimated_production_cost", None)
            legacy_currency = getattr(profile, "estimated_production_cost_currency", None)
            if legacy_cost is not None:
                cost_egp = self._to_egp(legacy_cost, legacy_currency or "EGP")

        if usd_goal is not None:
            goal_egp = float(usd_goal) * self.egp_per_usd
        elif goal_amount is not None:
            goal_egp = self._to_egp(goal_amount, goal_currency or "EGP")
        elif profile is not None and getattr(profile, "estimated_quantity", None) is not None and unit_cost is not None:
            goal_egp = unit_cost * profile.estimated_quantity

        unit_margin = None
        margin_pct = None
        if selling is not None and unit_cost is not None:
            unit_margin = selling - unit_cost
            margin_pct = unit_margin / selling if selling > 0 else None

        unit_margin_metric = self._metric(
            round(unit_margin, 2) if unit_margin is not None else None,
            ["selling_price", "unit_cost"] if unit_margin is not None else [],
            [name for name, value in (("selling_price", selling), ("unit_cost", unit_cost)) if value is None],
            "فارق السعر عن تكلفة الوحدة.", "Difference between selling price and unit cost.",
        )
        margin_pct_metric = self._metric(
            round(margin_pct, 6) if margin_pct is not None else None,
            ["selling_price", "unit_cost"] if margin_pct is not None else [],
            [name for name, value in (("selling_price", selling), ("unit_cost", unit_cost)) if value is None],
            "نسبة الهامش إلى سعر البيع.", "Unit margin expressed as a share of selling price.",
        )

        competitors = []
        if profile is not None:
            currency = getattr(profile, "price_currency", "EGP") or "EGP"
            competitors = [self._to_egp(value, currency) for value in (getattr(profile, "competitor_prices", None) or [])]
        price_position = None
        if selling is not None and competitors:
            avg = sum(competitors) / len(competitors)
            diff_pct = (selling - avg) / avg if avg > 0 else None
            if diff_pct is not None and diff_pct < -self.price_band_threshold:
                band = "below"
            elif diff_pct is not None and diff_pct > self.price_band_threshold:
                band = "above"
            else:
                band = "within"
            price_position = {
                "value": {"min": round(min(competitors), 2), "avg": round(avg, 2), "max": round(max(competitors), 2), "diff_pct": round(diff_pct, 6) if diff_pct is not None else None, "band": band},
                "inputs_used": ["selling_price", "competitor_prices"],
                "missing_inputs": [],
                "meaning": {"ar": "مقارنة سعر البيع بمتوسط أسعار المنافسين.", "en": "Selling price compared with competitor average."},
                "rule_of_thumb": True,
            }
        else:
            price_position = self._metric(
                None,
                [name for name, value in (("selling_price", selling), ("competitor_prices", competitors)) if value not in (None, [])],
                [name for name, value in (("selling_price", selling), ("competitor_prices", competitors)) if value in (None, [])],
                "مقارنة سعر البيع بمتوسط أسعار المنافسين.", "Selling price compared with competitor average.", True,
            )

        units_to_recover = None
        if goal_egp is not None and unit_margin is not None and unit_margin > 0:
            units_to_recover = math.ceil(goal_egp / unit_margin)
        units_metric = self._metric(
            units_to_recover,
            ["goal_amount", "unit_margin"] if units_to_recover is not None else [],
            [name for name, value in (("goal", goal_egp), ("unit_margin", unit_margin)) if value is None or (name == "unit_margin" and value <= 0)],
            "عدد الوحدات التقريبي المطلوب لاسترداد هدف التمويل.", "Approximate units needed to cover the funding goal.", True,
        )

        required_conversion = None
        if units_to_recover is not None and followers is not None and followers > 0:
            required_conversion = units_to_recover / followers
        conversion_metric = self._metric(
            round(required_conversion, 6) if required_conversion is not None else None,
            ["units_to_recover_goal", "followers_count"] if required_conversion is not None else [],
            [name for name, value in (("units_to_recover_goal", units_to_recover), ("followers_count", followers)) if value is None or (name == "followers_count" and value <= 0)],
            "نسبة التحويل التقريبية من عدد المتابعين المطلوبين لشراء الوحدات.", "Approximate share of followers needed to purchase the required units.", True,
        )

        monthly_units = None
        if marketing is not None and unit_margin is not None and unit_margin > 0:
            monthly_units = math.ceil(marketing / unit_margin)
        monthly_metric = self._metric(
            monthly_units,
            ["marketing_budget_monthly", "unit_margin"] if monthly_units is not None else [],
            [name for name, value in (("marketing_budget_monthly", marketing), ("unit_margin", unit_margin)) if value is None or (name == "unit_margin" and value <= 0)],
            "عدد الوحدات التقريبي شهريًا لتغطية ميزانية التسويق عند الهامش الحالي.", "Approximate monthly units needed to cover the marketing budget at the current margin.", True,
        )

        sensitivity = {}
        if selling is not None and unit_cost is not None:
            for label, selling_factor, cost_factor in (("sell_minus_10_cost_minus_10", 0.9, 0.9), ("sell_minus_10_cost_plus_10", 0.9, 1.1), ("sell_plus_10_cost_minus_10", 1.1, 0.9), ("sell_plus_10_cost_plus_10", 1.1, 1.1)):
                changed_selling = selling * selling_factor
                changed_cost = unit_cost * cost_factor
                changed_margin = changed_selling - changed_cost
                changed_margin_pct = changed_margin / changed_selling if changed_selling > 0 else None
                changed_units = math.ceil(goal_egp / changed_margin) if goal_egp is not None and changed_margin > 0 else None
                sensitivity[label] = {
                    "selling_price": round(changed_selling, 2),
                    "unit_cost": round(changed_cost, 2),
                    "margin_pct": round(changed_margin_pct, 6) if changed_margin_pct is not None else None,
                    "units_to_recover_goal": changed_units,
                }
        sensitivity_metric = self._metric(
            sensitivity if sensitivity else None,
            ["selling_price", "unit_cost"] + (["goal_amount"] if goal_egp is not None else []),
            [] if sensitivity else ["selling_price", "unit_cost"],
            "سيناريوهات حساسية عند تغير السعر والتكلفة بنسبة 10٪.", "Sensitivity scenarios when price and cost change by 10%.", True,
        )

        blockers = []
        actions = []
        if unit_margin is not None and unit_margin <= 0:
            blockers.append({"id": "non_positive_unit_margin", "severity": "critical", "title": "سعر البيع لا يغطي تكلفة الوحدة" if True else "", "numbers": {"unit_margin": round(unit_margin, 2), "selling_price": round(selling, 2), "unit_cost": round(unit_cost, 2)}, "title_en": "Selling price does not cover unit cost"})
            actions.append({"how": "راجع تكلفة الوحدة وحدد سعر بيع أعلى منها.", "how_en": "Review unit cost and set a selling price above it.", "time_estimate": "1-3 days", "done_when": "selling_price > unit_cost"})
        if goal_egp is not None and cost_egp is not None and goal_egp < cost_egp:
            blockers.append({"id": "goal_below_production_cost", "severity": "high", "title": "هدف التمويل أقل من تكلفة الإنتاج المقدرة", "numbers": {"goal_amount": round(goal_egp, 2), "estimated_production_cost": round(cost_egp, 2)}, "title_en": "Funding goal is below estimated production cost"})
            actions.append({"how": "راجع تكلفة الإنتاج وأعد حساب هدف التمويل.", "how_en": "Review production cost and recalculate the funding goal.", "time_estimate": "1-2 days", "done_when": "goal_amount >= estimated_production_cost"})
        if selling is not None and unit_cost is None:
            actions.append({"how": "أدخل تكلفة الوحدة لإكمال تحليل هامش الربح.", "how_en": "Enter unit cost to complete margin analysis.", "time_estimate": "10 minutes", "done_when": "unit_cost is provided"})
        if price_position and price_position["value"] is None:
            pass

        status = "ready"
        if any(blocker["severity"] == "critical" for blocker in blockers):
            status = "not_ready"
        elif blockers:
            status = "ready_with_conditions"
        elif selling is None or unit_cost is None or goal_egp is None:
            status = "ready_with_conditions"

        if not actions:
            if selling is not None and unit_cost is not None and goal_egp is not None:
                next_actions = [{
                    "how": "راجع الأرقام مع عملاء حقيقيين قبل ما تقرر.",
                    "how_en": "Validate the numbers with real customers before deciding.",
                    "time_estimate": "1-3 days",
                    "done_when": "Validation completed",
                }]
            else:
                next_actions = [{
                    "how": "أكمل بيانات التسعير والتمويل للتحقق النهائي.",
                    "how_en": "Complete pricing and funding inputs for a final check.",
                    "time_estimate": "10-30 minutes",
                    "done_when": "selling_price, unit_cost, and goal_amount are provided",
                }]
        else:
            next_actions = actions[:3]

        verdict = {
            "status": status,
            "blockers": blockers[:3],
            "next_actions": next_actions,
        }

        return {
            "currency": "EGP",
            "fx_rate": self.egp_per_usd,
            "fx_date": self.fx_date,
            "metrics": {
                "unit_margin": unit_margin_metric,
                "margin_pct": margin_pct_metric,
                "price_position": price_position,
                "units_to_recover_goal": units_metric,
                "required_conversion_pct": conversion_metric,
                "monthly_units_to_cover_marketing": monthly_metric,
                "sensitivity": sensitivity_metric,
            },
            "verdict": verdict,
        }

    def _to_egp(self, amount, currency):
        if amount is None:
            return None
        numeric = float(amount)
        if not math.isfinite(numeric) or numeric < 0:
            return None
        if (currency or "EGP").upper() == "USD":
            return numeric * self.egp_per_usd
        return numeric
