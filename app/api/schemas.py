"""Pydantic request/response schemas."""

from __future__ import annotations

from datetime import date, datetime
from typing import Literal

from pydantic import BaseModel, Field


class LoginRequest(BaseModel):
    username: str
    password: str


class TokenResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"
    username: str


class UserCreateRequest(BaseModel):
    employee_id: str
    name: str
    department: str = "General"
    email: str | None = None
    phone: str | None = None
    images: list[str] = Field(..., min_length=1, description="Base64 JPEG face samples")


class UserUpdateRequest(BaseModel):
    employee_id: str | None = None
    name: str | None = None
    department: str | None = None
    email: str | None = None
    phone: str | None = None


class UserResponse(BaseModel):
    id: int
    employee_id: str
    name: str
    department: str
    email: str | None = None
    phone: str | None = None
    created_at: datetime


class UserListResponse(BaseModel):
    users: list[UserResponse]


class SampleValidateResponse(BaseModel):
    valid: bool
    message: str


class DashboardStatsResponse(BaseModel):
    total_users: int
    present_today: int
    absent_today: int
    attendance_today: int


class MatchInfo(BaseModel):
    user_id: int
    employee_id: str
    name: str
    confidence: float
    distance: float
    is_match: bool
    can_mark: bool


class AttendanceProcessRequest(BaseModel):
    image: str
    liveness_verified: bool = False


class AttendanceProcessResponse(BaseModel):
    status: Literal["no_face", "unknown", "matched", "marked", "duplicate", "error"]
    message: str
    match: MatchInfo | None = None
    attendance_id: int | None = None


class AttendanceRecordResponse(BaseModel):
    id: int
    user_id: int
    employee_id: str | None = None
    name: str | None = None
    department: str | None = None
    attendance_date: date
    check_in_time: datetime
    confidence: float


class ReportListResponse(BaseModel):
    records: list[AttendanceRecordResponse]


class SettingsResponse(BaseModel):
    tolerance: float
    confidence: float
    strict_mode: bool
    min_face_samples: int


class MessageResponse(BaseModel):
    message: str
