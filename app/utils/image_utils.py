"""Image processing utilities."""

from __future__ import annotations

import cv2
import numpy as np
from numpy.typing import NDArray


def laplacian_variance(image: NDArray[np.uint8], min_side: int = 120) -> float:
    """Laplacian variance; upscales small ROIs so webcam face crops score fairly."""
    gray = cv2.cvtColor(image, cv2.COLOR_BGR2GRAY) if len(image.shape) == 3 else image
    h, w = gray.shape[:2]
    if min(h, w) < min_side and min(h, w) > 0:
        scale = min_side / min(h, w)
        gray = cv2.resize(gray, None, fx=scale, fy=scale, interpolation=cv2.INTER_LINEAR)
    return float(cv2.Laplacian(gray, cv2.CV_64F).var())


def is_blurry(image: NDArray[np.uint8], threshold: float = 40.0) -> bool:
    """Return True if Laplacian variance is below threshold (lower = stricter)."""
    return laplacian_variance(image) < threshold


def brightness_score(image: NDArray[np.uint8]) -> float:
    """Mean brightness 0-255."""
    gray = cv2.cvtColor(image, cv2.COLOR_BGR2GRAY) if len(image.shape) == 3 else image
    return float(np.mean(gray))


def is_well_lit(image: NDArray[np.uint8], min_brightness: float = 60.0, max_brightness: float = 220.0) -> bool:
    score = brightness_score(image)
    return min_brightness <= score <= max_brightness


def texture_variance(image: NDArray[np.uint8]) -> float:
    """Laplacian variance for anti-spoof texture analysis."""
    return laplacian_variance(image)


def crop_face(image: NDArray[np.uint8], top: int, right: int, bottom: int, left: int, padding: int = 20) -> NDArray[np.uint8]:
    """Crop face region with padding."""
    h, w = image.shape[:2]
    top = max(0, top - padding)
    left = max(0, left - padding)
    bottom = min(h, bottom + padding)
    right = min(w, right + padding)
    return image[top:bottom, left:right]
