from fastapi import APIRouter, Depends
from sqlalchemy.ext.asyncio import AsyncSession
from src.controllers import admin
from src.dependencies.is_admin import is_admin
from src.utils.db import get_db


admin_router = APIRouter(prefix="/admin", dependencies=[Depends(is_admin)])


@admin_router.get("/stats")
async def stats(db: AsyncSession = Depends(get_db)):
    return await admin.get_stats(db)
