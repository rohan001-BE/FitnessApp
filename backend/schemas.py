from pydantic import BaseModel, EmailStr
from typing import List, Optional
import datetime

class ActivityBase(BaseModel):
    activity_type: str
    duration_minutes: int
    calories_burned: float
    steps: Optional[int] = None
    date: Optional[datetime.date] = None

class ActivityCreate(ActivityBase):
    pass

class Activity(ActivityBase):
    id: int
    user_id: int

    class Config:
        from_attributes = True

class UserBase(BaseModel):
    name: str
    email: EmailStr

class UserCreate(UserBase):
    password: str

class User(UserBase):
    id: int
    created_at: datetime.datetime
    activities: List[Activity] = []

    class Config:
        from_attributes = True

class UserLogin(BaseModel):
    email: EmailStr
    password: str

class Token(BaseModel):
    access_token: str
    token_type: str
    user_id: int
    name: str

class TokenData(BaseModel):
    email: Optional[str] = None
