# GritFlow Backend — Plan 1: Scaffold + Email/Password Auth

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Stand up a FastAPI backend in `grit/backend/` with PostgreSQL, async SQLAlchemy, Alembic, and a working email/password auth system (`signup`, `login`, `refresh`, `logout`, `me`, password reset stub) — fully tested.

**Architecture:** FastAPI app factory pattern, async SQLAlchemy 2.0 + asyncpg, Alembic migrations, Argon2id password hashes, JWT access (15 min) + rotated refresh tokens (30 days, hashed in DB for revocation). Tests run against a real Postgres via testcontainers.

**Tech Stack:** Python 3.12, FastAPI, Uvicorn, SQLAlchemy 2.0 async, asyncpg, Alembic, pydantic-settings, argon2-cffi, python-jose, pytest, pytest-asyncio, httpx, testcontainers-postgres.

**Spec reference:** `docs/superpowers/specs/2026-05-04-gritflow-backend-design.md` (sections 2, 3, 4 (User/OAuthAccount/DeviceToken), 7).

---

## File Structure

```
grit/backend/
├── pyproject.toml
├── docker-compose.yml
├── alembic.ini
├── .env.example
├── alembic/
│   ├── env.py
│   ├── script.py.mako
│   └── versions/
├── app/
│   ├── __init__.py
│   ├── main.py                # FastAPI factory + health
│   ├── config.py              # pydantic-settings
│   ├── db.py                  # async engine + session
│   ├── deps.py                # current_user, get_db
│   ├── core/
│   │   ├── __init__.py
│   │   ├── security.py        # password hashing + JWT
│   │   └── errors.py          # exception handlers
│   └── auth/
│       ├── __init__.py
│       ├── models.py          # User, RefreshToken, PasswordResetToken
│       ├── schemas.py         # Pydantic request/response
│       ├── service.py         # business logic
│       └── router.py          # endpoints
└── tests/
    ├── __init__.py
    ├── conftest.py            # postgres testcontainer + httpx client
    ├── test_health.py
    ├── test_security.py
    └── auth/
        ├── __init__.py
        ├── test_signup.py
        ├── test_login.py
        ├── test_refresh.py
        ├── test_me.py
        └── test_password_reset.py
```

---

## Task 1: Repo scaffold

**Files:**
- Create: `grit/backend/pyproject.toml`
- Create: `grit/backend/.env.example`
- Create: `grit/backend/.gitignore`
- Create: `grit/backend/docker-compose.yml`
- Create: `grit/backend/app/__init__.py` (empty)

- [ ] **Step 1: Create `pyproject.toml`**

```toml
[project]
name = "gritflow-backend"
version = "0.1.0"
requires-python = ">=3.12"
dependencies = [
  "fastapi>=0.115",
  "uvicorn[standard]>=0.32",
  "sqlalchemy[asyncio]>=2.0.36",
  "asyncpg>=0.29",
  "alembic>=1.13",
  "pydantic>=2.9",
  "pydantic-settings>=2.6",
  "python-jose[cryptography]>=3.3",
  "argon2-cffi>=23.1",
  "python-multipart>=0.0.12",
  "email-validator>=2.2",
]

[project.optional-dependencies]
dev = [
  "pytest>=8.3",
  "pytest-asyncio>=0.24",
  "httpx>=0.27",
  "testcontainers[postgres]>=4.8",
  "ruff>=0.7",
  "black>=24.10",
  "mypy>=1.13",
]

[tool.pytest.ini_options]
asyncio_mode = "auto"
testpaths = ["tests"]

[tool.ruff]
line-length = 100
target-version = "py312"

[tool.black]
line-length = 100
target-version = ["py312"]
```

- [ ] **Step 2: Create `.env.example`**

```
DATABASE_URL=postgresql+asyncpg://grit:grit@localhost:5433/grit
JWT_SECRET=change-me-to-a-real-secret-at-least-32-bytes-long
JWT_ALGORITHM=HS256
ACCESS_TOKEN_TTL_MINUTES=15
REFRESH_TOKEN_TTL_DAYS=30
ENV=development
```

- [ ] **Step 3: Create `.gitignore`**

```
.venv/
__pycache__/
*.pyc
.env
.pytest_cache/
.mypy_cache/
.ruff_cache/
```

- [ ] **Step 4: Create `docker-compose.yml`**

```yaml
services:
  postgres:
    image: postgres:16-alpine
    environment:
      POSTGRES_USER: grit
      POSTGRES_PASSWORD: grit
      POSTGRES_DB: grit
    ports:
      - "5433:5432"
    volumes:
      - grit_pgdata:/var/lib/postgresql/data
volumes:
  grit_pgdata:
```

