from datetime import datetime, timezone

from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from app.core.config import settings
from app.db.session import get_db
from app.schemas.health import HealthResponse
from app.services.metadata_service import check_database_connection

router = APIRouter(tags=["Health"])


@router.get("/health", response_model=HealthResponse, summary="Service & Database Health Check")
def health_check(db: Session = Depends(get_db)) -> HealthResponse:
    """Return service availability and PostgreSQL connectivity status."""
    db_ok = check_database_connection(db)
    return HealthResponse(
        status="healthy" if db_ok else "degraded",
        database="connected" if db_ok else "disconnected",
        service=settings.APP_NAME,
        environment=settings.APP_ENV,
        version=settings.APP_VERSION,
        timestamp_utc=datetime.now(timezone.utc),
        phase="Phase 3 - Database Integration",
    )
