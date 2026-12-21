from fastapi import APIRouter, Depends, HTTPException
from app.api.dependencies import get_ask_use_case
from app.api.schemas import Question
from app.application.use_cases.ask_about_product import AskAboutProduct, ProductNotFound

router = APIRouter(prefix="/products", tags=["products"])

@router.post("/{code}/ask")
async def ask(code: str, body: Question, use_case: AskAboutProduct = Depends(get_ask_use_case)):
    try:
        return {"answer": await use_case.execute(code, body.question, body.lang)}
    except ProductNotFound:
        raise HTTPException(404, "Unknown product")
    except Exception as error:
        print(error)
        raise HTTPException(503, "AI service unavailable")