from fastapi import APIRouter, Depends, Header, HTTPException
from fastapi.exceptions import RequestValidationError
from fastapi.responses import StreamingResponse
from sqlalchemy.orm import Session
from pydantic import ValidationError
from io import BytesIO

from app.db.database import get_db
from app.db.models import Project, Analysis
from app.schemas.projects import ProjectCreate, ProjectPatch, ProjectProfile

router = APIRouter(prefix="/api/v1/projects", tags=["projects"])

SECTION_STEPS = {
    0: ("onboarding", {"field_id", "goals", "data_mode"}),
    1: ("basics", {"project_name", "stage", "audience_segments", "audience_description"}),
    2: ("product", {"name", "description", "differentiator", "pain_points", "pain_story"}),
    3: ("market", {"demand_strength", "competitors"}),
    4: ("finance", {"selling_price", "unit_cost", "marketing_budget", "numbers_unknown", "currency"}),
    5: ("validation", {"tested_with_customers", "online_only", "warranty_months", "followers", "confidence"}),
}


def completion(profile: dict) -> dict:
    result = {}
    for step, (name, fields) in SECTION_STEPS.items():
        answered = sum(profile.get(field) is not None for field in fields)
        result[name] = {"answered": answered, "total": len(fields), "complete": answered == len(fields), "percent": round(answered * 100 / len(fields))}
    return result


def owner_id(x_guest_id: str | None) -> str:
    return x_guest_id or "guest"


@router.post("", status_code=201)
def create_project(body: ProjectCreate, db: Session = Depends(get_db), x_guest_id: str | None = Header(default=None, alias="X-Guest-ID")):
    profile = body.model_dump(exclude_none=True)
    project = Project(owner_id=owner_id(x_guest_id), status="draft", current_step=0, profile=profile)
    db.add(project)
    db.commit()
    db.refresh(project)
    return {"success": True, "data": {"id": project.id, "status": project.status, "current_step": project.current_step, "profile": project.profile, "completion": completion(project.profile)}}


@router.patch("/{project_id}")
def patch_project(project_id: str, body: ProjectPatch, db: Session = Depends(get_db), x_guest_id: str | None = Header(default=None, alias="X-Guest-ID")):
    project = db.query(Project).filter(Project.id == project_id, Project.owner_id == owner_id(x_guest_id)).first()
    if not project:
        raise HTTPException(404, "Project not found")
    step_name, allowed = SECTION_STEPS[body.step]
    unknown = set(body.profile) - allowed
    if unknown:
        raise HTTPException(422, {"error": "validation_error", "message": f"Fields are not valid for step {body.step}", "unknown_fields": sorted(unknown)})
    try:
        merged = {**project.profile, **body.profile}
        ProjectProfile.model_validate(merged)
    except ValidationError as exc:
        raise RequestValidationError(exc.errors())
    if project.status == "analyzed":
        project.status = "draft"
    project.profile = merged
    project.current_step = max(project.current_step, body.step)
    db.commit()
    db.refresh(project)
    warnings = []
    if merged.get("selling_price") is not None and merged.get("unit_cost") is not None and merged["unit_cost"] >= merged["selling_price"]:
        warnings.append({"field": "unit_cost", "code": "unit_cost_not_below_selling_price", "message_ar": "تكلفة الوحدة لا تقل عن سعر البيع؛ راجع هامش الربح"})
    return {"success": True, "data": {"id": project.id, "status": project.status, "current_step": project.current_step, "profile": project.profile, "completion": completion(project.profile), "warnings": warnings}}


@router.get("")
def list_projects(db: Session = Depends(get_db), x_guest_id: str | None = Header(default=None, alias="X-Guest-ID")):
    projects = db.query(Project).filter(Project.owner_id == owner_id(x_guest_id)).order_by(Project.updated_at.desc()).all()
    return {"success": True, "data": [{"id": p.id, "status": p.status, "current_step": p.current_step, "project_name": p.profile.get("project_name") or p.profile.get("name") or "مشروع بدون اسم", "updated_at": p.updated_at.iso_now() if False else p.updated_at.isoformat(), "completion": completion(p.profile)} for p in projects]}


