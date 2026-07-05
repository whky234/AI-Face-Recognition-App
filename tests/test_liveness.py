from app.anti_spoofing.liveness_detector import eye_aspect_ratio


def test_eye_aspect_ratio_open_eye() -> None:
    eye = [(0, 0), (1, 2), (2, 2), (4, 0), (3, -2), (1, -2)]
    ear = eye_aspect_ratio(eye)
    assert ear > 0
