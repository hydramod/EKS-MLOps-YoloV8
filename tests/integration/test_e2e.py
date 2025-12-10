"""

End-to-end integration tests

Tests complete workflows across the entire system

"""

import os
import subprocess
from io import BytesIO
from pathlib import Path

import pytest
import requests
from PIL import Image


class TestLocalE2E:
    """End-to-end tests for local deployment"""

    @pytest.mark.skipif(
        not os.getenv("RUN_E2E_TESTS"),
        reason="E2E tests disabled - set RUN_E2E_TESTS=1 to enable",
    )
    def test_backend_to_prediction_flow(self, backend_url, prediction_timeout):
        """Test complete flow from health check to prediction"""

        # Step 1: Health check

        health_response = requests.get(f"{backend_url}/health", timeout=10)

        assert health_response.status_code == 200

        assert health_response.json()["status"] == "ok"

        # Step 2: Get service info

        root_response = requests.get(f"{backend_url}/", timeout=10)

        assert root_response.status_code == 200

        service_info = root_response.json()

        assert "endpoints" in service_info

        # Step 3: Make prediction

        img = Image.new("RGB", (640, 480), color="green")

        img_byte_arr = BytesIO()

        img.save(img_byte_arr, format="JPEG")

        img_byte_arr.seek(0)

        files = {"image": ("test.jpg", img_byte_arr, "image/jpeg")}

        predict_response = requests.post(
            f"{backend_url}/predict", files=files, timeout=prediction_timeout
        )

        assert predict_response.status_code == 200

        result = predict_response.json()

        assert result["success"] is True

        assert "detections" in result


class TestProductionE2E:
    """End-to-end tests for production deployment"""

    @pytest.mark.skipif(
        not os.getenv("RUN_PRODUCTION_TESTS"),
        reason="Production tests disabled - set RUN_PRODUCTION_TESTS=1 to enable",
    )
    def test_production_https_endpoint(self, production_url):
        """Test that production endpoint is accessible via HTTPS"""

        try:

            response = requests.get(f"{production_url}/health", timeout=10, verify=True)

            assert response.status_code == 200

        except requests.exceptions.SSLError:

            pytest.fail("SSL certificate validation failed")

    @pytest.mark.skipif(not os.getenv("RUN_PRODUCTION_TESTS"), reason="Production tests disabled")
    def test_production_ssl_certificate(self, production_url):
        """Test that production has valid SSL certificate"""

        response = requests.get(f"{production_url}/health", timeout=10)

        assert response.url.startswith("https://")


class TestKubernetesDeployment:
    """Tests for Kubernetes deployment status"""

    @pytest.fixture
    def kubectl_available(self):
        """Check if kubectl is available"""

        try:

            subprocess.run(["kubectl", "version", "--client"], capture_output=True, check=True)

            return True

        except (subprocess.CalledProcessError, FileNotFoundError):

            return False

    @pytest.mark.skipif(
        not os.getenv("RUN_K8S_TESTS"),
        reason="K8s tests disabled - set RUN_K8S_TESTS=1 to enable",
    )
    def test_backend_pods_running(self, kubectl_available, project_name):
        """Test that backend pods are running"""

        if not kubectl_available:

            pytest.skip("kubectl not available")

        result = subprocess.run(
            [
                "kubectl",
                "get",
                "pods",
                "-n",
                "yolov8",
                "-l",
                "app.kubernetes.io/component=backend",
                "-o",
                "jsonpath={.items[*].status.phase}",
            ],
            capture_output=True,
            text=True,
        )

        if result.returncode == 0 and result.stdout:

            phases = result.stdout.split()

            assert all(
                phase == "Running" for phase in phases
            ), f"Not all backend pods are running: {phases}"

    @pytest.mark.skipif(not os.getenv("RUN_K8S_TESTS"), reason="K8s tests disabled")
    def test_frontend_pods_running(self, kubectl_available):
        """Test that frontend pods are running"""

        if not kubectl_available:

            pytest.skip("kubectl not available")

        result = subprocess.run(
            [
                "kubectl",
                "get",
                "pods",
                "-n",
                "yolov8",
                "-l",
                "app.kubernetes.io/component=frontend",
                "-o",
                "jsonpath={.items[*].status.phase}",
            ],
            capture_output=True,
            text=True,
        )

        if result.returncode == 0 and result.stdout:

            phases = result.stdout.split()

            assert all(
                phase == "Running" for phase in phases
            ), f"Not all frontend pods are running: {phases}"

    @pytest.mark.skipif(not os.getenv("RUN_K8S_TESTS"), reason="K8s tests disabled")
    def test_ingress_has_address(self, kubectl_available):
        """Test that ingress has an external address"""

        if not kubectl_available:

            pytest.skip("kubectl not available")

        result = subprocess.run(
            [
                "kubectl",
                "get",
                "ingress",
                "-n",
                "yolov8",
                "-o",
                "jsonpath={.items[0].status.loadBalancer.ingress[0]}",
            ],
            capture_output=True,
            text=True,
        )

        if result.returncode == 0:

            assert result.stdout, "Ingress should have a load balancer address"


class TestDockerImages:
    """Tests for Docker images"""

    @pytest.fixture
    def docker_available(self):
        """Check if Docker is available"""

        try:

            subprocess.run(["docker", "version"], capture_output=True, check=True)

            return True

        except (subprocess.CalledProcessError, FileNotFoundError):

            return False

    @pytest.mark.skipif(
        not os.getenv("RUN_DOCKER_TESTS"),
        reason="Docker tests disabled - set RUN_DOCKER_TESTS=1 to enable",
    )
    def test_backend_dockerfile_builds(self, docker_available):
        """Test that backend Dockerfile builds successfully"""

        if not docker_available:

            pytest.skip("Docker not available")

        backend_dir = Path(__file__).parent.parent.parent / "app" / "backend"

        result = subprocess.run(
            ["docker", "build", "-t", "test-backend", "."],
            cwd=backend_dir,
            capture_output=True,
            text=True,
        )

        assert result.returncode == 0, f"Backend Docker build failed: {result.stderr}"

    @pytest.mark.skipif(not os.getenv("RUN_DOCKER_TESTS"), reason="Docker tests disabled")
    def test_frontend_dockerfile_builds(self, docker_available):
        """Test that frontend Dockerfile builds successfully"""

        if not docker_available:

            pytest.skip("Docker not available")

        frontend_dir = Path(__file__).parent.parent.parent / "app" / "frontend"

        result = subprocess.run(
            ["docker", "build", "-t", "test-frontend", "."],
            cwd=frontend_dir,
            capture_output=True,
            text=True,
        )

        assert result.returncode == 0, f"Frontend Docker build failed: {result.stderr}"