- [ ] **Step 5: Create empty `app/__init__.py`**

```python
```

- [ ] **Step 6: Install + verify**

```bash
cd grit/backend
python3.12 -m venv .venv
.venv/bin/pip install -e ".[dev]"
docker compose up -d
```

Expected: container `backend-postgres-1` running, `pip` install succeeds.

- [ ] **Step 7: Commit**

```bash
git add backend/pyproject.toml backend/.env.example backend/.gitignore backend/docker-compose.yml backend/app/__init__.py
git commit -m "chore(backend): scaffold project with pyproject and docker-compose"
```

---

## Task 2: Settings + DB engine + health endpoint

**Files:**
- Create: `backend/app/config.py`
- Create: `backend/app/db.py`
- Create: `backend/app/main.py`
- Create: `backend/tests/__init__.py` (empty)
- Create: `backend/tests/conftest.py`
- Create: `backend/tests/test_health.py`

- [ ] **Step 1: Write the failing test `tests/test_health.py`**

```python
import pytest

@pytest.mark.asyncio
async def test_health_returns_ok(client):
    response = await client.get("/health")
    assert response.status_code == 200
    assert response.json() == {"status": "ok"}
```

- [ ] **Step 2: Write `tests/conftest.py`**

```python
import asyncio
import os
import pytest
import pytest_asyncio
from httpx import ASGITransport, AsyncClient
from sqlalchemy.ext.asyncio import async_sessionmaker, create_async_engine
from testcontainers.postgres import PostgresContainer

from app.db import Base, get_db
from app.main import create_app


@pytest.fixture(scope="session")
def event_loop():
    loop = asyncio.new_event_loop()
    yield loop
    loop.close()


@pytest.fixture(scope="session")
def postgres_url():
    with PostgresContainer("postgres:16-alpine", driver="asyncpg") as pg:
        yield pg.get_connection_url()


@pytest_asyncio.fixture(scope="session")
async def engine(postgres_url):
    eng = create_async_engine(postgres_url, future=True)
    async with eng.begin() as conn:
        await conn.run_sync(Base.metadata.create_all)
    yield eng
    await eng.dispose()


@pytest_asyncio.fixture
async def db_session(engine):
    Session = async_sessionmaker(engine, expire_on_commit=False)
    async with Session() as session:
        yield session
        await session.rollback()


@pytest_asyncio.fixture
async def client(db_session):
    app = create_app()

    async def override_get_db():
        yield db_session

    app.dependency_overrides[get_db] = override_get_db
    transport = ASGITransport(app=app)
    async with AsyncClient(transport=transport, base_url="http://test") as ac:
        yield ac
```

