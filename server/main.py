import secrets
from datetime import date

from fastapi import Depends, FastAPI, HTTPException, Request
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from pydantic import BaseModel
from requests.exceptions import ConnectionError as ChainOffline

import blockchain

app = FastAPI(title="SecureChain")
# Lets the Flutter app call the server from Chrome
app.add_middleware(
    CORSMiddleware, allow_origins=["*"], allow_methods=["*"], allow_headers=["*"]
)

# Demo accounts, one per role
ACCOUNTS = {
    "fabricant": {"password": "fab123", "role": "fabricant", "actor": "Fabricant A"},
    "fournisseur": {"password": "fou123", "role": "fournisseur", "actor": "Fournisseur B"},
    "transporteur": {"password": "tra123", "role": "transporteur", "actor": "Transporteur C"},
    "distributeur": {"password": "dis123", "role": "distributeur", "actor": "Distributeur D"},
}
ORDER = ["fabricant", "fournisseur", "transporteur", "distributeur"]
tokens = {}  # token -> account, erased when the server restarts
bearer = HTTPBearer()


class Login(BaseModel):
    username: str
    password: str


class NewProduct(BaseModel):
    code: str
    name: str
    origin: str


class NewStep(BaseModel):
    place: str
    date: date


@app.exception_handler(ChainOffline)
def chain_offline(request: Request, error: ChainOffline):
    return JSONResponse(status_code=503, content={"detail": "Blockchain indisponible"})


def current_actor(auth: HTTPAuthorizationCredentials = Depends(bearer)):
    account = tokens.get(auth.credentials)
    if account is None:
        raise HTTPException(401, "Connexion requise")
    return account


def find_anomalies(steps):
    positions = [ORDER.index(step["role"]) for step in steps]
    dates = [step["date"] for step in steps]
    anomalies = []
    if positions and set(range(max(positions))) - set(positions):
        anomalies.append("Une étape manque dans le parcours")
    if positions != sorted(positions):
        anomalies.append("Les étapes ne sont pas dans le bon ordre")
    if dates != sorted(dates):
        anomalies.append("Une date est plus ancienne que celle de l'étape précédente")
    return anomalies


def read_product(code):
    product = blockchain.get_product(code)
    if product is None:
        raise HTTPException(404, "Produit inconnu")
    anomalies = find_anomalies(product["steps"])
    if not product["steps"]:
        product["status"] = "en attente"  # created, but nothing to check yet
    else:
        product["status"] = "suspect" if anomalies else "authentique"
    product["anomalies"] = anomalies
    return product


@app.post("/login")
def login(data: Login):
    account = ACCOUNTS.get(data.username)
    if account is None or account["password"] != data.password:
        raise HTTPException(401, "Identifiant ou mot de passe incorrect")
    token = secrets.token_hex(16)
    tokens[token] = account
    return {"token": token, "role": account["role"], "actor": account["actor"]}


@app.get("/products/{code}")
def get_product(code: str):
    return read_product(code)


@app.post("/products", status_code=201)
def create_product(data: NewProduct, actor=Depends(current_actor)):
    if actor["role"] != "fabricant":
        raise HTTPException(403, "Seul le fabricant peut créer un produit")
    if not data.code.strip():
        raise HTTPException(400, "Le code est vide")
    if blockchain.get_product(data.code) is not None:
        raise HTTPException(409, "Ce produit existe déjà")
    blockchain.create_product(data.code, data.name, actor["actor"], data.origin)
    return read_product(data.code)


@app.post("/products/{code}/steps", status_code=201)
def add_step(code: str, data: NewStep, actor=Depends(current_actor)):
    read_product(code)  # answers 404 if the product is unknown
    blockchain.add_step(
        code, actor["role"], actor["actor"], data.place, data.date.isoformat()
    )
    return read_product(code)