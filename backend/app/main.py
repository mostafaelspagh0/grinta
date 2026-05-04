from fastapi import FastAPI

from app.auth.router import router as auth_router
from app.users.router import router as users_router


def create_app() -> FastAPI:
    app = FastAPI(title="GritFlow API", version="0.1.0")

    @app.get("/health")
    async def health() -> dict[str, str]:
        return {"status": "ok"}

    app.include_router(auth_router, prefix="/api/v1")
    app.include_router(users_router, prefix="/api/v1")
    return app


app = create_app()
