"""FastAPI application entry point."""

from typing import Literal

from fastapi import FastAPI
from pydantic import BaseModel, ConfigDict


class HealthResponse(BaseModel):
    """Successful response from the health endpoint."""

    status: Literal["ok"]
    model_config = ConfigDict(json_schema_extra={"examples": [{"status": "ok"}]})


app = FastAPI(
    title="Календарь звонков",
    description="HTTP API for the calendar booking application.",
    servers=[{"url": "http://127.0.0.1:8000", "description": "Local development"}],
    openapi_tags=[{"name": "Health", "description": "Service health checks."}],
)


@app.get("/health", response_model=HealthResponse, tags=["Health"])
def health_check() -> HealthResponse:
    """Return a successful response for health checks."""
    return HealthResponse(status="ok")
