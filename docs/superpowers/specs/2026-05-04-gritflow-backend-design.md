# GritFlow Backend — Design Spec

**Date:** 2026-05-04
**Status:** Draft, awaiting user approval
**Scope:** Full-feature backend covering auth, sync, social, and backup in a single combined service per user direction (no decomposition).

---

## 1. Goals & Non-Goals

### Goals
- Multi-device sync of habits, check-ins, streaks for one user (CRDT-merged).
- Email/password + Google + Apple Sign-In auth.
- Backup/restore (falls out of sync — server is the canonical store).
- Social: friends, shared (co-owned) habits, groups with chat, leaderboards, public profiles + follows.
- Push notifications (FCM + APNs) for friend requests, group messages, shared-habit activity, scheduled reminders.

### Non-Goals (v1)
- Federated/E2E encryption.
- Web UI (API-only; existing Flutter app is the client).
- Hosted deployment (local dev only, per user decision).
- Moderation tooling beyond block/report endpoints.
- Payment / subscriptions.

---

## 2. Tech Stack

| Layer | Choice |
|-------|--------|
| Language | Python 3.12 |
| Framework | FastAPI |
| Server | Uvicorn (dev) |
| ORM | SQLAlchemy 2.0 async + Alembic |
| Database | PostgreSQL 16 (Docker for local) |
| CRDT | `pycrdt` (Y.js-compatible) on server, `y_crdt`-equivalent on Flutter |
| Real-time | WebSockets (FastAPI native) for chat + sync invalidation |
| Auth | `fastapi-users` or hand-rolled JWT (access + refresh); social via `authlib` |
| Push | `firebase-admin` (FCM) + `aioapns` (APNs) behind a single notifier interface |
| Object storage | Local filesystem (`./media/`) for v1; pluggable for S3 later |
| Testing | pytest, pytest-asyncio, httpx AsyncClient, testcontainers-postgres |
| Lint/format | ruff + black + mypy |

---

## 3. Repository Layout

Monorepo — backend lives inside the existing Flutter repo:

```
grit/
├── lib/                 # existing Flutter app
├── backend/
│   ├── pyproject.toml
│   ├── docker-compose.yml         # postgres for local dev
│   ├── alembic.ini
│   ├── alembic/
│   ├── app/
│   │   ├── main.py                # FastAPI factory
│   │   ├── config.py              # pydantic-settings
│   │   ├── db.py                  # async engine + session
│   │   ├── deps.py                # FastAPI dependencies (current_user, db)
│   │   ├── auth/                  # signup/login/refresh, social, password reset
│   │   ├── users/                 # profiles, follows, blocks
│   │   ├── habits/                # habits + check-ins (CRDT docs)
│   │   ├── sync/                  # CRDT sync endpoints + WS channel
│   │   ├── social/                # friends, shared habits
│   │   ├── groups/                # groups + chat (WS)
│   │   ├── leaderboards/
│   │   ├── notifications/         # device tokens, push dispatch
│   │   ├── media/                 # avatar/image upload
│   │   └── core/                  # shared models, errors, security, ws hub
│   └── tests/
└── docs/superpowers/specs/
```

Each module exposes: `models.py` (SQLAlchemy), `schemas.py` (Pydantic), `service.py` (business logic), `router.py` (FastAPI routes). Routers are mounted in `main.py`.

---

## 4. Data Model (high level)

### Identity & social
- **User** — id (uuid), email, password_hash (nullable), display_name, username (unique), avatar_url, bio, created_at, is_public.
- **OAuthAccount** — user_id, provider (google/apple), provider_subject.
- **DeviceToken** — user_id, platform (ios/android), token, last_seen_at.
- **Follow** — follower_id, followee_id (directed; mutual = friends).
- **FriendRequest** — from_id, to_id, status.
- **Block** — blocker_id, blocked_id.

### Habits & sync
- **Habit** — id, owner_id, type (checkin/count/timer), schedule_json, target, archived_at, **crdt_state (bytea)** — Y.js doc bytes; **crdt_version (int)** monotonic.
- **HabitMember** — habit_id, user_id, role (owner/co-owner) — for shared habits.
- **CheckIn** — habit_id, user_id, local_date, value (int/seconds), note, created_at, updated_at, **client_op_id** (idempotency).
- **SyncCursor** — user_id, device_id, last_seen_version — per-device pull cursor.

CRDT note: habit *metadata* (name, schedule, target) lives in the Y.js doc and merges automatically. Check-ins are append-only rows keyed by `(habit_id, user_id, local_date, client_op_id)`; last-write-wins on `(value, note)` by `updated_at` since same-day same-user edits don't conflict meaningfully. Manual resolution UI fires only when the CRDT detects a delete-vs-edit on the habit doc.

### Groups & chat
- **Group** — id, name, avatar_url, description, created_by.
- **GroupMember** — group_id, user_id, role (admin/member), joined_at.
- **Message** — id, group_id, author_id, body, created_at, edited_at, deleted_at.
- **MessageReaction** — message_id, user_id, emoji.

### Leaderboards
Materialized view refreshed hourly: `weekly_streak_leaderboard(user_id, friends_scope_id, streak_days, rank)`.

### Reports & moderation
- **Report** — reporter_id, target_type, target_id, reason, created_at, status.

---

## 5. API Surface (sketch)

All routes prefixed `/api/v1`. JSON responses, JWT bearer auth except where noted.

