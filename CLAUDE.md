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

## Emulator cores

- Shipped: fceumm (NES), Gambatte (GB/GBC), mGBA (GBA), PCSX ReARMed (PS1), Stella (Atari 2600),
  ProSystem (Atari 7800), Handy (Lynx), Beetle PCE Fast, Beetle NGP, Beetle WonderSwan,
  Mupen64Plus-Next (N64), PPSSPP (PSP), melonDS and DeSmuME (DS), bsnes (SNES, still to be built from source).
- Never ship non-commercial cores: Snes9x, Genesis Plus GX, PicoDrive, MAME 2003-Plus, FBNeo. They are excluded
  in `lemuroid-app/build.gradle.kts` packaging.
- Never add a core without checking its license file and asking the owner.
- Cores are bundled in the app only. Never download executable code (Google Play policy).
- Open items: build every core from a recorded source commit with NDK r28+ (fixes 16 KB RELRO alignment);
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

## Home screen plan (Godot)

- A 3D home screen built in Godot 4 (MIT), embedded with the Godot Android library (`GodotFragment`).
- Floating, original stylized 3D consoles scroll sideways. An original draconic martial artist (navy gi,
  dragon crest, scale shoulder armor, red sash) idles in a breathing stance, runs with the scroll, and on select
  does a special kick that sends the console flying at the camera, opening that system's game list.
- Vision (draft, still evolving; the owner will try different looks):
  - Setting: an endless white void, no walls, no horizon line, soft even light, like the empty white
    loading room in The Matrix (mood reference only, no assets from the film). A faint navy glow may tie it
    to the Kelvpad brand; to be tested.
  - The fighter stands in the void at the center of a wheel of floating consoles that circles around him,
    both clearly visible.
  - Scrolling turns the wheel, and the fighter walks with it, interacting with the wheel rather than standing
    in the background.
  - On select: a dragon fire roundhouse kick. A fiery dragon bursts from the kick, hits the console, and the
    console flies at the camera and opens into that system's game list.
  - It must look visually stunning: real 3D, particles, fire, glow, impact effects. Not flat or cartoonish.
  - Later idea: keep one or two base moves, but change the effect per console (blue fire, lightning, and so on).
  - Sound: background music in the void, plus effects for every action (footsteps as he walks the wheel,
    a whoosh on the spin, a dragon roar with the fire, a heavy impact on the console, a whoosh as it flies in).
    One setting mutes music and effects separately. All audio must be original or licensed for commercial use
    (CC0 preferred); never popular songs or sounds ripped from games or films. Record each file's source and
    license in `CHANGES-KELVPAD.md`.
- Menu fight mode (in the first release, the owner's decision): in the same white void, the player can fight
  a second, original fighter right on the home screen, with a health bar for each. It is a light mini fight,
  not a full fighting game: a few moves, a simple computer opponent, rounds that reset. Players can fight as
  long as they like and jump into a console's games whenever they want. Goal: keep people in the menu.
  - Ad safety: the bottom banner must never sit next to or under the fight controls. Keep a clear gap and no
    controls near the ad, so no one taps it by accident (Google AdMob bans layouts that cause accidental
    clicks). No ads pop up during a fight.
  - The second fighter is original too, never based on an existing game character.
- Godot tells the Kotlin app which system was picked; the game list and emulation stay Lemuroid's code.
- Lock the Godot screen to landscape (orientation changes can crash the embedded engine). Keep a simple 2D
  fallback for weak phones and Reduce Motion. Only one Godot instance per process.
- Never use an existing character (no Chun-Li, no Capcom, Bandai Namco or other game characters) or another
  game's assets or fonts, even as placeholders: this repo is public.
- 3D art pipeline: AI concept image, image-to-3D, cleanup in Blender, rig and animate in Mixamo, export `.glb`.
  Check each tool's license allows use in a commercial app.

## Working style

- Work on a branch, not `master`. Small commits with clear messages.
- The GitHub Actions build (`.github/workflows/kelvpad-build.yml`) must pass. It prints the dependency tree;
  check no unexpected closed Google library appears.
- Explain things to the owner in plain words; he is not a developer.
- Say what you checked and what you did not. This is not legal advice.
