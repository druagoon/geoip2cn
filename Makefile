.DEFAULT_GOAL := help

SHELL := bash

PYTHON_VERSION := 3.12

.PHONY: help
help: ## Print help message
	@echo "Usage: make [TARGET] [VARIABLES]"
	@awk 'BEGIN {FS = ":.*## "} /^[a-zA-Z0-9_-]+:.*## / {printf "  %-25s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

##@ Initialization

.PHONY: install-python
install-python: ## Check and install the specified Python version if not already installed
	@echo "Checking and installing Python $(PYTHON_VERSION)..."
	@if uv python find $(PYTHON_VERSION) &>/dev/null; then \
		uv python install $(PYTHON_VERSION); \
	fi

.PHONY: init
init: install-python ## Initialize the python virtual environment
	@echo "Initializing the python virtual environment..."
	@echo "This may take a while, please be patient..."
	@if [[ ! -d ".venv" ]]; then \
		uv venv --python=$(PYTHON_VERSION); \
	fi
	@uv sync --all-extras --all-groups

.PHONY: dev
dev: init ## Set up development environment
	@echo "Setting up development environment..."
	@echo "Installing pre-commit hooks and sample configuration..."
	@if [[ ! -f ".git/hooks/pre-commit" ]]; then \
		uv run pre-commit install; \
	fi
	@if [[ ! -f ".pre-commit-config.yaml" ]]; then \
		uv run pre-commit sample-config > .pre-commit-config.yaml; \
	fi

	@echo "Development environment setup complete."
	@echo "To run linting, use 'make lint'."
	@echo "To format code, use 'make fmt'."

##@ Lint && Format

.PHONY: fmt
fmt: fmt-python fmt-markdown fmt-toml ## Format all files

.PHONY: fmt-python
fmt-python: ## Format python files
	uv run black .
	uv run isort .
	uv run ruff check --fix .

.PHONY: fmt-markdown
fmt-markdown: ## Format markdown files
	rumdl fmt
	rumdl check --fix

.PHONY: fmt-toml
fmt-toml: ## Format toml files
	taplo fmt

.PHONY: lint
lint: lint-markdown lint-toml lint-yaml lint-python ## Run all linting checks

.PHONY: lint-markdown
lint-markdown: ## Check markdown files
	rumdl check

.PHONY: lint-toml
lint-toml: ## Check toml files
	taplo fmt --check

.PHONY: lint-yaml
lint-yaml: ## Check yaml files
	ryl check .

.PHONY: lint-python
lint-python: ## Check python files
	uv run black --check --diff --color .
	uv run isort --check-only --diff --color .
	uv run ruff check
	uv run mypy --pretty .
	uv run ty check

.PHONY: test
test: ## Run tests
	uv run pytest tests

.PHONY: run
run: ## Run the main.py script
	uv run main.py
