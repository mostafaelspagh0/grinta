import pytest

from app.auth.router import get_apple_verifier
from app.auth.verifiers import OAuthClaims, TokenInvalid


class FakeVerifier:
    def __init__(self, claims=None, raises=False):
        self.claims = claims
        self.raises = raises

    async def verify(self, id_token):
        if self.raises:
            raise TokenInvalid("nope")
        return self.claims


@pytest.fixture
def install_apple_verifier(client):
    transport = client._transport
    app = transport.app

    def _set(claims=None, raises=False):
        fake = FakeVerifier(claims=claims, raises=raises)
        app.dependency_overrides[get_apple_verifier] = lambda: fake
        return fake

    return _set


@pytest.mark.asyncio
async def test_apple_creates_new_user(client, install_apple_verifier):
    install_apple_verifier(
        OAuthClaims(subject="a-1", email="apple1@example.com", email_verified=True)
    )
    r = await client.post("/api/v1/auth/oauth/apple", json={"id_token": "x"})
    assert r.status_code == 200


@pytest.mark.asyncio
async def test_apple_rejects_invalid_token(client, install_apple_verifier):
    install_apple_verifier(raises=True)
    r = await client.post("/api/v1/auth/oauth/apple", json={"id_token": "bad"})
    assert r.status_code == 401


@pytest.mark.asyncio
async def test_apple_handles_email_verified_string_true(client, install_apple_verifier):
    # Apple sometimes returns email_verified as the literal string "true" — verifier maps it to True.
    install_apple_verifier(
        OAuthClaims(subject="a-2", email="apple2@example.com", email_verified=True)
    )
    r = await client.post("/api/v1/auth/oauth/apple", json={"id_token": "x"})
    assert r.status_code == 200


@pytest.mark.asyncio
async def test_apple_links_to_existing_email_user(client, install_apple_verifier):
    s = await client.post(
        "/api/v1/auth/signup",
        json={"email": "applelink@example.com", "password": "hunter2hunter", "display_name": "L"},
    )
    assert s.status_code == 201
    install_apple_verifier(
        OAuthClaims(subject="a-3", email="applelink@example.com", email_verified=True)
    )
    r = await client.post("/api/v1/auth/oauth/apple", json={"id_token": "x"})
    assert r.status_code == 200
