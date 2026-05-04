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
    r = await client.post("/api/v1/auth/password/forgot", json={"email": "reset-full@example.com"})
    assert r.status_code == 200
    token = r.json()["debug_reset_token"]
    assert token

    r2 = await client.post(
        "/api/v1/auth/password/reset",
        json={"token": token, "new_password": "newpassword123"},
    )
    assert r2.status_code == 204

    r3 = await client.post(
        "/api/v1/auth/login",
        json={"email": "reset-full@example.com", "password": "hunter2hunter"},
    )
    assert r3.status_code == 401

    r4 = await client.post(
        "/api/v1/auth/login",
        json={"email": "reset-full@example.com", "password": "newpassword123"},
    )
    assert r4.status_code == 200


@pytest.mark.asyncio
async def test_reset_token_single_use(client):
    await _signup(client, "reset-once@example.com")
    r = await client.post("/api/v1/auth/password/forgot", json={"email": "reset-once@example.com"})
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
    r = await client.post("/api/v1/auth/password/forgot", json={"email": "ghost@example.com"})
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
    r2 = await client.post("/api/v1/auth/refresh", json={"refresh_token": tokens["refresh_token"]})
    assert r2.status_code == 401
