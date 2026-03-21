from openai import OpenAI
from app.services.ai_base import AIProvider
from app.core.config import settings


class OpenAIService(AIProvider):
    def __init__(self):
        if not settings.OPENAI_API_KEY:
            raise ValueError("OPENAI_API_KEY is missing")

        self.client = OpenAI(api_key=settings.OPENAI_API_KEY)
        self.model = settings.OPENAI_MODEL

    async def generate_text(self, prompt: str) -> dict:
        response = self.client.responses.create(
            model=self.model,
            input=prompt
        )

        return {
            "provider": "openai",
            "model": self.model,
            "output": response.output_text
        }