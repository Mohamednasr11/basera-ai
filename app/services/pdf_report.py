from pathlib import Path
from jinja2 import Environment, FileSystemLoader, select_autoescape

TEMPLATES = Path(__file__).resolve().parents[1] / "templates"
FONTS = Path(__file__).resolve().parents[1] / "assets" / "fonts"


class PDFUnavailableError(RuntimeError):
    pass


def build_pdf(profile: dict, result: dict, lang: str = "ar") -> bytes:
    regular = FONTS / "Cairo-Regular.ttf"
    bold = FONTS / "Cairo-Bold.ttf"
    if not regular.is_file() or not bold.is_file():
        raise PDFUnavailableError("Bundled Cairo font is missing")

    env = Environment(loader=FileSystemLoader(str(TEMPLATES)), autoescape=select_autoescape(["html"]))
    template = env.get_template("report.html")
    html = template.render(
        project=profile,
        result=result,
        lang=lang,
        generated_at=result.get("generated_at") or "",
        font_regular_uri=regular.as_uri(),
        font_bold_uri=bold.as_uri(),
    )
    try:
        from weasyprint import HTML
        return HTML(string=html, base_url=str(TEMPLATES)).write_pdf()
    except (ImportError, OSError) as exc:
        raise PDFUnavailableError("WeasyPrint/Pango runtime is unavailable") from exc
