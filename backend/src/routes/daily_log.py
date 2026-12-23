from fastapi import APIRouter, Depends, Query, Response
from sqlalchemy.ext.asyncio import AsyncSession
from src.controllers import daily_log
from src.controllers.user import create_token
from src.dependencies.is_auth import is_authenticated
from src.models.user import UserModel
from src.schemas.daily_log import DailyLogCreateSchema, DailyLogOutputSchema
from src.utils.db import get_db


daily_log_router = APIRouter(prefix="/daily-logs")


@daily_log_router.post("", response_model=DailyLogOutputSchema)
async def save(body: DailyLogCreateSchema,
               response: Response,
               user: UserModel = Depends(is_authenticated),
               db: AsyncSession = Depends(get_db)):
    response.headers["X-New-Token"] = create_token(user.id)
    return await daily_log.save_daily_log(body, user, db)


@daily_log_router.get("", response_model=list[DailyLogOutputSchema])
async def list_all(days: int = Query(default=30, ge=1, le=365),
                   user: UserModel = Depends(is_authenticated),
                   db: AsyncSession = Depends(get_db)):
    return await daily_log.list_daily_logs(days, user, db)


@daily_log_router.post("/{log_id}/coach", response_model=DailyLogOutputSchema)
async def coach(log_id: int,
                user: UserModel = Depends(is_authenticated),
                db: AsyncSession = Depends(get_db)):
    return await daily_log.get_coach(log_id, user, db)
