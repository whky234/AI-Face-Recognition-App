"""Authentication routes."""

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from app.api.schemas import LoginRequest, TokenResponse
from app.api.security import create_access_token, get_db
from app.services.auth_service import AuthService

router = APIRouter(prefix="/auth", tags=["auth"])


@router.post("/login", response_model=TokenResponse)
def login(body: LoginRequest, session: Session = Depends(get_db)) -> TokenResponse:
    try:
        AuthService(session).ensure_default_admin()
        admin = AuthService(session).login(body.username, body.password)
        token = create_access_token(admin.username)
        return TokenResponse(access_token=token, username=admin.username)
    except Exception as exc:
        raise HTTPException(status_code=401, detail=str(getattr(exc, "message", exc))) from exc
