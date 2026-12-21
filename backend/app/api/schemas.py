from typing import Literal
from pydantic import BaseModel

class Question(BaseModel):
    question: str
    lang: Literal["fr", "en"] = "fr"