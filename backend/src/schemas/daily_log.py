import datetime as dt
from typing import Literal
from pydantic import BaseModel, ConfigDict, Field

StressLevel = Literal["Low", "Medium", "High", "Very High"]
Band        = Literal["good", "moderate", "at_risk"]


class DailyLogCreateSchema(BaseModel):
    model_config = ConfigDict(extra="forbid")

    date:                    dt.date
    avg_daily_usage_hours:   float = Field(ge=0, le=24)
    daily_unlocks:           int   = Field(ge=0, le=2000)
    stress_level:            StressLevel
    sleep_hours_per_night:   float = Field(ge=2, le=12)
    study_hours:             float = Field(ge=0, le=14)
    physical_activity_hours: float = Field(ge=0, le=6)
    estimated:               bool  = False


class DailyLogOutputSchema(DailyLogCreateSchema):
    id:    int
    score: float
    band:  Band
    coach: dict | None = None
