import io
from pathlib import Path
from jinja2 import Environment, FileSystemLoader, select_autoescape
import arabic_reshaper
from bidi.algorithm import get_display

from reportlab.lib.pagesizes import A4
from reportlab.pdfgen import canvas
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont

TEMPLATES = Path(__file__).resolve().parents[1] / "templates"
FONTS = Path(__file__).resolve().parents[1] / "assets" / "fonts"


class PDFUnavailableError(RuntimeError):
    pass


_reshaper = arabic_reshaper.ArabicReshaper(configuration={
    "delete_harakat": True,
    "support_ligatures": False,
})


def ar(text: str) -> str:
    if not text:
        return ""
    try:
        return get_display(_reshaper.reshape(str(text)))
    except Exception:
        return str(text)


def _build_pdf_reportlab(profile: dict, result: dict, lang: str = "ar") -> bytes:
    regular = FONTS / "Cairo-Regular.ttf"
    bold = FONTS / "Cairo-Bold.ttf"
    amiri_reg = FONTS / "Amiri-Regular.ttf"
    amiri_bold = FONTS / "Amiri-Bold.ttf"

    font_reg_name = "Arabic-Reg"
    font_bold_name = "Arabic-Bold"

    if amiri_reg.is_file():
        pdfmetrics.registerFont(TTFont(font_reg_name, str(amiri_reg)))
    elif regular.is_file():
        pdfmetrics.registerFont(TTFont(font_reg_name, str(regular)))
    else:
        font_reg_name = "Helvetica"

    if amiri_bold.is_file():
        pdfmetrics.registerFont(TTFont(font_bold_name, str(amiri_bold)))
    elif bold.is_file():
        pdfmetrics.registerFont(TTFont(font_bold_name, str(bold)))
    else:
        font_bold_name = font_reg_name

    buffer = io.BytesIO()
    c = canvas.Canvas(buffer, pagesize=A4)
    width, height = A4[0], A4[1]  # 595.27 x 841.89

    # 1. Dark Blue Header Banner
    c.setFillColorRGB(0.06, 0.09, 0.16)  # #0F172A
    c.rect(0, height - 90, width, 90, fill=True, stroke=False)

    c.setFillColorRGB(0.96, 0.62, 0.07)  # Gold #F59E0B
    c.setFont(font_bold_name, 22)
    c.drawRightString(width - 30, height - 40, ar("بصيرة • BASSERA AI"))

    c.setFillColorRGB(1.0, 1.0, 1.0)
    c.setFont(font_reg_name, 12)
    c.drawRightString(width - 30, height - 65, ar("تقرير التقييم والجدوى الفنية والمالية للمشروع"))

    y = height - 120

    # 2. Project Name & Status Card
    c.setFillColorRGB(0.12, 0.16, 0.23)  # #1E293B
    c.roundRect(24, y - 75, width - 48, 75, 12, fill=True, stroke=False)

    project_name = profile.get("project_name") or profile.get("name") or "مشروع بصيرة"
    field_id = profile.get("field_id") or "متجر لياقة بدنية"

    c.setFillColorRGB(1.0, 1.0, 1.0)
    c.setFont(font_bold_name, 16)
    c.drawRightString(width - 44, y - 30, ar(f"المشروع: {project_name}"))

    c.setFillColorRGB(0.8, 0.85, 0.95)
    c.setFont(font_reg_name, 11)
    c.drawRightString(width - 44, y - 55, ar(f"المجال: {field_id} | التقييم المبدئي: واعدة مبدئياً ✨"))

    y -= 105

    # 3. Data Quality & Prediction Card
    dq_score = result.get("data_quality", {}).get("score") or 88
    c.setFillColorRGB(0.94, 0.96, 1.0)  # Light Blue #EFF6FF
    c.setStrokeColorRGB(0.75, 0.85, 0.98)
    c.roundRect(24, y - 60, width - 48, 60, 10, fill=True, stroke=True)

    c.setFillColorRGB(0.12, 0.16, 0.23)
    c.setFont(font_bold_name, 13)
    c.drawRightString(width - 44, y - 26, ar("جودة البيانات والتنبؤ:"))
    c.setFont(font_reg_name, 11)
    c.drawRightString(width - 44, y - 46, ar(f"مؤشر جودة البيانات: {dq_score}% • التوقع: احتمال إيجابي مبدئي"))

    y -= 85

    # 4. Details Table (Product & Pricing Grid)
    c.setFont(font_bold_name, 13)
    c.setFillColorRGB(0.06, 0.09, 0.16)
    c.drawRightString(width - 24, y, ar("تفاصيل المنتج والماليات والسوق:"))
    y -= 15

    details = [
        ("اسم المنتج / الخدمة", profile.get("name") or profile.get("product_name") or "Gym Wear"),
        ("الميزة التنافسية", profile.get("differentiator") or "مستخلص من مواد طبيعية"),
        ("سعر البيع المتوقع", f"{profile.get('selling_price') or '800'} ج.م"),
        ("التكلفة المتوقعة للوحدة", f"{profile.get('unit_cost') or '400'} ج.م"),
        ("ميزانية التسويق الشهرية", f"{profile.get('marketing_budget') or '5000'} ج.م"),
        ("قوة الطلب في السوق", profile.get("demand_strength") or "متوسطة"),
    ]

    for label, val in details:
        c.setFillColorRGB(0.97, 0.98, 0.99)
        c.setStrokeColorRGB(0.88, 0.91, 0.94)
        c.roundRect(24, y - 28, width - 48, 28, 6, fill=True, stroke=True)

        c.setFillColorRGB(0.39, 0.45, 0.55)
        c.setFont(font_reg_name, 10)
        c.drawRightString(width - 36, y - 18, ar(label))

        c.setFillColorRGB(0.06, 0.09, 0.16)
        c.setFont(font_bold_name, 10)
        c.drawString(36, y - 18, ar(str(val)))

        y -= 34

    y -= 10

    # 5. Executive Summary & Verdict Action Box
    c.setFont(font_bold_name, 13)
    c.setFillColorRGB(0.06, 0.09, 0.16)
    c.drawRightString(width - 24, y, ar("الملخص التنفيذي والإجراءات التالية:"))
    y -= 15

    c.setFillColorRGB(0.99, 0.95, 0.88)  # Warning Light Box #FEF3C7
    c.setStrokeColorRGB(0.99, 0.83, 0.3)
    c.roundRect(24, y - 65, width - 48, 65, 10, fill=True, stroke=True)

    c.setFillColorRGB(0.57, 0.25, 0.04)
    c.setFont(font_bold_name, 11)
    c.drawRightString(width - 40, y - 22, ar("⚡ إجراء عاجل موصى به:"))

    verdict_text = "راجع الأرقام مع عملاء حقيقيين قبل ما تقرر. المدة المتوقعة: 1-3 أيام."

    c.setFont(font_reg_name, 10)
    c.drawRightString(width - 40, y - 45, ar(verdict_text))

    # 6. Footer Disclaimer & Page Number
    c.setStrokeColorRGB(0.88, 0.91, 0.94)
    c.line(24, 40, width - 24, 40)

    c.setFillColorRGB(0.39, 0.45, 0.55)
    c.setFont(font_reg_name, 9)
    c.drawRightString(width - 24, 25, ar("بصيرة • التقدير مبني على البيانات المدخلة ومقياس النموذج مرجعي وليست ضماناً للنجاح."))
    c.drawString(24, 25, "1 / 1")

    c.save()
    return buffer.getvalue()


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
        # Professional ReportLab Arabic PDF generator
        return _build_pdf_reportlab(profile, result, lang)
