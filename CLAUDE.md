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

## Home screen plan (Godot)

- A 3D home screen built in Godot 4 (MIT), embedded with the Godot Android library (`GodotFragment`).
- Original stylized 3D consoles on pedestals. An original draconic martial artist (navy gi, dragon crest, scale
  shoulder armor, red sash, silver streak in his hair; concept art approved 2026-12-22) hangs out in the space;
  the console you tap lights up with a quick pop and the screen fades, opening that system's game list. The kick was taken out on 2026-12-22
  (owner's call: it felt boring); the home screen direction is being rethought. Code: `kelvpad-home/` (Godot 4.8).
- Current main layout (owner's direction, 2026-12-22): "list" (`kelvpad-home/list_menu.tscn`). A vertical
  scrolling wheel of console names on the left in big slanted type (the selected one large and white on a red
  brush stroke, the rest smaller and fading), the host standing big in frame on the right (animated; fighting
  later), the selected console's 3D model floating beside him, all on the white void with navy ink strokes and a
  red slash. Swipe up/down to scroll, tap the selected name to open it. Inspired by the feel of big console-game
  menus (the owner showed a stylish RPG command menu and a fighting-game main menu as mood references), but
  Kelvpad's own layout, colors and open-licensed fonts (Anton, Oswald: SIL OFL, in `third_party/fonts/`); never
  copy another game's art, fonts or layout exactly. The pedestal layout (`pedestals.tscn`) is kept as a backup.
  - Framing (owner's call, 2026-12-22): the host is close to the camera, filling the right side from about the
    waist up, turned three-quarters toward the list; the selected console floats small next to the selected name.
  - Owner likes this layout (2026-12-22). Later: bring the kick back here, with the host kicking the floating
    console beside him when you open it (fast, about a second, a tap skips it), once the real fighter exists.
- Vision (draft, still evolving; the owner will try different looks):
  - Setting: an endless white void, no walls, no horizon line, soft even light, like the empty white
    loading room in The Matrix (mood reference only, no assets from the film). A faint navy glow may tie it
    to the Kelvpad brand; to be tested.
  - Layout (owner's choice, 2026-12-22, replaces the wheel): the consoles stand on glowing navy pedestals in an
    arc at the back of the void, like a small open space. One console per system the app plays (14), each with
    its own shape: Game Boy and Game Boy Color, the two Neo Geo Pockets and the two WonderSwans share one each.
  - Tapping a console opens it right away (owner's call, 2026-12-22): it lights up with a quick pop on its
    pedestal and the screen fades, in about a quarter of a second. It does not fly at the screen (owner's call). The fighter never slows that down; he is optional fun on top: tap or drag
    on the floor and he runs there, tap him and he throws a jab-cross. The open floor in front is where the menu
    fight happens.
  - Placeholder fighter until the real one exists: Quaternius's CC0 mannequin with its animations
    (`kelvpad-home/third_party/quaternius-ual/`), tinted navy. Before paying for or building the real fighter,
    the owner tests this screen on his phone and with a few people.
  - Camera: wide and high in the open space (room to fight). As he walks up to a console it moves in over his
    shoulder, so the console and its name fill the screen; walking away widens it again. Over the shoulder, not
    first person, so the fighter stays in view (owner to confirm).
  - It must look visually stunning: real 3D, particles, fire, glow, impact effects. Not flat or cartoonish.
  - Later idea: keep one or two base moves, but change the effect per console (blue fire, lightning, and so on).
  - Sound: background music in the void, plus effects for every action (footsteps as he runs,
    a soft pop as a console opens).
    One setting mutes music and effects separately. All audio must be original or licensed for commercial use
    (CC0 preferred); never popular songs or sounds ripped from games or films. Record each file's source and
    license in `CHANGES-KELVPAD.md`.
- Emulator first: the home screen is a "living menu", not a fighting game. The fighter is the app's host.
  - Random host: each time the app opens, the game picks one of two original fighters at random. There is no
    character select screen. The fighters have no names and no story.
    - Him: fire. The draconic martial artist (navy gi, dragon crest, scale shoulder armor, red sash); heavy hits.
    - Her: water, his opposite. Quick and flowing, white and silver outfit, a koi crest (the koi that climbs a
      waterfall and becomes a dragon). Stylized glowing water ribbons swirl around her like a fish tail, with
      splashes on hits; not realistic water, so it runs well on phones.
  - Quick way back to games: the console played last pulses gently on its pedestal. One tap goes back in. No "continue" button and no win streak counter (keep it a menu, not a game).
  - Consoles are small 3D models on pedestals that light up and pop when opened.
    Each one hints at its era with an original shape and its own colors (light grey, charcoal, purple and so
    on), with Kelvpad's ice-blue glow trim on all of them. Never a copy of real hardware or a logo. The system
    name is plain text in Kelvpad's own font underneath.
  - Speed: opening a console takes well under a second, and a tap skips it.
- Menu fight (in the first release, the owner's decision): the fight happens right on the home screen, in the
  same open white void, on the open floor in front of the pedestals. No separate fight screen, no pause menu, no quit button.
  - A second original fighter (the one not picked as host) is the computer opponent. Health bars for both,
    a few moves, rounds that reset. Players can fight as long as they like.
  - Touch controls with no drawn buttons: tap to punch, swipe to kick, hold to block.
  - During a fight, a slim row of console icons sits across the top and fades out. It fades back in after
    about two seconds without taps. Tapping an icon ends the fight and opens that system's games.
  - Goal: keep people in the menu, while it still looks and feels like an emulator.
  - Ad safety: a bottom banner (or a native ad box) only, always fully visible, never covered by a fighter or
    an effect. Above the banner is a no-touch strip where taps do nothing, so fight taps stay well away from the
    ad (AdMob bans layouts that cause accidental clicks). No ads pop up during a fight.
  - Both fighters are original, never based on an existing game character.
- Godot tells the Kotlin app which system was picked; the game list and emulation stay Lemuroid's code.
- Lock the Godot screen to landscape (orientation changes can crash the embedded engine). Keep a simple 2D
  fallback for weak phones and Reduce Motion. Only one Godot instance per process.
- Never use an existing character (no Chun-Li, no Capcom, Bandai Namco or other game characters) or another
  game's assets or fonts, even as placeholders: this repo is public.
- 3D art pipeline: AI concept image, image-to-3D, cleanup in Blender, rig and animate in Mixamo, export `.glb`.
  Check each tool's license allows use in a commercial app.

## The real fighter (status, 2026-12-25)

- The owner is building the first fighter (him, fire) in Blender, in a separate Claude chat on his Mac. The files and
  a `HANDOFF.md` are in his fighter folder on that Mac. The owner sends pictures for review; compare them closely
  with his concept art before calling anything done, and write his next prompt for the Blender chat.
- Approved and locked: body, face, eyes, eyebrows and hair shape (version 12).
- Next: the gi (top, collar, tunic flaps, pants; about 10,000 triangles or less).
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
