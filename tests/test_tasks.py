from fastapi.testclient import TestClient


def test_create_task_returns_201(client: TestClient) -> None:
    r = client.post("/tasks", json={"title": "test"})
    assert r.status_code == 201
    body = r.json()
    assert body["title"] == "test"
    assert body["status"] == "todo"


def test_create_task_rejects_empty_title(client: TestClient) -> None:
    r = client.post("/tasks", json={"title": ""})
    assert r.status_code == 422


def test_list_tasks_returns_empty_initially(client: TestClient) -> None:
    r = client.get("/tasks")
    assert r.status_code == 200
    assert r.json() == []


def test_get_nonexistent_task_returns_404(client: TestClient) -> None:
    r = client.get("/tasks/00000000-0000-0000-0000-000000000000")
    assert r.status_code == 404


def test_update_task_partial(client: TestClient) -> None:
    create = client.post("/tasks", json={"title": "original", "description": "keep me"})
    task_id = create.json()["id"]

    update = client.patch(f"/tasks/{task_id}", json={"title": "new"})
    assert update.status_code == 200
    assert update.json()["title"] == "new"
    assert update.json()["description"] == "keep me"


def test_delete_task(client: TestClient) -> None:
    create = client.post("/tasks", json={"title": "delete me"})
    task_id = create.json()["id"]

    delete = client.delete(f"/tasks/{task_id}")
    assert delete.status_code == 204

    get = client.get(f"/tasks/{task_id}")
    assert get.status_code == 404


def test_healthz_does_not_check_db(client: TestClient) -> None:
    r = client.get("/healthz")
    assert r.status_code == 200
    assert r.json() == {"status": "alive"}
