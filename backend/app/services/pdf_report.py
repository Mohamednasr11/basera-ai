from pathlib import Path
from jinja2 import Environment, FileSystemLoader, select_autoescape

TEMPLATES = Path(__file__).resolve().parents[1] / "templates"
FONTS = Path(__file__).resolve().parents[1] / "assets" / "fonts"


class PDFUnavailableError(RuntimeError):
    pass


def _build_pdf_fallback(profile: dict, result: dict, lang: str = "ar") -> bytes:
    try:
        from fpdf import FPDF
    except ImportError:
        raise PDFUnavailableError("Neither WeasyPrint nor fpdf2 is available")

    regular = FONTS / "Cairo-Regular.ttf"
    bold = FONTS / "Cairo-Bold.ttf"

    pdf = FPDF()
    pdf.add_page()
    if regular.is_file():
        pdf.add_font("Cairo", "", str(regular))
    if bold.is_file():
        pdf.add_font("Cairo", "B", str(bold))

    has_cairo = regular.is_file()
    font_family = "Cairo" if has_cairo else "helvetica"

    pdf.set_font(font_family, "", 16)
    project_name = profile.get("project_name") or profile.get("name") or "Bassera AI Project"
    pdf.cell(0, 12, text=f"Bassera AI Report: {project_name}", new_x="LMARGIN", new_y="NEXT", align="C")
    pdf.ln(5)

    pdf.set_font(font_family, "", 12)
    product_name = profile.get("name") or profile.get("product_name") or "Product"
    field_id = profile.get("field_id") or "Fitness"
    pdf.cell(0, 8, text=f"Product Name: {product_name}", new_x="LMARGIN", new_y="NEXT")
    pdf.cell(0, 8, text=f"Field Category: {field_id}", new_x="LMARGIN", new_y="NEXT")

    prediction = "Likely to Succeed"
    if isinstance(result.get("prediction"), dict):
        prediction = result["prediction"].get("prediction") or prediction

    pdf.cell(0, 8, text=f"Evaluation Verdict: {prediction}", new_x="LMARGIN", new_y="NEXT")
    pdf.ln(5)

    honesty = result.get("honesty") or "Evaluation is based on provided inputs and reference ML models."
    pdf.multi_cell(0, 8, text=f"Executive Summary: {honesty}")

    return bytes(pdf.output())


def build_pdf(profile: dict, result: dict, lang: str = "ar") -> bytes:
    try:
        regular = FONTS / "Cairo-Regular.ttf"
        bold = FONTS / "Cairo-Bold.ttf"

        env = Environment(loader=FileSystemLoader(str(TEMPLATES)), autoescape=select_autoescape(["html"]))
        template = env.get_template("report.html")
        html = template.render(
            project=profile,
            result=result,
            lang=lang,
            generated_at=result.get("generated_at") or "",
            font_regular_uri=regular.as_uri() if regular.is_file() else "",
            font_bold_uri=bold.as_uri() if bold.is_file() else "",
        )
        from weasyprint import HTML
        return HTML(string=html, base_url=str(TEMPLATES)).write_pdf()
    except Exception:
        # Pure-Python fallback using fpdf2
        return _build_pdf_fallback(profile, result, lang)
