"""Reports routes."""

from __future__ import annotations

from datetime import datetime

from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session

from app.api.schemas import AttendanceRecordResponse, ReportListResponse
from app.api.security import get_current_admin, get_db
from app.services.report_service import ReportService

router = APIRouter(prefix="/reports", tags=["reports"])


def _to_record(row: dict) -> AttendanceRecordResponse:
    d = datetime.strptime(row["Date"], "%Y-%m-%d").date()
    time_str = row["Time"]
    check_in = datetime.combine(
        d,
        datetime.strptime(time_str, "%H:%M:%S").time(),
    )
    conf_str = row["Confidence"].replace("%", "")
    return AttendanceRecordResponse(
        id=int(row["id"]),
        user_id=int(row["user_id"]),
        employee_id=row.get("Employee ID"),
        name=row.get("Name"),
        department=row.get("Department"),
        attendance_date=d,
        check_in_time=check_in,
        confidence=float(conf_str) / 100.0,
    )


@router.get("", response_model=ReportListResponse)
def get_reports(
    report_type: str = Query("daily", pattern="^(daily|weekly|monthly)$"),
    session: Session = Depends(get_db),
    _: str = Depends(get_current_admin),
) -> ReportListResponse:
    service = ReportService(session)
    if report_type == "daily":
        rows = service.daily_report()
    elif report_type == "weekly":
        rows = service.weekly_report()
    else:
        rows = service.monthly_report()
    return ReportListResponse(records=[_to_record(r) for r in rows])
