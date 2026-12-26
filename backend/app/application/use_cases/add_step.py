from app.application.ports import ProductRepository
from app.application.use_cases.get_product import GetProduct
from app.domain.models import Product, Step

class AddStep:
    """An abnormal step is still recorded, so that it can be reported."""

    def __init__(self, repo: ProductRepository):
        self.repo = repo

    async def execute(self, code: str, step: Step) -> Product:
        get_product = GetProduct(self.repo)
        await get_product.execute(code)  # raises ProductNotFound
        await self.repo.add_step(code, step)
        return await get_product.execute(code)
