"""Image decode and face processing for REST API."""

from __future__ import annotations

import base64
import logging

import cv2
import numpy as np
from numpy.typing import NDArray

from app.config.settings import get_settings
from app.recognition.face_encoder import FaceEncoder
from app.recognition.face_matcher import FaceMatcher, MatchResult
from app.utils.exceptions import FaceDetectionError
from app.utils.image_utils import laplacian_variance
from app.utils.image_utils import crop_face as crop_face_region

logger = logging.getLogger(__name__)


class FaceApiService:
    """Process uploaded images with dlib / face_recognition."""

    def __init__(self) -> None:
        self.encoder = FaceEncoder()
        self.matcher = FaceMatcher()
        self.settings = get_settings()

    @staticmethod
    def decode_image(data: str | bytes) -> NDArray[np.uint8]:
        if isinstance(data, str):
            payload = data.split(",", 1)[-1] if "," in data else data
            raw = base64.b64decode(payload)
        else:
            raw = data
        arr = np.frombuffer(raw, dtype=np.uint8)
        image = cv2.imdecode(arr, cv2.IMREAD_COLOR)
        if image is None:
            raise FaceDetectionError("Invalid or corrupted image data")
        return image

    def extract_sample(self, image: NDArray[np.uint8]) -> tuple[NDArray[np.float64], NDArray[np.uint8]]:
        encoding, cropped, _ = self.encoder.extract_valid_encoding(image, require_quality=True)
        return encoding, cropped

    def validate_sample(self, image: NDArray[np.uint8]) -> tuple[bool, str]:
        ok, msg = self.encoder.validate_capture(image)
        return ok, msg

    def match_face(
        self,
        image: NDArray[np.uint8],
        known_faces: list[dict],
    ) -> MatchResult | None:
        faces = self.encoder.detect_faces(image)
        if not faces:
            raise FaceDetectionError("No face detected")
        if len(faces) > 1:
            raise FaceDetectionError("Multiple faces detected")
        encoding = self.encoder.encode_face(image, faces[0])
        if encoding is None:
            raise FaceDetectionError("Failed to encode face")
        return self.matcher.match_against_known(encoding, known_faces)

    @staticmethod
    def image_to_base64(image: NDArray[np.uint8]) -> str:
        ok, buffer = cv2.imencode(".jpg", image)
        if not ok:
            raise FaceDetectionError("Failed to encode image")
        return base64.b64encode(buffer.tobytes()).decode("ascii")
