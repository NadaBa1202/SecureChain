from copy import deepcopy
from datetime import date
from app.domain.models import Product, Step

PRODUCTS = {
    "P001": Product("P001", "Huile d'olive", [
        Step("manufacturer", "Atelier A", "Sfax", date(2026, 12, 1)),
        Step("supplier", "Depot B", "Sousse", date(2026, 12, 5)),
        Step("transporter", "Trans C", "Tunis", date(2026, 12, 3)),
    ], manufacturer="Atelier A", origin="Sfax"),
    "P002": Product("P002", "Dattes", [
        Step("manufacturer", "Ferme D", "Douz", date(2026, 12, 1)),
        Step("supplier", "Depot E", "Gabes", date(2026, 12, 2)),
    ], manufacturer="Ferme D", origin="Douz"),
}

class FakeProductRepository:
    """In-memory stand-in for the blockchain. Data is lost when the server restarts."""

    def __init__(self):
        self.products = deepcopy(PRODUCTS)

    async def get(self, code: str) -> Product | None:
        return deepcopy(self.products.get(code))

    async def add(self, product: Product) -> None:
        if product.code in self.products:
            raise ValueError(f"Product {product.code} already exists")
        self.products[product.code] = deepcopy(product)

    async def add_step(self, code: str, step: Step) -> None:
        self.products[code].steps.append(deepcopy(step))
