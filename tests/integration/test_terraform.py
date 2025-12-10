"""
Integration tests for Terraform infrastructure
Validates Terraform configurations and deployed resources
"""

import json
import os
import subprocess
from pathlib import Path

import pytest


@pytest.fixture(scope="module")
def terraform_dir():
    """Returns the Terraform directory path"""
    return Path(__file__).parent.parent.parent / "infra"


@pytest.fixture(scope="module")
def terraform_vars():
    """Load Terraform variables"""
    vars_dict = {
        "aws_region": os.getenv("AWS_REGION", "us-east-1"),
        "project_name": os.getenv("PROJECT_NAME", "yolov8-mlops"),
        "environment": os.getenv("ENVIRONMENT", "production"),
    }
    return vars_dict


class TestTerraformValidation:
    """Tests for Terraform configuration validation"""

    def test_terraform_fmt_check(self, terraform_dir):
        """Test that all Terraform files are properly formatted"""
        result = subprocess.run(
            ["terraform", "fmt", "-check", "-recursive"],
            cwd=terraform_dir,
            capture_output=True,
            text=True,
        )
        assert result.returncode == 0, f"Terraform files not formatted: {result.stdout}"

    def test_terraform_init(self, terraform_dir):
        """Test that Terraform can initialize successfully"""
        # Skip if running in CI without AWS credentials
        if os.getenv("CI") and not os.getenv("AWS_ACCESS_KEY_ID"):
            pytest.skip("Skipping Terraform init in CI without credentials")

        result = subprocess.run(
            ["terraform", "init", "-backend=false"],
            cwd=terraform_dir,
            capture_output=True,
            text=True,
        )
        assert result.returncode == 0, f"Terraform init failed: {result.stderr}"

    def test_terraform_validate(self, terraform_dir):
        """Test that Terraform configuration is valid"""
        # Skip if running in CI without AWS credentials
        if os.getenv("CI") and not os.getenv("AWS_ACCESS_KEY_ID"):
            pytest.skip("Skipping Terraform validate in CI without credentials")

        # Initialize first
        subprocess.run(
            ["terraform", "init", "-backend=false"],
            cwd=terraform_dir,
            capture_output=True,
            text=True,
        )

        result = subprocess.run(
            ["terraform", "validate"], cwd=terraform_dir, capture_output=True, text=True
        )
        assert result.returncode == 0, f"Terraform validation failed: {result.stderr}"


class TestTerraformModules:
    """Tests for Terraform modules"""

    def test_vpc_module_exists(self, terraform_dir):
        """Test that VPC module exists"""
        vpc_module = terraform_dir / "modules" / "vpc"
        assert vpc_module.exists()
        assert (vpc_module / "main.tf").exists()

    def test_eks_module_exists(self, terraform_dir):
        """Test that EKS module exists"""
        eks_module = terraform_dir / "modules" / "eks"
        assert eks_module.exists()
        assert (eks_module / "main.tf").exists()

    def test_ecr_module_exists(self, terraform_dir):
        """Test that ECR module exists"""
        ecr_module = terraform_dir / "modules" / "ecr"
        assert ecr_module.exists()
        assert (ecr_module / "main.tf").exists()

    def test_helm_module_exists(self, terraform_dir):
        """Test that Helm module exists"""
        helm_module = terraform_dir / "modules" / "helm"
        assert helm_module.exists()
        assert (helm_module / "main.tf").exists()


class TestTerraformOutputs:
    """Tests for Terraform outputs (requires deployed infrastructure)"""

    @pytest.mark.skipif(os.getenv("CI") is not None, reason="Requires deployed infrastructure")
    def test_terraform_output_format(self, terraform_dir):
        """Test that Terraform outputs are valid JSON"""
        result = subprocess.run(
            ["terraform", "output", "-json"],
            cwd=terraform_dir,
            capture_output=True,
            text=True,
        )

        if result.returncode == 0:
            outputs = json.loads(result.stdout)
            assert isinstance(outputs, dict)


class TestTerraformSecurity:
    """Tests for Terraform security best practices"""

    def test_no_hardcoded_credentials(self, terraform_dir):
        """Test that no AWS credentials are hardcoded"""
        dangerous_patterns = [
            "AKIA",  # AWS Access Key prefix
            "aws_access_key_id",
            "aws_secret_access_key",
        ]

        tf_files = list(terraform_dir.rglob("*.tf"))

        for tf_file in tf_files:
            content = tf_file.read_text()
            for pattern in dangerous_patterns:
                # Skip variable declarations and examples
                if "variable" in content or "example" in tf_file.name:
                    continue
                assert pattern not in content, f"Potential hardcoded credential found in {tf_file}"

    def test_backend_encryption_enabled(self, terraform_dir):
        """Test that Terraform backend has encryption enabled"""
        provider_file = terraform_dir / "provider.tf"

        if provider_file.exists():
            content = provider_file.read_text()
            if "backend" in content and "s3" in content:
                assert "encrypt" in content, "S3 backend should have encryption enabled"
