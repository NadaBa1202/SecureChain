from app.domain.models import Product

ORDER = ["manufacturer", "supplier", "transporter", "distributor"]

def find_anomalies(product: Product) -> list[str]:
    positions = [ORDER.index(s.role) for s in product.steps]
    anomalies = []
    if positions and set(range(max(positions) + 1)) - set(positions):
        anomalies.append("A step is missing")
    if positions != sorted(positions):
        anomalies.append("Steps are in the wrong order")
    if any(b.date < a.date for a, b in zip(product.steps, product.steps[1:])):
        anomalies.append("A step is dated before the previous one")
    return anomalies