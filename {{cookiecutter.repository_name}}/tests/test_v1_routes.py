"""E2E v1 routes tests."""
from fastapi.testclient import TestClient
from {{cookiecutter.service}}.main import app

client = TestClient(app)


def test_echo():
    """Verify if payload sent will be equal in the response."""
    payload = {"hello": "world", "foo": "bar"}

    response = client.post("/v1/echo", json=payload)

    assert response.status_code == 200
    assert response.json() == payload
