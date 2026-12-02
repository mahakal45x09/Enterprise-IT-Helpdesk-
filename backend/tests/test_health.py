from fastapi.testclient import TestClient
from sqlalchemy.exc import SQLAlchemyError

from app.db.session import get_db
from app.main import app


def test_root_endpoint_returns_service_links(client: TestClient):
    response = client.get("/")
    assert response.status_code == 200
    payload = response.json()
    assert "message" in payload
    assert payload["health"] == "/api/v1/health"


def test_health_endpoint_returns_healthy_and_connected(client: TestClient):
    response = client.get("/api/v1/health")
    assert response.status_code == 200
    payload = response.json()
    assert payload["status"] == "healthy"
    assert payload["database"] == "connected"
    assert payload["phase"] == "Phase 3 - Database Integration"
    assert "timestamp_utc" in payload


def test_health_endpoint_reports_degraded_when_db_fails():
    class BrokenSession:
        def execute(self, *_args, **_kwargs):
            raise SQLAlchemyError("Simulated connection failure")

    def override_broken_db():
        yield BrokenSession()

    app.dependency_overrides[get_db] = override_broken_db
    try:
        with TestClient(app) as broken_client:
            response = broken_client.get("/api/v1/health")
            assert response.status_code == 200
            payload = response.json()
            assert payload["status"] == "degraded"
            assert payload["database"] == "disconnected"
    finally:
        app.dependency_overrides.clear()


def test_metadata_endpoint_returns_503_when_db_raises_error():
    class BrokenSession:
        def scalars(self, *_args, **_kwargs):
            raise SQLAlchemyError("Simulated query failure")

    def override_broken_db():
        yield BrokenSession()

    app.dependency_overrides[get_db] = override_broken_db
    try:
        with TestClient(app, raise_server_exceptions=False) as broken_client:
            response = broken_client.get("/api/v1/metadata/roles")
            assert response.status_code == 503
            assert response.json()["detail"] == "Database service is temporarily unavailable."
    finally:
        app.dependency_overrides.clear()


def test_unknown_route_returns_404(client: TestClient):
    response = client.get("/api/v1/nonexistent")
    assert response.status_code == 404
