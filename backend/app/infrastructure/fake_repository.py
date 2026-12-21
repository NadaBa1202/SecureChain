from datetime import date
from app.domain.models import Product, Step

PRODUCTS = {
    "P001": Product("P001", "Huile d'olive", [
        Step("manufacturer", "Atelier A", "Sfax", date(2026, 12, 1)),
        Step("supplier", "Depot B", "Sousse", date(2026, 12, 5)),
        Step("transporter", "Trans C", "Tunis", date(2026, 12, 3)),
    ]),
    "P002": Product("P002", "Dattes", [
        Step("manufacturer", "Ferme D", "Douz", date(2026, 12, 1)),
        Step("supplier", "Depot E", "Gabes", date(2026, 12, 2)),
    ]),
}

class FakeProductRepository:
    async def get(self, code: str) -> Product | None:
        return PRODUCTS.get(code)