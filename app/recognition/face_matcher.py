"""High-accuracy face matching with confidence scoring."""

from __future__ import annotations

from dataclasses import dataclass

import face_recognition
import numpy as np
from numpy.typing import NDArray

from app.config.settings import get_settings
from app.recognition.encoding_store import bytes_to_encoding


@dataclass(frozen=True)
class MatchResult:
    user_id: int
    employee_id: str
    name: str
    confidence: float
    distance: float
    is_match: bool
    can_mark: bool = False


class FaceMatcher:
    """Compare face encodings with strict threshold and average embedding support."""

    THRESHOLDS = {"strict": 0.40, "high": 0.45, "normal": 0.50}

    def __init__(self, tolerance: float | None = None, strict_mode: bool | None = None) -> None:
        settings = get_settings()
        self.tolerance = tolerance if tolerance is not None else settings.face_match_tolerance
        if strict_mode is None:
            strict_mode = settings.face_strict_mode
        if strict_mode and self.tolerance > self.THRESHOLDS["strict"]:
            self.tolerance = self.THRESHOLDS["strict"]

    @staticmethod
    def euclidean_distance(a: NDArray[np.float64], b: NDArray[np.float64]) -> float:
        return float(np.linalg.norm(a - b))

    @staticmethod
    def distance_to_confidence(distance: float, tolerance: float) -> float:
        """Map face distance to 0-1 confidence (1.0 = identical, 0.0 = at tolerance edge)."""
        if distance <= 0:
            return 1.0
        if distance >= tolerance:
            return 0.0
        return 1.0 - (distance / tolerance)

    def match_against_known(
        self,
        unknown_encoding: NDArray[np.float64],
        known_users: list[dict],
    ) -> MatchResult | None:
        """
        Match unknown encoding against registered users.

        known_users: list of dicts with keys:
            user_id, employee_id, name, encodings (list of bytes)
        """
        best: MatchResult | None = None
        settings = get_settings()

        for entry in known_users:
            raw_encodings = [bytes_to_encoding(e) for e in entry["encodings"]]
            if not raw_encodings:
                continue

            # Compare against every stored sample; use best (minimum) distance
            distances = face_recognition.face_distance(raw_encodings, unknown_encoding)
            min_distance = float(min(distances))
            is_match = min_distance <= self.tolerance
            confidence = self.distance_to_confidence(min_distance, self.tolerance)
            can_mark = is_match and confidence >= settings.confidence_threshold

            if is_match:
                candidate = MatchResult(
                    user_id=entry["user_id"],
                    employee_id=entry["employee_id"],
                    name=entry["name"],
                    confidence=confidence,
                    distance=min_distance,
                    is_match=True,
                    can_mark=can_mark,
                )
                if best is None or candidate.distance < best.distance:
                    best = candidate

        return best
