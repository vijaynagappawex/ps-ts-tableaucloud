.PHONY: default
default: help

.PHONY: help
help: ## Display this usage message
	@echo 'Usage:  make COMMAND'
	@egrep -h '\s##\s' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-20s\033[0m %s\n", $$1, $$2}'
	@echo

INHERIT ?= false
GH_TOKEN ?=
CHILD_TEMPLATE_VOLUME_PATH ?= "/action/workspace/child-template"
PROJECT_OUTPUT_DIR ?= output
PAYLOAD ?= "$$(jq -c '.' cookiecutter-combined.json)"
.PHONY: generate
generate: ## Generate a project locally in a folder called 'generated_project'
	@rm -rf $(PROJECT_OUTPUT_DIR)
	@if [ "$(INHERIT)" = "true" ]; then \
		echo "Generating project with inheritance"; \
		docker run --rm \
			-v $(PWD)/$(PROJECT_OUTPUT_DIR):/action/workspace/$(PROJECT_OUTPUT_DIR) \
			-v $(PWD):$(CHILD_TEMPLATE_VOLUME_PATH) \
			-e GH_TOKEN="$(GH_TOKEN)" \
			fabric-workflows/create-repository-from-template:local \
			-d $(CHILD_TEMPLATE_VOLUME_PATH) \
			-o $(PROJECT_OUTPUT_DIR) \
			-p $(PAYLOAD); \
	else \
		echo "Generating project without inheritance"; \
		docker build -t fabric-templates-python-api:latest .; \
		docker run --rm -v $(PWD)/$(PROJECT_OUTPUT_DIR):/output fabric-templates-python-api:latest; \
	fi

.PHONY: fabric-workflows
fabric-workflows: ## Git clone fabric workflows (assumes your git cli is already configured)
	@if git ls-remote https://github.com/wexinc/fabric-workflows.git >/dev/null ; then \
		rm -rf fabric-workflows; \
		git clone https://github.com/wexinc/fabric-workflows.git; \
		echo "Building fabric-workflows/create-repository-from-template..."; \
		docker build -t fabric-workflows/create-repository-from-template:local ./fabric-workflows/.github/actions/create-repository-from-template; \
	else \
		echo "Error: wexinc/fabric-workflows is not reachable - verify you can git clone from your terminal."; \
		exit 1; \
	fi

.PHONY: clean
clean: ## Remove generated files
	rm -rf fabric-workflows
	rm -rf $(PROJECT_OUTPUT_DIR)