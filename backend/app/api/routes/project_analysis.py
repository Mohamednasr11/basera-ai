from fastapi import APIRouter, Depends, Header, HTTPException
from fastapi.responses import StreamingResponse
from sqlalchemy.orm import Session
from datetime import datetime

from app.db.database import get_db
from app.db.models import Project, Analysis
from app.services.feature_mapper import map_profile_to_model_features, derive_goal, confidence_to_data_confidence, limited_estimate
from app.services.prediction_service import PredictionService, PredictionError
from app.ml.model_loader import ModelLoadError
from app.schemas.prediction import PredictionRequest
from app.core.config import settings


def project_analysis_router(prediction_service: PredictionService, insights_service) -> APIRouter:
    router = APIRouter(prefix="/api/v1/projects", tags=["project-analysis"])

    def find_project(project_id, db, guest_id):
        project = db.query(Project).filter(Project.id == project_id, Project.owner_id == (guest_id or "guest")).first()
        if not project:
            raise HTTPException(404, "Project not found")
        return project

    def quality(profile):
        def score(fields):
            answered = sum(profile.get(f) is not None and (not isinstance(profile.get(f), (list, dict, str)) or bool(profile.get(f))) for f in fields)
            return round(answered * 100 / len(fields))
        sections = {
            "product": score(["field_id", "name", "description", "differentiator", "pain_points"]),
            "pricing": score(["selling_price", "unit_cost", "marketing_budget", "currency"]),
            "market_research": score(["demand_strength", "competitors"]),
            "validation": score(["tested_with_customers", "online_only", "warranty_months", "followers", "confidence"]),
        }
        suggestions = []
        if sections["product"] < 100: suggestions.append({"section": "product", "action": "أكمل وصف المنتج ونقاط الألم"})
        if sections["pricing"] < 100: suggestions.append({"section": "pricing", "action": "أدخل سعر البيع والتكلفة والميزانية"})
        if sections["market_research"] < 100: suggestions.append({"section": "market_research", "action": "أضف مستوى الطلب والمنافسين"})
        if sections["validation"] < 100: suggestions.append({"section": "validation", "action": "أضف نتائج التحقق وثقة الأرقام"})
        overall = round(sum(sections.values()) / 4)
        return {"score": overall, "sections": sections, "suggestions": suggestions}

    @router.post("/{project_id}/analyze")
    def analyze(project_id: str, db: Session = Depends(get_db), x_guest_id: str | None = Header(default=None, alias="X-Guest-ID")):
        project = find_project(project_id, db, x_guest_id)
        profile = project.profile
        goal = derive_goal(profile)
        features = map_profile_to_model_features(profile)
        request = PredictionRequest(goal_amount=goal["goal_amount"], goal_currency=goal["goal_currency"], country="EG", lang="ar")
        try:
            prediction = prediction_service.predict(request)
        except (ModelLoadError, PredictionError) as exc:
            raise HTTPException(503 if isinstance(exc, ModelLoadError) else 422, str(exc))
        if goal.get("assumed") is True:
            prediction["data"]["goal_source"] = "assumed"
            if isinstance(prediction["data"].get("assumptions"), dict):
                prediction["data"]["assumptions"]["goal_assumed"] = True

        dq = quality(profile)
        from app.services.mentor_mapping import derive_mentor_needs
        mentor_needs = derive_mentor_needs(profile, dq)
        MentorMatchRequest = __import__("app.schemas.insights", fromlist=["MentorMatchRequest"]).MentorMatchRequest
        mentors = insights_service.match_mentors(MentorMatchRequest(identified_needs=mentor_needs))
        estimate = limited_estimate(profile)
        assumptions = prediction["data"].get("assumptions")
        if goal.get("assumed") is True and isinstance(assumptions, dict):
            assumptions["goal_assumed"] = True

        result = {
            "generated_at": datetime.utcnow().isoformat(), "model_version": settings.APP_VERSION,
            "goal": goal, "model_features": features, "data_quality": dq,
            "readiness": {"overall_assessment": "Needs Improvement" if dq["score"] < 70 else "Preparing for Launch", "mentor_needs": mentor_needs},
            "insights": {"limited_estimate": estimate, "data_confidence": confidence_to_data_confidence(profile)},
            "prediction": prediction["data"], "mentor_matches": mentors,
            "honesty": "التقدير مبني على بيانات محدودة ومقياس النموذج غير معاير وليست ضمانًا للنجاح",
            "assumptions": assumptions,
            "prediction_basis": prediction["data"].get("prediction_basis"),
        }
        analysis = Analysis(project_id=project.id, input_snapshot=dict(profile), result=result, model_version=settings.APP_VERSION)
        db.add(analysis)
        project.status = "analyzed"
        db.commit()
        db.refresh(analysis)
        return {"success": True, "data": {"analysis_id": analysis.id, **result}}

    @router.get("/{project_id}/report")
    def report(project_id: str, lang: str = "ar", db: Session = Depends(get_db), x_guest_id: str | None = Header(default=None, alias="X-Guest-ID"), x_lang: str | None = Header(default=None, alias="X-Lang")):
        project = find_project(project_id, db, x_guest_id)
        is_ar = lang == "ar" or (x_lang and x_lang.lower().startswith("ar"))
        stale_msg = "تحليل المشروع غير مكتمل أو منتهي الصلاحية. يرجى تشغيل /analyze أولاً." if is_ar else "Project analysis is stale or not performed. Please run /analyze first."
        if project.status != "analyzed":
            raise HTTPException(409, detail={"success": False, "error": "analysis_stale", "message": stale_msg, "detail": stale_msg})
        analysis = db.query(Analysis).filter(Analysis.project_id == project.id).order_by(Analysis.created_at.desc()).first()
        if not analysis:
            raise HTTPException(409, detail={"success": False, "error": "analysis_stale", "message": stale_msg, "detail": stale_msg})
        return {"success": True, "data": {"project_summary": project.profile, "generated_at": analysis.created_at.isoformat(), "model_version": analysis.model_version, **analysis.result}}

    @router.get("/{project_id}/report.pdf")
    def report_pdf(project_id: str, lang: str = "ar", db: Session = Depends(get_db), x_guest_id: str | None = Header(default=None, alias="X-Guest-ID"), x_lang: str | None = Header(default=None, alias="X-Lang")):
        project = find_project(project_id, db, x_guest_id)
        is_ar = lang == "ar" or (x_lang and x_lang.lower().startswith("ar"))
        stale_msg = "تحليل المشروع غير مكتمل أو منتهي الصلاحية. يرجى تشغيل /analyze أولاً." if is_ar else "Project analysis is stale or not performed. Please run /analyze first."
        if project.status != "analyzed":
            raise HTTPException(409, detail={"success": False, "error": "analysis_stale", "message": stale_msg, "detail": stale_msg})
        analysis = db.query(Analysis).filter(Analysis.project_id == project.id).order_by(Analysis.created_at.desc()).first()
        if not analysis:
            raise HTTPException(409, detail={"success": False, "error": "analysis_stale", "message": stale_msg, "detail": stale_msg})
        from app.services.pdf_report import build_pdf, _build_pdf_fallback, PDFUnavailableError
        try:
            pdf = build_pdf(project.profile, analysis.result, lang)
        except PDFUnavailableError as exc:
            try:
                pdf = _build_pdf_fallback(project.profile, analysis.result, lang)
            except Exception as fallback_exc:
                raise HTTPException(status_code=503, detail={"error":"pdf_unavailable","message":"WeasyPrint/Pango runtime or bundled Cairo font is unavailable","detail":str(fallback_exc)}) from fallback_exc
        return StreamingResponse(iter([pdf]), media_type="application/pdf", headers={"Content-Disposition": f'attachment; filename="bassera-{project.id}.pdf"'})

    return router
