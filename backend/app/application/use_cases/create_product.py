import secrets
from datetime import date
from app.application.ports import ProductRepository
from app.application.use_cases.get_product import GetProduct
from app.domain.models import Product, Step

class CreateProduct:
    def __init__(self, repo: ProductRepository):
        self.repo = repo

    async def execute(self, name: str, actor: str, place: str, day: date) -> Product:
        code = "P" + secrets.token_hex(4).upper()
        first_step = Step("manufacturer", actor, place, day)
        await self.repo.add(Product(code, name, [first_step]))
        return await GetProduct(self.repo).execute(code)
