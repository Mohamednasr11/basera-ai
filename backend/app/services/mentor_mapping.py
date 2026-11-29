"""Central project-gap to mentor-area mapping.

Project goals are not MentorArea values. This module derives valid MentorArea
values exclusively from data-quality gaps and insight fields.
"""

GOAL_TO_MENTOR_NEEDS = {
    "new_product_evaluation": "product_development",
    "competitor_analysis": "marketing",
    "market_opportunity": "marketing",
    "improve_existing_product": "product_development",
    "full_business_plan": "financial_advisory",
}

SECTION_TO_MENTOR_NEEDS = {
    "product": "product_development",
    "pricing": "financial_advisory",
    "market_research": "marketing",
    "validation": "crowdfunding",
}

VALID_MENTOR_AREAS = {
    "marketing", "product_development", "manufacturing",
    "financial_advisory", "ecommerce", "crowdfunding",
}


def derive_mentor_needs(profile: dict, data_quality: dict) -> list[str]:
    needs: set[str] = set()

    # Goals are represented in the project enum, never passed to MentorArea.
    for goal in profile.get("goals") or []:
        area = GOAL_TO_MENTOR_NEEDS.get(goal)
        if area in VALID_MENTOR_AREAS:
            needs.add(area)

    for section, score in data_quality.get("sections", {}).items():
        if isinstance(score, (int, float)) and score < 70:
            area = SECTION_TO_MENTOR_NEEDS.get(section)
            if area in VALID_MENTOR_AREAS:
                needs.add(area)

    if not needs:
        needs.add("marketing")
    return sorted(needs)
