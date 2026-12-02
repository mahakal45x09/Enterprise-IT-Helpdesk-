from fastapi.testclient import TestClient

from app.main import app

client = TestClient(app)


def test_root_endpoint_returns_service_links():
    response = client.get("/")
    assert response.status_code == 200
    payload = response.json()
    assert "message" in payload
    assert payload["health"] == "/api/v1/health"


def test_health_endpoint_returns_healthy_status():
    response = client.get("/api/v1/health")
    assert response.status_code == 200
    payload = response.json()
    assert payload["status"] == "healthy"
    assert payload["service"] == "Enterprise IT Helpdesk & SAP Support System"
    assert "timestamp_utc" in payload


def test_unknown_route_returns_404():
    response = client.get("/api/v1/nonexistent")
    assert response.status_code == 404
