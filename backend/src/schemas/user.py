from pydantic import BaseModel,ConfigDict,Field,EmailStr
from datetime import datetime
from typing import Literal

Gender = Literal["Male", "Female"]

class UserCreateSchema(BaseModel):

    name :str 
    email:EmailStr
    password:str

    
class UserLoginSchema(BaseModel):
    email:EmailStr
    password:str

class EmailSchema(BaseModel):
    email:EmailStr

class VerifySchema(BaseModel):
    email:EmailStr
    code:str = Field(pattern=r"^\d{6}$")

class ResetPasswordSchema(VerifySchema):
    password:str = Field(min_length=8)

class GoalsSchema(BaseModel):
    social_hours:   float = Field(default=3, ge=0, le=16)
    unlocks:        int   = Field(default=100, ge=0, le=400)
    sleep_hours:    float = Field(default=7.5, ge=2, le=12)
    study_hours:    float = Field(default=3, ge=0, le=14)
    activity_hours: float = Field(default=1, ge=0, le=6)


class UserUpdateSchema(BaseModel):
    model_config = ConfigDict(extra="forbid")

    age:     int = Field(ge=16, le=30)
    gender:  Gender
    country: str = Field(min_length=2, max_length=60)
    goals:   GoalsSchema


class UserOutputSchema(BaseModel):
    id: int
    name:str
    email:EmailStr
    profile_pic_url: str | None = None
    created_at:datetime
    is_verified: bool
    role: str
    age: int | None = None
    gender: str | None = None
    country: str | None = None
    goals: GoalsSchema | None = None
