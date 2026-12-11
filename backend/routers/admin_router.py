"""
Admin Router — platform management endpoints for admin users.
Handles shop approvals, user management, and platform settings.
"""

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from database import get_db
from models import User, Shop, PlatformSettings
from schemas import ShopResponse, UserResponse, SettingsResponse, SettingsUpdate
from auth import get_current_user, require_role

router = APIRouter(prefix="/api/admin", tags=["Admin"])


# ─── List Pending Shops ──────────────────────────────────────────

@router.get("/pending-shops", response_model=list[ShopResponse])
def list_pending_shops(
    current_user: User = Depends(require_role("admin")),
    db: Session = Depends(get_db),
):
    """Get all shops waiting for admin approval."""

    return db.query(Shop).filter(Shop.status == "pending").all()


# ─── Approve / Reject / Suspend Shop ─────────────────────────────

@router.put("/shops/{shop_id}/status", response_model=ShopResponse)
def update_shop_status(
    shop_id: str,
    status: str,
    current_user: User = Depends(require_role("admin")),
    db: Session = Depends(get_db),
):
    """Update a shop's status (approve, reject, or suspend)."""

    shop = db.query(Shop).filter(Shop.id == shop_id).first()
    if not shop:
        raise HTTPException(status_code=404, detail="Shop not found")

    if status not in ("approved", "suspended", "pending"):
        raise HTTPException(status_code=400, detail="Status must be 'approved', 'suspended', or 'pending'")

    shop.status = status
    db.commit()
    db.refresh(shop)
    return shop


# ─── List All Users ──────────────────────────────────────────────

@router.get("/users", response_model=list[UserResponse])
def list_users(
    role: str = None,
    search: str = None,
    current_user: User = Depends(require_role("admin")),
    db: Session = Depends(get_db),
):
    """List all users. Optionally filter by role or search by name/email."""

    query = db.query(User)

    if role:
        query = query.filter(User.role == role)
    if search:
        query = query.filter(
            (User.name.ilike(f"%{search}%")) | (User.email.ilike(f"%{search}%"))
        )

    return query.order_by(User.created_at.desc()).all()


# ─── Get Platform Settings ───────────────────────────────────────

@router.get("/settings", response_model=SettingsResponse)
def get_settings(
    current_user: User = Depends(require_role("admin")),
    db: Session = Depends(get_db),
):
    """Get current platform settings."""

    settings = db.query(PlatformSettings).first()
    if not settings:
        # Create default settings if they don't exist yet
        settings = PlatformSettings()
        db.add(settings)
        db.commit()
        db.refresh(settings)
    return settings


# ─── Update Platform Settings ────────────────────────────────────

@router.put("/settings", response_model=SettingsResponse)
def update_settings(
    data: SettingsUpdate,
    current_user: User = Depends(require_role("admin")),
    db: Session = Depends(get_db),
):
    """Update platform settings (maintenance mode, registrations, etc.)."""

    settings = db.query(PlatformSettings).first()
    if not settings:
        settings = PlatformSettings()
        db.add(settings)

    if data.maintenance_mode is not None:
        settings.maintenance_mode = data.maintenance_mode
    if data.pause_registrations is not None:
        settings.pause_registrations = data.pause_registrations
    if data.require_shop_approval is not None:
        settings.require_shop_approval = data.require_shop_approval
    if data.platform_commission is not None:
        settings.platform_commission = data.platform_commission

    db.commit()
    db.refresh(settings)
    return settings
