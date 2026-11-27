from typing import Optional


PRODUCT_FIELDS = ("field_id", "product_name", "product_description", "unique_value", "target_audience", "problem_solved", "prototype_status")
PRICING_FIELDS = ("selling_price", "unit_cost", "goal_amount_or_quantity")
MARKET_FIELDS = ("demand_level", "competitor_prices")
VALIDATION_FIELDS = ("customer_validation_status", "online_sales", "followers_count", "data_confidence")


class DataQualityEngine:
    @staticmethod
    def _filled(value: object) -> bool:
        if value is None:
            return False
        if isinstance(value, str):
            return bool(value.strip())
        if isinstance(value, (list, tuple, dict)):
            return len(value) > 0
        return True

    @staticmethod
    def _percentage(answered: int, expected: int) -> int:
        return round(min(100, max(0, 100 * answered / expected))) if expected else 0

    def calculate_sections(self, profile: Optional[object], goal_available: bool = False) -> dict:
        profile = profile

        def value(name):
            return getattr(profile, name, None) if profile is not None else None

        product_answers = [value(name) for name in ("field_id", "product_name", "product_description", "unique_value", "target_audience", "problem_solved", "prototype_status")]
        pricing_answers = [value("selling_price"), value("unit_cost")]
        pricing_answers.append(True if goal_available or value("estimated_quantity") is not None else None)
        market_answers = [value("demand_level"), value("competitor_prices")]
        validation_answers = [value("customer_validation_status"), value("online_sales") if value("online_sales") is not None else None, value("followers_count"), value("data_confidence")]

        groups = (
            ("product", PRODUCT_FIELDS, product_answers, "أكمل هوية المنتج وحالة النموذج الأولي"),
            ("pricing_costs", PRICING_FIELDS, pricing_answers, "أضف سعر البيع وتكلفة الوحدة والهدف أو الكمية"),
            ("market_research", MARKET_FIELDS, market_answers, "أضف مستوى الطلب وسعر منافس واحد على الأقل"),
            ("customer_validation", VALIDATION_FIELDS, validation_answers, "أكمل حالة التحقق والجمهور وثقة الإجابات"),
        )
        sections = {}
        for name, expected_fields, answers, tip in groups:
            answered_names = [field for field, answer in zip(expected_fields, answers) if self._filled(answer)]
            missing_names = [field for field, answer in zip(expected_fields, answers) if not self._filled(answer)]
            sections[name] = {
                "score": self._percentage(len(answered_names), len(expected_fields)),
                "answered_fields": answered_names,
                "missing_fields": missing_names,
                "improvement_tip": tip,
            }

        overall = round(sum(section["score"] for section in sections.values()) / 4)
        return {"overall": overall, "sections": sections}

    def calculate(self, profile: Optional[object], market_research: Optional[object] = None) -> dict:
        result = self.calculate_sections(profile)
        sections = result["sections"]
        return {
            "data_quality_score": result["overall"],
            "product_data_quality": sections["product"]["score"],
            "pricing_cost_quality": sections["pricing_costs"]["score"],
            "market_research_quality": sections["market_research"]["score"],
            "customer_validation_quality": sections["customer_validation"]["score"],
        }
