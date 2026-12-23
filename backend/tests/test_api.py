import pytest
from fastapi.testclient import TestClient
from app.api import dependencies as deps
from app.infrastructure.fake_repository import FakeProductRepository
from app.main import app

ROLES = ["manufacturer", "supplier", "transporter", "distributor"]

class FakeAI:
    """Replaces Llama so the tests are fast and always give the same result."""
    async def answer(self, question, product, lang):
        return f"{lang}:{product.status}"

    async def write_report(self, product, lang):
        return "Short summary."

class BrokenAI:
    async def answer(self, *args):
        raise ConnectionError("Ollama is off")
    write_report = answer

@pytest.fixture
def client(monkeypatch):
    for role in ROLES:
        monkeypatch.setenv(f"{role.upper()}_PASSWORD", "test-pass")
    repo = FakeProductRepository()  # fresh data for every test
    app.dependency_overrides[deps.get_repository] = lambda: repo
    app.dependency_overrides[deps.get_ai] = lambda: FakeAI()
    yield TestClient(app)
    app.dependency_overrides.clear()

def headers(client, role):
    r = client.post("/auth/login", json={"username": role, "password": "test-pass"})
    return {"Authorization": f"Bearer {r.json()['token']}"}

def new_product(client, date="2026-12-01"):
    r = client.post("/products", headers=headers(client, "manufacturer"),
                    json={"name": "Miel", "place": "Beja", "date": date})
    assert r.status_code == 201
    return r.json()["code"]

def add(client, code, role, date):
    return client.post(f"/products/{code}/steps", headers=headers(client, role),
                       json={"place": "Tunis", "date": date})

# --- history and status (functions 2 and 3) ---
def test_health(client):
    assert client.get("/health").json() == {"status": "ok"}

def test_suspect_product(client):
    body = client.get("/products/P001").json()
    assert body["status"] == "Suspect"
    assert body["anomalies"] == ["A step is dated before the previous one"]

def test_product_still_on_the_way_is_authentic(client):
    body = client.get("/products/P002").json()
    assert body["status"] == "Authentic" and body["anomalies"] == []

def test_unknown_product(client):
    r = client.get("/products/NOPE")
    assert r.status_code == 200 and r.json()["status"] == "Unknown"

# --- login, creation, steps (functions 4 and 5) ---
@pytest.mark.parametrize("username,password", [("supplier", "wrong"), ("hacker", "test-pass")])
def test_bad_login(client, username, password):
    r = client.post("/auth/login", json={"username": username, "password": password})
    assert r.status_code == 401

def test_writing_needs_a_token(client):
    r = client.post("/products/P002/steps", json={"place": "Tunis"})
    assert r.status_code == 401
    r = client.post("/products/P002/steps", json={"place": "Tunis"},
                    headers={"Authorization": "Bearer fake"})
    assert r.status_code == 401

def test_only_manufacturer_creates(client):
    r = client.post("/products", headers=headers(client, "supplier"),
                    json={"name": "Miel", "place": "Beja"})
    assert r.status_code == 403

def test_empty_name_is_refused(client):
    r = client.post("/products", headers=headers(client, "manufacturer"),
                    json={"name": "   ", "place": "Beja"})
    assert r.status_code == 422

def test_full_normal_journey(client):
    code = new_product(client)
    for day, role in enumerate(ROLES[1:], start=2):
        r = add(client, code, role, f"2026-12-0{day}")
    assert r.json()["status"] == "Authentic"
    assert [s["role"] for s in r.json()["steps"]] == ROLES

def test_skipped_step_is_recorded_and_flagged(client):
    r = add(client, new_product(client), "transporter", "2026-12-02")
    assert r.status_code == 201
    assert r.json()["anomalies"] == ["A step is missing"]

def test_wrong_order(client):
    code = new_product(client)
    add(client, code, "transporter", "2026-12-02")
    r = add(client, code, "supplier", "2026-12-03")
    assert r.json()["anomalies"] == ["Steps are in the wrong order"]

def test_step_on_unknown_product(client):
    assert add(client, "NOPE", "supplier", "2026-12-02").status_code == 404

# --- AI and report (functions 6 and 7) ---
def test_ask_receives_computed_status(client):
    r = client.post("/products/P001/ask", json={"question": "Is it real?", "lang": "en"})
    assert r.json() == {"answer": "en:Suspect"}

@pytest.mark.parametrize("body", [{"question": ""}, {"question": "x", "lang": "ar"}])
def test_bad_question(client, body):
    assert client.post("/products/P001/ask", json=body).status_code == 422

def test_ask_unknown_product(client):
    r = client.post("/products/NOPE/ask", json={"question": "Origin?"})
    assert r.status_code == 404

@pytest.mark.parametrize("lang", ["fr", "en"])
@pytest.mark.parametrize("code", ["P001", "P002"])
def test_report_is_a_pdf(client, code, lang):
    r = client.get(f"/products/{code}/report", params={"lang": lang})
    assert r.status_code == 200 and r.content.startswith(b"%PDF")

def test_report_unknown_product(client):
    assert client.get("/products/NOPE/report").status_code == 404

def test_ai_down_gives_503(client):
    app.dependency_overrides[deps.get_ai] = lambda: BrokenAI()
    r = client.post("/products/P001/ask", json={"question": "Origin?"})
    assert r.status_code == 503
    assert client.get("/products/P001/report").status_code == 503
    assert client.get("/products/P001").status_code == 200  # history still works

def test_qr_code(client):
    assert client.get("/products/P001/qrcode").content.startswith(b"\x89PNG")
    assert client.get("/products/NOPE/qrcode").status_code == 404
