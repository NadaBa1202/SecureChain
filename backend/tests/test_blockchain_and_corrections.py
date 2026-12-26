import asyncio
import pytest
from fastapi.testclient import TestClient
from app.api import dependencies as deps
from app.infrastructure.blockchain_repository import BlockchainProductRepository, BlockchainUnavailable
from app.infrastructure.fake_repository import FakeProductRepository
from app.main import app
from app.domain.models import Product, Step
from datetime import date

class FakeAI:
    async def answer(self, question, product, lang):
        return f"{lang}:{product.status}"

    async def write_report(self, product, lang):
        return "**Short** summary."

class BrokenAI:
    async def answer(self, *args):
        raise ConnectionError("Ollama is off")
    write_report = answer

@pytest.fixture
def client(monkeypatch):
    monkeypatch.setenv("MANUFACTURER_PASSWORD", "test-pass")
    repo = FakeProductRepository()
    app.dependency_overrides[deps.get_repository] = lambda: repo
    app.dependency_overrides[deps.get_ai] = lambda: FakeAI()
    yield TestClient(app)
    app.dependency_overrides.clear()

def manufacturer(client):
    r = client.post("/auth/login", json={"username": "manufacturer", "password": "test-pass"})
    return {"Authorization": f"Bearer {r.json()['token']}"}

# --- manufacturer and origin in the product ---
def test_product_has_manufacturer_and_origin(client):
    body = client.get("/products/P001").json()
    assert body["manufacturer"] == "Atelier A" and body["origin"] == "Sfax"
    assert body["manufacturer_contact"] is not None

def test_unknown_product_has_no_manufacturer(client):
    body = client.get("/products/NOPE").json()
    assert body["status"] == "Unknown" and body["manufacturer"] is None

# --- creating a product with code and origin ---
def test_create_with_code_and_origin(client):
    r = client.post("/products", headers=manufacturer(client),
                    json={"code": "P003", "name": "Dattes", "origin": "Douz",
                          "place": "Douz", "date": "2026-12-23"})
    body = r.json()
    assert r.status_code == 201 and body["code"] == "P003"
    assert body["origin"] == "Douz" and body["manufacturer"] == "Atelier A"
    assert client.get("/products/P003").json()["name"] == "Dattes"

def test_create_without_code_or_origin(client):
    r = client.post("/products", headers=manufacturer(client),
                    json={"name": "Miel", "place": "Beja", "code": "  ", "origin": ""})
    body = r.json()
    assert r.status_code == 201 and body["code"].startswith("P") and len(body["code"]) == 9
    assert body["origin"] == "Beja"

def test_duplicate_code_is_refused(client):
    r = client.post("/products", headers=manufacturer(client),
                    json={"code": "P001", "name": "Miel", "place": "Beja"})
    assert r.status_code == 409

@pytest.mark.parametrize("code", ["P 3", "../x", "a/b", "x" * 31])
def test_unsafe_code_is_refused(client, code):
    r = client.post("/products", headers=manufacturer(client),
                    json={"code": code, "name": "Miel", "place": "Beja"})
    assert r.status_code == 422

# --- report as text ---
@pytest.mark.parametrize("lang", ["fr", "en"])
def test_report_text(client, lang):
    r = client.get("/products/P001/report/text", params={"lang": lang})
    assert r.status_code == 200 and r.json() == {"text": "Short summary."}

def test_report_text_unknown_product(client):
    assert client.get("/products/NOPE/report/text").status_code == 404

def test_report_text_ai_down(client):
    app.dependency_overrides[deps.get_ai] = lambda: BrokenAI()
    assert client.get("/products/P001/report/text").status_code == 503

# --- blockchain repository (with a fake blockchain.py) ---
class FakeChain:
    def __init__(self):
        self.calls = []
        self.down = False

    def get_product(self, code):
        if self.down:
            raise ConnectionError("node off")
        if code != "P001":
            return None
        return {"name": "Huile", "manufacturer": "Atelier A", "origin": "Sfax",
                "steps": [{"role": "manufacturer", "actor": "Atelier A", "place": "Sfax",
                           "date": "2026-12-18"}]}

    def create_product(self, *args):
        self.calls.append(("create_product", *args))

    def add_step(self, *args):
        self.calls.append(("add_step", *args))

def test_repo_reads_a_product():
    product = asyncio.run(BlockchainProductRepository(FakeChain()).get("P001"))
    assert product.name == "Huile" and product.origin == "Sfax"
    assert product.steps[0].date == date(2026, 12, 18)

def test_repo_unknown_product_is_none():
    assert asyncio.run(BlockchainProductRepository(FakeChain()).get("NOPE")) is None

def test_repo_writes_product_then_steps():
    chain = FakeChain()
    product = Product("P9", "Miel", [Step("manufacturer", "Atelier A", "Beja", date(2026, 12, 1))],
                      manufacturer="Atelier A", origin="Beja")
    asyncio.run(BlockchainProductRepository(chain).add(product))
    assert chain.calls == [("create_product", "P9", "Miel", "Atelier A", "Beja"),
                           ("add_step", "P9", "manufacturer", "Atelier A", "Beja", "2026-12-01")]

def test_repo_node_down_raises_clear_error():
    chain = FakeChain()
    chain.down = True
    with pytest.raises(BlockchainUnavailable):
        asyncio.run(BlockchainProductRepository(chain).get("P001"))

def test_blockchain_off_gives_503():
    chain = FakeChain()
    chain.down = True
    app.dependency_overrides[deps.get_repository] = lambda: BlockchainProductRepository(chain)
    try:
        r = TestClient(app).get("/products/P001")
    finally:
        app.dependency_overrides.clear()
    assert r.status_code == 503 and r.json() == {"detail": "Blockchain unavailable"}
