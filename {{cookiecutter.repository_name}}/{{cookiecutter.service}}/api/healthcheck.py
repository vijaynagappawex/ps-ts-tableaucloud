"""This module contains the health check
to verify if your application is running properly."""
from datetime import datetime

from fastapi import APIRouter

health_router = APIRouter(tags=["health_check"])


@health_router.get("/healthy")
async def healthy():
    """Verify if application is running properly"""
    return {"success": True, "timestamp": datetime.now()}
