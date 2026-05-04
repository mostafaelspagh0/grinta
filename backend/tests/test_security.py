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
