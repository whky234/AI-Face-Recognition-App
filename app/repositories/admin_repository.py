"""Admin data access."""

from __future__ import annotations

from sqlalchemy import select

from app.models.admin import Admin
from app.repositories.base_repository import BaseRepository


class AdminRepository(BaseRepository):
    def get_by_username(self, username: str) -> Admin | None:
        stmt = select(Admin).where(Admin.username == username)
        return self.session.scalar(stmt)

    def create(self, admin: Admin) -> Admin:
        self.session.add(admin)
        self.session.flush()
        return admin

    def count(self) -> int:
        stmt = select(Admin)
        return len(list(self.session.scalars(stmt).all()))
