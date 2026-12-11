"""
Database configuration for Slotify backend.
Uses SQLite for simplicity (no server setup needed).
Switch to PostgreSQL for production by changing the URL.
"""

from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker, declarative_base

# SQLite database file will be created in the backend/ folder
SQLALCHEMY_DATABASE_URL = "sqlite:///./slotify.db"

# For SQLite, we need check_same_thread=False to allow FastAPI's async workers
engine = create_engine(
    SQLALCHEMY_DATABASE_URL,
    connect_args={"check_same_thread": False},
)

# Each request gets its own database session
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)

# Base class for all our database models
Base = declarative_base()


def get_db():
    """
    Dependency that provides a database session per request.
    Automatically closes the session when the request is done.
    """
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()
