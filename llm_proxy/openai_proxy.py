from typing import List, Optional
from fastapi import FastAPI
from pydantic import BaseModel
import requests
import time
import uuid

OLLAMA_URL = "http://127.0.0.1:11434"
DEFAULT_MODEL = "qwen2.5:7b-instruct"

app = FastAPI(title="Local OpenAI-Compatible Proxy (Ollama)", version="0.2")


class ChatMessage(BaseModel):
    role: str
    content: Optional[str] = None


class ChatCompletionRequest(BaseModel):
    model: Optional[str] = None
    messages: List[ChatMessage]
    temperature: Optional[float] = 0.2
    stream: Optional[bool] = False  # ignore, we don't support streaming


@app.get("/health")
def health():
    return {"status": "ok", "ollama": OLLAMA_URL}


@app.post("/v1/chat/completions")
def chat_completions(req: ChatCompletionRequest):
    model = req.model or DEFAULT_MODEL
    # aider/litellm may send "openai/qwen2.5:7b-instruct"
    if model and "/" in model:
        model = model.split("/")[-1]

    payload = {
        "model": model,
        "messages": [m.model_dump(exclude_none=True) for m in req.messages],
        "stream": False,
    }

    t0 = time.time()
    last_resp = None

    for delay in (0.0, 0.5, 1.0, 2.0, 4.0):
        if delay:
            time.sleep(delay)

        r = requests.post(f"{OLLAMA_URL}/api/chat", json=payload, timeout=600)
        last_resp = r

        if r.status_code in (502, 503, 504):
            continue

        if r.status_code >= 400:
            return {"error": {"message": f"Ollama error {r.status_code}: {r.text}", "type": "ollama_error"}}

        data = r.json()
        assistant_msg = data.get("message", {}) or {}
        content = assistant_msg.get("content", "")

        return {
            "id": f"chatcmpl-{uuid.uuid4().hex[:24]}",
            "object": "chat.completion",
            "created": int(time.time()),
            "model": model,
            "choices": [{
                "index": 0,
                "message": {"role": "assistant", "content": content},
                "finish_reason": "stop",
            }],
            "usage": {"prompt_tokens": None, "completion_tokens": None, "total_tokens": None},
            "latency_sec": round(time.time() - t0, 3),
        }

    # all retries failed
    txt = "" if last_resp is None else last_resp.text
    code = 502 if last_resp is None else last_resp.status_code
    return {"error": {"message": f"Ollama error {code}: {txt}", "type": "ollama_error"}}