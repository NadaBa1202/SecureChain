from typing import Protocol
from app.domain.models import Product

class ProductRepository(Protocol):
    async def get(self, code: str) -> Product | None: ...

class AIAssistant(Protocol):
    async def answer(self, question: str, product: Product, lang: str) -> str: ...