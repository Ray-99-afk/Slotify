"""
Shop Router — CRUD operations for shops.
Shopkeepers create/edit their shop. Customers browse approved shops.
"""

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from database import get_db
from models import User, Shop
from schemas import ShopCreate, ShopResponse, ShopUpdate
from auth import get_current_user

router = APIRouter(prefix="/api/shops", tags=["Shops"])


# ─── Create Shop (Shopkeeper only) ──────────────────────────────

@router.post("/", response_model=ShopResponse, status_code=201)
def create_shop(
    data: ShopCreate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Create a new shop. Only shopkeepers can do this."""

    if current_user.role != "shopkeeper":
        raise HTTPException(status_code=403, detail="Only shopkeepers can create a shop")

    # Check if shopkeeper already has a shop
    existing = db.query(Shop).filter(Shop.owner_id == current_user.id).first()
    if existing:
        raise HTTPException(status_code=400, detail="You already have a shop registered")

    new_shop = Shop(
        owner_id=current_user.id,
        name=data.name,
        description=data.description,
        address=data.address,
        latitude=data.latitude,
        longitude=data.longitude,
        category=data.category,
        photos=data.photos,
        operating_hours=data.operating_hours,
        status="pending",  # Needs admin approval
    )
    db.add(new_shop)
    db.commit()
    db.refresh(new_shop)
    return new_shop


# ─── List All Approved Shops (for customers) ────────────────────

@router.get("/", response_model=list[ShopResponse])
def list_shops(
    category: str = None,
    search: str = None,
    db: Session = Depends(get_db),
):
    """List all approved shops. Optionally filter by category or search name."""

    query = db.query(Shop).filter(Shop.status == "approved")

    if category:
        query = query.filter(Shop.category == category)
    if search:
        query = query.filter(Shop.name.ilike(f"%{search}%"))

    return query.all()


# ─── Get Shop by ID ──────────────────────────────────────────────

@router.get("/{shop_id}", response_model=ShopResponse)
def get_shop(shop_id: str, db: Session = Depends(get_db)):
    """Get a single shop's details by its ID."""

    shop = db.query(Shop).filter(Shop.id == shop_id).first()
    if not shop:
        raise HTTPException(status_code=404, detail="Shop not found")
    return shop


# ─── Get My Shop (Shopkeeper) ────────────────────────────────────

@router.get("/my/shop", response_model=ShopResponse)
def get_my_shop(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Get the current shopkeeper's own shop."""

    shop = db.query(Shop).filter(Shop.owner_id == current_user.id).first()
    if not shop:
        raise HTTPException(status_code=404, detail="You have not created a shop yet")
    return shop


# ─── Update Shop ─────────────────────────────────────────────────

@router.put("/{shop_id}", response_model=ShopResponse)
def update_shop(
    shop_id: str,
    data: ShopUpdate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Update a shop's details. Only the owner can edit their shop."""

    shop = db.query(Shop).filter(Shop.id == shop_id).first()
    if not shop:
        raise HTTPException(status_code=404, detail="Shop not found")

    # Only the owner or admin can update
    if shop.owner_id != current_user.id and current_user.role != "admin":
        raise HTTPException(status_code=403, detail="You can only edit your own shop")

    if data.name is not None:
        shop.name = data.name
    if data.description is not None:
        shop.description = data.description
    if data.address is not None:
        shop.address = data.address
    if data.latitude is not None:
        shop.latitude = data.latitude
    if data.longitude is not None:
        shop.longitude = data.longitude
    if data.category is not None:
        shop.category = data.category
    if data.photos is not None:
        shop.photos = data.photos
    if data.operating_hours is not None:
        shop.operating_hours = data.operating_hours

    db.commit()
    db.refresh(shop)
    return shop
