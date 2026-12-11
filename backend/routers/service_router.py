"""
Service Router — CRUD for services offered by a shop.
"""

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from database import get_db
from models import User, Shop, Service
from schemas import ServiceCreate, ServiceResponse, ServiceUpdate
from auth import get_current_user

router = APIRouter(prefix="/api/services", tags=["Services"])


# ─── Create Service ──────────────────────────────────────────────

@router.post("/", response_model=ServiceResponse, status_code=201)
def create_service(
    data: ServiceCreate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Add a new service to a shop. Only the shop owner can do this."""

    shop = db.query(Shop).filter(Shop.id == data.shop_id).first()
    if not shop:
        raise HTTPException(status_code=404, detail="Shop not found")
    if shop.owner_id != current_user.id:
        raise HTTPException(status_code=403, detail="You can only add services to your own shop")

    new_service = Service(
        shop_id=data.shop_id,
        name=data.name,
        description=data.description,
        image_url=data.image_url,
        price=data.price,
        duration_minutes=data.duration_minutes,
        is_available=data.is_available,
    )
    db.add(new_service)
    db.commit()
    db.refresh(new_service)
    return new_service


# ─── List Services for a Shop ────────────────────────────────────

@router.get("/shop/{shop_id}", response_model=list[ServiceResponse])
def list_shop_services(shop_id: str, db: Session = Depends(get_db)):
    """Get all services offered by a specific shop."""

    return db.query(Service).filter(Service.shop_id == shop_id).all()


# ─── Update Service ──────────────────────────────────────────────

@router.put("/{service_id}", response_model=ServiceResponse)
def update_service(
    service_id: str,
    data: ServiceUpdate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Update a service. Only the shop owner can edit."""

    service = db.query(Service).filter(Service.id == service_id).first()
    if not service:
        raise HTTPException(status_code=404, detail="Service not found")

    shop = db.query(Shop).filter(Shop.id == service.shop_id).first()
    if shop.owner_id != current_user.id:
        raise HTTPException(status_code=403, detail="You can only edit your own services")

    if data.name is not None:
        service.name = data.name
    if data.description is not None:
        service.description = data.description
    if data.image_url is not None:
        service.image_url = data.image_url
    if data.price is not None:
        service.price = data.price
    if data.duration_minutes is not None:
        service.duration_minutes = data.duration_minutes
    if data.is_available is not None:
        service.is_available = data.is_available

    db.commit()
    db.refresh(service)
    return service


# ─── Delete Service ──────────────────────────────────────────────

@router.delete("/{service_id}", status_code=204)
def delete_service(
    service_id: str,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Delete a service. Only the shop owner can delete."""

    service = db.query(Service).filter(Service.id == service_id).first()
    if not service:
        raise HTTPException(status_code=404, detail="Service not found")

    shop = db.query(Shop).filter(Shop.id == service.shop_id).first()
    if shop.owner_id != current_user.id:
        raise HTTPException(status_code=403, detail="You can only delete your own services")

    db.delete(service)
    db.commit()
