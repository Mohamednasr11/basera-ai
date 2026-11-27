import math


class FinancialConverter:
    def __init__(self, egp_per_usd: float):
        if egp_per_usd <= 0:
            raise ValueError("EGP_PER_USD must be positive")
        self.egp_per_usd = float(egp_per_usd)

    def to_usd(self, amount: float | int | None, currency: str | None = None) -> float:
        if amount is None:
            return 0.0
        numeric = float(amount)
        if not math.isfinite(numeric) or numeric < 0:
            return 0.0
        if (currency or "USD").upper() == "EGP":
            return numeric / self.egp_per_usd
        return numeric

    def initial_goal_usd(
        self,
        usd_goal: float | int | None,
        currency: str | None,
        unit_price: float | int | None,
        unit_cost: float | int | None,
        quantity: int | None,
    ) -> float | None:
        if usd_goal is not None:
            return self.to_usd(usd_goal, currency)
        if unit_cost is not None and quantity is not None:
            return self.to_usd(unit_cost * quantity, currency)
        if unit_cost is not None:
            return self.to_usd(unit_cost, currency)
        if unit_price is not None and quantity is not None:
            return self.to_usd(unit_price * quantity, currency)
        return None

    def derive_goal_usd(
        self,
        goal_amount: float | int | None,
        goal_currency: str | None,
        usd_goal: float | int | None,
        unit_cost: float | int | None,
        quantity: int | None,
        price_currency: str | None = None,
    ) -> tuple[float | None, str | None]:
        if usd_goal is not None:
            return float(usd_goal), "entered"
        if goal_amount is not None:
            currency = goal_currency or "EGP"
            return self.to_usd(goal_amount, currency), "entered"
        if unit_cost is not None and quantity is not None:
            return self.to_usd(float(unit_cost) * quantity, price_currency), "derived_from_unit_cost"
        return None, None
