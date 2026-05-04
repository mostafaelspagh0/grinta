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
    r = await client.get("/api/v1/auth/me", headers={"Authorization": "Bearer garbage.token.here"})
    assert r.status_code == 401


@pytest.mark.asyncio
async def test_me_rejects_refresh_token_used_as_access(client):
    tokens = await _signup(client, "me-wrong-type@example.com")
    r = await client.get(
        "/api/v1/auth/me",
        headers={"Authorization": f"Bearer {tokens['refresh_token']}"},
    )
    assert r.status_code == 401
