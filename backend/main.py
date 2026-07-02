from fastapi import FastAPI, Depends, HTTPException, status
from fastapi.middleware.cors import CORSMiddleware
from sqlalchemy.orm import Session
from sqlalchemy import func
from typing import List
from datetime import timedelta, date, datetime

from . import models, schemas, database
from passlib.context import CryptContext
from jose import JWTError, jwt

# Secret key for JWT (in production, use environment variable)
SECRET_KEY = "fitnessapp_secret_key_super_secure"
ALGORITHM = "HS256"
ACCESS_TOKEN_EXPIRE_MINUTES = 60 * 24 * 7 # 1 week

models.Base.metadata.create_all(bind=database.engine)

app = FastAPI(title="Fitness App API")

# Allow frontend access
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)

pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")

def verify_password(plain_password, hashed_password):
    return pwd_context.verify(plain_password, hashed_password)

def get_password_hash(password):
    return pwd_context.hash(password)

def create_access_token(data: dict, expires_delta: timedelta | None = None):
    to_encode = data.copy()
    if expires_delta:
        expire = datetime.utcnow() + expires_delta
    else:
        expire = datetime.utcnow() + timedelta(minutes=15)
    to_encode.update({"exp": expire})
    encoded_jwt = jwt.encode(to_encode, SECRET_KEY, algorithm=ALGORITHM)
    return encoded_jwt

@app.post("/signup", response_model=schemas.User)
def create_user(user: schemas.UserCreate, db: Session = Depends(database.get_db)):
    db_user = db.query(models.User).filter(models.User.email == user.email).first()
    if db_user:
        raise HTTPException(status_code=400, detail="Email already registered")
    
    hashed_password = get_password_hash(user.password)
    db_user = models.User(name=user.name, email=user.email, hashed_password=hashed_password)
    db.add(db_user)
    db.commit()
    db.refresh(db_user)
    return db_user

@app.post("/login", response_model=schemas.Token)
def login(user: schemas.UserLogin, db: Session = Depends(database.get_db)):
    db_user = db.query(models.User).filter(models.User.email == user.email).first()
    if not db_user or not verify_password(user.password, db_user.hashed_password):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Incorrect email or password",
            headers={"WWW-Authenticate": "Bearer"},
        )
    access_token_expires = timedelta(minutes=ACCESS_TOKEN_EXPIRE_MINUTES)
    access_token = create_access_token(
        data={"sub": db_user.email}, expires_delta=access_token_expires
    )
    return {
        "access_token": access_token, 
        "token_type": "bearer", 
        "user_id": db_user.id,
        "name": db_user.name
    }

@app.post("/activities/add", response_model=schemas.Activity)
def create_activity(activity: schemas.ActivityCreate, user_id: int, db: Session = Depends(database.get_db)):
    # Verify user exists
    user = db.query(models.User).filter(models.User.id == user_id).first()
    if not user:
        raise HTTPException(status_code=404, detail="User not found")
        
    db_activity = models.Activity(**activity.dict(), user_id=user_id)
    if not db_activity.date:
        db_activity.date = date.today()
    db.add(db_activity)
    db.commit()
    db.refresh(db_activity)
    return db_activity

@app.get("/activities/get/{user_id}", response_model=List[schemas.Activity])
def read_activities(user_id: int, skip: int = 0, limit: int = 100, db: Session = Depends(database.get_db)):
    activities = (
        db.query(models.Activity)
        .filter(models.Activity.user_id == user_id)
        .order_by(models.Activity.date.desc(), models.Activity.id.desc())
        .offset(skip)
        .limit(limit)
        .all()
    )
    return activities

@app.delete("/activities/delete/{activity_id}")
def delete_activity(activity_id: int, user_id: int, db: Session = Depends(database.get_db)):
    activity = db.query(models.Activity).filter(
        models.Activity.id == activity_id,
        models.Activity.user_id == user_id,
    ).first()
    if not activity:
        raise HTTPException(status_code=404, detail="Activity not found")

    db.delete(activity)
    db.commit()
    return {"detail": "Activity deleted"}

@app.get("/dashboard/{user_id}")
def get_dashboard_summary(user_id: int, db: Session = Depends(database.get_db)):
    today = date.today()
    # Get last 7 days including today
    start_of_period = today - timedelta(days=6)
    
    # Query today's stats
    today_activities = db.query(models.Activity).filter(models.Activity.user_id == user_id, models.Activity.date == today).all()
    today_steps = sum([a.steps for a in today_activities if a.steps])
    today_calories = sum([a.calories_burned for a in today_activities if a.calories_burned])
    today_duration = sum([a.duration_minutes for a in today_activities if a.duration_minutes])

    # Query daily stats for the last 7 days
    daily_stats_query = db.query(
        models.Activity.date,
        func.sum(models.Activity.steps).label('total_steps'),
        func.sum(models.Activity.calories_burned).label('total_calories'),
        func.sum(models.Activity.duration_minutes).label('total_duration')
    ).filter(
        models.Activity.user_id == user_id,
        models.Activity.date >= start_of_period
    ).group_by(models.Activity.date).all()
    
    # Map query results to a dictionary for easy lookup
    stats_map = {s.date: s for s in daily_stats_query}
    
    # Generate a list for all 7 days to ensure chart has data points even for empty days
    weekly_stats = []
    for i in range(7):
        current_date = start_of_period + timedelta(days=i)
        day_stat = stats_map.get(current_date)
        
        weekly_stats.append({
            "date": current_date.isoformat(),
            "steps": int(day_stat.total_steps) if day_stat and day_stat.total_steps else 0,
            "calories": float(day_stat.total_calories) if day_stat and day_stat.total_calories else 0,
            "duration": int(day_stat.total_duration) if day_stat and day_stat.total_duration else 0
        })

    return {
        "today_summary": {
            "steps": today_steps,
            "calories": today_calories,
            "duration": today_duration
        },
        "weekly_stats": weekly_stats
    }
