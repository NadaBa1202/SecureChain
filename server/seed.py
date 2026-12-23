import qrcode

import blockchain

PRODUCTS = {
    # Normal journey: Authentic
    "P001": {
        "info": ("Huile d'olive", "Fabricant A", "Sfax"),
        "steps": [
            ("manufacturer", "Fabricant A", "Sfax", "2026-12-18"),
            ("supplier", "Fournisseur B", "Tunis", "2026-12-19"),
            ("transporter", "Transporteur C", "Sousse", "2026-12-20"),
            ("distributor", "Distributeur D", "Monastir", "2026-12-21"),
        ],
    },
    # The supplier is missing and one date goes backwards: Suspect
    "P002": {
        "info": ("Miel de montagne", "Fabricant A", "Béja"),
        "steps": [
            ("manufacturer", "Fabricant A", "Béja", "2026-12-20"),
            ("transporter", "Transporteur C", "Tunis", "2026-12-18"),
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

# P999 is never created, so the API must answer "Unknown"
for code in [*PRODUCTS, "P999"]:
    qrcode.make(code).save(f"{code}.png")
    print(f"{code}.png saved")