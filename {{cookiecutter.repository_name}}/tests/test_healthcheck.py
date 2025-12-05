"""E2E health check tests."""
from fastapi.testclient import TestClient
from {{cookiecutter.service}}.main import app

client = TestClient(app)


def test_healthy():
    """Verify healthy check success status and response"""
    response = client.get("/healthy")

    assert response.status_code == 200
    assert response.json()["success"] is True
