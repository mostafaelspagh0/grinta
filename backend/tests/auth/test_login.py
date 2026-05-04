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
