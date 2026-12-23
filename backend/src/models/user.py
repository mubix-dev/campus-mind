from sqlalchemy import String,Integer,Column,DateTime,CheckConstraint,Boolean
from sqlalchemy.dialects.postgresql import JSONB
from src.utils.db import Base
from datetime import datetime

class UserModel(Base):
    __tablename__ = "users"

    id = Column(Integer,primary_key=True)
    name = Column(String,nullable=False)
    email=Column(String,unique=True,nullable=False)
    password=Column(String,nullable=False)
    profile_pic_url=Column(String,nullable=True)
    created_at= Column(DateTime,default=datetime.now)
    is_verified = Column(Boolean,nullable=False,server_default="false")

    role = Column(String,nullable=False,server_default="student")
    age = Column(Integer,nullable=True)
    gender = Column(String,nullable=True)
    country = Column(String,nullable=True)
    goals = Column(JSONB,nullable=True)

    __table_args__ = (
        CheckConstraint("email LIKE '%@%' ",name="check_valid_email"),
    )