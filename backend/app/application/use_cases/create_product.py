import secrets
from datetime import date
from app.application.ports import ProductRepository
from app.application.use_cases.get_product import GetProduct
from app.domain.models import Product, Step

class ProductAlreadyExists(Exception):
    pass

class CreateProduct:
    def __init__(self, repo: ProductRepository):
        self.repo = repo

    async def execute(self, name: str, actor: str, place: str, day: date,
                      origin: str | None = None, code: str | None = None) -> Product:
        if code is None:
            code = "P" + secrets.token_hex(4).upper()
        if await self.repo.get(code) is not None:
            raise ProductAlreadyExists(code)
        first_step = Step("manufacturer", actor, place, day)
        product = Product(code, name, [first_step], manufacturer=actor, origin=origin or place)
        await self.repo.add(product)
        return await GetProduct(self.repo).execute(code)
