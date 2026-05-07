from fastapi import APIRouter, Depends, status
from fastapi.responses import JSONResponse
from sqlalchemy import text
from sqlalchemy.orm import Session

from app.core.config import get_settings
from app.db.session import get_db

router = APIRouter(tags=["health"])


@router.get("/healthz")
def liveness() -> dict[str, str]:
    return {"status": "alive"}


@router.get("/readyz")
def readiness(db: Session = Depends(get_db)) -> JSONResponse:
    try:
        db.execute(text("SELECT 1"))
    except Exception:
        return JSONResponse(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            content={"status": "not_ready", "reason": "database_unreachable"},
        )
    return JSONResponse(content={"status": "ready"})


@router.get("/version")
def version() -> dict[str, str]:
    settings = get_settings()
    return {
        "app": settings.app_name,
        "git_sha": settings.git_sha,
        "image_tag": settings.image_tag,
    }
