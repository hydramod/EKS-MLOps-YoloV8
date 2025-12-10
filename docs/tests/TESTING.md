# Testing & Quality Assurance Guide

Comprehensive guide for testing, linting, and maintaining code quality in the YOLOv8 MLOps project.

## Table of Contents

- [Quick Start](#quick-start)
- [Testing](#testing)
- [Linting & Code Quality](#linting--code-quality)
- [Pre-commit Hooks](#pre-commit-hooks)
- [CI/CD Integration](#cicd-integration)
- [Troubleshooting](#troubleshooting)

## Quick Start

### Initial Setup

```bash
# Install test dependencies
make install-test

# Install pre-commit hooks
make pre-commit-install

# Run all checks
make verify
```

### Running Tests

```bash
# Run all tests
make test

# Run specific test suites
make test-backend          # Backend API tests
make test-terraform        # Terraform validation
make test-e2e             # End-to-end tests

# Run with coverage
make test-coverage
```

### Running Linters

```bash
# Run all linters
make lint

# Run specific linters
make lint-terraform
make lint-python
make lint-shell
make lint-docker
```

## Testing

### Test Structure

```
tests/
├── integration/
│   ├── test_backend_api.py      # Backend API endpoint tests
│   ├── test_terraform.py        # Terraform validation tests
│   ├── test_e2e.py              # End-to-end workflow tests
│   └── conftest.py              # Shared fixtures
├── requirements.txt
└── README.md
```

### Test Categories

#### 1. Backend API Tests

Tests Flask API endpoints including health checks, predictions, and CORS.

```bash
# Run backend tests
make test-backend

# Or directly with pytest
pytest tests/integration/test_backend_api.py -v
```

**Test Coverage:**

- ✅ Health endpoint (`/health`)
- ✅ Root endpoint (`/`)
- ✅ Prediction endpoint (`/predict`)
- ✅ CORS configuration
- ✅ Error handling
- ✅ Response format validation

#### 2. Terraform Tests

Validates Terraform configurations and infrastructure code.

```bash
# Run Terraform tests
make test-terraform

# Or directly with pytest
pytest tests/integration/test_terraform.py -v
```

**Test Coverage:**

- ✅ Terraform formatting
- ✅ Configuration validation
- ✅ Module structure
- ✅ Security best practices
- ✅ No hardcoded credentials

#### 3. End-to-End Tests

Tests complete workflows and system integration.

```bash
# Run E2E tests
make test-e2e

# Run specific E2E categories
make test-k8s              # Kubernetes deployment tests
make test-docker           # Docker image tests
```

**Test Coverage:**

- ✅ Complete API workflows
- ✅ Kubernetes pod status
- ✅ Docker image builds
- ✅ Production HTTPS endpoints
- ✅ SSL certificate validation

### Running Tests Locally

#### Backend Server Tests

1. Start the backend server:

```bash
cd app/backend
python app.py
```

2. Run tests against local server:

```bash
export BACKEND_URL=http://localhost:5000
make test-backend
```

#### With Docker

```bash
# Build and test Docker images
make docker-test
```

### Environment Variables for Testing

```bash
# Local testing
export BACKEND_URL=http://localhost:5000
export FRONTEND_URL=http://localhost:3000

# Production testing
export DOMAIN_NAME=yourdomain.com
export SUBDOMAIN=ml
export RUN_PRODUCTION_TESTS=1

# E2E testing
export RUN_E2E_TESTS=1
export RUN_K8S_TESTS=1
export RUN_DOCKER_TESTS=1

# AWS configuration
export AWS_REGION=us-east-1
export PROJECT_NAME=yolov8-mlops
```

### Test Markers

```bash
# Run only fast tests (skip slow image processing tests)
pytest tests/ -m "not slow"

# Run slow tests
pytest tests/ --run-slow

# Run specific markers
pytest tests/ -m integration
pytest tests/ -m e2e
pytest tests/ -m k8s
```

### Coverage Reports

```bash
# Generate HTML coverage report
make test-coverage

# View report
open htmlcov/index.html

# Generate XML for CI
pytest tests/ --cov=app --cov-report=xml
```

## Linting & Code Quality

### TFLint (Terraform)

Lints Terraform files for errors and best practices.

```bash
# Install tflint
brew install tflint  # macOS
# or
curl -s https://raw.githubusercontent.com/terraform-linters/tflint/master/install_linux.sh | bash

# Initialize tflint plugins
tflint --init

# Run tflint
make lint-terraform

# Or manually
cd infra
tflint --config=../.tflint.hcl --recursive
```

**Configuration:** `.tflint.hcl`

**Checks:**

- ✅ AWS resource validation
- ✅ Naming conventions
- ✅ Variable documentation
- ✅ Security rules
- ✅ Deprecated syntax
- ✅ Best practices

### Python Linting

Multiple tools ensure Python code quality:

#### Black (Code Formatter)

```bash
# Format Python code
make format-python

# Check formatting
black --check app/ tests/ --line-length=100
```

#### Flake8 (Style Guide Enforcement)

```bash
# Run flake8
make lint-python

# Or directly
flake8 app/ tests/ --max-line-length=100
```

#### isort (Import Sorting)

```bash
# Sort imports
isort app/ tests/ --profile black

# Check import sorting
isort --check-only app/ tests/
```

#### Bandit (Security Linting)

```bash
# Run security checks
bandit -r app/ -c .bandit
```

**Configuration Files:**

- `.bandit` - Bandit security scanner config

### Shell Script Linting

```bash
# Install shellcheck
brew install shellcheck  # macOS
sudo apt-get install shellcheck  # Ubuntu

# Lint shell scripts
make lint-shell
```

### Docker Linting

```bash
# Lint Dockerfiles
make lint-docker

# Or manually
docker run --rm -i hadolint/hadolint < app/backend/Dockerfile
docker run --rm -i hadolint/hadolint < app/frontend/Dockerfile
```

### Markdown Linting

```bash
# Install markdownlint
npm install -g markdownlint-cli

# Lint markdown files
markdownlint '**/*.md' --fix
```

**Configuration:** `.markdownlint.json`

## Pre-commit Hooks

Pre-commit hooks automatically run checks before each commit.

### Installation

```bash
# Install pre-commit
pip install pre-commit

# Install hooks
make pre-commit-install

# Or manually
pre-commit install
pre-commit install --hook-type commit-msg
```

### Configuration

See `.pre-commit-config.yaml` for full configuration.

**Hooks Included:**

1. **General Checks:**
   - Large file detection
   - Merge conflict detection
   - Private key detection
   - AWS credentials detection
   - End-of-file fixer
   - Trailing whitespace removal

2. **Terraform:**
   - `terraform fmt` - Format Terraform files
   - `terraform validate` - Validate configurations
   - `terraform docs` - Generate documentation
   - `tflint` - Lint Terraform files
   - `tfsec` - Security scanning

3. **Python:**
   - `black` - Code formatting
   - `flake8` - Style checking
   - `isort` - Import sorting
   - `bandit` - Security scanning

4. **Other:**
   - YAML/JSON validation
   - Markdown linting
   - Shell script linting
   - Dockerfile linting

### Running Pre-commit

```bash
# Run on staged files (automatic on commit)
pre-commit run

# Run on all files
make pre-commit-run

# Update hooks to latest versions
make pre-commit-update
```

### Skipping Hooks (Not Recommended)

```bash
# Skip pre-commit hooks (emergency only)
git commit --no-verify -m "Emergency fix"
```

## CI/CD Integration

### GitHub Actions

The project includes automated testing in CI/CD pipelines.

#### Test Workflow Example

```yaml
name: Tests

on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - name: Set up Python
        uses: actions/setup-python@v4
        with:
          python-version: '3.11'
      - name: Install dependencies
        run: |
          pip install -r tests/requirements.txt
      - name: Run tests
        run: |
          make test-coverage
      - name: Upload coverage
        uses: codecov/codecov-action@v3
        with:
          file: ./coverage.xml
```

#### Terraform Validation Workflow

```yaml
name: Terraform

on:
  pull_request:
    paths:
      - 'infra/**'

jobs:
  validate:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - name: Setup Terraform
        uses: hashicorp/setup-terraform@v2
      - name: Terraform Format
        run: terraform fmt -check -recursive
        working-directory: infra
      - name: Run TFLint
        uses: terraform-linters/setup-tflint@v3
        with:
          tflint_version: latest
      - name: TFLint
        run: tflint --config=.tflint.hcl --recursive
```

### Pre-commit CI

The project is configured for [pre-commit.ci](https://pre-commit.ci) which automatically:

- Runs pre-commit hooks on PRs
- Auto-fixes issues when possible
- Updates hooks weekly

## Troubleshooting

### Common Issues

#### 1. Tests Timing Out

**Problem:** Tests hang or timeout

**Solution:**

```bash
# Increase timeout in pytest.ini
timeout = 600

# Or for specific test
@pytest.mark.timeout(600)
def test_long_running():
    pass
```

#### 2. Terraform Init Fails

**Problem:** `terraform init` fails in tests

**Solution:**

```bash
# Tests skip if no AWS credentials in CI
export CI=true  # Will skip AWS-dependent tests
```

#### 3. Pre-commit Hooks Failing

**Problem:** Hooks fail on commit

**Solution:**

```bash
# Run and fix all issues
make pre-commit-run

# Update hooks
make pre-commit-update

# Reinstall hooks
pre-commit uninstall
make pre-commit-install
```

#### 4. Docker Tests Failing

**Problem:** Docker daemon not running

**Solution:**

```bash
# Start Docker daemon
sudo systemctl start docker

# Verify Docker
docker version
```

#### 5. TFLint Plugin Download Fails

**Problem:** Can't download tflint plugins

**Solution:**

```bash
# Initialize tflint plugins
cd infra
tflint --init
```

### Getting Help

1. Check test output for detailed error messages
2. Review logs in `tests/` directory
3. Run individual test files for debugging:

   ```bash
   pytest tests/integration/test_backend_api.py::TestBackendHealth::test_health_endpoint_responds -v
   ```

4. Use `--pdb` flag for interactive debugging:

   ```bash
   pytest tests/integration/test_backend_api.py --pdb
   ```

## Best Practices

### Writing Tests

1. **Descriptive names:** `test_health_endpoint_returns_200_ok()`
2. **One assertion per test:** Test single behavior
3. **Use fixtures:** Share setup code
4. **Mark slow tests:** `@pytest.mark.slow`
5. **Document requirements:** Use `@pytest.mark.skipif`

### Code Quality

1. **Format before commit:** `make format`
2. **Run linters locally:** `make lint`
3. **Fix issues immediately:** Don't accumulate tech debt
4. **Review pre-commit failures:** Understand what failed
5. **Keep coverage high:** Aim for >80%

### CI/CD

1. **Run tests locally first:** `make ci`
2. **Keep tests fast:** Use parallel execution
3. **Mock external services:** Don't depend on external APIs
4. **Use caching:** Cache dependencies in CI
5. **Monitor test flakiness:** Fix flaky tests immediately

## Summary of Commands

```bash
# Setup
make install-dev          # Install all dev dependencies
make pre-commit-install   # Install pre-commit hooks

# Testing
make test                 # Run integration tests
make test-all            # Run all tests including E2E
make test-coverage       # Generate coverage report

# Linting
make lint                # Run all linters
make format              # Format all code

# Pre-commit
make pre-commit-run      # Run pre-commit on all files

# Verification
make verify              # Run format, lint, and test

# CI simulation
make ci                  # Run CI checks locally
```

## Additional Resources

- [pytest documentation](https://docs.pytest.org/)
- [pre-commit documentation](https://pre-commit.com/)
- [TFLint documentation](https://github.com/terraform-linters/tflint)
- [Black documentation](https://black.readthedocs.io/)
- [Flake8 documentation](https://flake8.pycqa.org/)
