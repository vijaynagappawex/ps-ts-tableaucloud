FROM python:3.11.8-alpine3.19 AS python-base

ARG ENVIRONMENT="PROD"

ENV ENVIRONMENT=${ENVIRONMENT} \
  #  PYTHON
  PYTHONDONTWRITEBYTECODE=1 \
  PYTHONUNBUFFERED=1 \
  # Poetry:
  POETRY_VERSION=1.4.1 \
  POETRY_NO_INTERACTION=1 \
  POETRY_VIRTUALENVS_IN_PROJECT=true \
  POETRY_HOME="/opt/poetry" \
  POETRY_CACHE_DIR='/var/cache/pypoetry' \
  VENV_PATH="/code/.venv"

# prepend poetry and venv to path
ENV PATH="$POETRY_HOME/bin:$VENV_PATH/bin:$PATH"

FROM python-base as build

RUN pip install --no-cache-dir poetry==$POETRY_VERSION && \
    poetry --version

WORKDIR /code

# Copy only requirements, to cache them in docker layer
COPY ./poetry.lock* ./pyproject.toml README.md /code/

RUN poetry install --no-interaction --no-ansi \
  $(if [ $ENVIRONMENT != "LOCAL" ]; then echo '--only main'; fi)

COPY {{cookiecutter.service}}/ {{cookiecutter.service}}/

ENTRYPOINT ["uvicorn", "{{cookiecutter.service}}.main:app", "--reload", "--host", "0.0.0.0"]

FROM python-base AS prod

RUN addgroup -S appuser && adduser -S appuser -G appuser

WORKDIR /code

COPY --from=build /code /code

RUN pip install --no-cache-dir .

USER appuser

ENTRYPOINT ["uvicorn", "{{cookiecutter.service}}.main:app", "--host", "0.0.0.0"]
