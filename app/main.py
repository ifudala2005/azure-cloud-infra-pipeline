import os
import time
from fastapi import FastAPI, Depends
from pydantic import BaseModel
from sqlalchemy import create_engine, Column, Integer, String
from sqlalchemy.orm import declarative_base, sessionmaker, Session
from prometheus_fastapi_instrumentator import Instrumentator

DATABASE_URL = os.getenv("DATABASE_URL", "postgresql://clouduser:cloudpass123@db:5432/clouddb")

engine = create_engine(DATABASE_URL)
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)
Base = declarative_base()

class Note(Base):
    __tablename__ = "notes"
    id = Column(Integer, primary_key=True, index=True)
    title = Column(String, index=True)

class NoteCreate(BaseModel):
    title: str

app = FastAPI(title="Azure Cloud Lab API")

# Expose Prometheus metrics at /metrics
Instrumentator().instrument(app).expose(app)

@app.on_event("startup")
def startup():
    for _ in range(10):
        try:
            Base.metadata.create_all(bind=engine)
            break
        except Exception:
            time.sleep(2)

def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()

@app.get("/")
def root():
    return {"status": "online", "service": "FastAPI behind Nginx on Azure"}

@app.get("/health")
def health():
    return {"status": "healthy"}

@app.get("/notes")
def list_notes(db: Session = Depends(get_db)):
    return db.query(Note).all()

@app.post("/notes")
def create_note(note: NoteCreate, db: Session = Depends(get_db)):
    db_note = Note(title=note.title)
    db.add(db_note)
    db.commit()
    db.refresh(db_note)
    return db_note