import asyncio
import time

import httpx
from jose import jwt

from app.auth.verifiers import OAuthClaims, TokenInvalid

_APPLE_JWKS_URL = "https://appleid.apple.com/auth/keys"
_APPLE_ISS = "https://appleid.apple.com"


class AppleVerifier:
    def __init__(self, client_id: str | None = None):
        self.client_id = client_id
        self._jwks: dict | None = None
        self._jwks_fetched_at: float = 0.0
        self._lock = asyncio.Lock()

    async def _get_jwks(self) -> dict:
        async with self._lock:
            if self._jwks is None or time.time() - self._jwks_fetched_at > 3600:
                async with httpx.AsyncClient(timeout=5.0) as c:
                    resp = await c.get(_APPLE_JWKS_URL)
                    resp.raise_for_status()
                    self._jwks = resp.json()
                    self._jwks_fetched_at = time.time()
            assert self._jwks is not None
            return self._jwks

    async def verify(self, id_token: str) -> OAuthClaims:
        try:
            unverified_header = jwt.get_unverified_header(id_token)
            kid = unverified_header["kid"]
            jwks = await self._get_jwks()
            key = next((k for k in jwks["keys"] if k["kid"] == kid), None)
            if key is None:
                raise TokenInvalid("apple kid not found")
            payload = jwt.decode(
                id_token,
                key,
                algorithms=["RS256"],
                audience=self.client_id,
                issuer=_APPLE_ISS,
            )
        except TokenInvalid:
            raise
        except Exception as e:
            raise TokenInvalid(str(e)) from e

        ev = payload.get("email_verified", False)
        return OAuthClaims(
            subject=payload["sub"],
            email=payload.get("email"),
            email_verified=bool(ev) or ev == "true",
        )
