"""Attendance reports and export."""

from __future__ import annotations

import logging
from datetime import date, timedelta
from pathlib import Path

import pandas as pd
from sqlalchemy.orm import Session

from app.config.settings import get_settings
from app.repositories.attendance_repository import AttendanceRepository
from app.repositories.user_repository import UserRepository

logger = logging.getLogger(__name__)


class ReportService:
    def __init__(self, session: Session) -> None:
        self.attendance_repo = AttendanceRepository(session)
        self.user_repo = UserRepository(session)
        self.settings = get_settings()

    def _records_to_rows(self, records: list) -> list[dict]:
        rows = []
        for r in records:
            user = r.user
            rows.append(
                {
                    "id": r.id,
                    "user_id": r.user_id,
                    "Date": r.attendance_date.isoformat(),
                    "Time": r.check_in_time.strftime("%H:%M:%S") if r.check_in_time else "",
                    "Employee ID": user.employee_id if user else "",
                    "Name": user.name if user else "",
                    "Department": user.department if user else "",
                    "Confidence": f"{r.confidence * 100:.1f}%",
                    "Image": r.image_path or "",
                }
            )
        return rows

    def daily_report(self, report_date: date | None = None) -> list[dict]:
        report_date = report_date or date.today()
        records = self.attendance_repo.list_by_date_range(report_date, report_date)
        return self._records_to_rows(records)

    def weekly_report(self, end_date: date | None = None) -> list[dict]:
        end_date = end_date or date.today()
        start = end_date - timedelta(days=6)
        records = self.attendance_repo.list_by_date_range(start, end_date)
        return self._records_to_rows(records)

    def monthly_report(self, year: int | None = None, month: int | None = None) -> list[dict]:
        today = date.today()
        year = year or today.year
        month = month or today.month
        start = date(year, month, 1)
        if month == 12:
            end = date(year + 1, 1, 1) - timedelta(days=1)
        else:
            end = date(year, month + 1, 1) - timedelta(days=1)
        records = self.attendance_repo.list_by_date_range(start, end)
        return self._records_to_rows(records)

    def user_history(self, user_id: int) -> list[dict]:
        records = self.attendance_repo.get_user_history(user_id)
        return self._records_to_rows(records)

    def export_csv(self, rows: list[dict], filename: str, dest: Path | None = None) -> Path:
        path = dest or (self.settings.exports_dir / filename)
        path.parent.mkdir(parents=True, exist_ok=True)
        pd.DataFrame(rows).to_csv(path, index=False)
        logger.info("Exported CSV: %s", path)
        return path

    def export_excel(self, rows: list[dict], filename: str, dest: Path | None = None) -> Path:
        path = dest or (self.settings.exports_dir / filename)
        path.parent.mkdir(parents=True, exist_ok=True)
        pd.DataFrame(rows).to_excel(path, index=False, engine="openpyxl")
        logger.info("Exported Excel: %s", path)
        return path
