from datetime import datetime
from pydantic import BaseModel


class HealthResponse(BaseModel):
    """Schema returned by the service health-check endpoint."""

    status: str
    database: str
    service: str
    environment: str
    version: str
    timestamp_utc: datetime
    phase: str
