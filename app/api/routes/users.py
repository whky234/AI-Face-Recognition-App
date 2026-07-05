"""User registration and management routes."""

from __future__ import annotations

import logging

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from app.api.schemas import (
    MessageResponse,
    SampleValidateResponse,
    UserCreateRequest,
    UserListResponse,
    UserResponse,
    UserUpdateRequest,
)
from app.api.security import get_current_admin, get_db
from app.config.settings import get_settings
from app.services.face_api_service import FaceApiService
from app.services.user_service import UserService
from app.utils.exceptions import AppError

logger = logging.getLogger(__name__)
router = APIRouter(prefix="/users", tags=["users"])


def _user_to_response(user) -> UserResponse:
    return UserResponse(
        id=user.id,
        employee_id=user.employee_id,
        name=user.name,
        department=user.department,
        email=user.email,
        phone=user.phone,
        created_at=user.created_at,
    )


@router.get("", response_model=UserListResponse)
def list_users(
    session: Session = Depends(get_db),
    _: str = Depends(get_current_admin),
) -> UserListResponse:
    user_service = UserService(session)
    users = user_service.list_users()
    return UserListResponse(users=[_user_to_response(u) for u in users])


@router.post("/validate-sample", response_model=SampleValidateResponse)
def validate_sample(
    body: dict,
    _: str = Depends(get_current_admin),
) -> SampleValidateResponse:
    image_b64 = body.get("image", "")
    face_api = FaceApiService()
    try:
        image = face_api.decode_image(image_b64)
        ok, msg = face_api.validate_sample(image)
        return SampleValidateResponse(valid=ok, message=msg)
    except AppError as exc:
        return SampleValidateResponse(valid=False, message=exc.message)
    except Exception as exc:
        return SampleValidateResponse(valid=False, message=str(exc))


@router.post("/register", response_model=UserResponse)
def register_user(
    body: UserCreateRequest,
    session: Session = Depends(get_db),
    _: str = Depends(get_current_admin),
) -> UserResponse:
    settings = get_settings()
    if len(body.images) < settings.min_face_samples:
        raise HTTPException(
            status_code=400,
            detail=f"At least {settings.min_face_samples} face samples required",
        )

    face_api = FaceApiService()
    user_service = UserService(session)
    samples = []
    encodings = []

    for idx, img_b64 in enumerate(body.images):
        try:
            image = face_api.decode_image(img_b64)
            encoding, cropped = face_api.extract_sample(image)
            samples.append(cropped)
            encodings.append(encoding)
        except AppError as exc:
            raise HTTPException(
                status_code=400,
                detail=f"Sample {idx + 1} failed: {exc.message}",
            ) from exc

    try:
        user = user_service.register_user(
            employee_id=body.employee_id,
            name=body.name,
            department=body.department,
            email=body.email or "",
            phone=body.phone or "",
            face_samples=samples,
            encodings=encodings,
        )
    except ValueError as exc:
        raise HTTPException(status_code=400, detail=str(exc)) from exc
    except AppError as exc:
        raise HTTPException(status_code=400, detail=exc.message) from exc

    return _user_to_response(user)


@router.put("/{user_id}", response_model=UserResponse)
def update_user(
    user_id: int,
    body: UserUpdateRequest,
    session: Session = Depends(get_db),
    _: str = Depends(get_current_admin),
) -> UserResponse:
    user_service = UserService(session)
    try:
        user = user_service.update_user(
            user_id,
            employee_id=body.employee_id,
            name=body.name,
            department=body.department,
            email=body.email,
            phone=body.phone,
        )
    except ValueError as exc:
        raise HTTPException(status_code=400, detail=str(exc)) from exc
    except AppError as exc:
        raise HTTPException(status_code=400, detail=exc.message) from exc
    return _user_to_response(user)


@router.delete("/{user_id}", response_model=MessageResponse)
def delete_user(
    user_id: int,
    session: Session = Depends(get_db),
    _: str = Depends(get_current_admin),
) -> MessageResponse:
    user_service = UserService(session)
    user = user_service.user_repo.get_by_id(user_id)
    if user is None:
        raise HTTPException(status_code=404, detail="User not found")
    user_service.delete_user(user_id)
    return MessageResponse(message=f"Deleted user {user.name}")
