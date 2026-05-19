#!/usr/bin/env bash
# Converts a .txt file to an MP3 using Piper TTS (neural, human-sounding voices).
#
# Usage (inside container):  entrypoint.sh <input.txt> <output.mp3>
# Voice selected via $VOICE  (e.g. en_US-lessac-medium, en_US-amy-medium,
#                                  en_GB-alan-medium, en_US-ryan-high, ...)
# Browse voices: https://huggingface.co/rhasspy/piper-voices/tree/main

set -euo pipefail

INPUT="${1:-input.txt}"
OUTPUT="${2:-output.mp3}"
VOICE="${VOICE:-en_US-lessac-medium}"
VOICES_DIR="${VOICES_DIR:-/voices}"

if [[ ! -f "$INPUT" ]]; then
    echo "ERROR: input file '$INPUT' not found in /data (mount your folder with -v)." >&2
    exit 1
fi

# Parse voice id: e.g. en_US-lessac-medium  ->  lang=en, region=en_US, name=lessac, quality=medium
LANG_CODE="${VOICE%%_*}"                          # en
REGION="${VOICE%%-*}"                             # en_US
REST="${VOICE#*-}"                                # lessac-medium
NAME="${REST%-*}"                                 # lessac
QUALITY="${REST##*-}"                             # medium

MODEL_DIR="${VOICES_DIR}/${VOICE}"
MODEL="${MODEL_DIR}/${VOICE}.onnx"
CONFIG="${MODEL}.json"

if [[ ! -f "$MODEL" || ! -f "$CONFIG" ]]; then
    echo ">> Downloading voice '${VOICE}' ..."
    mkdir -p "$MODEL_DIR"
    BASE_URL="https://huggingface.co/rhasspy/piper-voices/resolve/main/${LANG_CODE}/${REGION}/${NAME}/${QUALITY}"
    wget -q --show-progress -O "$MODEL"  "${BASE_URL}/${VOICE}.onnx"
    wget -q --show-progress -O "$CONFIG" "${BASE_URL}/${VOICE}.onnx.json"
fi

TMP_WAV="$(mktemp --suffix=.wav)"
trap 'rm -f "$TMP_WAV"' EXIT

echo ">> Synthesizing speech with voice '${VOICE}' ..."
cat "$INPUT" | piper --model "$MODEL" --config "$CONFIG" --output_file "$TMP_WAV"

echo ">> Encoding to MP3 -> ${OUTPUT}"
ffmpeg -y -loglevel error -i "$TMP_WAV" -codec:a libmp3lame -qscale:a 2 "$OUTPUT"

echo ">> Done: ${OUTPUT}"
