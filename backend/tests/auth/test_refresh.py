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
    r = await client.post("/api/v1/auth/refresh", json={"refresh_token": tokens["refresh_token"]})
    assert r.status_code == 200
    new_tokens = r.json()
    assert new_tokens["refresh_token"] != tokens["refresh_token"]
    assert new_tokens["access_token"]


@pytest.mark.asyncio
async def test_refresh_old_token_revoked_after_rotation(client):
    tokens = await _signup_and_get_tokens(client, "ref-old@example.com")
    r1 = await client.post("/api/v1/auth/refresh", json={"refresh_token": tokens["refresh_token"]})
    assert r1.status_code == 200
    r2 = await client.post("/api/v1/auth/refresh", json={"refresh_token": tokens["refresh_token"]})
    assert r2.status_code == 401


@pytest.mark.asyncio
async def test_refresh_with_garbage_fails(client):
    r = await client.post("/api/v1/auth/refresh", json={"refresh_token": "not-a-real-token"})
    assert r.status_code == 401


@pytest.mark.asyncio
async def test_logout_revokes_refresh(client):
    tokens = await _signup_and_get_tokens(client, "ref-logout@example.com")
    r = await client.post("/api/v1/auth/logout", json={"refresh_token": tokens["refresh_token"]})
    assert r.status_code == 204
    r2 = await client.post("/api/v1/auth/refresh", json={"refresh_token": tokens["refresh_token"]})
    assert r2.status_code == 401
