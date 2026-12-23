import json
import os
from dataclasses import asdict
from ollama import AsyncClient
from app.domain.models import Product

SYSTEM_PROMPT = """You are SecureChain's assistant.
Answer ONLY from the product data provided.
If the answer is not in the data, say you don't know.
The status and anomalies are already computed: explain them, never change them.
Keep answers short and simple."""

class OllamaAssistant:
    def __init__(self):
        self.client = AsyncClient(timeout=60)
        self.model = os.getenv("OLLAMA_MODEL") or "llama3.2"

    async def answer(self, question: str, product: Product, lang: str) -> str:
        return await self._chat(f"Question: {question}", product, lang)

    async def write_report(self, product: Product, lang: str) -> str:
        task = (
            "Write one paragraph (80 words maximum) for a consumer report: "
            "describe the product's journey and explain its status. "
            "Plain text only: no title, no list, no markdown."
        )
        return await self._chat(task, product, lang)

    async def _chat(self, task: str, product: Product, lang: str) -> str:
        language = "French" if lang == "fr" else "English"
        data = json.dumps(asdict(product), default=str, ensure_ascii=False)
        response = await self.client.chat(
            model=self.model,
            messages=[
                {"role": "system", "content": SYSTEM_PROMPT},
                {"role": "user", "content": f"Product data:\n{data}\n\n{task}\nWrite in {language}."},
            ],
            options={"temperature": 0.2},
        )
        return response["message"]["content"].strip()
