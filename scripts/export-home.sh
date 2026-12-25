#!/usr/bin/env bash
# Packs the Godot home screen (kelvpad-home) into the debug app's assets, with the speed meter switched on.
# Usage: scripts/export-home.sh <path to the Godot 4.8 editor>
set -euo pipefail
GODOT="$(realpath "$1")"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/lemuroid-app/src/debug/assets/kelvpad-home.pck"
PRESETS="$ROOT/kelvpad-home/export_presets.cfg"
mkdir -p "$(dirname "$OUT")"
rm -f "$OUT"
cp "$ROOT/kelvpad-home/tools/export_presets.test.cfg" "$PRESETS"
trap 'rm -f "$PRESETS"' EXIT
"$GODOT" --headless --path "$ROOT/kelvpad-home" --import || true
"$GODOT" --headless --path "$ROOT/kelvpad-home" --export-pack KelvpadTestPack "$OUT"
[ -s "$OUT" ] || { echo "The home screen was not packed"; exit 1; }
ls -l "$OUT"
