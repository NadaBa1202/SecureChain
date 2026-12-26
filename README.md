# SecureChain

Check that a product is authentic by scanning its QR code with an Android phone.
Each step of the product's journey is stored in a local Ethereum blockchain, the API
finds the anomalies, and an AI (Llama, through Ollama) answers questions and writes a report.

Développement Mobile project, December 2026.
Team: Wejden Hammami, Nada Ben Abdelhafidh, Montaha Mattoussi.

## Demo video

[Watch the demo, filmed on an Android phone](demo/demo-securechain.mp4)

## How it works

```
Flutter app (Android phone)
        |   HTTP, same Wi-Fi
API FastAPI (backend, port 8000)  --->  Llama (Ollama)
        |
blockchain.py
        |
SecureChain.sol (local Hardhat node, port 8545)
```

| Folder | Content | Details |
| --- | --- | --- |
| `mobile/` | Flutter app: scan, product history, AI questions, PDF report, actor space, French and English | [mobile/README.md](mobile/README.md) |
| `backend/` | FastAPI API: status and anomalies, actor accounts, AI | [backend/README.md](backend/README.md) |
| `blockchain/` | Solidity contract and its tests (Hardhat) | [blockchain/README.md](blockchain/README.md) |
| `server/` | `blockchain.py`, `seed.py` (demo products) and their QR codes | |
| `demo/` | The demo video, filmed on the phone | |

## Installation (Windows, short version)

You need Flutter 3.50, Node.js 22 or newer, Python 3.11 or newer, Ollama, and an Android
phone on the same Wi-Fi as the computer. Commands start from the root of the repository.

**Once:**

```powershell
py -3.13 -m venv venv
venv\Scripts\python -m pip install -r backend\requirements.txt -r server\requirements.txt
cd blockchain
npm.cmd ci
npx.cmd hardhat build
cd ..\backend
copy .env.example .env
ollama pull llama3.2
```

Then open `backend\.env`: replace each `change-me` with a password, and `SECRET_KEY` with a long
random text. This file never goes to GitHub.

**Each time, in 3 terminals:**

```powershell
# Terminal 1: the blockchain (keep it open)
cd blockchain
npx.cmd hardhat node

# Terminal 2: the contract and the demo products
cd blockchain
npx.cmd hardhat ignition deploy ignition/modules/SecureChain.ts --network localhost
cd ..\server
..\venv\Scripts\python seed.py

# Terminal 3: the API (keep it open)
cd backend
..\venv\Scripts\python -m uvicorn app.main:app --host 0.0.0.0 --port 8000 --env-file .env
```

The blockchain is erased when terminal 1 stops. After restarting it, delete the folder
`blockchain\ignition\deployments\chain-31337`, then run terminal 2 again: otherwise Hardhat
thinks the contract is still deployed and `seed.py` fails.

**The app:** put the computer's IP address (`ipconfig`) in `mobile/lib/services/api.dart`,
then install it on the phone as explained in [mobile/README.md](mobile/README.md).

## Demo data

| QR code | Expected result |
| --- | --- |
| `server/P001.png` | Authentic: 4 steps in the right order |
| `server/P002.png` | Suspect: the supplier is missing and a date goes backwards |
| `server/P999.png` | Unknown: this code is not in the blockchain |

Actor accounts: `manufacturer`, `supplier`, `transporter` and `distributor`, with the passwords
chosen in `backend/.env`. Consumers need no account.
