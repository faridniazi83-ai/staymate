"""Small SQLite helpers for StayMate bookings."""

import sqlite3
from pathlib import Path
from typing import Any


DATABASE_PATH = Path(__file__).resolve().parent / "staymate.db"


def init_db() -> None:
    """Create the bookings table when the database is first used."""
    with sqlite3.connect(DATABASE_PATH) as connection:
        connection.execute(
            """
            CREATE TABLE IF NOT EXISTS bookings (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                booking_id TEXT UNIQUE,
                room_name TEXT,
                guest_name TEXT,
                phone TEXT,
                check_in_date TEXT,
                nights INTEGER,
                total_amount INTEGER,
                special_request TEXT,
                created_at TEXT
            )
            """
        )


def insert_booking(
    booking_id: str,
    room_name: str,
    guest_name: str,
    phone: str,
    check_in_date: str,
    nights: int,
    total_amount: int,
    special_request: str | None,
    created_at: str,
) -> None:
    """Save one booking row to SQLite."""
    with sqlite3.connect(DATABASE_PATH) as connection:
        connection.execute(
            """
            INSERT INTO bookings (
                booking_id, room_name, guest_name, phone, check_in_date,
                nights, total_amount, special_request, created_at
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
            """,
            (
                booking_id,
                room_name,
                guest_name,
                phone,
                check_in_date,
                nights,
                total_amount,
                special_request,
                created_at,
            ),
        )


def get_all_bookings() -> list[dict[str, Any]]:
    """Return all bookings as dictionaries, oldest first."""
    with sqlite3.connect(DATABASE_PATH) as connection:
        connection.row_factory = sqlite3.Row
        rows = connection.execute(
            "SELECT * FROM bookings ORDER BY id"
        ).fetchall()
        return [dict(row) for row in rows]
