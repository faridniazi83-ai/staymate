"""Pydantic models used by the booking API."""

from pydantic import BaseModel


class BookingCreate(BaseModel):
    room_name: str
    guest_name: str
    phone: str
    check_in_date: str
    nights: int
    total_amount: int
    special_request: str | None = None


class BookingResponse(BaseModel):
    booking_id: str
    message: str
