from fastapi import FastAPI

app = FastAPI(title="SecureChain API")

@app.get("/health")
def health():
    return {"status": "ok"}
