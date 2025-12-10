# Integration Tests

Comprehensive integration tests for the YOLOv8 MLOps platform.

## Overview

This test suite provides integration testing for:

- **Backend API** - Flask endpoints (health, predict)
- **Terraform Infrastructure** - Configuration validation
- **End-to-End Workflows** - Complete system flows
- **Kubernetes Deployment** - Pod and service status
- **Docker Images** - Build verification

## Setup

### Install Test Dependencies

```bash
pip install -r tests/requirements.txt
```

### Configure Environment

Set environment variables for testing:

```bash
# For local testing
export BACKEND_URL=http://localhost:5000
export FRONTEND_URL=http://localhost:3000

# For production testing
export DOMAIN_NAME=yourdomain.com
export SUBDOMAIN=ml
export RUN_PRODUCTION_TESTS=1

# For Kubernetes testing
export RUN_K8S_TESTS=1
export PROJECT_NAME=yolov8-mlops

# For Docker testing
export RUN_DOCKER_TESTS=1

# For E2E testing
export RUN_E2E_TESTS=1
```

## Running Tests

### Run All Tests

```bash
pytest tests/
```

### Run Specific Test Categories

```bash
# Backend API tests only
pytest tests/integration/test_backend_api.py

# Terraform validation tests
pytest tests/integration/test_terraform.py

# End-to-end tests
pytest tests/integration/test_e2e.py
```

### Run With Markers

```bash
# Run only fast tests
pytest -m "not slow"

# Run slow tests (image processing)
pytest --run-slow

# Run Kubernetes tests
pytest -m k8s

# Run Docker tests
pytest -m docker
```

### Run With Coverage

```bash
pytest tests/ --cov=app --cov-report=html --cov-report=term
```

### Parallel Execution

```bash
# Run tests in parallel (requires pytest-xdist)
pytest tests/ -n auto
```

## Test Structure

```
tests/
├── __init__.py
├── requirements.txt
├── README.md
├── integration/
│   ├── __init__.py
│   ├── conftest.py              # Pytest fixtures
│   ├── test_backend_api.py      # Backend API tests
│   ├── test_terraform.py        # Terraform validation
│   ├── test_e2e.py              # End-to-end tests
│   └── test_data/               # Test images and data
│       └── README.md
```

## Test Categories

### 1. Backend API Tests (`test_backend_api.py`)

Tests Flask API endpoints:

- Health endpoint (`/health`)
- Root endpoint (`/`)
- Prediction endpoint (`/predict`)
- CORS configuration

**Example:**

```bash
pytest tests/integration/test_backend_api.py -v
```

### 2. Terraform Tests (`test_terraform.py`)

Validates Terraform infrastructure:

- Configuration formatting
- Terraform validation
- Module structure
- Security best practices

**Example:**

```bash
pytest tests/integration/test_terraform.py -v
```

### 3. End-to-End Tests (`test_e2e.py`)

Tests complete workflows:

- Local deployment flow
- Production HTTPS endpoints
- Kubernetes deployment status
- Docker image builds

**Example:**

```bash
# Local E2E tests
export RUN_E2E_TESTS=1
pytest tests/integration/test_e2e.py::TestLocalE2E -v

# Production E2E tests
export RUN_PRODUCTION_TESTS=1
pytest tests/integration/test_e2e.py::TestProductionE2E -v

# Kubernetes tests
export RUN_K8S_TESTS=1
pytest tests/integration/test_e2e.py::TestKubernetesDeployment -v
```

## CI/CD Integration

### GitHub Actions

Add to your workflow:

```yaml
- name: Run Integration Tests
  run: |
    pip install -r tests/requirements.txt
    pytest tests/ -v --tb=short
  env:
    BACKEND_URL: ${{ secrets.BACKEND_URL }}
    AWS_REGION: ${{ secrets.AWS_REGION }}
```

### Pre-commit Hook

Tests are automatically run via pre-commit hooks (see `.pre-commit-config.yaml`).

## Test Data

Test images should be placed in `tests/integration/test_data/`. See the README in that directory for details.

## Common Issues

### Tests Timing Out

Increase timeout in `pytest.ini`:

```ini
timeout = 600
```

Or set per-test:

```python
@pytest.mark.timeout(600)
def test_long_running():

    pass
```

### Missing Test Dependencies

```bash
pip install -r tests/requirements.txt
```

### Kubernetes Tests Failing

Ensure kubectl is configured:

```bash
aws eks update-kubeconfig --region us-east-1 --name yolov8-mlops-production-eks
```

### Docker Tests Failing

Ensure Docker daemon is running:

```bash
docker version
```

## Writing New Tests

### Example Test Function

```python
def test_new_feature(backend_url, prediction_timeout):
    """Test description"""
    response = requests.get(f"{backend_url}/new-endpoint")
    assert response.status_code == 200
```

### Using Fixtures

```python
def test_with_fixture(sample_image_path):
    """Test using sample image"""
    with open(sample_image_path, 'rb') as f:
        image_data = f.read()
    # Test logic here
```

## Best Practices

1. **Use descriptive test names** - Test name should explain what it tests
2. **Test one thing** - Each test should verify a single behavior
3. **Use fixtures** - Reuse setup code via pytest fixtures
4. **Mark slow tests** - Use `@pytest.mark.slow` for tests taking >5s
5. **Clean up resources** - Use fixtures with cleanup or context managers
6. **Document requirements** - Use `@pytest.mark.skipif` for conditional tests

## Contributing

When adding new features, please:

1. Add corresponding integration tests
2. Update this README if needed
3. Ensure all tests pass before submitting PR

## Support

For issues with tests:

1. Check the test output for detailed error messages
2. Review the test logs in the `tests/` directory
3. Open an issue with the test failure details
