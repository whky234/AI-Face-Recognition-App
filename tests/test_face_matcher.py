"""Unit tests for face matching confidence logic."""

import numpy as np

from app.recognition.face_matcher import FaceMatcher


def test_distance_to_confidence_perfect_match() -> None:
    assert FaceMatcher.distance_to_confidence(0.0, 0.45) == 1.0


def test_distance_to_confidence_degrades() -> None:
    c = FaceMatcher.distance_to_confidence(0.225, 0.45)
    assert abs(c - 0.5) < 0.01


def test_euclidean_distance() -> None:
    a = np.zeros(128)
    b = np.ones(128)
    d = FaceMatcher.euclidean_distance(a, b)
    assert abs(d - np.sqrt(128)) < 0.01
