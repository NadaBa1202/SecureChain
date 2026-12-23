import os
import secrets
from dataclasses import dataclass
from datetime import datetime, timedelta, timezone
import jwt

# Four accounts created in advance, one per role. The username is the role.
ACCOUNTS = {
    "manufacturer": "Atelier A",
    "supplier": "Depot B",
    "transporter": "Trans C",
    "distributor": "Distrib D",
}
# Without SECRET_KEY, a random key is used: tokens stop working after a restart.
SECRET_KEY = os.getenv("SECRET_KEY") or secrets.token_hex(32)
TOKEN_HOURS = 8

@dataclass
class Actor:
    role: str
    name: str

def login(username: str, password: str) -> str | None:
    """Returns a token, or None if the username or password is wrong."""
    if username not in ACCOUNTS:
        return None
    expected = os.getenv(f"{username.upper()}_PASSWORD")
    if not expected or not secrets.compare_digest(password.encode(), expected.encode()):
        return None
    expires = datetime.now(timezone.utc) + timedelta(hours=TOKEN_HOURS)
    return jwt.encode({"sub": username, "exp": expires}, SECRET_KEY, algorithm="HS256")

def actor_from_token(token: str) -> Actor | None:
    try:
        role = jwt.decode(token, SECRET_KEY, algorithms=["HS256"])["sub"]
    except jwt.InvalidTokenError:
        return None
    return Actor(role, ACCOUNTS[role]) if role in ACCOUNTS else None

def manufacturer_contact() -> dict:
    return {
        "website": os.getenv("MANUFACTURER_WEBSITE") or "",
        "phone": os.getenv("MANUFACTURER_PHONE") or "",
    }
