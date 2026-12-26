# Kelvpad modifications

This file lists the changes Kelvpad made to Lemuroid, with dates, as required
by section 5(a) of the GNU General Public License version 3.

## 2026-12-20: rebrand

- App ID changed from `com.swordfish.lemuroid` to `site.kelvpad.app`; version reset to 0.1.0 (1).
- App name changed to Kelvpad in the build file and in all translated text.
- Launcher icons, TV banner, TV channel icon and notification icon replaced with Kelvpad artwork.
- Deep-link scheme changed from `lemuroid://` to `kelvpad://`.
- Release signing now reads the key from environment variables; no key or password is stored in the repository.
- Baseline profile package name updated to `site.kelvpad.app`.
- README replaced; the original is kept as `LEMUROID-README.md`.

## 2026-12-20: trim cores and remove core downloads

- Only 10 cores ship: fceumm, Gambatte, mGBA, PCSX ReARMed, Stella, ProSystem, Handy,
  Beetle PCE Fast, Beetle NGP and Beetle WonderSwan. The other 10 core files are excluded
  from packaging in `lemuroid-app/build.gradle.kts` and from the Play feature-module lists.
- Removed systems that used the excluded cores (SNES, Genesis, Sega CD, Master System,
  Game Gear, N64, PSP, FinalBurn Neo, MAME 2003-Plus, Nintendo DS, DOS, Nintendo 3DS)
  from `GameSystem.kt`, and their BIOS entries from `BiosManager.kt`. The `CoreID` and
  `SystemID` names stay in the code for now so existing `when` statements still compile.
- `CoreUpdaterImpl.kt` (free flavor) no longer downloads cores from GitHub; a missing core is an error.
- `GameLoader.kt` loads cores only from the app's native library folder, never from app storage.
- Removed the `RECORD_AUDIO` permission and microphone feature, which only the DS core used.

## 2026-12-20: add SNES, N64, DS and PSP back

- N64 (Mupen64Plus-Next), PSP (PPSSPP) and Nintendo DS (melonDS, DeSmuME) are included again,
  with their systems in `GameSystem.kt` and the DS BIOS entries in `BiosManager.kt`.
- SNES returns on a new core, bsnes (GPL v3), added as `CoreID.BSNES`. Snes9x stays excluded
  because its license forbids commercial use. The bsnes core file is not bundled yet; it will
  be built from source in CI.
- The microphone permission and feature are restored, because DS games can use the microphone.
  The app only asks for it when DS games are in the library.

## 2026-12-20: build pipeline

- Added `.github/workflows/kelvpad-build.yml`: builds the `freeBundle` debug APK and release
  bundle, saves the release dependency tree, and checks native library alignment.
- Removed Lemuroid's `publish.yml`, which used Lemuroid's own signing secrets.

## 2026-12-20: CLAUDE.md

- Added `CLAUDE.md` with the project rules for AI coding assistants.
- Added the draft home screen vision (white void, dragon fire kick) to `CLAUDE.md`.
- Home screen vision: consoles form a wheel circling the fighter, who walks as it turns.
- Home screen vision: music, sound effects and the per-console effect idea added to `CLAUDE.md`.
- Home screen plan: menu fight mode with two fighters and health bars, with ad-safety rules, added to `CLAUDE.md`.

## 2026-12-20: Android 16 target

- Target and compile SDK raised from 35 to 36 (required by Google Play for new apps), build tools 35.0.0,
  Android Gradle Plugin 8.4.0 to 8.9.3, Gradle 8.10.2 to 8.11.1.

## 2026-12-20: build cores from source

- Added `cores/cores.lock` (each core's repository and exact commit), `scripts/build-cores.sh` (builds them with
  NDK r28+) and the `kelvpad-cores` module that packages the results. First core: bsnes (SNES).
- The CI build installs NDK r28+, builds the cores (cached until the lock file changes) and reports each
  library's 16 KB alignment, including RELRO.
