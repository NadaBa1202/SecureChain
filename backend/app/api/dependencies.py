from fastapi import Depends, HTTPException
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from app.application.use_cases.add_step import AddStep
from app.application.use_cases.ask_about_product import AskAboutProduct
from app.application.use_cases.create_product import CreateProduct
from app.application.use_cases.generate_report import GenerateReport
from app.application.use_cases.get_product import GetProduct
from app.infrastructure.auth import Actor, actor_from_token
from app.infrastructure.fake_repository import FakeProductRepository
from app.infrastructure.ollama_assistant import OllamaAssistant
from app.infrastructure.pdf_generator import PdfReportRenderer

# One shared instance. Swap this line for the blockchain repository later.
repository = FakeProductRepository()

def get_repository():
    return repository

def get_ai():
    return OllamaAssistant()

def get_product_use_case(repo=Depends(get_repository)) -> GetProduct:
    return GetProduct(repo)

def get_ask_use_case(repo=Depends(get_repository), ai=Depends(get_ai)) -> AskAboutProduct:
    return AskAboutProduct(repo, ai)

def get_report_use_case(repo=Depends(get_repository), ai=Depends(get_ai)) -> GenerateReport:
    return GenerateReport(repo, ai, PdfReportRenderer())

def get_create_use_case(repo=Depends(get_repository)) -> CreateProduct:
    return CreateProduct(repo)

def get_add_step_use_case(repo=Depends(get_repository)) -> AddStep:
    return AddStep(repo)

bearer = HTTPBearer(auto_error=False)

def current_actor(credentials: HTTPAuthorizationCredentials | None = Depends(bearer)) -> Actor:
    actor = actor_from_token(credentials.credentials) if credentials else None
    if actor is None:
        raise HTTPException(401, "Login required")
    return actor
