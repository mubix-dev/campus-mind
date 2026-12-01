from fastapi import APIRouter, Depends
from fastapi.responses import JSONResponse
from sqlalchemy import text
from sqlalchemy.ext.asyncio import AsyncSession
from src.services import predictor
from src.utils.db import get_db
from src.utils.redis import redis_client

health_router = APIRouter(tags=["health"])


@health_router.get("/health")
async def health(db: AsyncSession = Depends(get_db)):

    checks = {"model": predictor.model is not None}

    try:
        await db.execute(text("SELECT 1"))
        checks["database"] = True
    except Exception:
        checks["database"] = False

    try:
        await redis_client.ping()
        checks["redis"] = True
    except Exception:
        checks["redis"] = False

    healthy = all(checks.values())
    return JSONResponse(
        status_code=200 if healthy else 503,
        content={
            "status": "ok" if healthy else "unhealthy",
            "model_version": predictor.MODEL_VERSION,
            **checks,
        },
    )
