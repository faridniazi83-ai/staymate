"""FastAPI application for creating and listing StayMate bookings."""

import asyncio
import secrets
from datetime import datetime, timezone

from fastapi import FastAPI, status
from fastapi.middleware.cors import CORSMiddleware

from database import get_all_bookings, init_db, insert_booking
from models import BookingCreate, BookingResponse


app = FastAPI(title="StayMate Booking API")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.on_event("startup")
def startup() -> None:
    """Prepare the local database when the API starts."""
    init_db()


@app.get("/health")
def health() -> dict[str, str]:
    return {"status": "ok"}


@app.post(
    "/bookings",
    response_model=BookingResponse,
    status_code=status.HTTP_201_CREATED,
)
async def create_booking(booking: BookingCreate) -> BookingResponse:
    await asyncio.sleep(1)

    now = datetime.now(timezone.utc)
    booking_id = f"SM-{now:%Y%m%d}-{secrets.token_hex(2).upper()}"

    insert_booking(
        booking_id=booking_id,
        room_name=booking.room_name,
        guest_name=booking.guest_name,
        phone=booking.phone,
        check_in_date=booking.check_in_date,
        nights=booking.nights,
        total_amount=booking.total_amount,
        special_request=booking.special_request,
        created_at=now.isoformat(),
    )

    return BookingResponse(
        booking_id=booking_id,
        message="Booking created successfully",
    )


@app.get("/bookings")
def list_bookings() -> list[dict]:
    return get_all_bookings()
