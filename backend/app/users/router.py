import uuid
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.ext.asyncio import AsyncSession

from app.auth.models import User
from app.db import get_db
from app.deps import current_user
from app.users import schemas, service

router = APIRouter(prefix="/users", tags=["users"])


async def _profile_out(db: AsyncSession, user: User) -> schemas.ProfileOut:
    return schemas.ProfileOut(
        id=user.id,
        email=user.email,
        username=user.username,
        display_name=user.display_name,
        bio=getattr(user, "bio", None),
        is_public=getattr(user, "is_public", True),
        follower_count=await service.follower_count(db, user.id),
        following_count=await service.following_count(db, user.id),
    )


@router.patch("/me", response_model=schemas.ProfileOut)
async def update_me(
    body: schemas.ProfileUpdate,
    me: User = Depends(current_user),
    db: AsyncSession = Depends(get_db),
):
    fields = body.model_dump(exclude_unset=True)
    if "username" in fields and fields["username"]:
        fields["username"] = fields["username"].lower()
    try:
        me = await service.update_profile(db, me, **fields)
    except service.UsernameTaken:
        raise HTTPException(status.HTTP_409_CONFLICT, "username taken")
    return await _profile_out(db, me)


@router.get("/by-username/{username}", response_model=schemas.ProfileOut)
async def get_by_username(
    username: str,
    db: AsyncSession = Depends(get_db),
):
    u = await service.get_by_username(db, username)
    if u is None:
        raise HTTPException(status.HTTP_404_NOT_FOUND, "user not found")
    return await _profile_out(db, u)


@router.get("/search", response_model=list[schemas.UserSummary])
async def search_users(q: str, db: AsyncSession = Depends(get_db)):
    return await service.search(db, q)


@router.post("/{user_id}/follow", status_code=204)
async def follow_user(
    user_id: uuid.UUID,
    me: User = Depends(current_user),
    db: AsyncSession = Depends(get_db),
):
    try:
        await service.follow(db, me, user_id)
    except service.CannotTargetSelf:
        raise HTTPException(status.HTTP_400_BAD_REQUEST, "cannot follow self")
    except service.UserNotFound:
        raise HTTPException(status.HTTP_404_NOT_FOUND, "user not found")
    except service.Blocked:
        raise HTTPException(status.HTTP_403_FORBIDDEN, "blocked")
    return None


@router.delete("/{user_id}/follow", status_code=204)
async def unfollow_user(
    user_id: uuid.UUID,
    me: User = Depends(current_user),
    db: AsyncSession = Depends(get_db),
):
    await service.unfollow(db, me, user_id)
    return None


@router.post("/{user_id}/block", status_code=204)
async def block_user(
    user_id: uuid.UUID,
    me: User = Depends(current_user),
    db: AsyncSession = Depends(get_db),
):
    try:
        await service.block(db, me, user_id)
    except service.CannotTargetSelf:
        raise HTTPException(status.HTTP_400_BAD_REQUEST, "cannot block self")
    except service.UserNotFound:
        raise HTTPException(status.HTTP_404_NOT_FOUND, "user not found")
    return None


@router.delete("/{user_id}/block", status_code=204)
async def unblock_user(
    user_id: uuid.UUID,
    me: User = Depends(current_user),
    db: AsyncSession = Depends(get_db),
):
    await service.unblock(db, me, user_id)
    return None
