"""Anti-spoofing: blink, head movement, texture, stability."""

from __future__ import annotations

from collections import deque
from dataclasses import dataclass, field

import cv2
import numpy as np
from numpy.typing import NDArray

from app.config.settings import get_settings
from app.utils.image_utils import texture_variance


def _euclidean(p1: tuple[float, float], p2: tuple[float, float]) -> float:
    return float(np.linalg.norm(np.array(p1) - np.array(p2)))


def eye_aspect_ratio(eye: list[tuple[int, int]]) -> float:
    """Eye Aspect Ratio for blink detection (dlib 6-point eye landmarks)."""
    if len(eye) < 6:
        return 0.0
    vertical_1 = _euclidean(eye[1], eye[5])
    vertical_2 = _euclidean(eye[2], eye[4])
    horizontal = _euclidean(eye[0], eye[3])
    if horizontal == 0:
        return 0.0
    return (vertical_1 + vertical_2) / (2.0 * horizontal)


@dataclass
class LivenessState:
    blink_count: int = 0
    head_movement_detected: bool = False
    smile_detected: bool = False
    texture_ok: bool = False
    stable_frames: int = 0
    is_live: bool = False
    message: str = "Initializing liveness check..."


class LivenessDetector:
    """Multi-signal liveness verification over consecutive frames."""

    EAR_THRESHOLD = 0.21
    EAR_CONSEC_FRAMES = 2
    HEAD_MOVE_THRESHOLD = 8.0
    SMILE_RATIO_THRESHOLD = 1.15

    def __init__(self) -> None:
        settings = get_settings()
        self.require_blink = settings.require_blink
        self.require_head_movement = settings.require_head_movement
        self.min_blinks = settings.min_blinks
        self.liveness_frames = settings.liveness_frames
        self.texture_min = settings.texture_variance_min
        self.stability_required = settings.face_stability_frames

        self._ear_history: deque[float] = deque(maxlen=30)
        self._nose_positions: deque[tuple[float, float]] = deque(maxlen=30)
        self._mouth_widths: deque[float] = deque(maxlen=20)
        self._frame_counter = 0
        self._blink_counter = 0
        self._closed_frames = 0

    def reset(self) -> None:
        self._ear_history.clear()
        self._nose_positions.clear()
        self._mouth_widths.clear()
        self._frame_counter = 0
        self._blink_counter = 0
        self._closed_frames = 0

    def _detect_smile(self, landmarks: dict) -> bool:
        mouth = landmarks.get("top_lip", []) + landmarks.get("bottom_lip", [])
        if len(mouth) < 4:
            return False
        left = mouth[0]
        right = mouth[-1]
        width = _euclidean(left, right)
        self._mouth_widths.append(width)
        if len(self._mouth_widths) < 5:
            return False
        avg = sum(self._mouth_widths) / len(self._mouth_widths)
        return width > avg * self.SMILE_RATIO_THRESHOLD

    def process_frame(
        self,
        frame: NDArray[np.uint8],
        landmarks: dict[str, list[tuple[int, int]]] | None,
        face_location: tuple[int, int, int, int] | None,
    ) -> LivenessState:
        state = LivenessState()
        self._frame_counter += 1

        if face_location:
            top, right, bottom, left = face_location
            face_roi = frame[max(0, top):bottom, max(0, left):right]
            if face_roi.size > 0:
                tv = texture_variance(face_roi)
                state.texture_ok = tv >= self.texture_min

        if landmarks:
            left_eye = landmarks.get("left_eye", [])
            right_eye = landmarks.get("right_eye", [])
            if left_eye and right_eye:
                ear = (eye_aspect_ratio(left_eye) + eye_aspect_ratio(right_eye)) / 2.0
                self._ear_history.append(ear)
                if ear < self.EAR_THRESHOLD:
                    self._closed_frames += 1
                else:
                    if self._closed_frames >= self.EAR_CONSEC_FRAMES:
                        self._blink_counter += 1
                    self._closed_frames = 0

            nose = landmarks.get("nose_tip", [])
            if nose:
                center = nose[len(nose) // 2]
                self._nose_positions.append((float(center[0]), float(center[1])))
                if len(self._nose_positions) >= 5:
                    positions = list(self._nose_positions)
                    xs = [p[0] for p in positions]
                    ys = [p[1] for p in positions]
                    movement = max(max(xs) - min(xs), max(ys) - min(ys))
                    state.head_movement_detected = movement >= self.HEAD_MOVE_THRESHOLD

            state.smile_detected = self._detect_smile(landmarks)

        state.blink_count = self._blink_counter
        state.stable_frames = min(self._frame_counter, self.stability_required)

        blink_ok = (not self.require_blink) or (self._blink_counter >= self.min_blinks)
        movement_ok = (not self.require_head_movement) or state.head_movement_detected
        frames_ok = self._frame_counter >= self.liveness_frames
        stability_ok = self._frame_counter >= self.stability_required

        state.is_live = (
            blink_ok
            and movement_ok
            and state.texture_ok
            and frames_ok
            and stability_ok
        )

        if not state.texture_ok:
            state.message = "Possible spoof: low texture (photo/screen?)"
        elif self.require_blink and not blink_ok:
            state.message = f"Blink to verify liveness ({self._blink_counter}/{self.min_blinks})"
        elif self.require_head_movement and not movement_ok:
            state.message = "Move your head slightly"
        elif not frames_ok:
            state.message = f"Hold still... ({self._frame_counter}/{self.liveness_frames})"
        elif state.is_live:
            state.message = "Liveness verified"
        else:
            state.message = "Verifying liveness..."

        return state
