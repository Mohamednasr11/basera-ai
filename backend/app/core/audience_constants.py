# Existing-audience thresholds derived from supplied follower count.
AUDIENCE_THRESHOLDS = (
    (100_000, "established"),
    (10_000, "growing"),
    (1, "small"),
)


def derive_audience_status(followers_count: int | None) -> str:
    if followers_count is None:
        return "none"
    for minimum, status in AUDIENCE_THRESHOLDS:
        if followers_count >= minimum:
            return status
    return "none"
