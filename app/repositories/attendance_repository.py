"""Attendance data access."""

from __future__ import annotations

from datetime import date, datetime, timedelta

from sqlalchemy import func, select
from sqlalchemy.orm import joinedload

from app.models.attendance import Attendance
from app.models.user import User
from app.repositories.base_repository import BaseRepository


class AttendanceRepository(BaseRepository):
    def create(self, attendance: Attendance) -> Attendance:
        self.session.add(attendance)
        self.session.flush()
        return attendance

    def exists_for_date(self, user_id: int, attendance_date: date) -> bool:
        stmt = select(Attendance.id).where(
            Attendance.user_id == user_id,
            Attendance.attendance_date == attendance_date,
        )
        return self.session.scalar(stmt) is not None

    def get_today_count(self, today: date | None = None) -> int:
        today = today or date.today()
        stmt = select(func.count()).select_from(Attendance).where(Attendance.attendance_date == today)
        return int(self.session.scalar(stmt) or 0)

    def list_by_date_range(
        self,
        start: date,
        end: date,
        user_id: int | None = None,
        department: str | None = None,
    ) -> list[Attendance]:
        stmt = (
            select(Attendance)
            .options(joinedload(Attendance.user))
            .where(Attendance.attendance_date >= start, Attendance.attendance_date <= end)
            .order_by(Attendance.attendance_date.desc(), Attendance.check_in_time.desc())
        )
        if user_id is not None:
            stmt = stmt.where(Attendance.user_id == user_id)
        if department:
            stmt = stmt.join(User).where(User.department == department)
        return list(self.session.scalars(stmt).unique().all())

    def get_user_history(self, user_id: int, limit: int = 100) -> list[Attendance]:
        stmt = (
            select(Attendance)
            .where(Attendance.user_id == user_id)
            .order_by(Attendance.attendance_date.desc())
            .limit(limit)
        )
        return list(self.session.scalars(stmt).all())
