"""Attendance routes."""

from __future__ import annotations

import logging

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from app.api.schemas import AttendanceProcessRequest, AttendanceProcessResponse, MatchInfo
from app.api.security import get_current_admin, get_db
from app.recognition.face_matcher import MatchResult
from app.services.attendance_service import AttendanceService
from app.services.face_api_service import FaceApiService
from app.services.user_service import UserService
from app.utils.exceptions import AppError, DuplicateAttendanceError, FaceDetectionError, FaceMatchError

logger = logging.getLogger(__name__)
router = APIRouter(prefix="/attendance", tags=["attendance"])


def _match_to_schema(match: MatchResult) -> MatchInfo:
    return MatchInfo(
        user_id=match.user_id,
        employee_id=match.employee_id,
        name=match.name,
        confidence=match.confidence,
        distance=match.distance,
        is_match=match.is_match,
        can_mark=getattr(match, "can_mark", match.confidence >= 0.5),
    )


@router.post("/process", response_model=AttendanceProcessResponse)
def process_attendance(
    body: AttendanceProcessRequest,
    session: Session = Depends(get_db),
    _: str = Depends(get_current_admin),
) -> AttendanceProcessResponse:
    logger.info("Attendance /process (liveness=%s)", body.liveness_verified)
    face_api = FaceApiService()
    user_service = UserService(session)
    attendance_service = AttendanceService(session)
    match_info: MatchInfo | None = None

    try:
        image = face_api.decode_image(body.image)
        known = user_service.get_known_faces_cache()
        if not known:
            return AttendanceProcessResponse(
                status="error",
                message="No registered users. Register first.",
            )

        match = face_api.match_face(image, known)
        if match is None or not match.is_match:
            return AttendanceProcessResponse(
                status="unknown",
                message="Unknown face — register first or adjust position",
            )

        match_info = _match_to_schema(match)
        if not match.can_mark:
            return AttendanceProcessResponse(
                status="matched",
                message=f"Recognized {match.name} — move closer ({match.confidence:.0%})",
                match=match_info,
            )

        if not body.liveness_verified:
            return AttendanceProcessResponse(
                status="matched",
                message="Face matched — complete liveness check",
                match=match_info,
            )

        record = attendance_service.mark_attendance(
            match, image, liveness_verified=True
        )
        return AttendanceProcessResponse(
            status="marked",
            message=f"Attendance marked for {match.name}",
            match=match_info,
            attendance_id=record.id,
        )
    except DuplicateAttendanceError as exc:
        return AttendanceProcessResponse(
            status="duplicate",
            message=exc.message,
            match=match_info,
        )
    except FaceDetectionError as exc:
        return AttendanceProcessResponse(status="no_face", message=exc.message)
    except (FaceMatchError, AppError) as exc:
        return AttendanceProcessResponse(status="error", message=getattr(exc, "message", str(exc)))
    except Exception as exc:
        logger.exception("Attendance process failed")
        raise HTTPException(status_code=500, detail=str(exc)) from exc
