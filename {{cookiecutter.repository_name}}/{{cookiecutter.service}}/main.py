"""Module providing the entrypoint for starting the api."""
from fastapi import FastAPI

from .api.healthcheck import health_router
from .api.v1.routes import v1Router

app = FastAPI()

app.include_router(health_router)
app.include_router(v1Router)
