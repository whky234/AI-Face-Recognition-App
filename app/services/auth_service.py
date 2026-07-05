"""Admin authentication service."""

from __future__ import annotations

import logging

import bcrypt
from sqlalchemy.orm import Session

from app.config.settings import get_settings
from app.models.admin import Admin
from app.repositories.admin_repository import AdminRepository
from app.utils.exceptions import AuthenticationError

logger = logging.getLogger(__name__)


class AuthService:
    def __init__(self, session: Session) -> None:
        self.repo = AdminRepository(session)
        self.session = session

    @staticmethod
    def hash_password(password: str) -> str:
        return bcrypt.hashpw(password.encode("utf-8"), bcrypt.gensalt()).decode("utf-8")

    @staticmethod
    def verify_password(password: str, password_hash: str) -> bool:
        return bcrypt.checkpw(password.encode("utf-8"), password_hash.encode("utf-8"))

    def ensure_default_admin(self) -> None:
        settings = get_settings()
        if self.repo.count() == 0:
            if not settings.admin_username or not settings.admin_password:
                raise ValueError(
                    "ADMIN_USERNAME and ADMIN_PASSWORD must be set in .env before first run"
                )
            admin = Admin(
                username=settings.admin_username,
                password_hash=self.hash_password(settings.admin_password),
            )
            self.repo.create(admin)
            self.session.commit()
            logger.info("Default admin account created: %s", settings.admin_username)

    def login(self, username: str, password: str) -> Admin:
        admin = self.repo.get_by_username(username.strip())
        if admin is None or not self.verify_password(password, admin.password_hash):
            raise AuthenticationError("Invalid username or password")
        return admin
