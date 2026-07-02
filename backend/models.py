from sqlalchemy import Column, Integer, String, Float, ForeignKey, DateTime, Date
from sqlalchemy.orm import relationship
import datetime
from .database import Base

class User(Base):
    __tablename__ = "users"

    id = Column(Integer, primary_key=True, index=True)
    name = Column(String(100), index=True)
    email = Column(String(100), unique=True, index=True)
    hashed_password = Column(String(255))
    created_at = Column(DateTime, default=datetime.datetime.utcnow)

    activities = relationship("Activity", back_populates="owner")

class Activity(Base):
    __tablename__ = "activities"

    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id"))
    date = Column(Date, default=datetime.date.today)
    activity_type = Column(String(100)) # e.g., Running, Walking, Cycling, Gym
    duration_minutes = Column(Integer)
    calories_burned = Column(Float)
    steps = Column(Integer, nullable=True)

    owner = relationship("User", back_populates="activities")
