from datetime import date, timedelta
from fastapi import HTTPException, status
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from src.models.daily_log import DailyLogModel
from src.models.user import UserModel
from src.schemas.daily_log import DailyLogCreateSchema
from src.schemas.user import GoalsSchema
from src.services.coach import build_coach
from src.services.predictor import predict_score, get_band


async def save_daily_log(body: DailyLogCreateSchema, user: UserModel, db: AsyncSession):
    if body.date > date.today() + timedelta(days=1):
        raise HTTPException(status.HTTP_400_BAD_REQUEST, "The date is in the future")

    result = await db.execute(
        select(DailyLogModel)
        .where(DailyLogModel.user_id == user.id)
        .where(DailyLogModel.date == body.date)
    )
    log = result.scalar_one_or_none()

    if log and body.estimated and not log.estimated:
        return log

    if not log:
        log = DailyLogModel(user_id=user.id)
        db.add(log)

    for field, value in body.model_dump().items():
        setattr(log, field, value)

    log.score = predict_score(log)
    log.band = get_band(log.score, log)
    log.coach = None

    await db.commit()
    await db.refresh(log)
    return log


async def list_daily_logs(days: int, user: UserModel, db: AsyncSession):
    result = await db.execute(
        select(DailyLogModel)
        .where(DailyLogModel.user_id == user.id)
        .where(DailyLogModel.date > date.today() - timedelta(days=days))
        .order_by(DailyLogModel.date.desc())
    )
    return result.scalars().all()


async def get_coach(log_id: int, user: UserModel, db: AsyncSession):
    log = await db.get(DailyLogModel, log_id)
    if not log or log.user_id != user.id:
        raise HTTPException(status.HTTP_404_NOT_FOUND, "Day not found")
    if log.coach:
        return log

    result = await db.execute(
        select(DailyLogModel)
        .where(DailyLogModel.user_id == user.id)
        .where(DailyLogModel.date < log.date)
        .where(DailyLogModel.date > log.date - timedelta(days=7))
        .order_by(DailyLogModel.date.desc())
    )
    goals = GoalsSchema(**(user.goals or {})).model_dump()
    log.coach = await build_coach(log, result.scalars().all(), goals)

    await db.commit()
    await db.refresh(log)
    return log
