from app.application.ports import AIAssistant, ProductRepository
from app.application.use_cases.get_product import GetProduct

class AskAboutProduct:
    def __init__(self, repo: ProductRepository, ai: AIAssistant):
        self.get_product = GetProduct(repo)
        self.ai = ai

    async def execute(self, code: str, question: str, lang: str) -> str:
        product = await self.get_product.execute(code)
        return await self.ai.answer(question, product, lang)
