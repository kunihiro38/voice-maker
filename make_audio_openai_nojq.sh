#!/usr/bin/env bash
# Generate Japanese narration using OpenAI TTS (gpt-4o-mini-tts) WITHOUT jq.
# Requirements:
#   - export OPENAI_API_KEY=sk-...
#   - macOS 'afconvert' for mp3->m4a conversion (or use ffmpeg if preferred)
#   - /usr/bin/python3 available
#
# Usage:
#   ./make_audio_openai_nojq.sh [input_txt] [voice] [out_basename]
# Defaults:
#   input_txt=narration.txt, voice=verse, out_basename=narration
#
# Suggested voices: alloy, verse, shimmer, nova, fable, onyx, echo
# Tip for youthful/charming JP female: try 'verse' or 'shimmer'.

set -euo pipefail

INPUT="${1:-narration.txt}"
VOICE="${2:-verse}"
BASENAME="${3:-narration}"

if [[ -z "${OPENAI_API_KEY:-}" ]]; then
  echo "ERROR: Please set OPENAI_API_KEY first: export OPENAI_API_KEY=sk-..." >&2
  exit 1
fi

TMP_JSON="$(mktemp /tmp/openai_tts_jsonXXXX).json"
TMP_MP3="$(mktemp /tmp/openai_ttsXXXX).mp3"

STYLE=$'【読み上げスタイル】日本語。20代前半の明るい女性。自然で親しみやすい抑揚。スピードは標準。語尾はやわらかく、聞き取りやすく。句点ごとにごく短いポーズ。'

/usr/bin/python3 - "$STYLE" "$INPUT" "$VOICE" > "$TMP_JSON" << 'PY'
import sys, json, pathlib
style, input_path, voice = sys.argv[1], sys.argv[2], sys.argv[3]
txt = pathlib.Path(input_path).read_text(encoding="utf-8")
payload = {
    "model": "gpt-4o-mini-tts",
    "voice": voice,
    "input": f"{style}\n{txt}"
}
print(json.dumps(payload, ensure_ascii=False))
PY

curl -s -X POST "https://api.openai.com/v1/audio/speech" \
  -H "Authorization: Bearer $OPENAI_API_KEY" \
  -H "Content-Type: application/json" \
  --data-binary @"$TMP_JSON" > "$TMP_MP3"

# Convert to AAC (M4A) for iMovie
if command -v afconvert >/dev/null 2>&1; then
  afconvert -f m4af -d aac "$TMP_MP3" "${BASENAME}.m4a"
elif command -v ffmpeg >/dev/null 2>&1; then
  ffmpeg -y -i "$TMP_MP3" -c:a aac "${BASENAME}.m4a" >/dev/null
else:
  echo "Saved MP3 at $TMP_MP3 (no converter found). Install ffmpeg or use afconvert for M4A." >&2
  exit 1
fi

echo "✅ Done. Wrote: ${BASENAME}.m4a (voice: $VOICE)"
