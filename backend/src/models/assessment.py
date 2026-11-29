from datetime import datetime
from sqlalchemy import Column, DateTime, Float, ForeignKey, Integer, String
from sqlalchemy.dialects.postgresql import JSONB
from src.utils.db import Base


class AssessmentModel(Base):
    __tablename__ = "assessments"

    id      = Column(Integer, primary_key=True)
    user_id = Column(Integer, ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True)

    age                     = Column(Integer, nullable=False)
    gender                  = Column(String, nullable=False)
    country                 = Column(String, nullable=False)
    academic_level          = Column(String, nullable=False)
    most_used_platform      = Column(String, nullable=False)
    purpose_of_use          = Column(String, nullable=False)
    avg_daily_usage_hours   = Column(Float, nullable=False)
    daily_unlocks           = Column(Integer, nullable=False)
    study_hours             = Column(Float, nullable=False)
    physical_activity_hours = Column(Float, nullable=False)
    sleep_hours_per_night   = Column(Float, nullable=False)
    stress_level            = Column(String, nullable=False)   

    score      = Column(Float, nullable=False)                 
    band       = Column(String, nullable=False)                
    insight    = Column(JSONB, nullable=True)
    created_at = Column(DateTime, default=datetime.now, index=True)