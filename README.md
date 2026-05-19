# hermes-mimo-helper

Hermes skill for delegating lightweight AI tasks to **Xiaomi MiMo API** — built for cost-aware multi-agent workflows.

## What is this?

A drop-in Hermes skill (`SKILL.md` + helper script) that lets your Hermes agent offload cheap, auxiliary tasks (translation, summarization, TTS, quick Q&A) to Xiaomi MiMo's API instead of burning main-model tokens on them.

The main agent stays focused on hard reasoning; MiMo handles the boilerplate.

## Why?

In multi-agent setups (like Hermes), most token spend goes to **input context**, not output reasoning. Routing auxiliary tasks to a cheaper, fit-for-purpose model (MiMo V2.5 Instruct) keeps the main session lean, faster, and more focused.

Common use cases:
- Translating Indonesian user messages to English for tool use
- Summarizing log files / chat history before reasoning over them
- Generating quick TTS for voice replies
- Answering throwaway factual questions

## Quick start

```bash
# 1. Install
git clone https://github.com/wildanoel/hermes-mimo-helper ~/.hermes/skills/mimo-helper
cd ~/.hermes/skills/mimo-helper

# 2. Configure
cp .env.example ~/.config/mimo/env
# edit ~/.config/mimo/env with your MIMO_API_KEY

# 3. Use directly
bash scripts/mimo.sh ask "halo, kamu siapa?"
bash scripts/mimo.sh translate en "Halo sayang"
bash scripts/mimo.sh summarize ./long-doc.md
bash scripts/mimo.sh tts "Reminder: meeting jam 3" default ./reminder.mp3

# 4. (Hermes) Load as skill
# Agent will discover SKILL.md automatically when you reference it
```

## Architecture

```
┌─────────────────────┐
│  Main agent         │  ← reasoning, tool use, memory
│  (Hermes)           │
└──────────┬──────────┘
           │ delegate via skill
           ▼
┌─────────────────────┐
│  mimo.sh wrapper    │  ← 4 idiomatic commands
└──────────┬──────────┘
           │ HTTPS
           ▼
┌─────────────────────┐
│  Xiaomi MiMo API    │  ← cheap, fast, focused
│  V2.5 Instruct/TTS  │
└─────────────────────┘
```

## Commands

| Command | Purpose | Example |
|---|---|---|
| `ask <prompt>` | Quick chat completion | `mimo.sh ask "what is HTTP 207?"` |
| `translate <lang> <text>` | Translation | `mimo.sh translate en "halo"` |
| `summarize <file\|->`  | Bullet summary | `cat log.txt \| mimo.sh summarize -` |
| `tts <text> [voice] [output]` | Text to speech | `mimo.sh tts "hello" default out.mp3` |

## Configuration

Create `~/.config/mimo/env`:

```bash
export MIMO_API_KEY="your-api-key-here"
export MIMO_API_BASE="https://api.xiaomimimo.com/v1"  # optional, defaults to production
export MIMO_MODEL_CHAT="mimo-v2.5-instruct"           # optional
export MIMO_MODEL_TTS="mimo-tts-v1"                   # optional
export MIMO_TIMEOUT="15"                              # optional, seconds
export MIMO_LOG_USAGE="true"                          # optional, log token usage
```

Permissions: `chmod 600 ~/.config/mimo/env`

## Use cases (real, from production)

1. **Multi-language ops** — User chats in Indonesian, but tools want English. MiMo translates inline before tool dispatch.
2. **Log triage** — When fail2ban floods syslog, MiMo summarizes the noise into 5 bullet points before the main agent decides whether to act.
3. **Voice replies** — MiMo TTS generates short audio replies for Telegram voice messages, way faster than spinning up a separate ElevenLabs call.
4. **Heartbeat checks** — Periodic "anything urgent?" scans use MiMo to summarize unread emails/notifications.

## Roadmap

- [ ] Add streaming support (currently non-streaming for simplicity)
- [ ] Caching layer for repeated translations
- [ ] Auto-fallback to main model if MiMo returns 5xx
- [ ] Token usage logging to `~/.local/share/mimo/usage.json`
- [ ] Hermes cronjob integration for scheduled summarization tasks

## License

MIT — use, fork, ship.

## Credits

Built for the [Xiaomi MiMo Orbit 100T](https://100t.xiaomimimo.com/) creator program.
Tested with Hermes Agent v2026.5.
