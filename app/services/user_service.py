"""User registration and management."""

from __future__ import annotations

import logging
from pathlib import Path

import cv2
import numpy as np
from numpy.typing import NDArray
from sqlalchemy.orm import Session

from app.config.settings import get_settings
from app.models.face_encoding import FaceEncoding
from app.models.user import User
from app.recognition.encoding_store import encoding_to_bytes
from app.recognition.face_encoder import FaceEncoder
from app.repositories.face_encoding_repository import FaceEncodingRepository
from app.repositories.user_repository import UserRepository
from app.utils.exceptions import DuplicateUserError, FaceDetectionError
from app.utils.validators import validate_email, validate_employee_id, validate_name, validate_phone

logger = logging.getLogger(__name__)


class UserService:
    def __init__(self, session: Session) -> None:
        self.session = session
        self.user_repo = UserRepository(session)
        self.encoding_repo = FaceEncodingRepository(session)
        self.encoder = FaceEncoder()
        self.settings = get_settings()

    def register_user(
        self,
        employee_id: str,
        name: str,
        department: str,
        email: str,
        phone: str,
        face_samples: list[NDArray[np.uint8]],
        encodings: list[NDArray[np.float64]],
    ) -> User:
        employee_id = employee_id.strip()
        name = name.strip()
        department = (department or "").strip() or "General"
        email = (email or "").strip()
        phone = (phone or "").strip()

        if not validate_employee_id(employee_id):
            raise ValueError("Invalid employee ID")
        if not validate_name(name):
            raise ValueError("Invalid name")
        if email and not validate_email(email):
            raise ValueError("Invalid email")
        if phone and not validate_phone(phone):
            raise ValueError("Invalid phone")

        if self.user_repo.get_by_employee_id(employee_id):
            raise DuplicateUserError(f"Employee ID '{employee_id}' already registered")

        min_samples = self.settings.min_face_samples
        if len(face_samples) < min_samples or len(encodings) < min_samples:
            raise FaceDetectionError(f"At least {min_samples} valid face samples required")

        user_dir = self.settings.faces_dir / employee_id
        user_dir.mkdir(parents=True, exist_ok=True)

        profile_path = user_dir / "profile.jpg"
        cv2.imwrite(str(profile_path), face_samples[0])

        user = User(
            employee_id=employee_id,
            name=name,
            department=department,
            email=email or None,
            phone=phone or None,
            image_path=str(profile_path),
        )
        self.user_repo.create(user)

        encoding_models = []
        for idx, enc in enumerate(encodings):
            sample_path = user_dir / f"sample_{idx:03d}.jpg"
            if idx < len(face_samples):
                cv2.imwrite(str(sample_path), face_samples[idx])
            encoding_models.append(
                FaceEncoding(user_id=user.id, encoding_data=encoding_to_bytes(enc))
            )
        self.encoding_repo.add_encodings(encoding_models)
        self.session.commit()
        logger.info("Registered user %s (%s)", user.name, user.employee_id)
        return user

    def update_user(
        self,
        user_id: int,
        *,
        employee_id: str | None = None,
        name: str | None = None,
        department: str | None = None,
        email: str | None = None,
        phone: str | None = None,
    ) -> User:
        user = self.user_repo.get_by_id(user_id)
        if user is None:
            raise ValueError("User not found")

        if employee_id is not None:
            employee_id = employee_id.strip()
            if not validate_employee_id(employee_id):
                raise ValueError("Invalid employee ID")
            existing = self.user_repo.get_by_employee_id(employee_id)
            if existing and existing.id != user_id:
                raise DuplicateUserError(f"Employee ID '{employee_id}' already registered")
            user.employee_id = employee_id

        if name is not None:
            name = name.strip()
            if not validate_name(name):
                raise ValueError("Invalid name")
            user.name = name

        if department is not None:
            user.department = department.strip() or "General"

        if email is not None:
            email = email.strip()
            if email and not validate_email(email):
                raise ValueError("Invalid email")
            user.email = email or None

        if phone is not None:
            phone = phone.strip()
            if phone and not validate_phone(phone):
                raise ValueError("Invalid phone")
            user.phone = phone or None

        self.session.commit()
        logger.info("Updated user %s (%s)", user.name, user.employee_id)
        return user

    def list_users(self) -> list[User]:
        return self.user_repo.list_all()

    def delete_user(self, user_id: int) -> None:
        user = self.user_repo.get_by_id(user_id)
        if user is None:
            return
        if user.image_path:
            path = Path(user.image_path)
            if path.parent.exists():
                import shutil
                shutil.rmtree(path.parent, ignore_errors=True)
        self.user_repo.delete(user)
        self.session.commit()

    def get_known_faces_cache(self) -> list[dict]:
        """Build cache for face matcher."""
        result = []
        for user, encodings in self.encoding_repo.get_all_with_users():
            result.append(
                {
                    "user_id": user.id,
                    "employee_id": user.employee_id,
                    "name": user.name,
                    "encodings": [e.encoding_data for e in encodings],
                }
            )
        return result
