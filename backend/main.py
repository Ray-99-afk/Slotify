"""
Slotify Backend — FastAPI Application Entry Point

Run with:
    cd backend
    pip install -r requirements.txt
    uvicorn main:app --reload

Then open http://localhost:8000/docs for the interactive API documentation.
"""

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from database import engine, Base
from models import User, Shop, Service, Staff, Booking, Review, PlatformSettings

# Import all routers
from routers import auth_router
from routers import shop_router
from routers import service_router
from routers import staff_router
from routers import booking_router
from routers import review_router
from routers import admin_router

# ─── Create all database tables on startup ────────────────────────
Base.metadata.create_all(bind=engine)

# ─── Initialize FastAPI app ──────────────────────────────────────

app = FastAPI(
    title="Slotify API",
    description="Backend API for the Slotify appointment booking platform",
    version="1.0.0",
)

# ─── CORS Middleware ─────────────────────────────────────────────
# This allows the Flutter app (running on a different port/device)
# to communicate with this API server.

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # In production, restrict this to your app's domain
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# ─── Register all routers ────────────────────────────────────────

app.include_router(auth_router.router)
app.include_router(shop_router.router)
app.include_router(service_router.router)
app.include_router(staff_router.router)
app.include_router(booking_router.router)
app.include_router(review_router.router)
app.include_router(admin_router.router)


# ─── Root endpoint (health check) ────────────────────────────────

@app.get("/")
def root():
    return {
        "app": "Slotify API",
        "status": "running",
        "docs": "Visit /docs for interactive API documentation",
    }
