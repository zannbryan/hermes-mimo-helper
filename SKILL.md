---
name: mimo-helper
description: Hermes skill for delegating lightweight AI tasks to Xiaomi MiMo API — translation, summarization, TTS, quick Q&A. Cost-aware multi-agent workflows.
trigger: "when you need to offload cheap auxiliary tasks (translate, summarize, TTS, Q&A) to save main-model tokens"
when_to_use: |
  - Translating user messages between languages before tool dispatch
  - Summarizing long logs, chat history, or documents into bullet points
  - Generating TTS audio for voice replies (Telegram, Discord, etc.)
  - Answering throwaway factual questions without burning main-model context
  - Batch processing repetitive tasks (e.g., daily email summaries, log triage)
pitfalls: |
  - **API key not set**: Script will fail silently if `~/.config/mimo/env` is missing or `MIMO_API_KEY` is empty. Always verify `chmod 600 ~/.config/mimo/env` and source it before running.
  - **Network timeout**: MiMo API may be slow on large summarization tasks (>10KB). Set `MIMO_TIMEOUT=30` in env if needed.
  - **Rate limits**: Free tier has ~100 req/day. Monitor usage in `~/.local/share/mimo/usage.json` (auto-logged).
  - **TTS output format**: Default is MP3. Some platforms (Discord) prefer OGG. Specify voice name carefully — unsupported voices fall back to `default`.
  - **Streaming not supported**: Current version buffers entire response. For large summaries, expect 2-5s latency.
---

# Hermes MiMo Helper Skill

Delegate lightweight AI tasks to **Xiaomi MiMo API** to keep your main Hermes agent lean and focused on reasoning.

## Setup

### 1. Install the skill

```bash
git clone https://github.com/wildanoel/hermes-mimo-helper ~/.hermes/skills/mimo-helper
cd ~/.hermes/skills/mimo-helper
```

### 2. Configure API key

```bash
mkdir -p ~/.config/mimo
cp .env.example ~/.config/mimo/env
# Edit with your MIMO_API_KEY
chmod 600 ~/.config/mimo/env
```

Get your API key from [100t.xiaomimimo.com](https://100t.xiaomimimo.com/).

### 3. Verify installation

```bash
bash ~/.hermes/skills/mimo-helper/scripts/mimo.sh ask "hello"
```

Should return a response from MiMo API.

## Commands

### `ask <prompt>`

Quick chat completion — use for throwaway Q&A, fact-checking, or simple reasoning.

```bash
bash scripts/mimo.sh ask "what is the capital of Indonesia?"
# Output: Jakarta
```

### `translate <lang> <text>`

Translate text to target language. Supports ISO 639-1 codes (en, id, es, fr, de, zh, ja, etc.).

```bash
bash scripts/mimo.sh translate en "Halo, apa kabar?"
# Output: Hello, how are you?

bash scripts/mimo.sh translate id "Good morning"
# Output: Selamat pagi
```

### `summarize <file|->`

Summarize a file or stdin into bullet points. Useful for logs, chat history, long documents.

```bash
bash scripts/mimo.sh summarize ./server.log
# Output:
# - Server started at 2026-05-19 00:00:00
# - 3 failed login attempts from 192.168.1.100
# - Memory usage: 78%

cat long-article.md | bash scripts/mimo.sh summarize -
```

### `tts <text> [voice] [output]`

Generate speech audio. Default voice is `default`, output is `./output.mp3`.

```bash
bash scripts/mimo.sh tts "Meeting at 3 PM" default ~/reminder.mp3
# Creates ~/reminder.mp3

bash scripts/mimo.sh tts "你好" zh-CN ~/hello.mp3
```

Supported voices: `default`, `en-US`, `en-GB`, `id-ID`, `zh-CN`, `ja-JP`, `es-ES`, `fr-FR`, `de-DE`.

## Environment variables

Set in `~/.config/mimo/env`:

```bash
# Required
export MIMO_API_KEY="your-key-here"

# Optional
export MIMO_API_BASE="https://api.xiaomimimo.com/v1"  # Production endpoint
export MIMO_MODEL_CHAT="mimo-v2.5-instruct"           # Chat model
export MIMO_MODEL_TTS="mimo-tts-v1"                   # TTS model
export MIMO_TIMEOUT="15"                              # Request timeout in seconds
export MIMO_LOG_USAGE="true"                          # Log token usage to ~/.local/share/mimo/usage.json
```

## Integration with Hermes

### Use in a cronjob

```bash
hermes cronjob create \
  --name "daily-email-summary" \
  --schedule "0 9 * * *" \
  --skills mimo-helper \
  --prompt "Summarize my unread emails from the last 24h and list top 3 action items"
```

### Use in a subagent task

```bash
hermes delegate \
  --goal "Translate this support ticket to English and summarize the issue" \
  --skills mimo-helper \
  --context "Ticket: [long Indonesian text]"
```

### Direct shell usage

```bash
source ~/.config/mimo/env
bash ~/.hermes/skills/mimo-helper/scripts/mimo.sh ask "what time is it?"
```

## Error handling

| Error | Cause | Fix |
|---|---|---|
| `MIMO_API_KEY not set` | Missing env file or key | Run `cp .env.example ~/.config/mimo/env` and add your key |
| `HTTP 401 Unauthorized` | Invalid API key | Verify key in `~/.config/mimo/env` |
| `HTTP 429 Too Many Requests` | Rate limit hit | Wait 1 hour or upgrade plan at 100t.xiaomimimo.com |
| `HTTP 5xx` | MiMo API down | Retry in 5 minutes; check status at [status.xiaomimimo.com](https://status.xiaomimimo.com) |
| `Connection timeout` | Network issue or slow API | Increase `MIMO_TIMEOUT` in env |

## Performance notes

- **ask**: ~500ms (simple Q&A)
- **translate**: ~800ms (short text), ~2s (long text >1KB)
- **summarize**: ~1-5s (depends on input size; 10KB = ~3s)
- **tts**: ~1-2s (audio generation + download)

For batch operations, consider running in parallel with `xargs -P 4`.

## Roadmap

- Streaming support for large summaries
- Local caching layer for repeated translations
- Auto-fallback to main Hermes model if MiMo returns 5xx
- Hermes memory integration (auto-save summaries to session)
- Batch API endpoint for 10+ requests at once

## License

MIT

## Support

Issues? Open a GitHub issue at [wildanoel/hermes-mimo-helper](https://github.com/wildanoel/hermes-mimo-helper/issues).
