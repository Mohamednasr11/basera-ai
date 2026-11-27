# UI API Mapping

## Field catalog

| UI field / Arabic label | API field | Type | Mapping |
|---|---|---|---|
| المكملات والتغذية | `product_profile.field_id=supplements_nutrition` | enum or normalized Arabic alias | Approximate: `Food` |
| الملابس الرياضية | `product_profile.field_id=sportswear` | enum or normalized Arabic alias | Approximate: `Fashion` |
| معدات الجيم | `product_profile.field_id=gym_equipment` | enum or normalized Arabic alias | Approximate: `Fashion` |
| إكسسوارات اللياقة | `product_profile.field_id=fitness_accessories` | enum or normalized Arabic alias | Approximate: `Fashion` |
| متجر لياقة بدنية | `product_profile.field_id=fitness_store` | enum or normalized Arabic alias | Approximate: `Fashion` |
| فكرة جديدة | `product_profile.field_id=new_idea` | enum or normalized Arabic alias | Approximate: `Design` |

## Product profile UI fields

| UI field | API field | Type / limits |
|---|---|---|
| اسم المنتج | `product_name` | string, max 200 |
| وصف المنتج | `product_description` | string, max 2000 |
| الجمهور المستهدف | `target_audience` | string, max 1000 |
| المشكلة | `problem_solved` | string, max 1000 |
| الميزة الأكثر اختلافًا | `unique_value` | string, max 500 |
| مستوى الطلب | `demand_level` | weak / medium / strong / unknown |
| سعر البيع | `selling_price` | number >= 0 |
| تكلفة الوحدة | `unit_cost` | number >= 0 |
| ميزانية التسويق الشهرية | `marketing_budget_monthly` | number >= 0 |
| عملة الأسعار | `price_currency` | EGP / USD |
| أسعار المنافسين | `competitor_prices` | list of positive numbers |
| البيع أونلاين؟ | `online_sales` | boolean or null (null = not sure) |
| عدد المتابعين | `followers_count` | integer >= 0 |
| ثقة الإجابات | `data_confidence` | high / medium / low |

## Dropdown mapping

- Prototype: `not_started`, `in_development`, `testable`, `prototype_ready`, `tested_with_users`.
- Customer validation: `none`, `planned`, `interviews`, `surveys`, `preorders`.
- Legacy fields are accepted if supplied but are not expected in missing-information responses and do not affect data quality.

## Audience derivation

- 0: `none`
- 1–9,999: `small`
- 10,000–99,999: `growing`
- 100,000+: `established`

`customer_confidence_score` is a deprecated 0–100 numeric alias for the user's self-reported confidence in answers. It is not model accuracy or a prediction probability.

## Funding and defaults

- `goal_amount` plus `goal_currency` is the UI goal shape.
- `usd_goal` means USD only and is deprecated.
- Sending both `goal_amount` and `usd_goal` returns 422.
- Missing launch month defaults to the current month; missing duration defaults to 30.
- Missing goal skips the model.

## Decision metrics

`/insights` and `/readiness` return `decision_metrics` as deterministic calculations only. Money is normalized to EGP using `EGP_PER_USD`; the date is returned as `FX_DATE`. Competitor ±10% thresholds are heuristic values controlled by `PRICE_BAND_THRESHOLD=0.10`, and are not ML guarantees.
