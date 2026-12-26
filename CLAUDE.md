# Kelvpad: rules for working in this repo

Kelvpad is a free, ad-supported, all-in-one retro game emulator for Android, released on Google Play only.
It is a fork of Lemuroid (GPL v3). The owner makes all product decisions; ask before changing scope.
Full research and decisions: https://claude.ai/artifact/BHa8RgkPnB6D7fdMvLtvhN

## License and credit (never break these)

- The whole app stays open source under GPL v3. Push matching source to GitHub for every Play release.
- Keep `COPYING` and every existing copyright header. Never remove credit to Lemuroid, Filippo Scognamiglio,
  the Retrograde Project, LibretroDroid or any core.
- Log every change, with its date, in `CHANGES-KELVPAD.md` (GPL v3 section 5a).
- New libraries: open source and GPL v3 compatible only (MIT, BSD, Apache 2.0, MPL 2.0, LGPL). Check the license
  file first. The one accepted exception is Google's ad SDK, kept inside `AdManager.kt` (see Ads).

## What is open and what is owned (owner's decision, 2026-12-20)

- Code is open: all source code (Kotlin, C/C++, build files, and Godot scripts and scene files) is GPL v3.
- Everything else Kelvpad makes is copyrighted by Maplehaven Studio, all rights reserved: the Kelvpad name and
  logo, the app icon, both fighters and their 3D models, textures and animations, the 3D consoles, the menu art,
  effects art, music written for Kelvpad, the website and store art. See `ASSETS-LICENSE.md`.
- Keep owned art in its own folders, list them in `ASSETS-LICENSE.md`, and never mix them into GPL code files.
- Never commit or push the real fighters (`.blend`, `.glb`, textures, concept art, previews) to this repo: it is
  public. Where to keep them (for example a private repo used at build time) is still to be decided; ask the owner.
- Exceptions: CC0 or other outside sounds and art stay under their own licenses (we cannot claim them), and
  Lemuroid's original images and layouts stay GPL v3.

## Emulator cores

- Shipped: fceumm (NES), Gambatte (GB/GBC), mGBA (GBA), PCSX ReARMed (PS1), Stella (Atari 2600),
  ProSystem (Atari 7800), Handy (Lynx), Beetle PCE Fast, Beetle NGP, Beetle WonderSwan,
  Mupen64Plus-Next (N64), PPSSPP (PSP), melonDS and DeSmuME (DS), bsnes (SNES). All 15 are built from source.
- Never ship non-commercial cores: Snes9x, Genesis Plus GX, PicoDrive, MAME 2003-Plus, FBNeo. They are excluded
  in `lemuroid-app/build.gradle.kts` packaging.
- Never add a core without checking its license file and asking the owner.
- Cores are bundled in the app only. Never download executable code (Google Play policy).
- Every core is built from the source commit recorded in `cores/cores.lock` by `scripts/build-cores.sh` (NDK r28+,
  for 16 KB pages). A core that fails to build falls back to the old prebuilt copy and is marked FALLBACK in
  `BUILT_FROM.txt`: fix it before release.
- Open items:
  Gambatte is GPL v2 only; the N64 core's Angrylion renderer license is unconfirmed.

## Ads

- Ads only in menus and the library, never during gameplay.
- All ad SDK code lives in one class, `AdManager.kt`. Nothing else imports the ad SDK.
- Two build variants: `ads` (AdMob, for Play) and `foss` (empty ad stub, no ad SDK), so ads can be removed
  within GPL v3's 30-day cure window if a copyright holder objects.
- No API keys, signing keys or passwords in the repo. Release signing reads `KELVPAD_KEYSTORE_*` env vars.

## Brand and Play listing

- Name Kelvpad, app ID `site.kelvpad.app`, website kelvpad.site. Developer name on Play: Maplehaven Studio.
- Look: deep navy gradient, soft light blue, red accents. Dark and powerful, not cartoonish.
- Never use console or company names (Nintendo, Sony, PlayStation, PS1, Game Boy) in the Play title, description
  or icon, and never real console logos or realistic branded console renders anywhere in the app's art.
