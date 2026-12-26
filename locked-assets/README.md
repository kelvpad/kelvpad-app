# Locked files

Files Kelvpad may use inside the app, but whose license does not allow handing them out by themselves. They are
encrypted here; `scripts/unlock-assets.sh` unlocks them during our own builds with the `KELVPAD_ASSETS_KEY` secret.
Without the key the app builds and works with Kelvpad's own files instead.

- `menu_music.ogg.enc`: "Carried Still" by Oraeth, from Pixabay (track 374547), Pixabay Content License. Trimmed into a
  loop and made quieter. Not covered by GPL v3 and not owned by Maplehaven Studio. Without it, the menu plays our own
  track, `lemuroid-app/src/main/res/raw/kelvpad_menu_music.ogg`.
