"""
SQLAlchemy ORM Models for Slotify.

These are the database tables — they mirror the Firestore collections
that the Flutter app was using, but now stored in a relational database.
"""

import uuid
from datetime import datetime

from sqlalchemy import (
    Column, String, Text, Float, Integer, Boolean, DateTime, Date,
    ForeignKey, JSON,
)
from sqlalchemy.orm import relationship

from database import Base


def generate_uuid():
    """Generate a unique ID string for each record."""
    return str(uuid.uuid4())


# ─── User ────────────────────────────────────────────────────────────────

class User(Base):
    __tablename__ = "users"

    id = Column(String, primary_key=True, default=generate_uuid)
    name = Column(String(100), nullable=False)
    email = Column(String(255), unique=True, nullable=False, index=True)
    phone = Column(String(20), nullable=True)
    password_hash = Column(String(255), nullable=False)
    role = Column(String(20), nullable=False, default="customer")  # admin | shopkeeper | customer
    saved_shop_ids = Column(JSON, default=list)  # List of shop IDs the user saved as favorites
    created_at = Column(DateTime, default=datetime.utcnow)

    # Relationships
    shops = relationship("Shop", back_populates="owner")
    bookings = relationship("Booking", back_populates="customer")
    reviews = relationship("Review", back_populates="customer")


# ─── Shop ────────────────────────────────────────────────────────────────

class Shop(Base):
    __tablename__ = "shops"

    id = Column(String, primary_key=True, default=generate_uuid)
    owner_id = Column(String, ForeignKey("users.id"), nullable=False)
    name = Column(String(200), nullable=False)
    description = Column(Text, default="")
    address = Column(String(500), default="")
    latitude = Column(Float, nullable=True)
    longitude = Column(Float, nullable=True)
    category = Column(String(100), default="")
    status = Column(String(20), default="pending")  # pending | approved | suspended
    photos = Column(JSON, default=list)  # List of image URL strings
    operating_hours = Column(JSON, default=dict)  # e.g. {"monday": {"open": "09:00", "close": "18:00"}, ...}
    rating = Column(Float, default=0.0)
    review_count = Column(Integer, default=0)
    created_at = Column(DateTime, default=datetime.utcnow)

    # Relationships
    owner = relationship("User", back_populates="shops")
    services = relationship("Service", back_populates="shop", cascade="all, delete-orphan")
    staff = relationship("Staff", back_populates="shop", cascade="all, delete-orphan")
    bookings = relationship("Booking", back_populates="shop")
    reviews = relationship("Review", back_populates="shop")


# ─── Service ─────────────────────────────────────────────────────────────

class Service(Base):
    __tablename__ = "services"

    id = Column(String, primary_key=True, default=generate_uuid)
    shop_id = Column(String, ForeignKey("shops.id"), nullable=False)
    name = Column(String(200), nullable=False)
    description = Column(Text, default="")
    image_url = Column(String(500), nullable=True)
    price = Column(Float, nullable=False, default=0.0)
    duration_minutes = Column(Integer, nullable=False, default=30)
    is_available = Column(Boolean, default=True)

    # Relationships
    shop = relationship("Shop", back_populates="services")
    bookings = relationship("Booking", back_populates="service")


# ─── Staff ───────────────────────────────────────────────────────────────

class Staff(Base):
    __tablename__ = "staff"

    id = Column(String, primary_key=True, default=generate_uuid)
    shop_id = Column(String, ForeignKey("shops.id"), nullable=False)
    name = Column(String(100), nullable=False)
    image_url = Column(String(500), nullable=True)
    services_offered = Column(JSON, default=list)  # List of service IDs this staff can perform
    working_hours = Column(JSON, default=dict)  # e.g. {"monday": {"start": "09:00", "end": "17:00"}, ...}
    break_times = Column(JSON, default=dict)  # e.g. {"monday": {"start": "13:00", "end": "14:00"}}
    leave_dates = Column(JSON, default=list)  # List of date strings like ["2026-12-25", "2026-01-01"]

    # Relationships
    shop = relationship("Shop", back_populates="staff")
    bookings = relationship("Booking", back_populates="staff_member")


# ─── Booking ─────────────────────────────────────────────────────────────

class Booking(Base):
    __tablename__ = "bookings"

    id = Column(String, primary_key=True, default=generate_uuid)
    customer_id = Column(String, ForeignKey("users.id"), nullable=False)
    shop_id = Column(String, ForeignKey("shops.id"), nullable=False)
    staff_id = Column(String, ForeignKey("staff.id"), nullable=True)
    service_id = Column(String, ForeignKey("services.id"), nullable=False)
    shop_name = Column(String(200), default="")  # Denormalized for quick display
    shop_image = Column(String(500), default="")
    service_name = Column(String(200), default="")
    date = Column(Date, nullable=False)
    start_time = Column(String(20), nullable=False)  # e.g. "09:00 AM"
    end_time = Column(String(20), default="")
    status = Column(String(20), default="pending")  # pending | confirmed | completed | cancelled | no-show
    total_price = Column(Float, default=0.0)
    created_at = Column(DateTime, default=datetime.utcnow)

    # Relationships
    customer = relationship("User", back_populates="bookings")
    shop = relationship("Shop", back_populates="bookings")
    staff_member = relationship("Staff", back_populates="bookings")
    service = relationship("Service", back_populates="bookings")
    review = relationship("Review", back_populates="booking", uselist=False)


# ─── Review ──────────────────────────────────────────────────────────────

class Review(Base):
    __tablename__ = "reviews"

    id = Column(String, primary_key=True, default=generate_uuid)
    booking_id = Column(String, ForeignKey("bookings.id"), nullable=False)
    shop_id = Column(String, ForeignKey("shops.id"), nullable=False)
    customer_id = Column(String, ForeignKey("users.id"), nullable=False)
    rating = Column(Float, nullable=False, default=0.0)
    comment = Column(Text, default="")
    created_at = Column(DateTime, default=datetime.utcnow)

    # Relationships
    booking = relationship("Booking", back_populates="review")
    shop = relationship("Shop", back_populates="reviews")
    customer = relationship("User", back_populates="reviews")


# ─── Platform Settings (singleton row) ───────────────────────────────────

class PlatformSettings(Base):
    __tablename__ = "platform_settings"

    id = Column(Integer, primary_key=True, default=1)
    maintenance_mode = Column(Boolean, default=False)
    pause_registrations = Column(Boolean, default=False)
    require_shop_approval = Column(Boolean, default=True)
    platform_commission = Column(Float, default=15.0)  # Percentage
