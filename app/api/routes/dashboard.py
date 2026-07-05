"""Dashboard routes."""

from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from app.api.schemas import DashboardStatsResponse
from app.api.security import get_current_admin, get_db
from app.services.attendance_service import AttendanceService

router = APIRouter(prefix="/dashboard", tags=["dashboard"])


@router.get("/stats", response_model=DashboardStatsResponse)
def dashboard_stats(
    session: Session = Depends(get_db),
    _: str = Depends(get_current_admin),
) -> DashboardStatsResponse:
    stats = AttendanceService(session).get_dashboard_stats()
    return DashboardStatsResponse(**stats)
