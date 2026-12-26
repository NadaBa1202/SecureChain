from fastapi import APIRouter, HTTPException
from app.api.schemas import Login, Token
from app.infrastructure.auth import ACCOUNTS, login

router = APIRouter(prefix="/auth", tags=["auth"])

@router.post("/login", response_model=Token)
def log_in(body: Login):
    token = login(body.username, body.password)
    if token is None:
        raise HTTPException(401, "Wrong username or password")
    return Token(token=token, role=body.username, name=ACCOUNTS[body.username])
