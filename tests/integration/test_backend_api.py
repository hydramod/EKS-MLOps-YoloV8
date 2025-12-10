"""
Integration tests for backend API endpoints
Tests the Flask API health and prediction endpoints
"""

from io import BytesIO

import pytest
import requests
from PIL import Image


class TestBackendHealth:
    """Tests for backend health endpoint"""

    def test_health_endpoint_responds(self, backend_url, health_check_timeout):
        """Test that health endpoint returns 200 OK"""
        response = requests.get(f"{backend_url}/health", timeout=health_check_timeout)
        assert response.status_code == 200

    def test_health_endpoint_returns_json(self, backend_url, health_check_timeout):
        """Test that health endpoint returns valid JSON"""
        response = requests.get(f"{backend_url}/health", timeout=health_check_timeout)
        assert response.headers["Content-Type"] == "application/json"
        data = response.json()
        assert "status" in data
        assert data["status"] == "ok"

    def test_health_endpoint_includes_model_info(self, backend_url, health_check_timeout):
        """Test that health endpoint includes model information"""
        response = requests.get(f"{backend_url}/health", timeout=health_check_timeout)
        data = response.json()
        assert "model" in data
        assert isinstance(data["model"], str)


class TestBackendRoot:
    """Tests for backend root endpoint"""

    def test_root_endpoint_responds(self, backend_url, health_check_timeout):
        """Test that root endpoint returns 200 OK"""
        response = requests.get(f"{backend_url}/", timeout=health_check_timeout)
        assert response.status_code == 200

    def test_root_endpoint_returns_service_info(self, backend_url, health_check_timeout):
        """Test that root endpoint returns service information"""
        response = requests.get(f"{backend_url}/", timeout=health_check_timeout)
        data = response.json()
        assert "service" in data
        assert "version" in data
        assert "endpoints" in data


class TestPredictionEndpoint:
    """Tests for prediction endpoint"""

    def test_predict_requires_post(self, backend_url, health_check_timeout):
        """Test that GET requests to /predict are not allowed"""
        response = requests.get(f"{backend_url}/predict", timeout=health_check_timeout)
        assert response.status_code == 405  # Method Not Allowed

    def test_predict_requires_image(self, backend_url, prediction_timeout):
        """Test that predict endpoint requires image file"""
        response = requests.post(f"{backend_url}/predict", timeout=prediction_timeout)
        assert response.status_code == 400
        data = response.json()
        assert "error" in data

    def test_predict_rejects_empty_filename(self, backend_url, prediction_timeout):
        """Test that predict endpoint rejects empty filename"""
        files = {"image": ("", BytesIO(b""), "image/jpeg")}
        response = requests.post(f"{backend_url}/predict", files=files, timeout=prediction_timeout)
        assert response.status_code == 400

    @pytest.mark.slow
    def test_predict_with_valid_image(self, backend_url, prediction_timeout):
        """Test prediction with a valid test image"""
        # Create a simple test image
        img = Image.new("RGB", (640, 480), color="red")
        img_byte_arr = BytesIO()
        img.save(img_byte_arr, format="JPEG")
        img_byte_arr.seek(0)
        files = {"image": ("test.jpg", img_byte_arr, "image/jpeg")}
        response = requests.post(f"{backend_url}/predict", files=files, timeout=prediction_timeout)
        assert response.status_code == 200
        data = response.json()
        assert "success" in data
        assert data["success"] is True
        assert "detections" in data
        assert isinstance(data["detections"], list)
        assert "image_size" in data
        assert "width" in data["image_size"]
        assert "height" in data["image_size"]

    @pytest.mark.slow
    def test_predict_detection_format(self, backend_url, prediction_timeout):
        """Test that detections have the correct format"""
        # Create a test image
        img = Image.new("RGB", (640, 480), color="blue")
        img_byte_arr = BytesIO()
        img.save(img_byte_arr, format="JPEG")
        img_byte_arr.seek(0)
        files = {"image": ("test.jpg", img_byte_arr, "image/jpeg")}
        response = requests.post(f"{backend_url}/predict", files=files, timeout=prediction_timeout)

        data = response.json()
        if len(data["detections"]) > 0:
            detection = data["detections"][0]
            assert "class" in detection
            assert "confidence" in detection
            assert "bbox" in detection
            assert "x1" in detection["bbox"]
            assert "y1" in detection["bbox"]
            assert "x2" in detection["bbox"]
            assert "y2" in detection["bbox"]
            # Validate data types
            assert isinstance(detection["class"], str)
            assert isinstance(detection["confidence"], float)
            assert 0.0 <= detection["confidence"] <= 1.0


class TestCORS:
    """Tests for CORS configuration"""

    def test_cors_headers_present(self, backend_url, health_check_timeout):
        """Test that CORS headers are present in response"""
        response = requests.options(
            f"{backend_url}/health",
            headers={"Origin": "http://localhost:3000"},
            timeout=health_check_timeout,
        )
        assert "Access-Control-Allow-Origin" in response.headers


def pytest_addoption(parser):
    """Add custom pytest options"""
    parser.addoption(
        "--run-slow",
        action="store_true",
        default=False,
        help="Run slow tests including image processing",
    )


def pytest_configure(config):
    """Register custom markers"""
    config.addinivalue_line(
        "markers", "slow: marks tests as slow (deselect with '-m \"not slow\"')"
    )
