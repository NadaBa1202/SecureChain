from app.application.use_cases.ask_about_product import AskAboutProduct
from app.infrastructure.fake_repository import FakeProductRepository
from app.infrastructure.ollama_assistant import OllamaAssistant

def get_ask_use_case() -> AskAboutProduct:
    return AskAboutProduct(FakeProductRepository(), OllamaAssistant())