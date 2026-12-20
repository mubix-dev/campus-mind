from datetime import datetime
from sqlalchemy import Boolean, Column, Date, DateTime, Float, ForeignKey, Integer, String, UniqueConstraint
from sqlalchemy.dialects.postgresql import JSONB
from src.utils.db import Base


class DailyLogModel(Base):
    __tablename__ = "daily_logs"

    id      = Column(Integer, primary_key=True)
    user_id = Column(Integer, ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True)
    date    = Column(Date, nullable=False)

    avg_daily_usage_hours = Column(Float, nullable=False)
    daily_unlocks         = Column(Integer, nullable=False)

    stress_level            = Column(String, nullable=False)
    sleep_hours_per_night   = Column(Float, nullable=False)
    study_hours             = Column(Float, nullable=False)
    physical_activity_hours = Column(Float, nullable=False)
    estimated               = Column(Boolean, nullable=False, default=False)

    score      = Column(Float, nullable=False)
    band       = Column(String, nullable=False)
    coach      = Column(JSONB, nullable=True)
    created_at = Column(DateTime, default=datetime.now)

    __table_args__ = (UniqueConstraint("user_id", "date"),)