- [ ] **Step 3: Run test (expect failure — modules don't exist yet)**

```bash
cd grit/backend && .venv/bin/pytest tests/test_health.py -v
```

Expected: ImportError on `app.db` or `app.main`.

- [ ] **Step 4: Write `app/config.py`**

```python
from functools import lru_cache
from pydantic import Field
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", extra="ignore")

    database_url: str = Field(...)
    jwt_secret: str = Field(...)
    jwt_algorithm: str = "HS256"
    access_token_ttl_minutes: int = 15
    refresh_token_ttl_days: int = 30
    env: str = "development"


@lru_cache
def get_settings() -> Settings:
    return Settings()
```

- [ ] **Step 5: Write `app/db.py`**

```python
from typing import AsyncIterator
from sqlalchemy.ext.asyncio import (
    AsyncSession,
    async_sessionmaker,
    create_async_engine,
)
from sqlalchemy.orm import DeclarativeBase

from app.config import get_settings


class Base(DeclarativeBase):
    pass


_engine = None
_sessionmaker: async_sessionmaker[AsyncSession] | None = None


def get_engine():
    global _engine, _sessionmaker
    if _engine is None:
        settings = get_settings()
        _engine = create_async_engine(settings.database_url, future=True)
        _sessionmaker = async_sessionmaker(_engine, expire_on_commit=False)
    return _engine


async def get_db() -> AsyncIterator[AsyncSession]:
    if _sessionmaker is None:
        get_engine()
    assert _sessionmaker is not None
    async with _sessionmaker() as session:
        yield session
```

- [ ] **Step 6: Write `app/main.py`**

```python
from fastapi import FastAPI


def create_app() -> FastAPI:
    app = FastAPI(title="GritFlow API", version="0.1.0")

    @app.get("/health")
    async def health() -> dict[str, str]:
        return {"status": "ok"}

    return app


app = create_app()
```

- [ ] **Step 7: Run test (expect pass)**

```bash
.venv/bin/pytest tests/test_health.py -v
```

Expected: 1 passed.

- [ ] **Step 8: Run server manually to sanity-check**

```bash
cp .env.example .env
.venv/bin/uvicorn app.main:app --reload --port 8000 &
curl localhost:8000/health
```

Expected: `{"status":"ok"}`. Stop the server with `kill %1`.

- [ ] **Step 9: Commit**

```bash
git add backend/app/config.py backend/app/db.py backend/app/main.py backend/tests/
git commit -m "feat(backend): add settings, db engine, and health endpoint"
```

---

## Task 3: Alembic setup + first migration (users table)

**Files:**
- Create: `backend/alembic.ini`
- Create: `backend/alembic/env.py`
- Create: `backend/alembic/script.py.mako` (from `alembic init` boilerplate)
- Create: `backend/alembic/versions/0001_users.py`
- Create: `backend/app/auth/__init__.py` (empty)
- Create: `backend/app/auth/models.py`

- [ ] **Step 1: Bootstrap Alembic**

```bash
cd grit/backend
.venv/bin/alembic init -t async alembic
```

This generates `alembic.ini`, `alembic/env.py`, `alembic/script.py.mako`, and `alembic/versions/`.

- [ ] **Step 2: Edit `alembic.ini` — set `sqlalchemy.url` blank**

Find line `sqlalchemy.url = ...` and set to:
```
sqlalchemy.url =
```
(Real URL comes from settings.)

- [ ] **Step 3: Replace `alembic/env.py` with**

```python
import asyncio
from logging.config import fileConfig

from sqlalchemy.engine import Connection
from sqlalchemy.ext.asyncio import async_engine_from_config
from sqlalchemy import pool
from alembic import context

from app.config import get_settings
from app.db import Base
from app.auth import models as _auth_models  # noqa: F401  ensure metadata loaded

config = context.config
if config.config_file_name is not None:
    fileConfig(config.config_file_name)

config.set_main_option("sqlalchemy.url", get_settings().database_url)
target_metadata = Base.metadata


def do_run_migrations(connection: Connection) -> None:
    context.configure(connection=connection, target_metadata=target_metadata)
    with context.begin_transaction():
        context.run_migrations()


async def run_async_migrations() -> None:
    connectable = async_engine_from_config(
        config.get_section(config.config_ini_section, {}),
        prefix="sqlalchemy.",
        poolclass=pool.NullPool,
    )
    async with connectable.connect() as connection:
        await connection.run_sync(do_run_migrations)
    await connectable.dispose()


def run_migrations_online() -> None:
    asyncio.run(run_async_migrations())


run_migrations_online()
```

- [ ] **Step 4: Create `app/auth/__init__.py` (empty)**

```python
```

- [ ] **Step 5: Write `app/auth/models.py`**

```python
import uuid
from datetime import datetime
from sqlalchemy import String, DateTime, Boolean, ForeignKey, func
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.db import Base


class User(Base):
    __tablename__ = "users"

    id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True), primary_key=True, default=uuid.uuid4
    )
    email: Mapped[str] = mapped_column(String(320), unique=True, index=True, nullable=False)
    password_hash: Mapped[str | None] = mapped_column(String(255), nullable=True)
    display_name: Mapped[str] = mapped_column(String(80), nullable=False, default="")
    username: Mapped[str | None] = mapped_column(String(40), unique=True, index=True)
    is_email_verified: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now(), nullable=False
    )
    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        server_default=func.now(),
        onupdate=func.now(),
        nullable=False,
    )

    refresh_tokens: Mapped[list["RefreshToken"]] = relationship(
        back_populates="user", cascade="all, delete-orphan"
    )


class RefreshToken(Base):
    __tablename__ = "refresh_tokens"

    id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True), primary_key=True, default=uuid.uuid4
    )
    user_id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True), ForeignKey("users.id", ondelete="CASCADE"), index=True
    )
    token_hash: Mapped[str] = mapped_column(String(128), unique=True, nullable=False)
    expires_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), nullable=False)
    revoked_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now(), nullable=False
    )

    user: Mapped[User] = relationship(back_populates="refresh_tokens")


class PasswordResetToken(Base):
    __tablename__ = "password_reset_tokens"

    id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True), primary_key=True, default=uuid.uuid4
    )
    user_id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True), ForeignKey("users.id", ondelete="CASCADE"), index=True
    )
    token_hash: Mapped[str] = mapped_column(String(128), unique=True, nullable=False)
    expires_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), nullable=False)
    used_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now(), nullable=False
    )
```

- [ ] **Step 6: Generate the initial migration**

```bash
.venv/bin/alembic revision --autogenerate -m "users and tokens"
```

Expected: a file appears at `alembic/versions/<hash>_users_and_tokens.py`. Rename to `0001_users.py` for clarity. Review it: should contain `op.create_table("users"...)`, `refresh_tokens`, `password_reset_tokens`.

- [ ] **Step 7: Run the migration**

```bash
.venv/bin/alembic upgrade head
```

Expected: tables created. Verify:
```bash
docker exec -it backend-postgres-1 psql -U grit -d grit -c "\dt"
```
Expected: lists `users`, `refresh_tokens`, `password_reset_tokens`, `alembic_version`.

- [ ] **Step 8: Commit**

```bash
git add backend/alembic.ini backend/alembic/ backend/app/auth/
git commit -m "feat(backend): add user/token models and initial migration"
```

---

## Task 4: Password hashing + JWT helpers

**Files:**
- Create: `backend/app/core/__init__.py` (empty)
- Create: `backend/app/core/security.py`
- Create: `backend/tests/test_security.py`

- [ ] **Step 1: Write `tests/test_security.py`**

```python
from datetime import timedelta
import pytest
from jose import jwt
from app.core.security import (
    hash_password,
    verify_password,
    create_access_token,
    decode_token,
    new_refresh_token,
    hash_token,
)
from app.config import get_settings


def test_password_roundtrip():
    h = hash_password("hunter2")
    assert h != "hunter2"
    assert verify_password("hunter2", h)
    assert not verify_password("wrong", h)


def test_access_token_encodes_subject():
    token = create_access_token("user-123")
    settings = get_settings()
    payload = jwt.decode(token, settings.jwt_secret, algorithms=[settings.jwt_algorithm])
    assert payload["sub"] == "user-123"
    assert payload["type"] == "access"


def test_decode_token_rejects_expired():
    token = create_access_token("user-123", ttl=timedelta(seconds=-1))
    with pytest.raises(Exception):
        decode_token(token)


def test_refresh_token_is_random_and_hash_is_deterministic():
    raw1 = new_refresh_token()
    raw2 = new_refresh_token()
    assert raw1 != raw2
    assert hash_token(raw1) == hash_token(raw1)
    assert hash_token(raw1) != hash_token(raw2)
```

- [ ] **Step 2: Run test (expect ImportError)**

```bash
.venv/bin/pytest tests/test_security.py -v
```

Expected: ModuleNotFoundError on `app.core.security`.

- [ ] **Step 3: Create `app/core/__init__.py` (empty)**

```python
```

- [ ] **Step 4: Write `app/core/security.py`**

```python
import hashlib
import secrets
from datetime import datetime, timedelta, timezone
from argon2 import PasswordHasher
from argon2.exceptions import VerifyMismatchError
from jose import jwt

from app.config import get_settings

_ph = PasswordHasher()


def hash_password(password: str) -> str:
    return _ph.hash(password)


def verify_password(password: str, hashed: str) -> bool:
    try:
        return _ph.verify(hashed, password)
    except VerifyMismatchError:
        return False


def create_access_token(subject: str, ttl: timedelta | None = None) -> str:
    settings = get_settings()
    if ttl is None:
        ttl = timedelta(minutes=settings.access_token_ttl_minutes)
    now = datetime.now(timezone.utc)
    payload = {
        "sub": subject,
        "type": "access",
        "iat": int(now.timestamp()),
        "exp": int((now + ttl).timestamp()),
    }
    return jwt.encode(payload, settings.jwt_secret, algorithm=settings.jwt_algorithm)


def decode_token(token: str) -> dict:
    settings = get_settings()
    return jwt.decode(token, settings.jwt_secret, algorithms=[settings.jwt_algorithm])


def new_refresh_token() -> str:
    return secrets.token_urlsafe(48)


def hash_token(raw: str) -> str:
    return hashlib.sha256(raw.encode()).hexdigest()
```

- [ ] **Step 5: Run test (expect pass)**

```bash
.venv/bin/pytest tests/test_security.py -v
```

Expected: 4 passed.

- [ ] **Step 6: Commit**

```bash
git add backend/app/core/ backend/tests/test_security.py
git commit -m "feat(backend): add argon2 password hashing and JWT helpers"
```

---

## Task 5: Auth schemas + service skeleton

**Files:**
- Create: `backend/app/auth/schemas.py`
- Create: `backend/app/auth/service.py`

- [ ] **Step 1: Write `app/auth/schemas.py`**

```python
import uuid
from datetime import datetime
from pydantic import BaseModel, EmailStr, Field, ConfigDict


class SignupRequest(BaseModel):
    email: EmailStr
    password: str = Field(min_length=8, max_length=128)
    display_name: str = Field(default="", max_length=80)


class LoginRequest(BaseModel):
    email: EmailStr
    password: str


class RefreshRequest(BaseModel):
    refresh_token: str


class LogoutRequest(BaseModel):
    refresh_token: str


class TokenPair(BaseModel):
    access_token: str
    refresh_token: str
    token_type: str = "bearer"


class UserOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: uuid.UUID
    email: EmailStr
    display_name: str
    username: str | None
    is_email_verified: bool
    created_at: datetime


class ForgotPasswordRequest(BaseModel):
    email: EmailStr


class ResetPasswordRequest(BaseModel):
    token: str
    new_password: str = Field(min_length=8, max_length=128)


class ForgotPasswordResponse(BaseModel):
    # In v1 we return the token in the response for local dev (no email sender yet).
    # When email is wired up, this becomes {"status": "sent"}.
    debug_reset_token: str
```

- [ ] **Step 2: Write `app/auth/service.py`**

```python
import uuid
from datetime import datetime, timedelta, timezone
from typing import Sequence
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.auth.models import PasswordResetToken, RefreshToken, User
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
            expires_at=datetime.now(timezone.utc)
            + timedelta(days=settings.refresh_token_ttl_days),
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


async def create_password_reset(db: AsyncSession, email: str) -> str | None:
    user = await db.scalar(select(User).where(User.email == email.lower()))
    if not user:
        return None
    raw = new_refresh_token()  # reuse 48-byte URL-safe random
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
    # Revoke all live refresh tokens for safety.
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
```

- [ ] **Step 3: Commit (no tests yet — service tested via router tests next)**

```bash
git add backend/app/auth/schemas.py backend/app/auth/service.py
git commit -m "feat(auth): add schemas and service layer"
```

---

## Task 6: Auth router + dependency injection

**Files:**
- Create: `backend/app/deps.py`
- Create: `backend/app/auth/router.py`
- Modify: `backend/app/main.py`

- [ ] **Step 1: Write `app/deps.py`**

```python
import uuid
from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from jose import JWTError
from sqlalchemy.ext.asyncio import AsyncSession

from app.auth import service as auth_service
from app.auth.models import User
from app.core.security import decode_token
from app.db import get_db

_bearer = HTTPBearer(auto_error=False)


async def current_user(
    creds: HTTPAuthorizationCredentials | None = Depends(_bearer),
    db: AsyncSession = Depends(get_db),
) -> User:
    if creds is None:
        raise HTTPException(status.HTTP_401_UNAUTHORIZED, "missing bearer token")
    try:
        payload = decode_token(creds.credentials)
    except JWTError:
        raise HTTPException(status.HTTP_401_UNAUTHORIZED, "invalid token")
    if payload.get("type") != "access":
        raise HTTPException(status.HTTP_401_UNAUTHORIZED, "wrong token type")
    user_id = uuid.UUID(payload["sub"])
    user = await auth_service.get_user(db, user_id)
    if user is None:
        raise HTTPException(status.HTTP_401_UNAUTHORIZED, "user not found")
    return user
```

- [ ] **Step 2: Write `app/auth/router.py`**

```python
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.ext.asyncio import AsyncSession

from app.auth import schemas, service
from app.auth.models import User
from app.db import get_db
from app.deps import current_user

router = APIRouter(prefix="/auth", tags=["auth"])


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
async def forgot_password(
    body: schemas.ForgotPasswordRequest, db: AsyncSession = Depends(get_db)
):
    raw = await service.create_password_reset(db, body.email)
    # Always return 200 with a token even if user is missing? For local dev, expose token only when user exists.
    # In production this becomes a generic "if account exists, email sent".
    return schemas.ForgotPasswordResponse(debug_reset_token=raw or "")


@router.post("/password/reset", status_code=204)
async def reset_password(
    body: schemas.ResetPasswordRequest, db: AsyncSession = Depends(get_db)
):
    try:
        await service.reset_password(db, body.token, body.new_password)
    except service.InvalidResetToken:
        raise HTTPException(status.HTTP_400_BAD_REQUEST, "invalid or expired reset token")
    return None
```

- [ ] **Step 3: Modify `app/main.py` to mount router**

```python
from fastapi import FastAPI

from app.auth.router import router as auth_router


def create_app() -> FastAPI:
    app = FastAPI(title="GritFlow API", version="0.1.0")

    @app.get("/health")
    async def health() -> dict[str, str]:
        return {"status": "ok"}

    app.include_router(auth_router, prefix="/api/v1")
    return app


app = create_app()
```

- [ ] **Step 4: Commit**

```bash
git add backend/app/deps.py backend/app/auth/router.py backend/app/main.py
git commit -m "feat(auth): add router with signup/login/refresh/logout/me/password endpoints"
```

---

## Task 7: Signup tests

**Files:**
- Create: `backend/tests/auth/__init__.py` (empty)
- Create: `backend/tests/auth/test_signup.py`

- [ ] **Step 1: Write tests `tests/auth/test_signup.py`**

```python
import pytest


@pytest.mark.asyncio
async def test_signup_creates_user_and_returns_tokens(client):
    r = await client.post(
        "/api/v1/auth/signup",
        json={"email": "alice@example.com", "password": "hunter2hunter", "display_name": "Alice"},
    )
    assert r.status_code == 201
    body = r.json()
    assert body["access_token"]
    assert body["refresh_token"]
    assert body["token_type"] == "bearer"


@pytest.mark.asyncio
async def test_signup_rejects_duplicate_email(client):
    payload = {"email": "bob@example.com", "password": "hunter2hunter", "display_name": "Bob"}
    r1 = await client.post("/api/v1/auth/signup", json=payload)
    assert r1.status_code == 201
    r2 = await client.post("/api/v1/auth/signup", json=payload)
    assert r2.status_code == 409


@pytest.mark.asyncio
async def test_signup_rejects_short_password(client):
    r = await client.post(
        "/api/v1/auth/signup",
        json={"email": "carol@example.com", "password": "short", "display_name": "Carol"},
    )
    assert r.status_code == 422


@pytest.mark.asyncio
async def test_signup_rejects_invalid_email(client):
    r = await client.post(
        "/api/v1/auth/signup",
        json={"email": "not-an-email", "password": "hunter2hunter", "display_name": "X"},
    )
    assert r.status_code == 422
```

- [ ] **Step 2: Run tests**

```bash
.venv/bin/pytest tests/auth/test_signup.py -v
```

Expected: 4 passed.

- [ ] **Step 3: Commit**

```bash
git add backend/tests/auth/
git commit -m "test(auth): cover signup happy path and validation"
```

---

## Task 8: Login tests

**Files:**
- Create: `backend/tests/auth/test_login.py`

- [ ] **Step 1: Write `tests/auth/test_login.py`**

```python
import pytest


async def _signup(client, email="dan@example.com", password="hunter2hunter"):
    r = await client.post(
        "/api/v1/auth/signup",
        json={"email": email, "password": password, "display_name": "Dan"},
    )
    assert r.status_code == 201
    return r.json()


@pytest.mark.asyncio
async def test_login_succeeds_with_correct_password(client):
    await _signup(client, "login-ok@example.com")
    r = await client.post(
        "/api/v1/auth/login",
        json={"email": "login-ok@example.com", "password": "hunter2hunter"},
    )
    assert r.status_code == 200
    assert r.json()["access_token"]


@pytest.mark.asyncio
async def test_login_fails_with_wrong_password(client):
    await _signup(client, "login-bad@example.com")
    r = await client.post(
        "/api/v1/auth/login",
        json={"email": "login-bad@example.com", "password": "wrong-password-x"},
    )
    assert r.status_code == 401


@pytest.mark.asyncio
async def test_login_fails_for_unknown_email(client):
    r = await client.post(
        "/api/v1/auth/login",
        json={"email": "ghost@example.com", "password": "hunter2hunter"},
    )
    assert r.status_code == 401


@pytest.mark.asyncio
async def test_login_email_is_case_insensitive(client):
    await _signup(client, "MixedCase@Example.com")
    r = await client.post(
        "/api/v1/auth/login",
        json={"email": "mixedcase@example.com", "password": "hunter2hunter"},
    )
    assert r.status_code == 200
```

- [ ] **Step 2: Run**

```bash
.venv/bin/pytest tests/auth/test_login.py -v
```

Expected: 4 passed.

- [ ] **Step 3: Commit**

```bash
git add backend/tests/auth/test_login.py
git commit -m "test(auth): cover login success and failure modes"
```

---

## Task 9: Refresh tests

**Files:**
- Create: `backend/tests/auth/test_refresh.py`

- [ ] **Step 1: Write `tests/auth/test_refresh.py`**

```python
import pytest


async def _signup_and_get_tokens(client, email):
    r = await client.post(
        "/api/v1/auth/signup",
        json={"email": email, "password": "hunter2hunter", "display_name": "X"},
    )
    return r.json()


@pytest.mark.asyncio
async def test_refresh_rotates_token(client):
    tokens = await _signup_and_get_tokens(client, "ref-rot@example.com")
    r = await client.post(
        "/api/v1/auth/refresh", json={"refresh_token": tokens["refresh_token"]}
    )
    assert r.status_code == 200
    new_tokens = r.json()
    assert new_tokens["refresh_token"] != tokens["refresh_token"]
    assert new_tokens["access_token"]


@pytest.mark.asyncio
async def test_refresh_old_token_revoked_after_rotation(client):
    tokens = await _signup_and_get_tokens(client, "ref-old@example.com")
    r1 = await client.post(
        "/api/v1/auth/refresh", json={"refresh_token": tokens["refresh_token"]}
    )
    assert r1.status_code == 200
    # Replay original token — must fail.
    r2 = await client.post(
        "/api/v1/auth/refresh", json={"refresh_token": tokens["refresh_token"]}
    )
    assert r2.status_code == 401


@pytest.mark.asyncio
async def test_refresh_with_garbage_fails(client):
    r = await client.post("/api/v1/auth/refresh", json={"refresh_token": "not-a-real-token"})
    assert r.status_code == 401


@pytest.mark.asyncio
async def test_logout_revokes_refresh(client):
    tokens = await _signup_and_get_tokens(client, "ref-logout@example.com")
    r = await client.post(
        "/api/v1/auth/logout", json={"refresh_token": tokens["refresh_token"]}
    )
    assert r.status_code == 204
    r2 = await client.post(
        "/api/v1/auth/refresh", json={"refresh_token": tokens["refresh_token"]}
    )
    assert r2.status_code == 401
```

- [ ] **Step 2: Run**

```bash
.venv/bin/pytest tests/auth/test_refresh.py -v
```

Expected: 4 passed.

- [ ] **Step 3: Commit**

```bash
git add backend/tests/auth/test_refresh.py
git commit -m "test(auth): cover refresh rotation, replay protection, logout"
```

---

## Task 10: /me tests

**Files:**
- Create: `backend/tests/auth/test_me.py`

- [ ] **Step 1: Write `tests/auth/test_me.py`**

```python
import pytest


async def _signup(client, email):
    r = await client.post(
        "/api/v1/auth/signup",
        json={"email": email, "password": "hunter2hunter", "display_name": "Eve"},
    )
    return r.json()


@pytest.mark.asyncio
async def test_me_returns_user_with_valid_token(client):
    tokens = await _signup(client, "me-ok@example.com")
    r = await client.get(
        "/api/v1/auth/me",
        headers={"Authorization": f"Bearer {tokens['access_token']}"},
    )
    assert r.status_code == 200
    body = r.json()
    assert body["email"] == "me-ok@example.com"
    assert body["display_name"] == "Eve"
    assert "id" in body


@pytest.mark.asyncio
async def test_me_rejects_missing_token(client):
    r = await client.get("/api/v1/auth/me")
    assert r.status_code == 401


@pytest.mark.asyncio
async def test_me_rejects_invalid_token(client):
    r = await client.get(
        "/api/v1/auth/me", headers={"Authorization": "Bearer garbage.token.here"}
    )
    assert r.status_code == 401


@pytest.mark.asyncio
async def test_me_rejects_refresh_token_used_as_access(client):
    tokens = await _signup(client, "me-wrong-type@example.com")
    r = await client.get(
        "/api/v1/auth/me",
        headers={"Authorization": f"Bearer {tokens['refresh_token']}"},
    )
    assert r.status_code == 401
```

- [ ] **Step 2: Run**

```bash
.venv/bin/pytest tests/auth/test_me.py -v
```

Expected: 4 passed.

- [ ] **Step 3: Commit**

```bash
git add backend/tests/auth/test_me.py
git commit -m "test(auth): cover /me happy path and token validation"
```

---

## Task 11: Password reset tests

**Files:**
- Create: `backend/tests/auth/test_password_reset.py`

- [ ] **Step 1: Write `tests/auth/test_password_reset.py`**

```python
import pytest


async def _signup(client, email):
    r = await client.post(
        "/api/v1/auth/signup",
        json={"email": email, "password": "hunter2hunter", "display_name": "Frank"},
    )
    return r.json()


@pytest.mark.asyncio
async def test_full_reset_flow(client):
    await _signup(client, "reset-full@example.com")
    r = await client.post(
        "/api/v1/auth/password/forgot", json={"email": "reset-full@example.com"}
    )
    assert r.status_code == 200
    token = r.json()["debug_reset_token"]
    assert token

    r2 = await client.post(
        "/api/v1/auth/password/reset",
        json={"token": token, "new_password": "newpassword123"},
    )
    assert r2.status_code == 204

    # Old password no longer works.
    r3 = await client.post(
        "/api/v1/auth/login",
        json={"email": "reset-full@example.com", "password": "hunter2hunter"},
    )
    assert r3.status_code == 401

    # New password works.
    r4 = await client.post(
        "/api/v1/auth/login",
        json={"email": "reset-full@example.com", "password": "newpassword123"},
    )
    assert r4.status_code == 200


@pytest.mark.asyncio
async def test_reset_token_single_use(client):
    await _signup(client, "reset-once@example.com")
    r = await client.post(
        "/api/v1/auth/password/forgot", json={"email": "reset-once@example.com"}
    )
    token = r.json()["debug_reset_token"]
    r1 = await client.post(
        "/api/v1/auth/password/reset",
        json={"token": token, "new_password": "newpassword123"},
    )
    assert r1.status_code == 204
    r2 = await client.post(
        "/api/v1/auth/password/reset",
        json={"token": token, "new_password": "anotherpassword456"},
    )
    assert r2.status_code == 400


@pytest.mark.asyncio
async def test_reset_invalid_token(client):
    r = await client.post(
        "/api/v1/auth/password/reset",
        json={"token": "nope", "new_password": "newpassword123"},
    )
    assert r.status_code == 400


@pytest.mark.asyncio
async def test_forgot_for_unknown_email_returns_empty_token(client):
    r = await client.post(
        "/api/v1/auth/password/forgot", json={"email": "ghost@example.com"}
    )
    assert r.status_code == 200
    assert r.json()["debug_reset_token"] == ""


@pytest.mark.asyncio
async def test_reset_revokes_existing_refresh_tokens(client):
    tokens = await _signup(client, "reset-revoke@example.com")
    r = await client.post(
        "/api/v1/auth/password/forgot", json={"email": "reset-revoke@example.com"}
    )
    reset_token = r.json()["debug_reset_token"]
    await client.post(
        "/api/v1/auth/password/reset",
        json={"token": reset_token, "new_password": "newpassword123"},
    )
    # Old refresh token should be revoked.
    r2 = await client.post(
        "/api/v1/auth/refresh", json={"refresh_token": tokens["refresh_token"]}
    )
    assert r2.status_code == 401
```

- [ ] **Step 2: Run**

```bash
.venv/bin/pytest tests/auth/test_password_reset.py -v
```

Expected: 5 passed.

- [ ] **Step 3: Commit**

```bash
git add backend/tests/auth/test_password_reset.py
git commit -m "test(auth): cover password reset flow including refresh revocation"
```

---

## Task 12: Full suite + lint + manual smoke

**Files:** none

- [ ] **Step 1: Run full test suite**

```bash
cd grit/backend && .venv/bin/pytest -v
```

Expected: all tests pass (~22 tests).

- [ ] **Step 2: Run linters**

```bash
.venv/bin/ruff check app/ tests/
.venv/bin/black --check app/ tests/
```

Expected: zero issues. If ruff/black flags anything, fix and re-run before continuing.

- [ ] **Step 3: Manual smoke against running server**

```bash
.venv/bin/uvicorn app.main:app --port 8000 &
SERVER_PID=$!
sleep 1
curl -s -X POST localhost:8000/api/v1/auth/signup \
  -H "Content-Type: application/json" \
  -d '{"email":"smoke@example.com","password":"hunter2hunter","display_name":"Smoke"}' | tee /tmp/signup.json
ACCESS=$(python -c "import json; print(json.load(open('/tmp/signup.json'))['access_token'])")
curl -s localhost:8000/api/v1/auth/me -H "Authorization: Bearer $ACCESS"
kill $SERVER_PID
```

Expected: signup returns tokens, `/me` returns the user JSON.

- [ ] **Step 4: Commit any lint fixes if needed; otherwise no-op.**

```bash
git status
```

If clean, plan complete.

---

## Self-Review Notes

**Spec coverage (Plan 1 scope):**
- Section 2 stack picks: ✓ all in pyproject.
- Section 3 layout: ✓ subset corresponding to auth + core + db.
- Section 4 User/RefreshToken: ✓ models + migration. (DeviceToken/OAuthAccount deferred to Plan 2/9.)
- Section 7 email/password JWT flow: ✓ signup, login, refresh-rotation, revocation, password reset.

**Out of scope (later plans):** Google/Apple OAuth (Plan 2), email verification email sending (deferred — `is_email_verified` column in place), profile fields beyond display_name (Plan 3).

**Open issues to track:**
- Email verification: column exists but no flow. Plan 2 or a hardening pass should add a `/auth/verify-email` endpoint and require `is_email_verified=true` for sensitive ops.
- Password reset currently leaks token in response for local dev — must change before any deployment. Tracked as a blocker for deployment plan.
- No rate limiting yet — added in Plan 11.