- Added `scripts/check-16kb.py`, which checks the full 16 KB rule (LOAD alignment, and RELRO aligned or filling its segment) for 64-bit libraries in CI.

## 2026-12-20: all cores built from source, and the living menu plan

- `cores/cores.lock` now lists all 15 cores with exact commits; `scripts/build-cores.sh` supports ndk-build and
  CMake (mGBA), extra build options (N64 with GLES3), and falls back to the old prebuilt copy if a core fails.
- The app no longer packages the prebuilt `bundled-cores` module from the `lemuroid-cores` submodule; the
  submodule stays only as the fallback source.
- CI timeout raised, and it uploads each core's build log and where each core came from.
- Home screen plan in `CLAUDE.md`: random host fighter (a man and a woman), fight right on the menu with tap,
  swipe and hold controls, a fading console row, a one-second skippable kick, and a no-touch strip above the ad.

## 2026-12-20: last three cores and LibretroDroid from source

- Stella pinned to release 7.0c (newer commits do not build with the Android NDK yet).
- melonDS: added `cores/patches/melonds/0001-android-gnu-strerror_r.patch` (picks the right `strerror_r` on
  Android). `build-cores.sh` now applies any patches in `cores/patches/<core>/` before building.
- PPSSPP is built with CMake (`-DLIBRETRO=ON`), the way its own libretro CI builds it for Android.
- LibretroDroid 0.14.0 (GPL v3, by Filippo Scognamiglio) is now built from source as the `libretrodroid-src`
  submodule with NDK r28+, replacing the JitPack binary, so its native library meets the 16 KB page rule.

## 2026-12-20: code open, art owned

- Added `ASSETS-LICENSE.md`: Kelvpad's original art and brand assets are owned by Maplehaven Studio (all rights
  reserved); the code stays GPL v3. Rule added to `CLAUDE.md`.
