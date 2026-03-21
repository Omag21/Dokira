from google import genai
from app.services.ai_base import AIProvider
from app.core.config import settings


class GeminiService(AIProvider):
    def __init__(self):
        if not settings.GEMINI_API_KEY:
            raise ValueError("GEMINI_API_KEY is missing")

        self.client = genai.Client(api_key=settings.GEMINI_API_KEY)
        self.model = settings.GEMINI_MODEL

    async def generate_text(self, prompt: str) -> dict:
        response = self.client.models.generate_content(
            model=self.model,
            contents=prompt
        )

        return {
            "provider": "gemini",
            "model": self.model,
            "output": response.text
        }