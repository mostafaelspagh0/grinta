import uuid
from datetime import datetime, timedelta, timezone
from typing import Sequence
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.auth.models import OAuthAccount, PasswordResetToken, RefreshToken, User
from app.auth.verifiers import OAuthClaims
from app.core.security import (
    create_access_token,
    hash_password,
    hash_token,
    new_refresh_token,
    verify_password,
)
from app.config import get_settings


class AuthError(Exception):
    pass


class EmailAlreadyRegistered(AuthError):
    pass


class InvalidCredentials(AuthError):
    pass


class InvalidRefreshToken(AuthError):
    pass


class InvalidResetToken(AuthError):
    pass


class OAuthEmailNotVerified(AuthError):
    pass


async def signup(db: AsyncSession, email: str, password: str, display_name: str) -> User:
    existing = await db.scalar(select(User).where(User.email == email.lower()))
    if existing:
        raise EmailAlreadyRegistered()
    user = User(
        email=email.lower(),
        password_hash=hash_password(password),
        display_name=display_name,
    )
    db.add(user)
    await db.commit()
    await db.refresh(user)
    return user


async def issue_token_pair(db: AsyncSession, user: User) -> tuple[str, str]:
    access = create_access_token(str(user.id))
    raw_refresh = new_refresh_token()
    settings = get_settings()
    db.add(
        RefreshToken(
            user_id=user.id,
            token_hash=hash_token(raw_refresh),
            expires_at=datetime.now(timezone.utc) + timedelta(days=settings.refresh_token_ttl_days),
        )
    )
    await db.commit()
    return access, raw_refresh


async def login(db: AsyncSession, email: str, password: str) -> tuple[User, str, str]:
    user = await db.scalar(select(User).where(User.email == email.lower()))
    if not user or not user.password_hash or not verify_password(password, user.password_hash):
        raise InvalidCredentials()
    access, refresh = await issue_token_pair(db, user)
    return user, access, refresh


async def rotate_refresh(db: AsyncSession, raw_refresh: str) -> tuple[str, str]:
    token_hash = hash_token(raw_refresh)
    row = await db.scalar(select(RefreshToken).where(RefreshToken.token_hash == token_hash))
    now = datetime.now(timezone.utc)
    if not row or row.revoked_at is not None or row.expires_at < now:
        raise InvalidRefreshToken()
    row.revoked_at = now
    user = await db.get(User, row.user_id)
    assert user is not None
    access, new_raw = await issue_token_pair(db, user)
    return access, new_raw


async def revoke_refresh(db: AsyncSession, raw_refresh: str) -> None:
    token_hash = hash_token(raw_refresh)
    row = await db.scalar(select(RefreshToken).where(RefreshToken.token_hash == token_hash))
    if row and row.revoked_at is None:
        row.revoked_at = datetime.now(timezone.utc)
        await db.commit()


async def get_user(db: AsyncSession, user_id: uuid.UUID) -> User | None:
    return await db.get(User, user_id)


async def oauth_login(
    db: AsyncSession, provider: str, claims: OAuthClaims
) -> tuple[User, str, str]:
    acct = await db.scalar(
        select(OAuthAccount).where(
            OAuthAccount.provider == provider,
            OAuthAccount.provider_subject == claims.subject,
        )
    )
    user: User | None = None
    if acct is not None:
        user = await db.get(User, acct.user_id)

    if user is None and claims.email and claims.email_verified:
        user = await db.scalar(select(User).where(User.email == claims.email.lower()))

    if user is None:
        if not claims.email or not claims.email_verified:
            raise OAuthEmailNotVerified()
        user = User(
            email=claims.email.lower(),
            password_hash=None,
            display_name="",
            is_email_verified=True,
        )
        db.add(user)
        await db.flush()

    if acct is None:
        db.add(OAuthAccount(user_id=user.id, provider=provider, provider_subject=claims.subject))

    await db.commit()
    await db.refresh(user)
    access, refresh = await issue_token_pair(db, user)
    return user, access, refresh


async def create_password_reset(db: AsyncSession, email: str) -> str | None:
    user = await db.scalar(select(User).where(User.email == email.lower()))
    if not user:
        return None
    raw = new_refresh_token()
    db.add(
        PasswordResetToken(
            user_id=user.id,
            token_hash=hash_token(raw),
            expires_at=datetime.now(timezone.utc) + timedelta(hours=1),
        )
    )
    await db.commit()
    return raw


async def reset_password(db: AsyncSession, raw_token: str, new_password: str) -> None:
    token_hash = hash_token(raw_token)
    row = await db.scalar(
        select(PasswordResetToken).where(PasswordResetToken.token_hash == token_hash)
    )
    now = datetime.now(timezone.utc)
    if not row or row.used_at is not None or row.expires_at < now:
        raise InvalidResetToken()
    user = await db.get(User, row.user_id)
    assert user is not None
    user.password_hash = hash_password(new_password)
    row.used_at = now
    live: Sequence[RefreshToken] = (
        await db.scalars(
            select(RefreshToken).where(
                RefreshToken.user_id == user.id, RefreshToken.revoked_at.is_(None)
            )
        )
    ).all()
    for t in live:
        t.revoked_at = now
    await db.commit()
