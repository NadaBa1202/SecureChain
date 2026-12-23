import datetime as dt
from typing import Annotated, Literal
from pydantic import BaseModel, Field, StringConstraints

Lang = Literal["fr", "en"]
Text = Annotated[str, StringConstraints(strip_whitespace=True, min_length=1, max_length=60)]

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

class StepOut(BaseModel):
    role: str
    actor: str
    place: str
    date: dt.date

class Contact(BaseModel):
    website: str
    phone: str

class ProductOut(BaseModel):
    code: str
    name: str | None = None
    status: Literal["Authentic", "Suspect", "Unknown"]
    anomalies: list[str] = []
    steps: list[StepOut] = []
    manufacturer_contact: Contact | None = None
