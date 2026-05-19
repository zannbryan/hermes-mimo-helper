# MiMo API Reference

## Endpoints

### Chat Completions

```
POST /v1/chat/completions
Authorization: Bearer {MIMO_API_KEY}
Content-Type: application/json
```

**Request:**
```json
{
  "model": "mimo-v2.5-instruct",
  "messages": [
    {"role": "user", "content": "Your prompt here"}
  ],
  "temperature": 0.7,
  "max_tokens": 1024,
  "top_p": 0.9
}
```

**Response:**
```json
{
  "id": "chatcmpl-xxx",
  "object": "chat.completion",
  "created": 1234567890,
  "model": "mimo-v2.5-instruct",
  "choices": [
    {
      "index": 0,
      "message": {
        "role": "assistant",
        "content": "Response text here"
      },
      "finish_reason": "stop"
    }
  ],
  "usage": {
    "prompt_tokens": 10,
    "completion_tokens": 20,
    "total_tokens": 30
  }
}
```

### Text-to-Speech

```
POST /v1/audio/speech
Authorization: Bearer {MIMO_API_KEY}
Content-Type: application/json
```

**Request:**
```json
{
  "model": "mimo-tts-v1",
  "input": "Text to convert to speech",
  "voice": "default",
  "response_format": "mp3"
}
```

**Response:** Binary MP3 audio data

## Models

| Model | Purpose | Max Tokens | Cost |
|---|---|---|---|
| `mimo-v2.5-instruct` | Chat, Q&A, translation, summarization | 4096 | ~$0.001/1K tokens |
| `mimo-tts-v1` | Text-to-speech | N/A | ~$0.01/1K chars |

## Voices (TTS)

- `default` — neutral, English
- `en-US` — American English
- `en-GB` — British English
- `id-ID` — Indonesian
- `zh-CN` — Simplified Chinese
- `ja-JP` — Japanese
- `es-ES` — Spanish
- `fr-FR` — French
- `de-DE` — German

## Error Codes

| Code | Meaning | Action |
|---|---|---|
| 200 | Success | None |
| 400 | Bad request (invalid JSON, missing fields) | Check payload format |
| 401 | Unauthorized (invalid API key) | Verify `MIMO_API_KEY` |
| 429 | Rate limit exceeded | Wait 1 hour or upgrade plan |
| 500 | Server error | Retry in 5 minutes |
| 503 | Service unavailable | Check [status.xiaomimimo.com](https://status.xiaomimimo.com) |

## Rate Limits

**Free tier:**
- 100 requests/day
- 10 requests/minute
- 50K tokens/day

**Pro tier:**
- 10K requests/day
- 100 requests/minute
- 1M tokens/day

Upgrade at [100t.xiaomimimo.com](https://100t.xiaomimimo.com/).

## Authentication

All requests require `Authorization: Bearer {MIMO_API_KEY}` header.

Get your API key from your account dashboard at [100t.xiaomimimo.com/dashboard](https://100t.xiaomimimo.com/dashboard).

## Timeouts

Default: 15 seconds per request. Adjust with `MIMO_TIMEOUT` env var.

Large summarization tasks (>10KB) may take 3-5 seconds.
