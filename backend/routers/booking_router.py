"""
Booking Router — create, view, and manage appointment bookings.
"""

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from database import get_db
from models import User, Shop, Service, Booking
from schemas import BookingCreate, BookingResponse, BookingStatusUpdate
from auth import get_current_user

router = APIRouter(prefix="/api/bookings", tags=["Bookings"])


# ─── Create Booking (Customer) ───────────────────────────────────

@router.post("/", response_model=BookingResponse, status_code=201)
def create_booking(
    data: BookingCreate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Book an appointment. Only customers can create bookings."""

    if current_user.role != "customer":
        raise HTTPException(status_code=403, detail="Only customers can create bookings")

    # Validate shop exists
    shop = db.query(Shop).filter(Shop.id == data.shop_id).first()
    if not shop:
        raise HTTPException(status_code=404, detail="Shop not found")
    if shop.status != "approved":
        raise HTTPException(status_code=400, detail="This shop is not currently accepting bookings")

    # Validate service exists
    service = db.query(Service).filter(Service.id == data.service_id).first()
    if not service:
        raise HTTPException(status_code=404, detail="Service not found")

    # ── Double-booking protection ──
    # Check if this time slot is already taken for the same staff on the same date
    conflict = db.query(Booking).filter(
        Booking.shop_id == data.shop_id,
        Booking.date == data.date,
        Booking.start_time == data.start_time,
        Booking.status.in_(["pending", "confirmed"]),
    )
    if data.staff_id:
        conflict = conflict.filter(Booking.staff_id == data.staff_id)

    if conflict.first():
        raise HTTPException(
            status_code=409,
            detail="This time slot is already booked. Please choose a different time.",
        )

    new_booking = Booking(
        customer_id=current_user.id,
        shop_id=data.shop_id,
        staff_id=data.staff_id,
        service_id=data.service_id,
        shop_name=shop.name,
        shop_image=shop.photos[0] if shop.photos else "",
        service_name=service.name,
        date=data.date,
        start_time=data.start_time,
        end_time=data.end_time,
        status="pending",
        total_price=service.price,
    )
    db.add(new_booking)
    db.commit()
    db.refresh(new_booking)
    return new_booking


# ─── My Bookings (Customer) ──────────────────────────────────────

@router.get("/my-bookings", response_model=list[BookingResponse])
def get_my_bookings(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Get all bookings for the currently logged-in customer."""

    return (
        db.query(Booking)
        .filter(Booking.customer_id == current_user.id)
        .order_by(Booking.date.desc())
        .all()
    )


# ─── Shop Bookings (Shopkeeper) ──────────────────────────────────

@router.get("/shop-bookings", response_model=list[BookingResponse])
def get_shop_bookings(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Get all bookings for the shopkeeper's shop."""

    shop = db.query(Shop).filter(Shop.owner_id == current_user.id).first()
    if not shop:
        raise HTTPException(status_code=404, detail="You don't have a shop")

    return (
        db.query(Booking)
        .filter(Booking.shop_id == shop.id)
        .order_by(Booking.date.desc())
        .all()
    )


# ─── Update Booking Status ───────────────────────────────────────

@router.put("/{booking_id}/status", response_model=BookingResponse)
def update_booking_status(
    booking_id: str,
    data: BookingStatusUpdate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """
    Update a booking's status.
    - Customers can cancel their own bookings.
    - Shopkeepers can confirm, complete, or mark no-show for their shop's bookings.
    - Admins can update any booking.
    """

    booking = db.query(Booking).filter(Booking.id == booking_id).first()
    if not booking:
        raise HTTPException(status_code=404, detail="Booking not found")

    valid_statuses = {"pending", "confirmed", "completed", "cancelled", "no-show"}
    if data.status not in valid_statuses:
        raise HTTPException(status_code=400, detail=f"Status must be one of: {valid_statuses}")

    # Permission checks
    if current_user.role == "customer":
        if booking.customer_id != current_user.id:
            raise HTTPException(status_code=403, detail="You can only update your own bookings")
        if data.status != "cancelled":
            raise HTTPException(status_code=403, detail="Customers can only cancel bookings")
    elif current_user.role == "shopkeeper":
        shop = db.query(Shop).filter(Shop.owner_id == current_user.id).first()
        if not shop or booking.shop_id != shop.id:
            raise HTTPException(status_code=403, detail="You can only manage your own shop's bookings")
    # Admins can update anything

    booking.status = data.status
    db.commit()
    db.refresh(booking)
    return booking
