import asyncio

from google.auth.transport import requests as g_requests
from google.oauth2 import id_token as g_id_token

from app.auth.verifiers import OAuthClaims, TokenInvalid


class GoogleVerifier:
    def __init__(self, client_id: str | None = None):
        self.client_id = client_id

    async def verify(self, id_token: str) -> OAuthClaims:
        def _do() -> dict:
            req = g_requests.Request()
            try:
                return g_id_token.verify_oauth2_token(id_token, req, self.client_id)
            except Exception as e:
                raise TokenInvalid(str(e)) from e

        info = await asyncio.to_thread(_do)
        return OAuthClaims(
            subject=info["sub"],
            email=info.get("email"),
            email_verified=bool(info.get("email_verified", False)),
        )
