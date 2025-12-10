"""
pytest fixtures and configuration for integration tests
"""

import os
from pathlib import Path

import pytest


@pytest.fixture(scope="session")
def test_data_dir():
    """Returns the path to test data directory"""
    return Path(__file__).parent / "test_data"


@pytest.fixture(scope="session")
def sample_image_path(test_data_dir):
    """Returns path to a sample test image"""
    image_path = test_data_dir / "test_image.jpg"
    if not image_path.exists():
        pytest.skip("Test image not found. Please add a test image.")
    return image_path


@pytest.fixture(scope="session")
def backend_url():
    """Returns the backend URL from environment or default"""
    return os.getenv("BACKEND_URL", "http://localhost:5000")


@pytest.fixture(scope="session")
def frontend_url():
    """Returns the frontend URL from environment or default"""
    return os.getenv("FRONTEND_URL", "http://localhost:3000")


@pytest.fixture(scope="session")
def production_url():
    """Returns the production URL from environment"""
    domain = os.getenv("DOMAIN_NAME", "example.com")
    subdomain = os.getenv("SUBDOMAIN", "ml")
    return f"https://{subdomain}.{domain}"


@pytest.fixture(scope="session")
def aws_region():
    """Returns AWS region from environment"""
    return os.getenv("AWS_REGION", "us-east-1")


@pytest.fixture(scope="session")
def project_name():
    """Returns project name from environment"""
    return os.getenv("PROJECT_NAME", "yolov8-mlops")


@pytest.fixture
def health_check_timeout():
    """Timeout for health check requests in seconds"""
    return 10


@pytest.fixture
def prediction_timeout():
    """Timeout for prediction requests in seconds"""
    return 30
