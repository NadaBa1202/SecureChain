from dataclasses import dataclass, field
from datetime import date

@dataclass
class Step:
    role: str
    actor: str
    place: str
    date: date

@dataclass
class Product:
    code: str
    name: str
    steps: list[Step]
    status: str = ""
    anomalies: list[str] = field(default_factory=list)
    manufacturer: str = ""
    origin: str = ""