import datetime as dt
from typing import Annotated, Literal
from pydantic import BaseModel, Field, StringConstraints, field_validator

Lang = Literal["fr", "en"]
Text = Annotated[str, StringConstraints(strip_whitespace=True, min_length=1, max_length=60)]
# A product code goes in a URL and in a QR code: letters, digits, - and _ only.
Code = Annotated[str, StringConstraints(strip_whitespace=True, pattern=r"^[A-Za-z0-9_-]{1,30}$")]

class Question(BaseModel):
    question: Annotated[str, StringConstraints(strip_whitespace=True, min_length=1, max_length=500)]
    lang: Lang = "fr"

class Answer(BaseModel):
    answer: str

class Login(BaseModel):
    username: str
    password: str

class Token(BaseModel):
    token: str
    role: str
    name: str

class NewStep(BaseModel):
    place: Text
    date: dt.date = Field(default_factory=dt.date.today)

class NewProduct(NewStep):
    name: Text
    origin: Text | None = None  # if missing, the place of the first step is used
    code: Code | None = None    # if missing, the server makes one

    @field_validator("code", "origin", mode="before")
    @classmethod
    def blank_is_missing(cls, value):
        return None if isinstance(value, str) and not value.strip() else value

class StepOut(BaseModel):
    role: str
    actor: str
    place: str
    date: dt.date

class Contact(BaseModel):
    website: str
    phone: str

class ReportText(BaseModel):
    text: str

class ProductOut(BaseModel):
    code: str
    name: str | None = None
    manufacturer: str | None = None
    origin: str | None = None
    status: Literal["Authentic", "Suspect", "Unknown"]
    anomalies: list[str] = []
    steps: list[StepOut] = []
    manufacturer_contact: Contact | None = None
