"""
Staff Router — CRUD for staff members of a shop.
"""

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from database import get_db
from models import User, Shop, Staff
from schemas import StaffCreate, StaffResponse, StaffUpdate
from auth import get_current_user

router = APIRouter(prefix="/api/staff", tags=["Staff"])


# ─── Add Staff ───────────────────────────────────────────────────

@router.post("/", response_model=StaffResponse, status_code=201)
def add_staff(
    data: StaffCreate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Add a staff member to a shop. Only the shop owner can do this."""

    shop = db.query(Shop).filter(Shop.id == data.shop_id).first()
    if not shop:
        raise HTTPException(status_code=404, detail="Shop not found")
    if shop.owner_id != current_user.id:
        raise HTTPException(status_code=403, detail="You can only add staff to your own shop")

    new_staff = Staff(
        shop_id=data.shop_id,
        name=data.name,
        image_url=data.image_url,
        services_offered=data.services_offered,
        working_hours=data.working_hours,
        break_times=data.break_times,
        leave_dates=data.leave_dates,
    )
    db.add(new_staff)
    db.commit()
    db.refresh(new_staff)
    return new_staff


# ─── List Staff for a Shop ───────────────────────────────────────

@router.get("/shop/{shop_id}", response_model=list[StaffResponse])
def list_shop_staff(shop_id: str, db: Session = Depends(get_db)):
    """Get all staff members of a specific shop."""

    return db.query(Staff).filter(Staff.shop_id == shop_id).all()


# ─── Update Staff ────────────────────────────────────────────────

@router.put("/{staff_id}", response_model=StaffResponse)
def update_staff(
    staff_id: str,
    data: StaffUpdate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Update a staff member's details."""

    staff = db.query(Staff).filter(Staff.id == staff_id).first()
    if not staff:
        raise HTTPException(status_code=404, detail="Staff member not found")

    shop = db.query(Shop).filter(Shop.id == staff.shop_id).first()
    if shop.owner_id != current_user.id:
        raise HTTPException(status_code=403, detail="You can only edit your own staff")

    if data.name is not None:
        staff.name = data.name
    if data.image_url is not None:
        staff.image_url = data.image_url
    if data.services_offered is not None:
        staff.services_offered = data.services_offered
    if data.working_hours is not None:
        staff.working_hours = data.working_hours
    if data.break_times is not None:
        staff.break_times = data.break_times
    if data.leave_dates is not None:
        staff.leave_dates = data.leave_dates

    db.commit()
    db.refresh(staff)
    return staff


# ─── Delete Staff ────────────────────────────────────────────────

@router.delete("/{staff_id}", status_code=204)
def delete_staff(
    staff_id: str,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Remove a staff member from a shop."""

    staff = db.query(Staff).filter(Staff.id == staff_id).first()
    if not staff:
        raise HTTPException(status_code=404, detail="Staff member not found")

    shop = db.query(Shop).filter(Shop.id == staff.shop_id).first()
    if shop.owner_id != current_user.id:
        raise HTTPException(status_code=403, detail="You can only remove your own staff")

    db.delete(staff)
    db.commit()
