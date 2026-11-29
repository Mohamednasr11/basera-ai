import unicodedata
import re

FIELD_CATALOG = {
    "supplements": {"ar": "المكملات والتغذية", "category": "Food", "note": "Approximate mapping: nutrition and supplement products are mapped to Food."},
    "supplements_nutrition": {"ar": "المكملات والتغذية", "category": "Food", "note": "Approximate mapping: nutrition and supplement products are mapped to Food."},
    "sportswear": {"ar": "الملابس الرياضية", "category": "Fashion", "note": "Approximate mapping: apparel is mapped to Fashion."},
    "gym_equipment": {"ar": "معدات الجيم", "category": "Fashion", "note": "Approximate mapping: physical fitness equipment is mapped to Fashion."},
    "fitness_accessories": {"ar": "إكسسوارات اللياقة", "category": "Fashion", "note": "Approximate mapping: fitness accessories are mapped to Fashion."},
    "fitness_store": {"ar": "متجر لياقة بدنية", "category": "Fashion", "note": "Approximate mapping: a fitness retail store is mapped to Fashion."},
    "new_idea": {"ar": "فكرة جديدة", "category": "Design", "note": "Approximate fallback: a new idea is mapped to Design until a more specific field is provided."},
}

ARABIC_ALIASES = {v["ar"]: k for k, v in FIELD_CATALOG.items()}


def normalize_text(value: str) -> str:
    text = unicodedata.normalize("NFKC", value or "").strip().lower()
    text = "".join(ch for ch in text if not unicodedata.combining(ch))
    text = text.replace("أ", "ا").replace("إ", "ا").replace("آ", "ا").replace("ى", "ي").replace("ة", "ه")
    return re.sub(r"\s+", " ", text)


def normalize_field_id(value: object) -> str:
    if value is None:
        return value
    text = normalize_text(str(value))
    for label, field_id in ARABIC_ALIASES.items():
        if normalize_text(label) == text:
            return field_id
    # English labels and enum ids are normalized case-insensitively.
    if text in FIELD_CATALOG:
        return text
    return str(value).strip()
