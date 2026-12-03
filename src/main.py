"""FastAPI application entry point."""

from fastapi import FastAPI

app = FastAPI(title="Календарь звонков")


@app.get("/health")
def health_check() -> dict[str, str]:
    """Return a successful response for health checks."""
    return {"status": "ok"}
