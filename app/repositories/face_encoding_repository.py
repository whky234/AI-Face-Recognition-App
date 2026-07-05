"""Face encoding data access."""

from __future__ import annotations

from sqlalchemy import select
from sqlalchemy.orm import Session, joinedload

from app.models.face_encoding import FaceEncoding
from app.models.user import User
from app.repositories.base_repository import BaseRepository


class FaceEncodingRepository(BaseRepository):
    def add_encodings(self, encodings: list[FaceEncoding]) -> None:
        self.session.add_all(encodings)
        self.session.flush()

    def get_by_user(self, user_id: int) -> list[FaceEncoding]:
        stmt = select(FaceEncoding).where(FaceEncoding.user_id == user_id)
        return list(self.session.scalars(stmt).all())

    def get_all_with_users(self) -> list[tuple[User, list[FaceEncoding]]]:
        stmt = select(User).options(joinedload(User.encodings)).order_by(User.id)
        users = list(self.session.scalars(stmt).unique().all())
        return [(u, u.encodings) for u in users if u.encodings]

    def delete_by_user(self, user_id: int) -> None:
        for enc in self.get_by_user(user_id):
            self.session.delete(enc)
