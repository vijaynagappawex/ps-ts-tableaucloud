"""This module contains the v1 routes of your api."""
from fastapi import APIRouter, Body

v1Router = APIRouter(prefix="/v1", tags=["v1"])


@v1Router.post("/echo")
async def echo(payload: dict = Body(...)):
    """Return payload sent by user"""
    return payload
