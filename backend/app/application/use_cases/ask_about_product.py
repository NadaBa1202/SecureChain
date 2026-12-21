from app.application.ports import AIAssistant, ProductRepository
from app.domain.anomaly_rules import find_anomalies

class ProductNotFound(Exception):
    pass

class AskAboutProduct:
    def __init__(self, repo: ProductRepository, ai: AIAssistant):
        self.repo = repo
        self.ai = ai

    async def execute(self, code: str, question: str, lang: str) -> str:
        product = await self.repo.get(code)
        if product is None:
            raise ProductNotFound(code)
        product.anomalies = find_anomalies(product)
        product.status = "Suspect" if product.anomalies else "Authentic"
        return await self.ai.answer(question, product, lang)