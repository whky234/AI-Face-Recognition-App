"""Central application controller wiring services and session."""

from __future__ import annotations

from contextlib import contextmanager
from typing import Generator

from sqlalchemy.orm import Session

from app.database.session import get_session_factory, init_db
from app.services.attendance_service import AttendanceService
from app.services.auth_service import AuthService
from app.services.report_service import ReportService
from app.services.user_service import UserService


class AppController:
    def __init__(self) -> None:
        init_db()
        self._session_factory = get_session_factory()
        with self.session() as session:
            AuthService(session).ensure_default_admin()

    @contextmanager
    def session(self) -> Generator[Session, None, None]:
        session = self._session_factory()
        try:
            yield session
            session.commit()
        except Exception:
            session.rollback()
            raise
        finally:
            session.close()

    def auth_service(self, session: Session) -> AuthService:
        return AuthService(session)

    def user_service(self, session: Session) -> UserService:
        return UserService(session)

    def attendance_service(self, session: Session) -> AttendanceService:
        return AttendanceService(session)

    def report_service(self, session: Session) -> ReportService:
        return ReportService(session)
