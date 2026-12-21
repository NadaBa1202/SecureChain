from fastapi import FastAPI
from app.api.routers import products

app = FastAPI(title="SecureChain API")
app.include_router(products.router)

@app.get("/health")
def health():
    return {"status": "ok"}