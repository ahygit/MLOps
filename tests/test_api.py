import pytest
import sys
import os
sys.path.append(os.path.join(os.path.dirname(__file__), '..'))

from api.app import app

@pytest.fixture
def client():
    app.config['TESTING'] = True
    with app.test_client() as client:
        yield client

def test_health_endpoint(client):
    """Test the health check endpoint."""
    response = client.get('/health')
    assert response.status_code in [200, 503]  # Model may or may not be loaded
    data = response.get_json()
    assert 'status' in data
    assert 'model_loaded' in data

def test_metrics_endpoint(client):
    """Test the Prometheus metrics endpoint."""
    response = client.get('/metrics')
    assert response.status_code == 200
    assert 'text/plain' in response.content_type or 'text/plain; version=0.0.4' in response.content_type
