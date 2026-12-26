import asyncio
from datetime import date
from app.domain.models import Product, Step

try:  # web3 raises its own error when the node does not answer
    from web3.exceptions import ProviderConnectionError
    NODE_DOWN = (OSError, ProviderConnectionError)
except ImportError:
    NODE_DOWN = (OSError,)

class BlockchainUnavailable(Exception):
    pass

class BlockchainProductRepository:
    """Reads and writes products in the smart contract, through blockchain.py (Montaha)."""

    def __init__(self, chain=None):
        self._chain = chain  # tests give a fake; otherwise blockchain.py is loaded on first use

    async def _call(self, function: str, *args):
        def run():
            if self._chain is None:
                from app.infrastructure import blockchain
                self._chain = blockchain
            return getattr(self._chain, function)(*args)

        try:
            # web3 is synchronous: a thread keeps the server free while it waits
            return await asyncio.to_thread(run)
        except FileNotFoundError:
            raise  # a wrong path to the contract is a bug, not "blockchain off"
        except NODE_DOWN as error:
            raise BlockchainUnavailable(str(error)) from error

    async def get(self, code: str) -> Product | None:
        data = await self._call("get_product", code)
        if data is None:
            return None
        steps = [Step(s["role"], s["actor"], s["place"], date.fromisoformat(str(s["date"])[:10]))
                 for s in data["steps"]]
        return Product(code, data["name"], steps,
                       manufacturer=data["manufacturer"], origin=data["origin"])

    async def add(self, product: Product) -> None:
        await self._call("create_product", product.code, product.name,
                         product.manufacturer, product.origin)
        for step in product.steps:
            await self.add_step(product.code, step)

    async def add_step(self, code: str, step: Step) -> None:
        await self._call("add_step", code, step.role, step.actor, step.place,
                         step.date.isoformat())
