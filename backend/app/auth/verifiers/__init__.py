from dataclasses import dataclass
from typing import Protocol


@dataclass(frozen=True)
class OAuthClaims:
    subject: str
    email: str | None
    email_verified: bool


class TokenInvalid(Exception):
    pass


class Verifier(Protocol):
    async def verify(self, id_token: str) -> OAuthClaims: ...
