import pytest

from app.auth.router import get_google_verifier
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
def install_google_verifier(client):
    transport = client._transport
    app = transport.app

    def _set(claims=None, raises=False):
        fake = FakeVerifier(claims=claims, raises=raises)
        app.dependency_overrides[get_google_verifier] = lambda: fake
        return fake

    return _set


@pytest.mark.asyncio
async def test_google_creates_new_user_on_first_login(client, install_google_verifier):
    install_google_verifier(
        OAuthClaims(subject="g-1", email="newg@example.com", email_verified=True)
    )
    r = await client.post("/api/v1/auth/oauth/google", json={"id_token": "x"})
    assert r.status_code == 200
    assert r.json()["access_token"]


@pytest.mark.asyncio
async def test_google_rejects_invalid_token(client, install_google_verifier):
    install_google_verifier(raises=True)
    r = await client.post("/api/v1/auth/oauth/google", json={"id_token": "bad"})
    assert r.status_code == 401


@pytest.mark.asyncio
async def test_google_rejects_unverified_email(client, install_google_verifier):
    install_google_verifier(OAuthClaims(subject="g-2", email="x@example.com", email_verified=False))
    r = await client.post("/api/v1/auth/oauth/google", json={"id_token": "x"})
    assert r.status_code == 400


@pytest.mark.asyncio
async def test_google_links_to_existing_user_by_email(client, install_google_verifier):
    s = await client.post(
        "/api/v1/auth/signup",
        json={"email": "linkme@example.com", "password": "hunter2hunter", "display_name": "L"},
    )
    assert s.status_code == 201
    install_google_verifier(
        OAuthClaims(subject="g-3", email="linkme@example.com", email_verified=True)
    )
    r = await client.post("/api/v1/auth/oauth/google", json={"id_token": "x"})
    assert r.status_code == 200
    r2 = await client.post("/api/v1/auth/oauth/google", json={"id_token": "x"})
    assert r2.status_code == 200


@pytest.mark.asyncio
async def test_google_returning_user_keeps_same_account(client, install_google_verifier):
    install_google_verifier(
        OAuthClaims(subject="g-stable", email="stable@example.com", email_verified=True)
    )
    r1 = await client.post("/api/v1/auth/oauth/google", json={"id_token": "x"})
    r2 = await client.post("/api/v1/auth/oauth/google", json={"id_token": "x"})
    me1 = await client.get(
        "/api/v1/auth/me",
        headers={"Authorization": f"Bearer {r1.json()['access_token']}"},
    )
    me2 = await client.get(
        "/api/v1/auth/me",
        headers={"Authorization": f"Bearer {r2.json()['access_token']}"},
    )
    assert me1.json()["id"] == me2.json()["id"]
