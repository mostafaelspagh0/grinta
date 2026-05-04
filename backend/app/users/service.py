import uuid
from sqlalchemy import func, or_, select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.ext.asyncio import AsyncSession

from app.auth.models import User
from app.users.models import Block, Follow


class UsersError(Exception):
    pass


class UsernameTaken(UsersError):
    pass


class UserNotFound(UsersError):
    pass


class CannotTargetSelf(UsersError):
    pass


class Blocked(UsersError):
    pass


async def update_profile(db: AsyncSession, user: User, **fields) -> User:
    for k, v in fields.items():
        if v is None:
            continue
        setattr(user, k, v)
    try:
        await db.commit()
    except IntegrityError:
        await db.rollback()
        raise UsernameTaken()
    await db.refresh(user)
    return user


async def get_by_username(db: AsyncSession, username: str) -> User | None:
    return await db.scalar(select(User).where(User.username == username.lower()))


async def search(db: AsyncSession, q: str, limit: int = 20) -> list[User]:
    pattern = f"%{q.lower()}%"
    rows = await db.scalars(
        select(User)
        .where(or_(User.username.ilike(pattern), User.display_name.ilike(pattern)))
        .limit(limit)
    )
    return list(rows.all())


async def follow(db: AsyncSession, follower: User, target_id: uuid.UUID) -> None:
    if follower.id == target_id:
        raise CannotTargetSelf()
    target = await db.get(User, target_id)
    if target is None:
        raise UserNotFound()
    blocked = await db.scalar(
        select(Block).where(
            ((Block.blocker_id == target_id) & (Block.blocked_id == follower.id))
            | ((Block.blocker_id == follower.id) & (Block.blocked_id == target_id))
        )
    )
    if blocked is not None:
        raise Blocked()
    existing = await db.get(Follow, {"follower_id": follower.id, "followee_id": target_id})
    if existing is None:
        db.add(Follow(follower_id=follower.id, followee_id=target_id))
        await db.commit()


async def unfollow(db: AsyncSession, follower: User, target_id: uuid.UUID) -> None:
    row = await db.get(Follow, {"follower_id": follower.id, "followee_id": target_id})
    if row is not None:
        await db.delete(row)
        await db.commit()


async def block(db: AsyncSession, blocker: User, target_id: uuid.UUID) -> None:
    if blocker.id == target_id:
        raise CannotTargetSelf()
    if await db.get(User, target_id) is None:
        raise UserNotFound()
    existing = await db.get(Block, {"blocker_id": blocker.id, "blocked_id": target_id})
    if existing is None:
        db.add(Block(blocker_id=blocker.id, blocked_id=target_id))
    # Drop any follow edges in either direction.
    for fr, fe in ((blocker.id, target_id), (target_id, blocker.id)):
        f = await db.get(Follow, {"follower_id": fr, "followee_id": fe})
        if f is not None:
            await db.delete(f)
    await db.commit()


async def unblock(db: AsyncSession, blocker: User, target_id: uuid.UUID) -> None:
    row = await db.get(Block, {"blocker_id": blocker.id, "blocked_id": target_id})
    if row is not None:
        await db.delete(row)
        await db.commit()


async def follower_count(db: AsyncSession, user_id: uuid.UUID) -> int:
    n = await db.scalar(select(func.count()).where(Follow.followee_id == user_id))
    return int(n or 0)


async def following_count(db: AsyncSession, user_id: uuid.UUID) -> int:
    n = await db.scalar(select(func.count()).where(Follow.follower_id == user_id))
    return int(n or 0)
