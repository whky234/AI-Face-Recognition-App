"""Custom application exceptions."""


class AppError(Exception):
    """Base application error."""

    def __init__(self, message: str) -> None:
        self.message = message
        super().__init__(message)


class CameraError(AppError):
    """Webcam or capture failure."""


class FaceDetectionError(AppError):
    """Face not detected or invalid face data."""


class DuplicateUserError(AppError):
    """User with same employee ID already exists."""


class DuplicateAttendanceError(AppError):
    """Attendance already marked for today."""


class AuthenticationError(AppError):
    """Invalid credentials or session."""


class LivenessError(AppError):
    """Anti-spoofing / liveness check failed."""


class FaceMatchError(AppError):
    """Face did not match registered user with required confidence."""
