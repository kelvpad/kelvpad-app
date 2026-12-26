#!/usr/bin/env bash
# Unlocks files we may use in the app but not hand out by themselves (see locked-assets/README.md).
# Needs KELVPAD_ASSETS_KEY; without it the app is built with our own files instead.
# Copyright (C) 2026 Maplehaven Studio. GPL v3 (see COPYING).
set -euo pipefail
cd "$(dirname "$0")/.."
if [ -z "${KELVPAD_ASSETS_KEY:-}" ]; then
  echo "KELVPAD_ASSETS_KEY is not set: using Kelvpad's own menu music."; exit 0
fi
music=$(mktemp)
openssl enc -d -aes-256-cbc -pbkdf2 -iter 200000 -in locked-assets/menu_music.ogg.enc -out "$music" -pass env:KELVPAD_ASSETS_KEY
[ "$(head -c 4 "$music")" = OggS ] || { echo "The key does not fit the locked music."; exit 1; }
mv "$music" lemuroid-app/src/main/res/raw/kelvpad_menu_music.ogg
chmod 644 lemuroid-app/src/main/res/raw/kelvpad_menu_music.ogg
echo "Menu music: Carried Still by Oraeth"
