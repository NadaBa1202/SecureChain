from app.application.ports import AIAssistant, ProductRepository, ReportRenderer
from app.application.use_cases.get_product import GetProduct

class GenerateReport:
    def __init__(self, repo: ProductRepository, ai: AIAssistant, renderer: ReportRenderer):
        self.get_product = GetProduct(repo)
        self.ai = ai
        self.renderer = renderer

    async def execute(self, code: str, lang: str) -> bytes:
        product = await self.get_product.execute(code)
        summary = await self.ai.write_report(product, lang)
        return self.renderer.render(product, summary, lang)
