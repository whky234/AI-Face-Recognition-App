"""User data access."""

from __future__ import annotations

from sqlalchemy import func, select
from sqlalchemy.orm import Session, joinedload

from app.models.user import User
from app.repositories.base_repository import BaseRepository


class UserRepository(BaseRepository):
    def get_by_id(self, user_id: int) -> User | None:
        return self.session.get(User, user_id)

    def get_by_employee_id(self, employee_id: str) -> User | None:
        stmt = select(User).where(User.employee_id == employee_id)
        return self.session.scalar(stmt)

    def list_all(self, limit: int = 10000) -> list[User]:
        stmt = select(User).order_by(User.created_at.desc()).limit(limit)
        return list(self.session.scalars(stmt).all())

    def count(self) -> int:
        return int(self.session.scalar(select(func.count()).select_from(User)) or 0)

    def create(self, user: User) -> User:
        self.session.add(user)
        self.session.flush()
        return user

    def delete(self, user: User) -> None:
        self.session.delete(user)

    def get_with_encodings(self, user_id: int) -> User | None:
        stmt = select(User).options(joinedload(User.encodings)).where(User.id == user_id)
        return self.session.scalar(stmt)