- `build-cores.sh` runs ndk-build once per ABI (fixes melonDS's 32-bit build picking up 64-bit JIT settings).
- LibretroDroid is compiled with `-include functional` (a missing include that newer NDKs no longer forgive).
- Home screen plan: second fighter is a water fighter with a koi crest; fighters have no names; the wheel starts on
  the last console played.

## 2026-12-21: plan wording

- `CLAUDE.md`: cores list now says all 15 cores are built from source.

## 2026-12-22: first version of the 3D home screen (Godot 4.8)

- New `kelvpad-home/` Godot 4.8 project (code, GPL v3): white void, a wheel of 17 consoles that turns with a
  swipe (the fighter walks with it), and a tap that triggers the kick: a fire dragon hits the console and it flies
  at the camera, then the app is told which system to open (`KelvpadBridge`, Kotlin side still to be written).
- Everything is placeholder art made in code: a stand-in mannequin and simple original console shapes. The real
  fighter and consoles (Blender, Mixamo) will replace them. No outside assets are used.
- CI: a new job imports the Godot project and runs the turn-and-kick test, failing on any script error.
- Not yet: embedding in the Android app, the menu fight, the water fighter, sound, the 2D fallback.
- Layout changed (owner's choice): the wheel is replaced by 14 consoles on glowing pedestals in an arc at the back
  of an open space. Tap a console and the fighter runs to it and kicks it; tap or drag the floor to run around.
  Paired systems share one console (GB/GBC, NGP/NGPC, WS/WSC), and every console has its own stand-in shape.
- Home screen: consoles spread further apart, each with its own colors, and bigger names. The camera now moves in
  over the fighter's shoulder as he walks up to a console and pulls back wide when he walks away.
- Home screen: the kick and the fire dragon effect are taken out (owner's call). Reaching a console now lifts it off
  its pedestal and flies it into the screen before its games open. Removed `fire_fx.gd` and `flame_ribbon.gd`.
- Home screen: tapping a console now opens it right away (owner's call); the fighter is optional fun (tap or drag
  the floor to run, tap him for a jab-cross).
- Placeholder fighter replaced by a mannequin with real animations: Quaternius, Universal Animation Library
  (Standard), CC0 1.0, copied from the CC0 mirror github.com/J-Ponzo/gltf-universal-animation-library into
  `kelvpad-home/third_party/quaternius-ual/` with its license. The capsule stand-in script is removed.
- Home screen: the console no longer flies at the screen (owner's call); it pops on its pedestal and the screen fades.
- New main home screen layout "list" (owner's direction): `list_menu.tscn` with `wheel_list.gd` (scrolling wheel
  of console names), `ink_background.gd` (painted background drawn in code) and `list_menu.gd`. The pedestal
  layout is renamed `pedestals.tscn` and kept as a backup. CI now tests both layouts.
- Added fonts Anton and Oswald (SIL Open Font License 1.1) from github.com/google/fonts, with their licenses, in
  `kelvpad-home/third_party/fonts/`.
- Plan: the owner approved the list layout; the kick may come back later as the host kicking the floating console.
- List layout: camera moved in close; the host fills the right side from the waist up (owner's call); console floats next to the selected name.

## 2026-12-25: fighter notes

- `CLAUDE.md`: added the rule that the real fighters are never committed to this public repo, and where the fighter stands.

## 2026-12-25: 3D home screen in a test app (branch `test-3d-home`)

- Debug builds get a second app icon, "Kelvpad 3D test", that shows the Godot list home screen with the mannequin
  (`lemuroid-app/src/debug/.../home3d/`). The normal app icon and the release build are unchanged by it.
- New library, debug builds only: `org.godotengine:godot:4.8.0.stable` (MIT).
- `MainActivity.kt` can be asked to open one console's games; Back then returns to the 3D screen.
- `LemuroidApplication.kt`: the 3D screen runs in its own process and does not take the game process lock.
- `phone_test.gd` (test builds only): a "Run test" button that adds fighters, switches costly effects off one at a
  time, measures each step, and shows a results page with a Share button. `PhoneInfo.java` reads the phone model,
  memory, heat, opening time and recent crashes of this app. Nothing is sent unless the user presses Share.
- `scripts/export-home.sh` packs the Godot project into the app; `.github/workflows/home3d-test.yml` builds the test
  app for phones and tries it on an emulator (`scripts/smoke-home3d.sh`).
- Known limits: needs Android 7 or newer; "Game Boy" opens only the Game Boy list, not Game Boy Color.
- After the owner's first try on his phone: long console names split onto two lines when selected, so they never cover
  the console (which now stands clear of the name on every screen shape); the Kelvpad logo replaces the Godot opening
  picture; the game list stays sideways when it is opened from the 3D screen.
- Phone held upright (owner's call): the 3D menu now has an upright layout, with the host on top and the names and the
  console below him, and turns with the phone. The game list turns with the phone too, instead of staying sideways.
- `OPEN-PROBLEMS.md`: running list of open problems in the app (owner's request).

## 2026-12-26: new look, and a game list of our own (test build 5)

- New main menu `menu.tscn` with `menu.gd` and `menu_backdrop.gd`: dark, thin lettering, consoles in a row you swipe
  across, OPEN and FIGHT buttons (FIGHT only says "coming soon"), search and settings, room for the ad banner. Tapping
  the host no longer makes him punch. The list layout is kept as a backup.
- New page `KelvpadGamesScreen.kt` with `KelvpadGamesViewModel.kt` and `KelvpadTheme.kt`: the games of the console
  opened on the 3D menu. Game Boy shows Game Boy Color games too. New query `selectAllBySystems` in `GameDao.kt`.
- The 3D menu and the game list blend: the console glides to the spot where the list shows it, and back.
- `MainActivity.kt`, `MainTopBar.kt`: the 3D menu can open the game list, search or settings directly; those use the new
  colors and lettering then. New theme `LemuroidMaterialTheme.Main` without a preview window.
- `KelvpadBridge.java`: `openScreen`, and the app is started quietly behind the menu so the first list opens fast.
- Less memory: smaller shadow maps, a smaller upload buffer, no glow pass. Godot's lighter Compatibility renderer was tried
  too, but its 3D shaders do not fit on the emulator's graphics chip, so it is only a switch in test builds.
- Pictures of our console models for the game list, `res/drawable-nodpi` and `res/drawable-land-nodpi`
  (`kelvpad_console_*.webp`), drawn by `kelvpad-home/tools/console_shots.gd`. Owned art: see `ASSETS-LICENSE.md`.
- New font: Montserrat Light and Medium (SIL Open Font License 1.1).
- `scripts/make-test-game.py`: writes a tiny Game Boy program of our own, so the emulator check can play something.
- `CLAUDE.md`: the owner's decisions about the menu, the fight, the lair, the ads and the prize wheel.
- Soft clicks (`KelvpadSound.kt`, `menu_sound.gd`) when swiping, tapping and opening, with a switch in Settings, Sound.
  The two sounds (`kelvpad-home/audio/`, `res/raw/kelvpad_click.wav`) were made for Kelvpad with a short script. The
  menu can also play music with its own switch; the track is still to be chosen.
- The menu uses the strip beside the camera hole now, so it lines up with the game list. Test builds get a "Graphics"
  button that restarts the menu with Godot's other renderer.

## 2026-12-26: menu music (test build 6)

- The menu plays its own music, with a switch in Settings, Sound. The track (`kelvpad-home/audio/menu_music.ogg`, 73
  seconds, loops) was composed for Kelvpad in code, with no recordings or samples from anyone else.
- Upright handhelds stand a little higher on the menu, so their ring no longer touches the name.

## 2026-12-26: the ring under the consoles (test build 7)

- `menu.gd`: every console floats with its lowest point on the same line, and the ring lies flat on the floor below it, so
  the ring no longer cuts through any of the 14 consoles and no console touches its name.
- Menu music: softer mix (calmer drums and bass, less sharpness), quieter on the menu, and new vocal harmony: a soft choir
  and a second voice under the melody. All voices are made in code; no recordings.
- The music goes on through the game lists, search and settings, and only stops for a game or when Kelvpad is not on
  screen. The app itself plays it now (`KelvpadMusic.kt`; the file moved to `res/raw/kelvpad_menu_music.ogg`), and the
  3D menu tells it when it shows or hides (`MenuLink.java`, `MenuLinkProvider.java`, which replaces `WarmUpProvider`).
- Menu music picked by the owner: "Carried Still" by Oraeth, from Pixabay (track 374547, Pixabay Content License: free for
  commercial use inside a work, no credit needed, not to be handed out by itself). Kept encrypted in `locked-assets/` and
  unlocked at build time; builds without the key play our own track.

## 2026-12-26: games no longer vanish from the list (test build 8)

- `KelvpadGameFolders.kt`: the app keeps every games folder the user chooses. Choosing a second one used to replace the
  first, and its games vanished. Folders inside each other count once. Settings: "Add a games folder" and "Forget games
  folders".
- `LemuroidLibrary.kt`, `StorageAccessFrameworkProvider.kt`: games are only forgotten after a scan that could read
  everything, not after one that failed or was interrupted.
- `StorageFrameworkPickerLauncher.kt`: always asks Android to keep the permission for the chosen folder, also when the same
  folder is chosen again.
- `GameInteractor.kt`: games start without the notifications permission. Android does not need it for that, and the message
  sent people to Lemuroid's old home screen, which the 3D menu replaced.

## 2026-12-26: names and pictures in the game list (test build 9)

- `KelvpadGamesScreen.kt`: game names use the whole width and wrap instead of being cut off; underscores in file names show
  as spaces. Games without a cover show the picture of their console.
