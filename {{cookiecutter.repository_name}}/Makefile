dev_env:=$(if $(DEV_ENV),$(DEV_ENV),'docker')

.PHONY: default
default: help

.PHONY: help
help: ## Displays this usage message
	@echo 'Management commands for actions:'
	@echo
	@echo 'Usage:  make COMMAND'
	@egrep -h '\s##\s' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-20s\033[0m %s\n", $$1, $$2}'
	@echo

.PHONY: lint
lint: ## Lint project for common style and formatting issues.
ifeq ($(dev_env),local)
	@echo "Running local"
	poetry run pre-commit run --all-files --config .pre-commit-config.yaml
else
	@echo "Running via docker"
	docker exec -it {{cookiecutter.service}} poetry run pre-commit run --all-files --config .pre-commit-config.yaml
endif

.PHONY: test
test: ## Run all project tests
ifeq ($(dev_env),local)
	@echo "Running local"
	poetry run pytest
else
	@echo "Running via docker"
	docker exec -it {{cookiecutter.service}} poetry run pytest
endif

.PHONY: up
up: ## Install dependencies and run in dev mode
ifeq ($(dev_env),local)
	@echo "Running local"
	poetry run uvicorn {{cookiecutter.service}}.main:app --reload --host 0.0.0.0 --port 8000
else
	@echo "Running via docker"
	docker-compose up -d --build
endif

.PHONY: down
down: ## Destroy docker containers
ifeq ($(dev_env),local)
	@echo "skip."
else
	@echo "Destroying {{cookiecutter.service}} containers"
	docker-compose down
endif

.PHONY: build-image
IMAGE_TAG ?= latest
IMAGE_NAME ?= {{cookiecutter.service}}
build-image: ## Build docker image
	@echo "Building images"
	docker build -t $(IMAGE_NAME):$(IMAGE_TAG) .

.PHONY: clean
clean: ## Clean up cache resources
	find . -type d -name "__pycache__" -prune -exec rm -rf {} \;
	find . -type d -name ".pytest_cache" -prune -exec rm -rf {} \;
	find . -type d -name ".venv" -prune -exec rm -rf {} \;
