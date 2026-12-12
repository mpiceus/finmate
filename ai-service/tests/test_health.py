from fastapi.testclient import TestClient

from app.main import create_app


def test_liveness_without_auth_does_not_call_pipeline(client, pipeline):
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json() == {"status": "ok", "service": "finmate-ai"}
    pipeline.assert_not_awaited()


def test_health_and_docs_policy_in_production_without_provider_keys(settings):
    settings.app_env = "production"
    with TestClient(create_app(settings)) as client:
        assert client.get("/health").status_code == 200
        assert client.get("/docs").status_code == 404
        assert client.get("/redoc").status_code == 404
        assert client.get("/openapi.json").status_code == 404
