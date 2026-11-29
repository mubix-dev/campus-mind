# src/schemas/assessment.py
from datetime import datetime
from typing import Literal
from pydantic import BaseModel, ConfigDict, Field

Gender         = Literal["Male", "Female"]
AcademicLevel  = Literal["High School", "Undergraduate", "Graduate"]
Platform       = Literal["Facebook", "Instagram", "KakaoTalk", "LINE", "LinkedIn", "Snapchat",
                         "TikTok", "Twitter", "VKontakte", "WeChat", "WhatsApp", "YouTube"]
Purpose        = Literal["Education", "Entertainment", "Networking", "News"]
StressLevel    = Literal["Low", "Medium", "High", "Very High"]
Band           = Literal["good", "moderate", "at_risk"]



class AssessmentCreateSchema(BaseModel):
    model_config = ConfigDict(extra="forbid")   

    age:                     int   = Field(ge=16, le=30)
    gender:                  Gender
    country:                 str   = Field(min_length=2, max_length=60)
    academic_level:          AcademicLevel
    most_used_platform:      Platform
    purpose_of_use:          Purpose
    avg_daily_usage_hours:   float = Field(ge=0, le=16)
    daily_unlocks:           int   = Field(ge=0, le=400)
    study_hours:             float = Field(ge=0, le=14)
    physical_activity_hours: float = Field(ge=0, le=6)
    sleep_hours_per_night:   float = Field(ge=2, le=12)
    stress_level:            StressLevel


class AssessmentOutputSchema(AssessmentCreateSchema):
    id:        int
    score:      float
    band:       Band
    insight:    dict | None = None
    created_at: datetime


class AssessmentListItemSchema(BaseModel):
    id:        int
    score:      float
    band:       Band
    created_at: datetime