from app.services.openai_service import OpenAIService
from app.services.gemini_service import GeminiService
from app.core.config import settings


def get_ai_service(provider: str | None = None):
    selected = (provider or settings.DEFAULT_AI_PROVIDER).lower()

    if selected == "openai":
        return OpenAIService()

    if selected == "gemini":
        return GeminiService()

    raise ValueError(f"Unsupported provider: {selected}")