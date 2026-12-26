# SecureChain backend

## Install and run (from the `backend` folder)
    python -m venv .venv
    .venv\Scripts\activate            (Linux/Mac: source .venv/bin/activate)
    pip install -r requirements.txt
    copy .env.example .env            (Linux/Mac: cp) then edit .env
    ollama pull llama3.2
    uvicorn app.main:app --reload --env-file .env

Interactive documentation: http://127.0.0.1:8000/docs

## Layers
| Folder | Role |
|---|---|
| domain | Product, Step, anomaly rules. No framework. |
| application | Use cases and ports (interfaces). |
| infrastructure | Ollama, PDF, repository, accounts. |
| api | FastAPI routes and schemas. |

## API (for the Flutter app)
| Method | Path | Token | Use |
|---|---|---|---|
| GET | /products/{code} | no | History and status (Unknown is a 200) |
| POST | /products/{code}/ask | no | {"question": "...", "lang": "fr"} |
| GET | /products/{code}/report?lang=fr | no | PDF |
| GET | /products/{code}/report/text?lang=fr | no | {"text": "..."} (same summary, as text) |
| GET | /products/{code}/qrcode | no | PNG of the QR code |
| POST | /auth/login | no | {"username": "supplier", "password": "..."} |
| POST | /products | manufacturer | {"name": "...", "place": "...", "date": "2026-12-01", "origin": "...", "code": "..."} |
| POST | /products/{code}/steps | any actor | {"place": "...", "date": "2026-12-02"} |

`date` is optional (default: today). `origin` is optional (default: `place`). `code` is optional (letters, digits, - and _; default: made by the server). Send the token as `Authorization: Bearer <token>`.
Errors: 401 login, 403 wrong role, 404 unknown product, 409 code already used, 422 bad input, 503 AI or blockchain unavailable.
`anomalies` are in English: translate them in the app.

## Flutter
- Android emulator: the server is http://10.0.2.2:8000
- Real phone, same Wi-Fi: add `--host 0.0.0.0` to uvicorn and use the computer's IP.
- In android/app/src/main/AndroidManifest.xml: add the INTERNET permission and
  android:usesCleartextTraffic="true", otherwise the APK cannot call an http server.

## Blockchain
`infrastructure/blockchain_repository.py` implements the three methods of `ProductRepository`
(`get`, `add`, `add_step`) on top of `infrastructure/blockchain.py` (Montaha).
Start the Hardhat node and deploy the contract first. If the node is off, the API answers 503.
To work without the blockchain, put `REPOSITORY=fake` in `.env` (data kept in memory, lost on restart).
