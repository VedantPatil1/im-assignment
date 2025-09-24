"""
Main application script for the FastAPI server.
"""
import os
import logging

from fastapi import FastAPI, APIRouter, Response
from pydantic_settings import BaseSettings

class Settings(BaseSettings):
    """
    Configuration settings for the FastAPI server.
    """
    APP_VERSION: str = os.getenv('APP_VERSION', '0.1')
    APP_TITLE: str = os.getenv('APP_TITLE', 'FastAPI Server')


settings = Settings()
logger = logging.getLogger(__name__)
api_router = APIRouter()


@api_router.get('/get_info')
async def get_info():
    return {'version': settings.APP_VERSION}


def create_app() -> FastAPI:
    """
    Create the FastAPI application instance.
    """
    app = FastAPI(title=settings.APP_TITLE, version=settings.APP_VERSION)

    app.include_router(api_router)

    return app


setup_logger()
app = create_app()
