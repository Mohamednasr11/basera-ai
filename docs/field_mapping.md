# Bassera Field Mapping

## Real model feature list

The saved ML pipeline uses exactly:

| Model feature | Source | Mapping |
|---|---|---|
| `main_category` | onboarding `field_id` | supplements→Food; sportswear/gym_equipment/fitness_accessories/fitness_store→Fashion; new_idea→Design |
| `country` | project/profile | Default `EG` |
| `launch_month` | profile | Current month as a default; not collected by a screen |
| `log_goal_usd` | profile goal or default | `log1p(goal USD)` |
| `duration_days` | profile | Default 30 days |

These mappings are not assumptions of project success. They are the direct inputs available to the existing trained model.

## Screen fields not used directly by the ML model

| Screen field | Storage | Used by |
|---|---|---|
| `goals` | JSON profile | Readiness/report/mentor needs |
| `data_mode` | JSON profile | Report and future collection UX |
| `project_name`, `stage`, `audience_segments`, `audience_description` | JSON profile | Report summary |
| `name`, `description`, `differentiator`, `pain_points`, `pain_story` | JSON profile | Product section and PDF |
| `demand_strength` | JSON profile | Market data-quality |
| `competitors` | JSON profile | Market data-quality and PDF competitor table |
| `selling_price`, `unit_cost`, `marketing_budget`, `currency`, `numbers_unknown` | JSON profile | Pricing data-quality, insights, PDF |
| `tested_with_customers`, `online_only`, `warranty_months`, `followers`, `confidence` | JSON profile | Validation data-quality, confidence estimate, PDF |

## Default goal derivation

When the legacy `goal_amount` is absent, Bassera derives:

- supplements: 150,000 EGP
- sportswear: 200,000 EGP
- gym equipment: 300,000 EGP
- fitness accessories: 100,000 EGP
- fitness store: 250,000 EGP
- new idea: 150,000 EGP

The chosen amount is `field base + (10 × marketing_budget)` when the profile currency is EGP. For USD profiles, the field base is converted using 49 EGP/USD and the same 10× marketing-budget rule is applied. The response sets `assumed=true` and includes the source reason.

## Confidence lowering

- `confident` → `high` data confidence
- `close_estimate` → `medium`
- `guess` → `low`
- `numbers_unknown=true` or low confidence marks the response as a limited estimate.

The model score remains uncalibrated and is never a guaranteed probability of success.

## Placeholder goal formula

For legacy `/predict` and `/insights` requests with no goal, the placeholder is:

- EGP: `field base + (10 × marketing_budget)`.
- USD: `(field base / 49) + (10 × marketing_budget)`.

Field bases: supplements 150,000 EGP; sportswear 200,000 EGP; gym equipment 300,000 EGP; fitness accessories 100,000 EGP; fitness store 250,000 EGP; new idea 150,000 EGP.

This formula is a placeholder assumption, not a trained or market-derived forecast.

## Confidence policy chosen: limited-estimate label only

Bassera does **not** change feature weights or re-score the model based on confidence. `guess` or `numbers_unknown=true` sets `limited_estimate=true` and an explanatory label. This avoids claiming that confidence changed model internals.

## Project UI enum catalog (`/api/v1/meta.project_enums`)

`project_enums` is additive metadata for project wizard fields. Existing `/meta.enums` keys remain unchanged.

| Group | Key | Arabic label | Status |
|---|---|---|---|
| field_id | supplements | المكملات والتغذية | definitive |
| field_id | sportswear | الملابس الرياضية | definitive |
| field_id | gym_equipment | معدات الجيم | definitive |
| field_id | fitness_accessories | إكسسوارات اللياقة | definitive |
| field_id | fitness_store | متجر لياقة بدنية | definitive |
| field_id | new_idea | فكرة مشروع جديد | definitive |
| goals | new_product_evaluation | تقييم منتج جديد | definitive |
| goals | competitor_analysis | تحليل المنافسين | definitive |
| goals | market_opportunity | اكتشاف فرص السوق | definitive |
| goals | improve_existing_product | تطوير منتج حالي | definitive |
| goals | full_business_plan | بناء خطة عمل متكاملة | definitive |
| data_mode | have_data | عندي بيانات جاهزة | definitive |
| data_mode | collecting | لسه بجمع المعلومات | definitive |
| stage | idea | فكرة قيد الدراسة | definitive |
| stage | in_development | منتج قيد التطوير | definitive |
| stage | prototype | not supplied | provisional |
| stage | launched | not supplied | provisional |
| audience_segments | beginners | المبتدئين | definitive |
| audience_segments | fitness_enthusiasts | المهتمين باللياقة | definitive |
| audience_segments | pro_athletes | الرياضيين المحترفين | definitive |
| audience_segments | trainers | المدربين | definitive |
| audience_segments | business_owners | أصحاب الأعمال | definitive |
| demand_strength | weak | ضعيف | definitive |
| demand_strength | medium | متوسط | definitive |
| demand_strength | strong | قوي | definitive |
| demand_strength | unsure | مش متأكد | definitive |
| confidence | confident | متأكد | definitive |
| confidence | close_estimate | تقدير قريب | definitive |
| confidence | guess | مجرد تخمين | definitive |
| tested_with_customers | not_yet | لم أختبر الفكرة بعد | definitive |
| tested_with_customers | interviews, pilot, sales | not supplied | provisional |
| online_only | unsure | غير متأكد | definitive |
| online_only | yes, no | not supplied | provisional |

### Pain point keys

| Key | Arabic label | Status |
|---|---|---|
| high_price | السعر مرتفع | definitive |
| takes_space | المنتج ياخد مساحة كبيرة | definitive |
| hard_to_use | صعب الاستخدام | definitive |
| low_quality | الجودة ضعيفة | definitive |
| no_warranty | مفيش ضمان كويس | definitive |
| not_for_beginners | مفيش منتج مناسب للمبتدئين | definitive |
| other | مشكلة أخرى | definitive |

Entries marked `provisional: true` do not define or invent Arabic labels.

## Saved-project data quality

`POST /api/v1/projects/{id}/data-quality` reads the persisted project profile. It works before `/analyze`.

The response remains additive and contains:

- `score`: overall quality percentage.
- `sections`: `{product, pricing, market_research, validation}` percentages.
- `suggestions`: machine-readable improvement actions.
- `numbers_unknown`: whether the saved profile reported unknown numbers.

When `numbers_unknown=true`, pricing is set to `0` and a `numbers_unknown` suggestion is reported. Numeric price/cost fields in the saved profile are not treated as known values. No new USD behavior is introduced; the UI uses EGP.