@router.get("/{project_id}")
def get_project(project_id: str, db: Session = Depends(get_db), x_guest_id: str | None = Header(default=None, alias="X-Guest-ID")):
    project = db.query(Project).filter(Project.id == project_id, Project.owner_id == owner_id(x_guest_id)).first()
    if not project:
        raise HTTPException(404, "Project not found")
    return {"success": True, "data": {"id": project.id, "status": project.status, "current_step": project.current_step, "profile": project.profile, "completion": completion(project.profile), "created_at": project.created_at.isoformat(), "updated_at": project.updated_at.isoformat()}}


@router.delete("/{project_id}", status_code=204)
def delete_project(project_id: str, db: Session = Depends(get_db), x_guest_id: str | None = Header(default=None, alias="X-Guest-ID")):
    project = db.query(Project).filter(Project.id == project_id, Project.owner_id == owner_id(x_guest_id)).first()
    if not project:
        raise HTTPException(404, "Project not found")
    db.delete(project)
    db.commit()
    return None


@router.post("/{project_id}/data-quality")
def project_data_quality(project_id: str, db: Session = Depends(get_db), x_guest_id: str | None = Header(default=None, alias="X-Guest-ID")):
    project = db.query(Project).filter(Project.id == project_id, Project.owner_id == owner_id(x_guest_id)).first()
    if not project:
        raise HTTPException(404, "Project not found")

    profile = project.profile or {}

    def filled(value):
        if value is None:
            return False
        if isinstance(value, str):
            return bool(value.strip())
        if isinstance(value, (list, dict)):
            return len(value) > 0
        return True

    def score(fields):
        answered = sum(1 for field in fields if filled(profile.get(field)))
        return round(answered * 100 / len(fields))

    product_fields = ["field_id", "name", "description", "differentiator", "pain_points"]
    validation_fields = ["tested_with_customers", "online_only", "warranty_months", "followers", "confidence"]

    product = score(product_fields)

    competitors = profile.get("competitors") or []
    market_research = (50 if filled(profile.get("demand_strength")) else 0) + (50 if len(competitors) >= 3 else 0)

    validation = score(validation_fields)
    tested_status = profile.get("tested_with_customers")
    confidence = profile.get("confidence")
    if tested_status == "not_yet" or confidence == "guess":
        validation = min(validation, 20)

    if profile.get("numbers_unknown") is True:
        pricing = 0
        pricing_numbers_unknown = True
    else:
        pricing = score(["selling_price", "unit_cost", "marketing_budget", "currency"])
        pricing_numbers_unknown = False

    overall = round((product + pricing + market_research + validation) / 4)

    suggestions = []
    if product < 100:
        suggestions.append({
            "section": "product",
            "action": "complete_product_profile",
            "message_ar": "أكمل وصف المنتج ونقاط الألم",
        })

    if pricing_numbers_unknown:
        suggestions.append({
            "section": "pricing",
            "action": "numbers_unknown",
            "message_ar": "تم الإبلاغ بأن الأرقام غير معروفة؛ أدخل التقديرات عند توفرها",
            "reported": True,
        })
    elif pricing < 100:
        suggestions.append({
            "section": "pricing",
            "action": "add_pricing_numbers",
            "message_ar": "أدخل سعر البيع والتكلفة والميزانية",
        })

    competitors = profile.get("competitors") or []
    market_filled = 1 if filled(profile.get("demand_strength")) else 0
    market_filled += 1 if len(competitors) >= 1 else 0
    if market_filled < 2:
        suggestions.append({
            "section": "market_research",
            "action": "add_competitors",
            "message_ar": "أضف مستوى الطلب والمنافسين",
            "min": 3,
        })

    if validation < 100:
        suggestions.append({
            "section": "validation",
            "action": "add_customer_validation",
            "message_ar": "أضف نتائج التحقق وثقة الأرقام",
        })

    return {
        "success": True,
        "data": {
            "score": overall,
            "sections": {
                "product": product,
                "pricing": pricing,
                "market_research": market_research,
                "validation": validation,
            },
            "suggestions": suggestions,
            "numbers_unknown": pricing_numbers_unknown,
        },
    }
