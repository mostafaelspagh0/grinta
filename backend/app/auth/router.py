from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.ext.asyncio import AsyncSession

from app.auth import schemas, service
from app.auth.models import User
from app.auth.verifiers import TokenInvalid, Verifier
from app.auth.verifiers.apple import AppleVerifier
from app.auth.verifiers.google import GoogleVerifier
from app.db import get_db
from app.deps import current_user

router = APIRouter(prefix="/auth", tags=["auth"])

_google_verifier: Verifier = GoogleVerifier()
_apple_verifier: Verifier = AppleVerifier()


def get_google_verifier() -> Verifier:
    return _google_verifier


def get_apple_verifier() -> Verifier:
    return _apple_verifier


@router.post("/signup", response_model=schemas.TokenPair, status_code=201)
async def signup(body: schemas.SignupRequest, db: AsyncSession = Depends(get_db)):
    try:
        user = await service.signup(db, body.email, body.password, body.display_name)
    except service.EmailAlreadyRegistered:
        raise HTTPException(status.HTTP_409_CONFLICT, "email already registered")
    access, refresh = await service.issue_token_pair(db, user)
    return schemas.TokenPair(access_token=access, refresh_token=refresh)


@router.post("/login", response_model=schemas.TokenPair)
async def login(body: schemas.LoginRequest, db: AsyncSession = Depends(get_db)):
    try:
        _, access, refresh = await service.login(db, body.email, body.password)
    except service.InvalidCredentials:
        raise HTTPException(status.HTTP_401_UNAUTHORIZED, "invalid credentials")
    return schemas.TokenPair(access_token=access, refresh_token=refresh)


@router.post("/refresh", response_model=schemas.TokenPair)
async def refresh(body: schemas.RefreshRequest, db: AsyncSession = Depends(get_db)):
    try:
        access, new_refresh = await service.rotate_refresh(db, body.refresh_token)
    except service.InvalidRefreshToken:
        raise HTTPException(status.HTTP_401_UNAUTHORIZED, "invalid refresh token")
    return schemas.TokenPair(access_token=access, refresh_token=new_refresh)


@router.post("/logout", status_code=204)
async def logout(body: schemas.LogoutRequest, db: AsyncSession = Depends(get_db)):
    await service.revoke_refresh(db, body.refresh_token)
    return None


@router.get("/me", response_model=schemas.UserOut)
async def me(user: User = Depends(current_user)):
    return user


@router.post("/password/forgot", response_model=schemas.ForgotPasswordResponse)
async def forgot_password(body: schemas.ForgotPasswordRequest, db: AsyncSession = Depends(get_db)):
    raw = await service.create_password_reset(db, body.email)
    return schemas.ForgotPasswordResponse(debug_reset_token=raw or "")


@router.post("/oauth/google", response_model=schemas.TokenPair)
async def oauth_google(
    body: schemas.OAuthLoginRequest,
    db: AsyncSession = Depends(get_db),
    verifier: Verifier = Depends(get_google_verifier),
):
    try:
        claims = await verifier.verify(body.id_token)
    except TokenInvalid:
        raise HTTPException(status.HTTP_401_UNAUTHORIZED, "invalid google id token")
    try:
        _, access, refresh = await service.oauth_login(db, "google", claims)
    except service.OAuthEmailNotVerified:
        raise HTTPException(status.HTTP_400_BAD_REQUEST, "email not verified by provider")
    return schemas.TokenPair(access_token=access, refresh_token=refresh)


@router.post("/oauth/apple", response_model=schemas.TokenPair)
async def oauth_apple(
    body: schemas.OAuthLoginRequest,
    db: AsyncSession = Depends(get_db),
    verifier: Verifier = Depends(get_apple_verifier),
):
    try:
        claims = await verifier.verify(body.id_token)
    except TokenInvalid:
        raise HTTPException(status.HTTP_401_UNAUTHORIZED, "invalid apple id token")
    try:
        _, access, refresh = await service.oauth_login(db, "apple", claims)
    except service.OAuthEmailNotVerified:
        raise HTTPException(status.HTTP_400_BAD_REQUEST, "email not verified by provider")
    return schemas.TokenPair(access_token=access, refresh_token=refresh)


@router.post("/password/reset", status_code=204)
async def reset_password(body: schemas.ResetPasswordRequest, db: AsyncSession = Depends(get_db)):
    try:
        await service.reset_password(db, body.token, body.new_password)
    except service.InvalidResetToken:
        raise HTTPException(status.HTTP_400_BAD_REQUEST, "invalid or expired reset token")
    return None
