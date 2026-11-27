from app.core.field_catalog import FIELD_CATALOG, normalize_field_id, normalize_text


class CategoryMapper:
    _ALIASES = {category.lower(): category for category in ("Technology", "Design", "Food", "Fashion", "Games", "Crafts", "Publishing")}

    @classmethod
    def map(cls, value: object) -> str:
        if value is None:
            return "Design"
        text = normalize_text(str(value))
        if text in cls._ALIASES:
            return cls._ALIASES[text]

        field_id = normalize_field_id(value)
        if field_id in FIELD_CATALOG:
            return FIELD_CATALOG[field_id]["category"]

        # Conservative fallback for legacy free-text category input.
        if any(word in text for word in ("gym", "sport", "fitness", "apparel", "wear", "accessory", "ملابس", "لياقه", "مكملات", "تغذيه")):
            if any(word in text for word in ("مكملات", "تغذيه", "food", "nutrition", "supplement")):
                return "Food"
            return "Fashion"
        if any(word in text for word in ("food", "nutrition", "supplement", "meal", "drink", "طعام", "مشروب")):
            return "Food"
        if any(word in text for word in ("game", "gaming", "لعبه", "العاب")):
            return "Games"
        if any(word in text for word in ("technology", "tech", "electronics", "software", "app", "تقني", "الكتروني")):
            return "Technology"
        if any(word in text for word in ("publish", "book", "media", "نشر", "كتاب")):
            return "Publishing"
        if any(word in text for word in ("craft", "handmade", "حرف")):
            return "Crafts"
        return "Design"
