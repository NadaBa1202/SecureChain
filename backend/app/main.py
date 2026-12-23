import logging
import httpx
import ollama
from fastapi import FastAPI, Request
from fastapi.responses import JSONResponse
from app.api.routers import auth, products
from app.application.use_cases.get_product import ProductNotFound

app = FastAPI(title="SecureChain API")
app.include_router(auth.router)
app.include_router(products.router)

@app.get("/health")
def health():
    return {"status": "ok"}

@app.exception_handler(ProductNotFound)
def product_not_found(request: Request, error: ProductNotFound):
    return JSONResponse({"detail": "Unknown product"}, status_code=404)

# Ollama stopped, model not downloaded, or answer too slow
@app.exception_handler(ConnectionError)
@app.exception_handler(ollama.ResponseError)
@app.exception_handler(httpx.HTTPError)
def ai_unavailable(request: Request, error: Exception):
    logging.getLogger("uvicorn.error").warning("AI unavailable: %r", error)
    return JSONResponse({"detail": "The AI service is unavailable"}, status_code=503)
