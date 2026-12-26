from app.application.ports import ProductRepository
from app.domain.anomaly_rules import find_anomalies
from app.domain.models import Product

class ProductNotFound(Exception):
    pass

class GetProduct:
    """Loads a product and computes its status. The only place where status is decided."""

    def __init__(self, repo: ProductRepository):
        self.repo = repo

    async def execute(self, code: str) -> Product:
        product = await self.repo.get(code)
        if product is None:
            raise ProductNotFound(code)
        product.anomalies = find_anomalies(product)
        product.status = "Suspect" if product.anomalies else "Authentic"
        return product
