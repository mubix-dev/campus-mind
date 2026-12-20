from contextlib import asynccontextmanager
from fastapi import FastAPI
from src.utils.db import Base,engine
from src.routes.user import user_router
from src.routes.assessment import assessment_router
from src.routes.daily_log import daily_log_router
from src.routes.health import health_router
from src.utils.redis import redis_client
from src.services.predictor import load_model

@asynccontextmanager
async def lifespan(app: FastAPI):
    load_model()
    await redis_client.ping()
    async with engine.begin() as conn:
        await conn.run_sync(Base.metadata.create_all)
    yield
    await redis_client.aclose()
    await engine.dispose()



app = FastAPI(title="CampusMind", lifespan=lifespan)

app.include_router(user_router,prefix="/api/v1")
app.include_router(assessment_router,prefix="/api/v1")
app.include_router(daily_log_router,prefix="/api/v1")
app.include_router(health_router,prefix="/api/v1")


@app.get("/")
def read_root():
    return {
        "message":"Server is running..."
    }