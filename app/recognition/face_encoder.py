"""Face detection and encoding using dlib / face_recognition."""

from __future__ import annotations

import logging
from typing import Any

import cv2
import face_recognition
import numpy as np
from numpy.typing import NDArray

from app.config.settings import get_settings
from app.utils.exceptions import FaceDetectionError
from app.utils.image_utils import crop_face, is_well_lit, laplacian_variance

logger = logging.getLogger(__name__)


class FaceEncoder:
    """Extract face encodings from images using HOG/CNN detectors."""

    def __init__(self, model: str = "hog") -> None:
        self.model = model  # 'hog' or 'cnn'

    def detect_faces(self, image: NDArray[np.uint8]) -> list[tuple[int, int, int, int]]:
        """Return list of (top, right, bottom, left) face locations."""
        rgb = cv2.cvtColor(image, cv2.COLOR_BGR2RGB)
        locations = face_recognition.face_locations(rgb, model=self.model)
        return locations

    def get_landmarks(self, image: NDArray[np.uint8]) -> list[dict[str, list[tuple[int, int]]]]:
        rgb = cv2.cvtColor(image, cv2.COLOR_BGR2RGB)
        return face_recognition.face_landmarks(rgb)

    def encode_face(
        self,
        image: NDArray[np.uint8],
        location: tuple[int, int, int, int] | None = None,
        num_jitters: int = 1,
    ) -> NDArray[np.float64] | None:
        rgb = cv2.cvtColor(image, cv2.COLOR_BGR2RGB)
        locations = [location] if location else face_recognition.face_locations(rgb, model=self.model)
        if not locations:
            return None
        encodings = face_recognition.face_encodings(rgb, known_face_locations=locations, num_jitters=num_jitters)
        return encodings[0] if encodings else None

    def validate_capture(self, image: NDArray[np.uint8]) -> tuple[bool, str]:
        """Validate lighting, single face, and sharpness on the face region (not full frame)."""
        if not is_well_lit(image):
            return False, "Poor lighting. Adjust position or room lighting."
        faces = self.detect_faces(image)
        if len(faces) == 0:
            return False, "No face detected."
        if len(faces) > 1:
            return False, "Multiple faces detected. Only one person allowed."

        settings = get_settings()
        top, right, bottom, left = faces[0]
        face_roi = crop_face(image, top, right, bottom, left, padding=10)
        sharpness = laplacian_variance(face_roi)
        if sharpness < settings.blur_threshold:
            return (
                False,
                f"Face not sharp enough (score {sharpness:.0f}). "
                "Hold still, move closer, or add light.",
            )
        return True, "OK"

    def extract_valid_encoding(
        self,
        image: NDArray[np.uint8],
        require_quality: bool = True,
    ) -> tuple[NDArray[np.float64], NDArray[np.uint8], tuple[int, int, int, int]]:
        """Validate and return encoding, cropped face image, and location."""
        ok, msg = self.validate_capture(image)
        if require_quality and not ok:
            raise FaceDetectionError(msg)
        faces = self.detect_faces(image)
        if not faces:
            raise FaceDetectionError("No face detected.")
        location = faces[0]
        encoding = self.encode_face(image, location)
        if encoding is None:
            raise FaceDetectionError("Failed to generate face encoding.")
        top, right, bottom, left = location
        cropped = crop_face(image, top, right, bottom, left)
        return encoding, cropped, location
