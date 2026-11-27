from fastapi import APIRouter

from app.schemas.insights import (
    MentorDirectoryResponse,
    MentorMatchRequest,
    MentorMatchResponse,
)

router = APIRouter(prefix="/api/v1", tags=["mentors"])


def mentors_router(service) -> APIRouter:
    @router.get("/mentors", response_model=MentorDirectoryResponse)
    def mentors():
        return service.mentor_directory()

    @router.post("/mentors/match", response_model=MentorMatchResponse)
    def match_mentors(request: MentorMatchRequest):
        return service.match_mentors(request)

    return router
