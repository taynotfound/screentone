#!/usr/bin/env bash
# Downloads the speech models (about 620 MB) that dictation and Claude's voice use. Ready ones are skipped.
set -euo pipefail
M=${TAY_CLAUDE_MODELS:-$HOME/.local/share/tay-claude/models}; U=https://github.com/k2-fsa/sherpa-onnx/releases/download
mkdir -p "$M"; tmp=$(mktemp -d "$M/.new.XXXX"); trap 'rm -rf "$tmp"' EXIT
get() {   # group, name
  [ -d "$M/$2" ] && return
  echo "Fetching $2"; curl -fL --progress-bar -o "$tmp/a.tar.bz2" "$U/$1/$2.tar.bz2"
  tar -xjf "$tmp/a.tar.bz2" -C "$tmp" --no-same-owner "$2"; rm "$tmp/a.tar.bz2"; mv "$tmp/$2" "$M/"
}
[ -f "$M/silero_vad_v5.onnx" ] || { curl -fsSL -o "$tmp/vad" "$U/asr-models/silero_vad_v5.onnx"; mv "$tmp/vad" "$M/silero_vad_v5.onnx"; }
get asr-models sherpa-onnx-nemo-parakeet-tdt-0.6b-v3-int8
get tts-models sherpa-onnx-supertonic-3-tts-int8-2026-05-11
echo "Done. Hold Super and D and speak."
