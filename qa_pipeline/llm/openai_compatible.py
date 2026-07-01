from __future__ import annotations

import json
import os
import urllib.request
from dataclasses import dataclass


@dataclass
class OpenAICompatibleResult:
    ok: bool
    text: str
    error: str = ""
    provider: str = "openai_compatible"


class OpenAICompatibleProvider:
    """Tiny dependency-free OpenAI-compatible chat client.

    This is intentionally minimal so the enterprise build does not require a new
    SDK package.  It works with OpenAI-compatible /chat/completions APIs such as
    OpenAI and DeepSeek when the base URL, API key and model are configured.
    """

    def __init__(self, provider: str = "openai", api_key: str = "", base_url: str = "", model: str = "") -> None:
        self.provider = (provider or "openai").strip().lower()
        self.api_key = api_key or self._env_key(self.provider)
        self.base_url = (base_url or self._default_base_url(self.provider)).rstrip("/")
        self.model = model or self._default_model(self.provider)

    @staticmethod
    def _env_key(provider: str) -> str:
        if provider == "deepseek":
            return os.getenv("DEEPSEEK_API_KEY", "")
        return os.getenv("OPENAI_API_KEY", "")

    @staticmethod
    def _default_base_url(provider: str) -> str:
        if provider == "deepseek":
            return os.getenv("DEEPSEEK_BASE_URL", "https://api.deepseek.com")
        return os.getenv("OPENAI_BASE_URL", "https://api.openai.com/v1")

    @staticmethod
    def _default_model(provider: str) -> str:
        if provider == "deepseek":
            return os.getenv("DEEPSEEK_MODEL", "deepseek-chat")
        return os.getenv("OPENAI_MODEL", "gpt-4.1-mini")

    def is_configured(self) -> bool:
        return bool(self.api_key and self.base_url and self.model)

    def chat(self, prompt: str, system: str = "") -> OpenAICompatibleResult:
        if not self.is_configured():
            return OpenAICompatibleResult(False, "", f"{self.provider} is not configured. Set API key/base URL/model in .env or GUI provider config.", provider=self.provider)
        payload = {
            "model": self.model,
            "messages": [
                {"role": "system", "content": system or "You are an enterprise QA automation assistant. Return concise, auditable guidance."},
                {"role": "user", "content": prompt or ""},
            ],
            "temperature": 0.2,
        }
        url = self.base_url + "/chat/completions"
        req = urllib.request.Request(
            url,
            data=json.dumps(payload).encode("utf-8"),
            headers={"Content-Type": "application/json", "Authorization": f"Bearer {self.api_key}"},
            method="POST",
        )
        try:
            with urllib.request.urlopen(req, timeout=180) as resp:
                data = json.loads(resp.read().decode("utf-8", errors="replace"))
            text = (((data.get("choices") or [{}])[0].get("message") or {}).get("content") or "").strip()
            return OpenAICompatibleResult(True, text, provider=self.provider)
        except Exception as exc:
            return OpenAICompatibleResult(False, "", f"{type(exc).__name__}: {exc}", provider=self.provider)
