import qrcode

import blockchain

PRODUCTS = {
    # Normal journey: authentique
    "P001": {
        "info": ("Huile d'olive", "Fabricant A", "Sfax"),
        "steps": [
            ("fabricant", "Fabricant A", "Sfax", "2026-12-18"),
            ("fournisseur", "Fournisseur B", "Tunis", "2026-12-19"),
            ("transporteur", "Transporteur C", "Sousse", "2026-12-20"),
            ("distributeur", "Distributeur D", "Monastir", "2026-12-21"),
        ],
    },
    # The supplier is missing and one date goes backwards: suspect
    "P002": {
        "info": ("Miel de montagne", "Fabricant A", "Béja"),
        "steps": [
            ("fabricant", "Fabricant A", "Béja", "2026-12-20"),
            ("transporteur", "Transporteur C", "Tunis", "2026-12-18"),
        ],
    },
}

for code, product in PRODUCTS.items():
    if blockchain.get_product(code) is not None:
        print(code, "already exists, skipped")
        continue
    blockchain.create_product(code, *product["info"])
    for step in product["steps"]:
        blockchain.add_step(code, *step)
    print(code, "created")

# P999 is never created, so the app must answer "Inconnu"
for code in [*PRODUCTS, "P999"]:
    qrcode.make(code).save(f"{code}.png")
    print(f"{code}.png saved")