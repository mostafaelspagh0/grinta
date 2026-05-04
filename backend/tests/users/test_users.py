import pytest


async def _signup(client, email, display="X"):
    r = await client.post(
        "/api/v1/auth/signup",
        json={"email": email, "password": "hunter2hunter", "display_name": display},
    )
    assert r.status_code == 201
    return r.json()


async def _auth(token):
    return {"Authorization": f"Bearer {token}"}


@pytest.mark.asyncio
async def test_update_username_then_lookup(client):
    t = await _signup(client, "uname@example.com")
    r = await client.patch(
        "/api/v1/users/me",
        json={"username": "alice", "bio": "I run"},
        headers=await _auth(t["access_token"]),
    )
    assert r.status_code == 200
    assert r.json()["username"] == "alice"

    r2 = await client.get("/api/v1/users/by-username/alice")
    assert r2.status_code == 200
    assert r2.json()["bio"] == "I run"


@pytest.mark.asyncio
async def test_username_collision(client):
    a = await _signup(client, "a@example.com")
    b = await _signup(client, "b@example.com")
    r = await client.patch(
        "/api/v1/users/me",
        json={"username": "shared"},
        headers=await _auth(a["access_token"]),
    )
    assert r.status_code == 200
    r2 = await client.patch(
        "/api/v1/users/me",
        json={"username": "shared"},
        headers=await _auth(b["access_token"]),
    )
    assert r2.status_code == 409


@pytest.mark.asyncio
async def test_search(client):
    a = await _signup(client, "search-a@example.com", display="Searcher One")
    await client.patch(
        "/api/v1/users/me",
        json={"username": "searchone"},
        headers=await _auth(a["access_token"]),
    )
    r = await client.get("/api/v1/users/search?q=search")
    assert r.status_code == 200
    bodies = r.json()
    assert any(b["username"] == "searchone" for b in bodies)


@pytest.mark.asyncio
async def test_follow_unfollow(client):
    a = await _signup(client, "fa@example.com")
    b = await _signup(client, "fb@example.com")
    me_b = await client.get("/api/v1/auth/me", headers=await _auth(b["access_token"]))
    target_id = me_b.json()["id"]

    r = await client.post(
        f"/api/v1/users/{target_id}/follow", headers=await _auth(a["access_token"])
    )
    assert r.status_code == 204

    r2 = await client.delete(
        f"/api/v1/users/{target_id}/follow", headers=await _auth(a["access_token"])
    )
    assert r2.status_code == 204


@pytest.mark.asyncio
async def test_cannot_follow_self(client):
    a = await _signup(client, "self@example.com")
    me = await client.get("/api/v1/auth/me", headers=await _auth(a["access_token"]))
    r = await client.post(
        f"/api/v1/users/{me.json()['id']}/follow",
        headers=await _auth(a["access_token"]),
    )
    assert r.status_code == 400


@pytest.mark.asyncio
async def test_block_prevents_follow(client):
    a = await _signup(client, "blka@example.com")
    b = await _signup(client, "blkb@example.com")
    me_a = await client.get("/api/v1/auth/me", headers=await _auth(a["access_token"]))
    me_b = await client.get("/api/v1/auth/me", headers=await _auth(b["access_token"]))

    r = await client.post(
        f"/api/v1/users/{me_b.json()['id']}/block",
        headers=await _auth(a["access_token"]),
    )
    assert r.status_code == 204

    r2 = await client.post(
        f"/api/v1/users/{me_a.json()['id']}/follow",
        headers=await _auth(b["access_token"]),
    )
    assert r2.status_code == 403
