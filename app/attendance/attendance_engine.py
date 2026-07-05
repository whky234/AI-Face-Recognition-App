"""Real-time attendance processing engine."""

from __future__ import annotations

import logging
from dataclasses import dataclass
from typing import Callable

import cv2
import numpy as np
from numpy.typing import NDArray

from app.anti_spoofing.liveness_detector import LivenessDetector, LivenessState
from app.config.settings import get_settings
from app.recognition.face_encoder import FaceEncoder
from app.recognition.face_matcher import FaceMatcher, MatchResult
from app.services.attendance_service import AttendanceService

logger = logging.getLogger(__name__)


@dataclass
class FrameResult:
    annotated_frame: NDArray[np.uint8]
    match: MatchResult | None
    liveness: LivenessState | None
    status_message: str
    fps: float


class AttendanceEngine:
    """Process webcam frames for face match + liveness + attendance."""

    def __init__(
        self,
        attendance_service: AttendanceService,
        known_faces: list[dict],
        on_attendance_marked: Callable[[MatchResult], None] | None = None,
    ) -> None:
        self.attendance_service = attendance_service
        self.known_faces = known_faces
        self.on_marked = on_attendance_marked
        self.encoder = FaceEncoder()
        self.matcher = FaceMatcher()
        self.liveness = LivenessDetector()
        self.settings = get_settings()
        self._frame_index = 0
        self._stable_match: MatchResult | None = None
        self._stable_count = 0
        self._marked_user_ids: set[int] = set()

    def update_known_faces(self, known_faces: list[dict]) -> None:
        self.known_faces = known_faces

    def process_frame(self, frame: NDArray[np.uint8], fps: float = 0.0) -> FrameResult:
        self._frame_index += 1
        display = frame.copy()
        match: MatchResult | None = None
        liveness_state: LivenessState | None = None
        status = "Looking for face..."

        if self._frame_index % (self.settings.frame_skip + 1) != 0:
            cv2.putText(display, f"FPS: {fps:.1f}", (10, 30), cv2.FONT_HERSHEY_SIMPLEX, 0.7, (0, 255, 0), 2)
            return FrameResult(display, None, None, status, fps)

        rgb_frame = frame
        faces = self.encoder.detect_faces(rgb_frame)

        if len(faces) == 0:
            self.liveness.reset()
            self._stable_match = None
            self._stable_count = 0
            status = "No face detected"
        elif len(faces) > 1:
            status = "Multiple faces - only one person allowed"
            for loc in faces:
                self._draw_box(display, loc, (0, 0, 255), "Multiple faces")
        else:
            location = faces[0]
            landmarks_list = self.encoder.get_landmarks(rgb_frame)
            landmarks = landmarks_list[0] if landmarks_list else None
            liveness_state = self.liveness.process_frame(frame, landmarks, location)

            encoding = self.encoder.encode_face(rgb_frame, location)
            if encoding is not None and self.known_faces:
                match = self.matcher.match_against_known(encoding, self.known_faces)

            if match and match.is_match:
                if match.can_mark:
                    color = (0, 255, 0)
                    label = f"{match.name} ({match.confidence * 100:.0f}%)"
                else:
                    color = (0, 200, 255)
                    label = f"{match.name} ({match.confidence * 100:.0f}%)"
                    status = f"Recognized — move closer / improve lighting ({match.confidence * 100:.0f}%)"

                if match.can_mark and liveness_state and liveness_state.is_live:
                    self._stable_count += 1
                    self._stable_match = match
                    status = "Verifying... hold still"
                    if self._stable_count >= self.settings.face_stability_frames:
                        if match.user_id not in self._marked_user_ids:
                            try:
                                self.attendance_service.mark_attendance(
                                    match, frame, liveness_verified=True
                                )
                                self._marked_user_ids.add(match.user_id)
                                status = f"Attendance marked: {match.name}"
                                if self.on_marked:
                                    self.on_marked(match)
                            except Exception as exc:
                                status = str(exc.message if hasattr(exc, "message") else exc)
                        else:
                            status = f"Already marked: {match.name}"
                elif match.can_mark:
                    self._stable_count = 0
                    status = liveness_state.message if liveness_state else "Liveness check..."
                self._draw_box(display, location, color, label)
            else:
                self._stable_count = 0
                color = (0, 165, 255)
                label = "Unknown"
                status = "Unknown face — register first or adjust position"
                self._draw_box(display, location, color, label)

        cv2.putText(display, status, (10, 60), cv2.FONT_HERSHEY_SIMPLEX, 0.6, (255, 255, 255), 2)
        cv2.putText(display, f"FPS: {fps:.1f}", (10, 30), cv2.FONT_HERSHEY_SIMPLEX, 0.7, (0, 255, 0), 2)
        if liveness_state:
            cv2.putText(
                display,
                liveness_state.message[:60],
                (10, display.shape[0] - 20),
                cv2.FONT_HERSHEY_SIMPLEX,
                0.5,
                (200, 200, 200),
                1,
            )
        return FrameResult(display, match, liveness_state, status, fps)

    @staticmethod
    def _draw_box(
        frame: NDArray[np.uint8],
        location: tuple[int, int, int, int],
        color: tuple[int, int, int],
        label: str,
    ) -> None:
        top, right, bottom, left = location
        cv2.rectangle(frame, (left, top), (right, bottom), color, 2)
        cv2.rectangle(frame, (left, bottom - 25), (right, bottom), color, cv2.FILLED)
        cv2.putText(frame, label, (left + 6, bottom - 6), cv2.FONT_HERSHEY_SIMPLEX, 0.5, (0, 0, 0), 1)
