from pydantic import BaseModel, Field
from typing import Literal


class ChatRequest(BaseModel):
    prompt: str = Field(..., min_length=1)
    provider: Literal["openai", "gemini"] | None = None


class ChatResponse(BaseModel):
    provider: str
    model: str
    output: str