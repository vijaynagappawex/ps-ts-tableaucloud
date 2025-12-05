# {{cookiecutter.repository_name}}

[![build](https://github.com/wexinc/{{cookiecutter.repository_name}}/actions/workflows/build.yml/badge.svg)](https://github.com/wexinc/{{cookiecutter.repository_name}}/actions/workflows/build.yml)
[![OpsLevel](https://github.com/wexinc/{{cookiecutter.repository_name}}/actions/workflows/opslevel-schema.yml/badge.svg)](https://github.com/wexinc/{{cookiecutter.repository_name}}/actions/workflows/opslevel-schema.yml)

## Description

TODO: please provide a description for this repository.

## Features

- Docker based
- Makefile and Docker Compose for local development and testing
- Production ready image utilizing multi-stage builds
- FastAPI
- Poetry for dependency management
- Test Suite using pytest, starting with 100% code coverage
- CI pipelines using GitHub Actions
- GitHub Settings
- DeepSource static analysis

### Useful links

- [OpsLevel](https://app.opslevel.com/services/{{ cookiecutter.repository_name | slugify }}) - service catalog
- [DeepSource](https://app.deepsource.com/gh/wexinc/{{ cookiecutter.repository_name | slugify }}) - static analysis results

## Repository Layout

```sh
{{cookiecutter.repository_name}}
  ├── .github/... # <- Github settings
  ├── {{cookiecutter.service}}/
  │   ├── api # <- Inbound access
  │   │   └── ...
  │   ├── core # <- Business-related modules
  │   │   └── ...
  │   └── main.py # <- Application entrypoint
  ├── tests
  ├── .deepsource.toml # <- Static analysis configuration
  ├── .dockerignore
  ├── .gitignore
  ├── Dockerfile # <- Image with multi stage build
  ├── Makefile # <- Scripts to make it easier local development
  ├── README.md
  ├── api.http # <- Send HTTP request and view response in VSC (install 'REST Client' extension).
  ├── docker-compose.yml # Local development with docker
  ├── opslevel.yml # Internal Developer Portal file
  └── pyproject.toml # Service metadata
```

## How to Run

### With Docker

You can use Docker to run the service container and start the server with hot reload on port 8000 using this command:

```sh
make up
```

This will use docker-compose to spin up your service container.

Clean up:

```sh
make down
```

### Without Docker

To run the service without Docker, you'll need to meet these requirements:

- Python ^3.10
- [Poetry](https://python-poetry.org/docs/)

Once you have these, run this command to start the server with hot reload on port 8000:

```sh
poetry install # install dependencies

make up DEV_ENV='local'
```

## Documentation

You can access the Swagger documentation for your application once it's running at [http://localhost:8000/docs](http://localhost:8000/docs).

## Production

When you're ready to deploy your application, you can build your image with this command:

```sh
IMAGE_TAG='latest'
IMAGE_NAME='{{cookiecutter.service}}'

make build-image IMAGE_TAG=$IMAGE_TAG IMAGE_NAME=$IMAGE_NAME
```

This will build an image of your application that you can deploy to production.