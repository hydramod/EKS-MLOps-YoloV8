# Makefile for YOLOv8 MLOps Project
# Provides convenient commands for testing, linting, and deployment

.PHONY: help install install-dev install-test lint lint-terraform lint-python test test-unit test-integration test-e2e test-all format format-terraform format-python pre-commit-install pre-commit-run clean docker-build docker-test

# Default target
help:
	@echo "YOLOv8 MLOps - Available Commands"
	@echo "=================================="
	@echo ""
	@echo "Setup:"
	@echo "  make install              Install production dependencies"
	@echo "  make install-dev          Install development dependencies"
	@echo "  make install-test         Install test dependencies"
	@echo "  make pre-commit-install   Install pre-commit hooks"
	@echo ""
	@echo "Testing:"
	@echo "  make test                 Run all tests"
	@echo "  make test-unit            Run unit tests"
	@echo "  make test-integration     Run integration tests"
	@echo "  make test-e2e             Run end-to-end tests"
	@echo "  make test-backend         Run backend API tests"
	@echo "  make test-terraform       Run Terraform validation tests"
	@echo "  make test-coverage        Run tests with coverage report"
	@echo ""
	@echo "Linting:"
	@echo "  make lint                 Run all linters"
	@echo "  make lint-terraform       Lint Terraform files"
	@echo "  make lint-python          Lint Python files"
	@echo "  make lint-shell           Lint shell scripts"
	@echo "  make lint-docker          Lint Dockerfiles"
	@echo ""
	@echo "Formatting:"
	@echo "  make format               Format all code"
	@echo "  make format-terraform     Format Terraform files"
	@echo "  make format-python        Format Python files"
	@echo ""
	@echo "Pre-commit:"
	@echo "  make pre-commit-run       Run pre-commit on all files"
	@echo "  make pre-commit-update    Update pre-commit hooks"
	@echo ""
	@echo "Docker:"
	@echo "  make docker-build         Build Docker images"
	@echo "  make docker-test          Test Docker images locally"
	@echo ""
	@echo "Cleanup:"
	@echo "  make clean                Remove temporary files"
	@echo ""

# Installation targets
install:
	pip install -r app/backend/requirements.txt

install-dev: install install-test
	pip install black flake8 isort bandit pytest-cov

install-test:
	pip install -r tests/requirements.txt

pre-commit-install:
	pip install pre-commit
	pre-commit install
	pre-commit install --hook-type commit-msg

# Testing targets
test: test-integration

test-unit:
	@echo "Running unit tests..."
	pytest tests/ -m "not integration and not e2e" -v

test-integration:
	@echo "Running integration tests..."
	pytest tests/integration/ -v

test-e2e:
	@echo "Running end-to-end tests..."
	export RUN_E2E_TESTS=1 && pytest tests/integration/test_e2e.py -v

test-backend:
	@echo "Running backend API tests..."
	pytest tests/integration/test_backend_api.py -v

test-terraform:
	@echo "Running Terraform tests..."
	pytest tests/integration/test_terraform.py -v

test-k8s:
	@echo "Running Kubernetes tests..."
	export RUN_K8S_TESTS=1 && pytest tests/integration/test_e2e.py::TestKubernetesDeployment -v

test-docker:
	@echo "Running Docker tests..."
	export RUN_DOCKER_TESTS=1 && pytest tests/integration/test_e2e.py::TestDockerImages -v

test-all:
	@echo "Running all tests..."
	export RUN_E2E_TESTS=1 RUN_K8S_TESTS=1 RUN_DOCKER_TESTS=1 && pytest tests/ -v

test-coverage:
	@echo "Running tests with coverage..."
	pytest tests/ --cov=app --cov-report=html --cov-report=term --cov-report=xml -v
	@echo "Coverage report generated in htmlcov/index.html"

test-slow:
	@echo "Running slow tests..."
	pytest tests/ --run-slow -v

# Linting targets
lint: lint-terraform lint-python lint-shell lint-docker
	@echo "All linting completed!"

lint-terraform:
	@echo "Linting Terraform files..."
	cd infra && terraform fmt -check -recursive
	cd infra && terraform init -backend=false
	cd infra && terraform validate
	tflint --init
	tflint --config=.tflint.hcl --recursive

lint-python:
	@echo "Linting Python files..."
	flake8 app/ tests/ --max-line-length=100 --extend-ignore=E203,W503
	black --check app/ tests/ --line-length=100
	isort --check-only app/ tests/ --profile black --line-length=100
	bandit -r app/ -c .bandit

lint-shell:
	@echo "Linting shell scripts..."
	shellcheck scripts/*.sh

lint-docker:
	@echo "Linting Dockerfiles..."
	docker run --rm -i hadolint/hadolint < app/backend/Dockerfile
	docker run --rm -i hadolint/hadolint < app/frontend/Dockerfile

# Formatting targets
format: format-terraform format-python
	@echo "All formatting completed!"

format-terraform:
	@echo "Formatting Terraform files..."
	terraform fmt -recursive infra/

format-python:
	@echo "Formatting Python files..."
	black app/ tests/ --line-length=100
	isort app/ tests/ --profile black --line-length=100

# Pre-commit targets
pre-commit-run:
	@echo "Running pre-commit on all files..."
	pre-commit run --all-files

pre-commit-update:
	@echo "Updating pre-commit hooks..."
	pre-commit autoupdate

# Docker targets
docker-build:
	@echo "Building Docker images..."
	docker build -t yolov8-backend:test app/backend/
	docker build -t yolov8-frontend:test app/frontend/

docker-test: docker-build
	@echo "Testing backend container..."
	docker run -d -p 5000:5000 --name backend-test yolov8-backend:test
	sleep 5
	curl http://localhost:5000/health || (docker stop backend-test && docker rm backend-test && exit 1)
	docker stop backend-test
	docker rm backend-test
	@echo "Backend container test passed!"


# Cleanup targets
clean:
	@echo "Cleaning up temporary files..."
	find . -type d -name "__pycache__" -exec rm -rf {} + 2>/dev/null || true
	find . -type d -name ".pytest_cache" -exec rm -rf {} + 2>/dev/null || true
	find . -type d -name "*.egg-info" -exec rm -rf {} + 2>/dev/null || true
	find . -type f -name "*.pyc" -delete
	find . -type f -name "*.pyo" -delete
	find . -type f -name ".coverage" -delete
	rm -rf htmlcov/ .coverage coverage.xml
	rm -rf .terraform/ infra/.terraform/ infra/**/.terraform/
	rm -f terraform.tfstate* infra/terraform.tfstate*
	@echo "Cleanup completed!"

# Development workflow
dev-setup: install-dev pre-commit-install
	@echo "Development environment setup completed!"
	@echo "Run 'make test' to verify everything works"

# CI/CD workflow
ci: lint test-coverage
	@echo "CI checks completed!"

# Quick verification
verify: format lint test
	@echo "All verifications passed!"
