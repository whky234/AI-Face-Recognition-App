"""Application configuration loaded from environment variables."""

from __future__ import annotations

import os
from dataclasses import dataclass, field
from functools import lru_cache
from pathlib import Path

from dotenv import load_dotenv

PROJECT_ROOT = Path(__file__).resolve().parents[2]
load_dotenv(PROJECT_ROOT / ".env")


def _bool(value: str | None, default: bool = False) -> bool:
    if value is None:
        return default
    return value.strip().lower() in {"1", "true", "yes", "on"}


def _float(value: str | None, default: float) -> float:
    try:
        return float(value) if value is not None else default
    except (TypeError, ValueError):
        return default


def _int(value: str | None, default: int) -> int:
    try:
        return int(value) if value is not None else default
    except (TypeError, ValueError):
        return default


@dataclass(frozen=True)
class Settings:
    """Centralized application settings."""

    app_name: str = "FaceMatch Attendance System"
    app_env: str = "development"
    debug: bool = False
    project_root: Path = field(default_factory=lambda: PROJECT_ROOT)

    database_url: str = "sqlite:///data/attendance.db"

    secret_key: str = "change-me"
    admin_username: str = "admin"
    admin_password: str = "admin123"

    face_match_tolerance: float = 0.45
    face_strict_mode: bool = True
    min_face_samples: int = 10
    face_stability_frames: int = 5
    confidence_threshold: float = 0.85
    blur_threshold: float = 40.0

    require_blink: bool = True
    require_head_movement: bool = True
    min_blinks: int = 1
    liveness_frames: int = 15
    texture_variance_min: float = 50.0

    camera_index: int = 0
    frame_skip: int = 2
    target_fps: int = 30

    faces_dir: Path = field(default_factory=lambda: PROJECT_ROOT / "data" / "faces")
    attendance_dir: Path = field(default_factory=lambda: PROJECT_ROOT / "data" / "attendance")
    exports_dir: Path = field(default_factory=lambda: PROJECT_ROOT / "data" / "exports")
    logs_dir: Path = field(default_factory=lambda: PROJECT_ROOT / "logs")

    log_level: str = "INFO"

    @property
    def database_path(self) -> Path:
        url = self.database_url.replace("sqlite:///", "")
        path = Path(url)
        if not path.is_absolute():
            path = self.project_root / path
        return path


def reload_settings() -> Settings:
    """Clear settings cache after environment changes."""
    get_settings.cache_clear()
    return get_settings()


@lru_cache
def get_settings() -> Settings:
    """Return cached settings instance."""
    root = PROJECT_ROOT
    return Settings(
        app_name=os.getenv("APP_NAME", "FaceMatch Attendance System"),
        app_env=os.getenv("APP_ENV", "development"),
        debug=_bool(os.getenv("DEBUG"), False),
        project_root=root,
        database_url=os.getenv("DATABASE_URL", "sqlite:///data/attendance.db"),
        secret_key=os.getenv("SECRET_KEY", "change-me"),
        admin_username=os.getenv("ADMIN_USERNAME", "admin"),
        admin_password=os.getenv("ADMIN_PASSWORD", "admin123"),
        face_match_tolerance=_float(os.getenv("FACE_MATCH_TOLERANCE"), 0.45),
        face_strict_mode=_bool(os.getenv("FACE_STRICT_MODE"), True),
        min_face_samples=_int(os.getenv("MIN_FACE_SAMPLES"), 10),
        face_stability_frames=_int(os.getenv("FACE_STABILITY_FRAMES"), 5),
        confidence_threshold=_float(os.getenv("CONFIDENCE_THRESHOLD"), 0.50),
        blur_threshold=_float(os.getenv("BLUR_THRESHOLD"), 40.0),
        require_blink=_bool(os.getenv("REQUIRE_BLINK"), True),
        require_head_movement=_bool(os.getenv("REQUIRE_HEAD_MOVEMENT"), True),
        min_blinks=_int(os.getenv("MIN_BLINKS"), 1),
        liveness_frames=_int(os.getenv("LIVENESS_FRAMES"), 15),
        texture_variance_min=_float(os.getenv("TEXTURE_VARIANCE_MIN"), 50.0),
        camera_index=_int(os.getenv("CAMERA_INDEX"), 0),
        frame_skip=_int(os.getenv("FRAME_SKIP"), 2),
        target_fps=_int(os.getenv("TARGET_FPS"), 30),
        faces_dir=root / os.getenv("FACES_DIR", "data/faces"),
        attendance_dir=root / os.getenv("ATTENDANCE_DIR", "data/attendance"),
        exports_dir=root / os.getenv("EXPORTS_DIR", "data/exports"),
        logs_dir=root / os.getenv("LOGS_DIR", "logs"),
        log_level=os.getenv("LOG_LEVEL", "INFO"),
    )


def ensure_directories() -> None:
    """Create required data directories."""
    settings = get_settings()
    for path in (
        settings.faces_dir,
        settings.attendance_dir,
        settings.exports_dir,
        settings.logs_dir,
        settings.database_path.parent,
    ):
        path.mkdir(parents=True, exist_ok=True)
