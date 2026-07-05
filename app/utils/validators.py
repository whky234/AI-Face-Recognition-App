"""Input validation helpers."""

from __future__ import annotations

import re


EMAIL_PATTERN = re.compile(r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$")
PHONE_PATTERN = re.compile(r"^\+?[\d\s\-()]{7,20}$")


def validate_email(email: str) -> bool:
    return bool(EMAIL_PATTERN.match(email.strip()))


def validate_phone(phone: str) -> bool:
    return bool(PHONE_PATTERN.match(phone.strip()))


def validate_employee_id(employee_id: str) -> bool:
    cleaned = employee_id.strip()
    if not (2 <= len(cleaned) <= 50):
        return False
    allowed = cleaned.replace("_", "").replace("-", "")
    return allowed.isalnum()


def validate_name(name: str) -> bool:
    return 2 <= len(name.strip()) <= 100
