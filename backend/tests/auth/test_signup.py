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
