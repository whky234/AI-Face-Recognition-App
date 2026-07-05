"""Attendance marking business logic."""

from __future__ import annotations

import logging
from datetime import date, datetime
from pathlib import Path

import cv2
import numpy as np
from numpy.typing import NDArray
from sqlalchemy.orm import Session

from app.config.settings import get_settings
from app.models.attendance import Attendance
from app.recognition.face_encoder import FaceEncoder
from app.recognition.face_matcher import FaceMatcher, MatchResult
from app.repositories.attendance_repository import AttendanceRepository
from app.repositories.user_repository import UserRepository
from app.utils.exceptions import DuplicateAttendanceError, FaceMatchError, LivenessError

logger = logging.getLogger(__name__)


class AttendanceService:
    def __init__(self, session: Session) -> None:
        self.session = session
        self.attendance_repo = AttendanceRepository(session)
        self.user_repo = UserRepository(session)
        self.encoder = FaceEncoder()
        self.matcher = FaceMatcher()
        self.settings = get_settings()
        self._known_cache: list[dict] | None = None

    def refresh_cache(self, known_faces: list[dict]) -> None:
        self._known_cache = known_faces

    def get_dashboard_stats(self) -> dict[str, int]:
        today = date.today()
        total_users = self.user_repo.count()
        present_today = self.attendance_repo.get_today_count(today)
        return {
            "total_users": total_users,
            "present_today": present_today,
            "absent_today": max(0, total_users - present_today),
            "attendance_today": present_today,
        }

    def mark_attendance(
        self,
        match: MatchResult,
        frame: NDArray[np.uint8],
        liveness_verified: bool,
    ) -> Attendance:
        if not match.is_match:
            raise FaceMatchError("Face does not match any registered user")
        if not getattr(match, "can_mark", match.confidence >= self.settings.confidence_threshold):
            raise FaceMatchError(
                f"Match confidence {match.confidence:.1%} too low — "
                f"move closer to the camera"
            )
        if not liveness_verified:
            raise LivenessError("Liveness verification failed")

        today = date.today()
        if self.attendance_repo.exists_for_date(match.user_id, today):
            raise DuplicateAttendanceError(f"Attendance already marked for {match.name} today")

        att_dir = self.settings.attendance_dir / today.isoformat()
        att_dir.mkdir(parents=True, exist_ok=True)
        timestamp = datetime.now().strftime("%H%M%S")
        image_path = att_dir / f"{match.employee_id}_{timestamp}.jpg"
        cv2.imwrite(str(image_path), frame)

        record = Attendance(
            user_id=match.user_id,
            attendance_date=today,
            check_in_time=datetime.now(),
            confidence=match.confidence,
            image_path=str(image_path),
        )
        self.attendance_repo.create(record)
        self.session.commit()
        logger.info("Attendance marked: %s (%.1f%%)", match.name, match.confidence * 100)
        return record
