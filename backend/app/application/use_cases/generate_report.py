from app.application.ports import AIAssistant, ProductRepository, ReportRenderer
from app.application.use_cases.get_product import GetProduct

class GenerateReport:
    def __init__(self, repo: ProductRepository, ai: AIAssistant, renderer: ReportRenderer):
        self.get_product = GetProduct(repo)
        self.ai = ai
        self.renderer = renderer

    async def _summary(self, code: str, lang: str):
        product = await self.get_product.execute(code)
        return product, await self.ai.write_report(product, lang)

    async def execute(self, code: str, lang: str) -> bytes:
        product, summary = await self._summary(code, lang)
        return self.renderer.render(product, summary, lang)

    async def text(self, code: str, lang: str) -> str:
        """Same summary as the PDF, as plain text, for the app to show and to build its own PDF."""
        _, summary = await self._summary(code, lang)
        return summary.replace("**", "").strip()
