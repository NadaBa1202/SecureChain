import json
from datetime import datetime, timezone
from pathlib import Path

from web3 import Web3

CONTRACT_ADDRESS = "0x5FbDB2315678afecb367f032d93F642f64180aa3"
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
ARTIFACT = (
    ROOT / "blockchain" / "artifacts"
    / "contracts" / "SecureChain.sol" / "SecureChain.json"
)
w3 = Web3(Web3.HTTPProvider("http://127.0.0.1:8545"))
abi = json.loads(ARTIFACT.read_text(encoding="utf-8"))["abi"]
contract = w3.eth.contract(address=CONTRACT_ADDRESS, abi=abi)


def _send(call):
    # Account 0 deployed the contract, so it is the only one allowed to write
    tx_hash = call.transact({"from": w3.eth.accounts[0]})
    w3.eth.wait_for_transaction_receipt(tx_hash)


def create_product(code, name, manufacturer, origin):
    _send(contract.functions.createProduct(code, name, manufacturer, origin))


def add_step(code, role, actor, place, date):
    # date is text such as "2026-12-20"
    day = datetime.strptime(date, "%Y-%m-%d").replace(tzinfo=timezone.utc)
    timestamp = int(day.timestamp())
    _send(contract.functions.addStep(code, role, actor, place, timestamp))


def get_product(code):
    _, name, manufacturer, origin, exists = contract.functions.getProduct(code).call()
    if not exists:
        return None
    steps = [
        {
            "role": role,
            "actor": actor,
            "place": place,
            "date": datetime.fromtimestamp(date, timezone.utc).strftime("%Y-%m-%d"),
        }
        for role, actor, place, date in contract.functions.getSteps(code).call()
    ]
    return {
        "code": code,
        "name": name,
        "manufacturer": manufacturer,
        "origin": origin,
        "steps": steps,
    }


if __name__ == "__main__":
    print("Connected:", w3.is_connected())
    if get_product("P001") is None:
        create_product("P001", "Huile d'olive", "Fabricant A", "Sfax")
        add_step("P001", "manufacturer", "Fabricant A", "Sfax", "2026-12-20")
        add_step("P001", "supplier", "Fournisseur B", "Tunis", "2026-12-21")
    print(json.dumps(get_product("P001"), indent=2, ensure_ascii=False))
    print("Unknown code:", get_product("XXX"))