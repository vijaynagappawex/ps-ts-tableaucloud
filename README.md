# Fabric Python API Template

[![Release](https://github.com/wexinc/fabric-templates-python-api/actions/workflows/release.yml/badge.svg)](https://github.com/wexinc/fabric-templates-python-api/actions/workflows/release.yml)

This repository serves as a template for creating a Python/FastAPI based repository.
Refer to the template README for available features.

## Feature Matrix

| Feature | Details |
| ----------- | ----------- |
| REST API | FastAPI, Poetry, OpenAPI docs |
| Test coverage | Pytest |
| Docker | Dockerfile, Docker-compose stack |
| OpsLevel | Service schema file |
| Deepsource | PR checks, static analysis |
| GitHub settings | Issue templates, repository configuration, CODEOWNERS |
| GitHub Actions | CI/CD pipelines |
| Development utilities | Makefile |

## Usage

> Note: This action is set to `DRAFT` so it is not GA yet.

Run the [Create Python API](https://app.opslevel.com/actions?actionId=Z2lkOi8vb3BzbGV2ZWwvQ3VzdG9tQWN0aW9uczo6VHJpZ2dlckRlZmluaXRpb24vMjQ5) action in OpsLevel.

## Local Development

Generate a project inheriting from the base template by running the commands below.
You must have a GitHub token to clone the base template from within the `create-repository-from-template` action.
Additionally, your `git` CLI must be already configured in order to `git clone`.

You can modify the Cookiecutter input parameters via the `cookiecutter-combined.json` file.

```sh
export GH_TOKEN="your-github-token" # 
make fabric-workflows
make generate INHERIT=true
```

Verify the result in the `./output` directory.

### Child template only

Alternatively, if you don't need to merge with the base template files, you can generate a project without inheriting from the base template (GitHub credentials are not needed):

```sh
make generate
```

You can modify the Cookiecutter input parameters via the `cookiecutter.json` file.

### Cleanup

Remove all generated files:

```sh
make clean
```

## Note

This is a basic Python REST API template and you can modify your generated repository as per your requirement.

