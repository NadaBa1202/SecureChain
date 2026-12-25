# SecureChain: blockchain

SecureChain checks that a product is authentic by scanning its QR code. This part
contains the smart contract that stores each product's journey, and the Python file that
the API uses to read and write it.

```
Flutter app
   |
API (backend, port 8000)
   |
blockchain.py
   |
SecureChain.sol (Hardhat, port 8545)
```

The Flutter app only talks to the API. Its routes are described in `backend/README.md`.

| File | Content |
| --- | --- |
| `blockchain/contracts/SecureChain.sol` | The smart contract |
| `blockchain/test/SecureChain.ts` | Its 5 tests |
| `blockchain/ignition/modules/SecureChain.ts` | Deployment |
| `server/blockchain.py` | Reads and writes the contract |
| `server/seed.py` | Creates the demo products and their QR codes |

## 1. Install (once)

You need [Node.js](https://nodejs.org) 22 or newer, [Python](https://www.python.org) 3 and Git.
This was tested on Windows with Node 26 and Python 3.14. The commands are for PowerShell and
start from the root of the repository. On Mac or Linux, write `npm` and `npx` without `.cmd`,
and `/` instead of `\`.

```powershell
cd blockchain
npm.cmd ci
npx.cmd hardhat build
npx.cmd hardhat test
cd ..\server
python -m pip install -r requirements.txt
```

`hardhat build` is required: it creates the `artifacts` folder, which is not on GitHub.
The tests should end with `5 passing`.

## 2. Start (each time)

**Terminal 1, the blockchain. Keep it open:**

```powershell
cd blockchain
npx.cmd hardhat node
```

**Terminal 2, the contract and the demo products:**

```powershell
cd blockchain
npx.cmd hardhat ignition deploy ignition/modules/SecureChain.ts --network localhost
cd ..\server
python seed.py
```

The address shown must be `0x5FbDB2315678afecb367f032d93F642f64180aa3`, the one written in
`server/blockchain.py`.

**Terminal 3, the API:** see `backend/README.md`.

**The blockchain is erased when terminal 1 stops.** After restarting it, run terminal 2 again.
Products added through the app are lost, only the demo products come back.

## 3. Demo data

`seed.py` saves these QR codes in the `server` folder. A QR code contains only the product code,
as plain text.

| QR code | Expected result |
| --- | --- |
| `P001.png` | `Authentic`, 4 steps |
| `P002.png` | `Suspect`: the supplier is missing and a date goes backwards |
| `P999.png` | `Unknown`: this product is never created |

The roles stored in the blockchain are `manufacturer`, `supplier`, `transporter` and `distributor`.
The API needs exactly these words to find the anomalies.

## 4. Connect the API

`blockchain.py` has three functions:

| Function | Result |
| --- | --- |
| `get_product(code)` | The product, or `None` if the code is unknown |
| `create_product(code, name, manufacturer, origin)` | Creates a product with no steps |
| `add_step(code, role, actor, place, date)` | Adds a step at the end of the journey |

Dates are text written `YYYY-MM-DD`. A product looks like this:

```json
{
  "code": "P001",
  "name": "Huile d'olive",
  "manufacturer": "Fabricant A",
  "origin": "Sfax",
  "steps": [
    {"role": "manufacturer", "actor": "Fabricant A", "place": "Sfax", "date": "2026-12-18"}
  ]
}
```

The file only stores and reads the data. The API computes the status and the anomalies.

Errors to handle in the API:

| Error | Cause |
| --- | --- |
| `requests.exceptions.ConnectionError` | The blockchain is not running |
| `web3.exceptions.BadFunctionCallOutput` | The contract is not deployed |
| `web3.exceptions.ContractLogicError` | The product already exists, the code is empty, or a step was added to an unknown product |

The functions wait for the blockchain, so call them with `asyncio.to_thread` in an `async` route.

**If `blockchain.py` is moved,** change `ARTIFACT` at the top of the file: it must point to
`blockchain/artifacts/contracts/SecureChain.sol/SecureChain.json` at the root of the repository.
For example, from `backend/app/infrastructure/`, replace `.parent.parent` with `.parents[3]`.
`seed.py` imports this file, so its import must change too. The API also needs `web3` in its
`requirements.txt`.

## 5. Problems

| Problem | Solution |
| --- | --- |
| `FileNotFoundError ... SecureChain.json` | Run `npx.cmd hardhat build` in `blockchain` |
| Connection refused on port 8545 | Start terminal 1, then run terminal 2 |
| `BadFunctionCallOutput` | The contract is not deployed: run terminal 2 |
| The deployed address is not `0x5FbD...0aa3` | Stop terminal 1, start it again, then run terminal 2. Do not use `--reset` |
| `P001` has 2 steps instead of 4 | `blockchain.py` was run before `seed.py`. Restart terminal 1, then run terminal 2 |
| PowerShell refuses to run `npm` or `npx` | Write `npm.cmd` and `npx.cmd` |

## 6. Limits

- The blockchain is local and temporary. It is not a public network.
- Only the server's account can write to the contract. The roles are checked by the API.
