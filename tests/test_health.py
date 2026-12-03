"""Smoke tests for the HTTP API."""

from fastapi.testclient import TestClient

from src.main import app


def test_health_endpoint_returns_successful_response() -> None:
    with TestClient(app) as client:
        response = client.get("/health")

    assert response.status_code == 200
    assert response.json() == {"status": "ok"}
