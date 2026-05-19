#!/bin/bash
# mimo.sh — Hermes MiMo API wrapper
# Delegates lightweight tasks (translate, summarize, TTS, Q&A) to Xiaomi MiMo API

set -euo pipefail

# Load config
CONFIG_FILE="${HOME}/.config/mimo/env"
if [[ ! -f "$CONFIG_FILE" ]]; then
  echo "Error: $CONFIG_FILE not found. Run: cp .env.example ~/.config/mimo/env" >&2
  exit 1
fi
source "$CONFIG_FILE"

# Defaults
MIMO_API_KEY="${MIMO_API_KEY:-}"
MIMO_API_BASE="${MIMO_API_BASE:-https://api.xiaomimimo.com/v1}"
MIMO_MODEL_CHAT="${MIMO_MODEL_CHAT:-mimo-v2.5-instruct}"
MIMO_MODEL_TTS="${MIMO_MODEL_TTS:-mimo-tts-v1}"
MIMO_TIMEOUT="${MIMO_TIMEOUT:-15}"
MIMO_LOG_USAGE="${MIMO_LOG_USAGE:-false}"

if [[ -z "$MIMO_API_KEY" ]]; then
  echo "Error: MIMO_API_KEY not set in $CONFIG_FILE" >&2
  exit 1
fi

# Logging
log_usage() {
  if [[ "$MIMO_LOG_USAGE" == "true" ]]; then
    local usage_file="${HOME}/.local/share/mimo/usage.json"
    mkdir -p "$(dirname "$usage_file")"
    # Placeholder: in real implementation, parse response headers for token counts
    echo "{\"timestamp\": \"$(date -u +%Y-%m-%dT%H:%M:%SZ)\", \"command\": \"$1\", \"tokens\": 0}" >> "$usage_file"
  fi
}

# Command: ask
cmd_ask() {
  local prompt="$1"
  local payload=$(cat <<EOF
{
  "model": "$MIMO_MODEL_CHAT",
  "messages": [
    {"role": "user", "content": "$prompt"}
  ],
  "temperature": 0.7,
  "max_tokens": 1024
}
EOF
)
  
  local response=$(curl -s \
    --max-time "$MIMO_TIMEOUT" \
    -X POST "$MIMO_API_BASE/chat/completions" \
    -H "Authorization: Bearer $MIMO_API_KEY" \
    -H "Content-Type: application/json" \
    -d "$payload")
  
  # Extract text from response (assumes standard OpenAI-compatible format)
  echo "$response" | grep -o '"content":"[^"]*"' | head -1 | cut -d'"' -f4
  log_usage "ask"
}

# Command: translate
cmd_translate() {
  local target_lang="$1"
  local text="$2"
  
  local prompt="Translate the following text to $target_lang. Return only the translated text, no explanation:\n\n$text"
  local payload=$(cat <<EOF
{
  "model": "$MIMO_MODEL_CHAT",
  "messages": [
    {"role": "user", "content": "$prompt"}
  ],
  "temperature": 0.3,
  "max_tokens": 512
}
EOF
)
  
  local response=$(curl -s \
    --max-time "$MIMO_TIMEOUT" \
    -X POST "$MIMO_API_BASE/chat/completions" \
    -H "Authorization: Bearer $MIMO_API_KEY" \
    -H "Content-Type: application/json" \
    -d "$payload")
  
  echo "$response" | grep -o '"content":"[^"]*"' | head -1 | cut -d'"' -f4
  log_usage "translate"
}

# Command: summarize
cmd_summarize() {
  local input_file="$1"
  local text=""
  
  if [[ "$input_file" == "-" ]]; then
    text=$(cat)
  else
    text=$(cat "$input_file")
  fi
  
  # Truncate if too large (MiMo has token limits)
  if [[ ${#text} -gt 50000 ]]; then
    text="${text:0:50000}... [truncated]"
  fi
  
  local prompt="Summarize the following text into 5-7 bullet points. Be concise:\n\n$text"
  local payload=$(cat <<EOF
{
  "model": "$MIMO_MODEL_CHAT",
  "messages": [
    {"role": "user", "content": "$prompt"}
  ],
  "temperature": 0.5,
  "max_tokens": 512
}
EOF
)
  
  local response=$(curl -s \
    --max-time "$MIMO_TIMEOUT" \
    -X POST "$MIMO_API_BASE/chat/completions" \
    -H "Authorization: Bearer $MIMO_API_KEY" \
    -H "Content-Type: application/json" \
    -d "$payload")
  
  echo "$response" | grep -o '"content":"[^"]*"' | head -1 | cut -d'"' -f4
  log_usage "summarize"
}

# Command: tts
cmd_tts() {
  local text="$1"
  local voice="${2:-default}"
  local output="${3:-./output.mp3}"
  
  local payload=$(cat <<EOF
{
  "model": "$MIMO_MODEL_TTS",
  "input": "$text",
  "voice": "$voice",
  "response_format": "mp3"
}
EOF
)
  
  curl -s \
    --max-time "$MIMO_TIMEOUT" \
    -X POST "$MIMO_API_BASE/audio/speech" \
    -H "Authorization: Bearer $MIMO_API_KEY" \
    -H "Content-Type: application/json" \
    -d "$payload" \
    -o "$output"
  
  echo "Audio saved to: $output"
  log_usage "tts"
}

# Main dispatcher
main() {
  local cmd="${1:-}"
  
  case "$cmd" in
    ask)
      if [[ $# -lt 2 ]]; then
        echo "Usage: $0 ask <prompt>" >&2
        exit 1
      fi
      cmd_ask "$2"
      ;;
    translate)
      if [[ $# -lt 3 ]]; then
        echo "Usage: $0 translate <lang> <text>" >&2
        exit 1
      fi
      cmd_translate "$2" "$3"
      ;;
    summarize)
      if [[ $# -lt 2 ]]; then
        echo "Usage: $0 summarize <file|->" >&2
        exit 1
      fi
      cmd_summarize "$2"
      ;;
    tts)
      if [[ $# -lt 2 ]]; then
        echo "Usage: $0 tts <text> [voice] [output]" >&2
        exit 1
      fi
      cmd_tts "$2" "${3:-default}" "${4:-./output.mp3}"
      ;;
    *)
      echo "Usage: $0 {ask|translate|summarize|tts} [args...]" >&2
      echo "" >&2
      echo "Commands:" >&2
      echo "  ask <prompt>              Quick chat completion" >&2
      echo "  translate <lang> <text>   Translate text to language" >&2
      echo "  summarize <file|->        Summarize file or stdin" >&2
      echo "  tts <text> [voice] [out]  Generate speech audio" >&2
      exit 1
      ;;
  esac
}

main "$@"
