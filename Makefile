.DEFAULT_GOAL := help

SHELL := bash

.PHONY: help
help: ## Print help message
	@echo "Usage: make [TARGET] [VARIABLES]"
	@awk 'BEGIN {FS = ":.*## "} /^[a-zA-Z0-9_-]+:.*## / {printf "  %-25s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

##@ Initialization

.PHONY: init
init: ## Sync the locked runtime environment
	uv sync --locked --no-dev

.PHONY: dev
dev: ## Sync the locked development environment
	uv sync --locked

##@ Lint && Format

.PHONY: fmt
fmt: fmt-python fmt-markdown fmt-toml ## Format all files

.PHONY: fmt-python
fmt-python: ## Format python files
	uv run ruff check --fix
	uv run ty check --fix
	uv run isort .
	uv run ruff format

.PHONY: fmt-markdown
fmt-markdown: ## Format markdown files
	rumdl check --fix
	rumdl fmt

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
	uv run isort --check-only --diff --color .
	uv run ruff check
	uv run ruff format --check
	uv run ty check

.PHONY: test
test: ## Run tests
	uv run pytest tests

.PHONY: run
run: ## Render nftables configuration
	uv run --locked --no-dev geoip2cn render
