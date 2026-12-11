"""
Pydantic Schemas for Slotify API.

These define the shape of JSON data the API accepts (requests)
and returns (responses). They also handle validation automatically.
"""

from datetime import datetime, date
from typing import Optional
from pydantic import BaseModel, EmailStr, Field


# ═══════════════════════════════════════════════════════════════════
#  AUTH & USER
# ═══════════════════════════════════════════════════════════════════

class UserCreate(BaseModel):
    name: str
    email: str
    password: str
    phone: Optional[str] = None
    role: str = "customer"  # "customer" or "shopkeeper"


class UserLogin(BaseModel):
    email: str
    password: str


class UserResponse(BaseModel):
    id: str
    name: str
    email: str
    phone: Optional[str] = None
    role: str
    saved_shop_ids: list[str] = []
    created_at: datetime

    class Config:
        from_attributes = True  # Allows creating from SQLAlchemy model


class UserUpdate(BaseModel):
    name: Optional[str] = None
    phone: Optional[str] = None
    saved_shop_ids: Optional[list[str]] = None


class TokenResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"
    user: UserResponse


# ═══════════════════════════════════════════════════════════════════
#  SHOP
# ═══════════════════════════════════════════════════════════════════

class ShopCreate(BaseModel):
    name: str
    description: str = ""
    address: str = ""
    latitude: Optional[float] = None
    longitude: Optional[float] = None
    category: str = ""
    photos: list[str] = []
    operating_hours: dict = {}


class ShopResponse(BaseModel):
    id: str
    owner_id: str
    name: str
    description: str
    address: str
    latitude: Optional[float] = None
    longitude: Optional[float] = None
    category: str
    status: str
    photos: list[str] = []
    operating_hours: dict = {}
    rating: float = 0.0
    review_count: int = 0
    created_at: datetime

    class Config:
        from_attributes = True


class ShopUpdate(BaseModel):
    name: Optional[str] = None
    description: Optional[str] = None
    address: Optional[str] = None
    latitude: Optional[float] = None
    longitude: Optional[float] = None
    category: Optional[str] = None
    photos: Optional[list[str]] = None
    operating_hours: Optional[dict] = None


# ═══════════════════════════════════════════════════════════════════
#  SERVICE
# ═══════════════════════════════════════════════════════════════════

class ServiceCreate(BaseModel):
    shop_id: str
    name: str
    description: str = ""
    image_url: Optional[str] = None
    price: float = 0.0
    duration_minutes: int = 30
    is_available: bool = True


class ServiceResponse(BaseModel):
    id: str
    shop_id: str
    name: str
    description: str
    image_url: Optional[str] = None
    price: float
    duration_minutes: int
    is_available: bool

    class Config:
        from_attributes = True


class ServiceUpdate(BaseModel):
    name: Optional[str] = None
    description: Optional[str] = None
    image_url: Optional[str] = None
    price: Optional[float] = None
    duration_minutes: Optional[int] = None
    is_available: Optional[bool] = None


# ═══════════════════════════════════════════════════════════════════
#  STAFF
# ═══════════════════════════════════════════════════════════════════

class StaffCreate(BaseModel):
    shop_id: str
    name: str
    image_url: Optional[str] = None
    services_offered: list[str] = []
    working_hours: dict = {}
    break_times: dict = {}
    leave_dates: list[str] = []


class StaffResponse(BaseModel):
    id: str
    shop_id: str
    name: str
    image_url: Optional[str] = None
    services_offered: list[str] = []
    working_hours: dict = {}
    break_times: dict = {}
    leave_dates: list[str] = []

    class Config:
        from_attributes = True


class StaffUpdate(BaseModel):
    name: Optional[str] = None
    image_url: Optional[str] = None
    services_offered: Optional[list[str]] = None
    working_hours: Optional[dict] = None
    break_times: Optional[dict] = None
    leave_dates: Optional[list[str]] = None


# ═══════════════════════════════════════════════════════════════════
#  BOOKING
# ═══════════════════════════════════════════════════════════════════

class BookingCreate(BaseModel):
    shop_id: str
    service_id: str
    staff_id: Optional[str] = None
    date: date
    start_time: str
    end_time: str = ""


class BookingResponse(BaseModel):
    id: str
    customer_id: str
    shop_id: str
    staff_id: Optional[str] = None
    service_id: str
    shop_name: str
    shop_image: str
    service_name: str
    date: date
    start_time: str
    end_time: str
    status: str
    total_price: float
    created_at: datetime

    class Config:
        from_attributes = True


class BookingStatusUpdate(BaseModel):
    status: str  # pending | confirmed | completed | cancelled | no-show


# ═══════════════════════════════════════════════════════════════════
#  REVIEW
# ═══════════════════════════════════════════════════════════════════

class ReviewCreate(BaseModel):
    booking_id: str
    shop_id: str
    rating: float = Field(ge=0, le=5)
    comment: str = ""


class ReviewResponse(BaseModel):
    id: str
    booking_id: str
    shop_id: str
    customer_id: str
    rating: float
    comment: str
    created_at: datetime

    class Config:
        from_attributes = True


# ═══════════════════════════════════════════════════════════════════
#  PLATFORM SETTINGS (Admin)
# ═══════════════════════════════════════════════════════════════════

class SettingsResponse(BaseModel):
    maintenance_mode: bool
    pause_registrations: bool
    require_shop_approval: bool
    platform_commission: float

    class Config:
        from_attributes = True


class SettingsUpdate(BaseModel):
    maintenance_mode: Optional[bool] = None
    pause_registrations: Optional[bool] = None
    require_shop_approval: Optional[bool] = None
    platform_commission: Optional[float] = None
