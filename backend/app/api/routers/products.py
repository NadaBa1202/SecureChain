from dataclasses import asdict
from io import BytesIO
import qrcode
from fastapi import APIRouter, Depends, HTTPException, Response
from app.api import dependencies as deps
from app.api.schemas import Answer, Lang, NewProduct, NewStep, ProductOut, Question, ReportText
from app.application.use_cases.get_product import ProductNotFound
from app.domain.models import Product, Step
from app.infrastructure.auth import Actor, manufacturer_contact

router = APIRouter(prefix="/products", tags=["products"])

def to_out(product: Product) -> ProductOut:
    return ProductOut(**asdict(product), manufacturer_contact=manufacturer_contact())

@router.get("/{code}", response_model=ProductOut)
async def read_product(code: str, use_case=Depends(deps.get_product_use_case)):
    try:
        return to_out(await use_case.execute(code))
    except ProductNotFound:
        # "Unknown" is a normal scan result, not an error.
        return ProductOut(code=code, status="Unknown")

@router.post("/{code}/ask", response_model=Answer)
async def ask(code: str, body: Question, use_case=Depends(deps.get_ask_use_case)):
    return Answer(answer=await use_case.execute(code, body.question, body.lang))

@router.get("/{code}/report")
async def report(code: str, lang: Lang = "fr", use_case=Depends(deps.get_report_use_case)):
    pdf = await use_case.execute(code, lang)
    return Response(pdf, media_type="application/pdf",
                    headers={"Content-Disposition": 'attachment; filename="report.pdf"'})

@router.get("/{code}/report/text", response_model=ReportText)
async def report_text(code: str, lang: Lang = "fr", use_case=Depends(deps.get_report_use_case)):
    return ReportText(text=await use_case.text(code, lang))

@router.get("/{code}/qrcode")
async def qr_code(code: str, use_case=Depends(deps.get_product_use_case)):
    await use_case.execute(code)  # no QR code for an unknown product
    buffer = BytesIO()
    qrcode.make(code).save(buffer, format="PNG")  # the QR holds only the product code
    return Response(buffer.getvalue(), media_type="image/png")

@router.post("", response_model=ProductOut, status_code=201)
async def create_product(body: NewProduct, actor: Actor = Depends(deps.current_actor),
                         use_case=Depends(deps.get_create_use_case)):
    if actor.role != "manufacturer":
        raise HTTPException(403, "Only the manufacturer can create a product")
    return to_out(await use_case.execute(body.name, actor.name, body.place, body.date,
                                         origin=body.origin, code=body.code))

@router.post("/{code}/steps", response_model=ProductOut, status_code=201)
async def add_step(code: str, body: NewStep, actor: Actor = Depends(deps.current_actor),
                   use_case=Depends(deps.get_add_step_use_case)):
    # Role and name come from the token, so an actor cannot pretend to be another one.
    step = Step(actor.role, actor.name, body.place, body.date)
    return to_out(await use_case.execute(code, step))
