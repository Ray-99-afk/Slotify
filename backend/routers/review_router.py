"""
Review Router — customers leave reviews after completed bookings.
"""

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from sqlalchemy import func

from database import get_db
from models import User, Shop, Booking, Review
from schemas import ReviewCreate, ReviewResponse
from auth import get_current_user

router = APIRouter(prefix="/api/reviews", tags=["Reviews"])


# ─── Create Review ───────────────────────────────────────────────

@router.post("/", response_model=ReviewResponse, status_code=201)
def create_review(
    data: ReviewCreate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Leave a review for a completed booking. Only the booking's customer can review."""

    if current_user.role != "customer":
        raise HTTPException(status_code=403, detail="Only customers can leave reviews")

    # Validate booking
    booking = db.query(Booking).filter(Booking.id == data.booking_id).first()
    if not booking:
        raise HTTPException(status_code=404, detail="Booking not found")
    if booking.customer_id != current_user.id:
        raise HTTPException(status_code=403, detail="You can only review your own bookings")
    if booking.status != "completed":
        raise HTTPException(status_code=400, detail="You can only review completed bookings")

    # Check if already reviewed
    existing = db.query(Review).filter(Review.booking_id == data.booking_id).first()
    if existing:
        raise HTTPException(status_code=400, detail="You have already reviewed this booking")

    new_review = Review(
        booking_id=data.booking_id,
        shop_id=data.shop_id,
        customer_id=current_user.id,
        rating=data.rating,
        comment=data.comment,
    )
    db.add(new_review)

    # Update shop's average rating and review count
    shop = db.query(Shop).filter(Shop.id == data.shop_id).first()
    if shop:
        avg_rating = (
            db.query(func.avg(Review.rating))
            .filter(Review.shop_id == data.shop_id)
            .scalar()
        )
        review_count = (
            db.query(func.count(Review.id))
            .filter(Review.shop_id == data.shop_id)
            .scalar()
        )
        # +1 because current review isn't committed yet
        shop.rating = round(((avg_rating or 0) * (review_count or 0) + data.rating) / ((review_count or 0) + 1), 1)
        shop.review_count = (review_count or 0) + 1

    db.commit()
    db.refresh(new_review)
    return new_review


# ─── Get Reviews for a Shop ──────────────────────────────────────

@router.get("/shop/{shop_id}", response_model=list[ReviewResponse])
def get_shop_reviews(shop_id: str, db: Session = Depends(get_db)):
    """Get all reviews for a specific shop, newest first."""

    return (
        db.query(Review)
        .filter(Review.shop_id == shop_id)
        .order_by(Review.created_at.desc())
        .all()
    )