- Never bundle games, ROMs, BIOS or firmware.
- Kelvpad must look and feel clearly different from Lemuroid (Play's repetitive content policy).

## Home screen (Godot), decided with the owner up to 2026-12-26

This replaces the older plans (white void, navy ink and red brush, slanted Anton lettering, the up-down name list, the
pedestals, "lock to landscape"). `list_menu.tscn` and `pedestals.tscn` stay in the repo as backups only.

- Built in Godot 4 (MIT) and embedded with the Godot Android library, in its own process. One Godot instance per process.
- Look, everywhere in the app: near black (`#06070B`), modern and elegant; Montserrat (SIL OFL), thin and wide-spaced; one
  ember-orange accent. Real 3D, fire, glow. Never cartoonish, never "like a kid did it".
- Main layout: the phone held upright, and it turns with the phone. So do the game list and the games.
- `kelvpad-home/menu.tscn`: the host fills the screen. Below him the consoles stand in a row you swipe across; the lit
  one is in the middle, its neighbors run off the edges so people see they can swipe, and the row loops. It opens on
  the console played last. Buttons OPEN and FIGHT, small round ones for search and settings, room for the ad banner at
  the bottom. Long names never cover the console.
- One console per system the app plays (14). Game Boy also shows Game Boy Color games; the two Neo Geo Pockets and the
  two WonderSwans share one each. Own shapes and colors that hint at the era, never real hardware or logos.
- Opening a console must feel like one app: the host fades to dark, the console glides to its place at the top of the
  game list, the name and covers rise in. Back plays it in reverse. Under half a second each way. The console's spot
  is in both `menu.gd` (`open_console_spot`) and `KelvpadGamesScreen.kt`: change them together, and redraw the pictures
  with `kelvpad-home/tools/console_shots.gd`.
- Game list (`KelvpadGamesScreen.kt`): console name and picture, number of games, All / Favorites / Recent, covers two
  across, hearts, search, ad space. Names are never cut off; a game without a cover shows its console. Settings and search follow the same look later.
- Placeholder host until the real fighter exists: Quaternius's CC0 mannequin, tinted navy.
- Host: he stands there and looks menacing. No punch on the menu; fighting belongs behind FIGHT.
- Setting (next): a real 3D dragon's lair with lava. A fire dragon, modeled on the crest of his gi, circles him in an
  endless loop and never covers his face or the consoles. A beach is a later idea for the water fighter.
- Two original fighters, no names, no story, picked at random as the host each time the app opens. No character select.
  - Him: fire. The draconic martial artist (navy gi, dragon crest, scale shoulder armor, red sash); heavy hits.
  - Her: water, his opposite. Quick and flowing, white and silver outfit, a koi crest. Stylized glowing water ribbons.
- Fight (in the first release; mannequins first): opens from the FIGHT button, upright and sideways. It takes place on
  the lair's real 3D ground, not in front of a picture. No row of consoles; just a Back button. Health bars for both.
  No drawn move buttons: tap to punch, swipe to kick, hold to block.
- Ads: a banner on the menu and the game list. None during a fight. A full-screen ad after every other finished fight,
  when a health bar is empty and before the Back and Replay buttons; none if the player pressed Back mid-fight. Keep
  every button well clear of the banner.
- Later, only when the owner says so: a "VS" opening with both faces and round dots in the fight; a prize wheel (looks
  only: gi and fire colors, lair looks, console skins, win poses; a free daily spin and one for watching an ad; show
  the chances; never money, games or saves); console skins of our own design.
- Games folders: every folder the user chooses is kept. Never forget games after a scan that failed or was interrupted.
- Sound (owner, 2026-12-26): the menu music is "Carried Still" by Oraeth (Pixabay), his pick, played quietly. Its license
  forbids handing it out by itself, so it is only in the repo encrypted (`locked-assets/`); our own track is the spare.
  It plays on through the game lists, search and settings, and stops for games. And soft
  clicks that never annoy. Settings has a separate switch for each. Any other music: original or licensed for
  commercial use (CC0 preferred); never popular songs or sounds from games or films. Record source and license in
  `CHANGES-KELVPAD.md`.
- Keep a simple 2D menu for weak phones and Reduce Motion.
- Never use an existing character (no Goku, no Chun-Li, no Capcom, Bandai Namco or other game characters) or another
  game's assets or fonts, even as placeholders: this repo is public.
- 3D art pipeline: AI concept image, image-to-3D, cleanup in Blender, rig and animate in Mixamo, export `.glb`.
  Check each tool's license allows use in a commercial app.

## Testing the app with the owner

- He sends all his notes at once. Fix them together in one build, broken things first. Keep what he already approved.
- Before giving him the file: run it on the emulator, look at the screenshots yourself, compare with his notes.
- Then say what was fixed, what could not be checked, and what he should try on his phone (Galaxy S23 Ultra).
- Keep `OPEN-PROBLEMS.md` up to date.
- Before release: both fighters finished. If the Play account is a personal one made after 2023-11-13, Google wants 12
  testers for 14 days first.

## The real fighter (status, 2026-12-26)

- The owner is building the first fighter (him, fire) in Blender, in a separate Claude chat on his Mac. The files and
  a `HANDOFF.md` are in his fighter folder on that Mac. The owner sends pictures for review; compare them closely
  with his concept art before calling anything done, and write his next prompt for the Blender chat.
- Approved and locked: body, face, eyes, eyebrows and hair shape (version 12).
- Now: the gi. Version 13 has one (9,452 triangles, 52,788 in total) but is not approved; version 14 is next.
- Then: shoulder armor, sash, arm wraps, boots, forearm scales. Then textures (skin, frown lines, eye shadows, cheek
  scales, dragon crest, fabric, hair strands and shine). Then remove hidden skin, animate an idle stance and a
  jab-cross, and export a `.glb` for Godot 4.8.
- About 41,000 triangles before the gi. 30,000 is a goal, not a limit; the owner's phone decides.
- When the `.glb` arrives he replaces the mannequin (same calls as `mannequin_fighter.gd`), without being committed.

## Working style

- Work on a branch, not `master`. Small commits with clear messages.
- The GitHub Actions build (`.github/workflows/kelvpad-build.yml`) must pass. It prints the dependency tree;
  check no unexpected closed Google library appears.
- Explain things to the owner in plain words; he is not a developer.
- Say what you checked and what you did not. This is not legal advice.