**Auth** (`/auth`): `POST /signup`, `POST /login`, `POST /refresh`, `POST /logout`, `POST /password/forgot`, `POST /password/reset`, `POST /oauth/google`, `POST /oauth/apple`, `GET /me`, `PATCH /me`.

**Users** (`/users`): `GET /{username}`, `GET /search?q=`, `POST /{id}/follow`, `DELETE /{id}/follow`, `POST /{id}/block`, `GET /me/followers`, `GET /me/following`.

**Friends** (`/friends`): `POST /requests` (send), `POST /requests/{id}/accept`, `DELETE /requests/{id}`, `GET /requests/incoming`, `GET /` (list).

**Habits** (`/habits`): `GET /`, `POST /`, `GET /{id}`, `PATCH /{id}`, `DELETE /{id}`, `POST /{id}/share` (invite co-owner), `POST /{id}/checkins`, `GET /{id}/checkins?from=&to=`.

**Sync** (`/sync`): `POST /pull` (body: cursors per habit) → returns CRDT updates + new check-ins; `POST /push` → applies CRDT updates + check-in ops with idempotency; `WS /ws` → server pushes "doc N changed" events so clients pull lazily.

**Groups** (`/groups`): full CRUD + `/{id}/members`, `/{id}/messages` (REST history), `WS /groups/{id}/chat`.

**Leaderboards** (`/leaderboards`): `GET /friends/weekly`, `GET /groups/{id}/weekly`.

**Notifications** (`/notifications`): `POST /devices` (register token), `DELETE /devices/{token}`, `GET /` (in-app feed), `POST /{id}/read`.

**Media** (`/media`): `POST /upload` (multipart) → returns URL; served from `/media/{path}`.

**Reports** (`/reports`): `POST /`.

---

## 6. Sync Protocol

1. Client maintains a Y.js doc per habit + a list of pending check-in ops with `client_op_id`s.
2. **Push:** client sends `{habit_updates: [{habit_id, update_bytes}], checkin_ops: [...]}`. Server merges Y.js updates server-side (`pycrdt`), bumps `crdt_version`, stores ops, returns server version.
3. **Pull:** client sends per-habit `last_seen_version` map. Server returns CRDT updates since that version + new check-ins.
4. **WS invalidation:** when any device pushes, server broadcasts `{habit_id, version}` to all that user's other live WS sessions; clients pull on their own schedule.
5. **Conflict UI:** server flags habits where a tombstone-vs-edit divergence is detected and returns `needs_resolution: true`; client shows "Habit was deleted on Device A and renamed on Device B — keep or discard?" picker.

Idempotency is enforced via `client_op_id` UNIQUE constraint on check-in ops.

---

## 7. Auth Flow

- **Email/password:** Argon2id password hash. JWT access (15 min) + refresh (30 days, rotated, stored hashed in DB for revocation).
- **Google/Apple:** client obtains ID token natively, posts to `/oauth/{provider}`; server verifies signature, finds-or-creates `OAuthAccount`, links to a User row by verified email when available.
- **Account linking:** if a user signs up with email then later uses Google with the same email, the OAuth account is linked to the existing user (after email verification).

---

## 8. Push Notifications

Single `Notifier` interface with `send(user_id, payload)`. Resolves all device tokens for the user, fans out via FCM/APNs concrete adapters. Triggered events:

- Friend request received / accepted
- Group message (batched: max 1 push per group per minute per user)
- Shared-habit co-owner check-in
- Scheduled habit reminders (cron-like task — APScheduler in-process for v1)
- Mention in group chat

In-app notification feed mirrors every push so users see history.

---

## 9. Security & Abuse

- All endpoints rate-limited (slowapi: per-IP and per-user buckets).
- Password reset and signup gated by email verification.
- Block list is enforced everywhere users intersect (search, follow, group invites, chat).
- WS channels authenticated via JWT in connect query / cookie; group channel checks membership on every connect.
- Reports route to a `Report` table; v1 leaves moderation manual (DB query).

---

## 10. Testing Strategy

- **Unit:** services, CRDT merge logic, streak math (port existing Dart streak tests as parity tests).
- **Integration:** httpx AsyncClient against a real Postgres testcontainer; one fixture per module.
- **WS:** test client simulates two devices, verifies sync invalidation + chat fan-out.
- **Auth:** OAuth providers mocked at the verifier seam.
- Coverage target: 80% on services and routers.

---

## 11. Build Sequence (preview — actual plan goes in `writing-plans` phase)

1. Repo scaffold + Postgres + FastAPI hello + CI.
2. Auth (email/password + JWT).
3. Social auth (Google + Apple).
4. User profiles, follows, blocks.
5. Habits + check-ins REST (no sync yet).
6. CRDT sync push/pull + WS invalidation.
7. Friends + friend requests + shared habits.
8. Groups + chat (WS).
9. Leaderboards.
10. Push notifications + scheduled reminders.
11. Media uploads.
12. Reports + rate limiting + hardening pass.

---

## 12. Open Questions / Risks

- **Flutter CRDT library parity** — `pycrdt` ↔ Flutter Y-CRDT compatibility is the highest-risk technical bet. Spike in step 6 before committing.
- **Apple Sign-In private email relay** — handle the `@privaterelay.appleid.com` case for account linking.
- **APScheduler in-process** is a stand-in; will need a real worker (RQ/Celery) once deployed.
- The Flutter app currently has only sync *stubs*; client work to wire CRDT + auth + WS is significant and lives in a separate Flutter-side spec.
