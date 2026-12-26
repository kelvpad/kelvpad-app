# Kelvpad app: open problems

Running list for the app, broken things first. Updated with every test build. The fighter has his own list in the
owner's private `HANDOFF.md`; never put his files or pictures here.

Last updated: 2026-12-26, after test build 5 (commit bc37cd8).

## Broken or wrong
1. Memory on the owner's phone was 942 MB in build 4. Build 5 has smaller shadow maps, a smaller upload buffer and no glow
   pass; the emulator cannot show the saving, his next phone test will. Next idea: draw the 3D part at 1080 wide.
2. Godot's light renderer draws no fighter or consoles on the emulator (its shaders need more room than the chip there
   has). Only a "Graphics" switch in test builds.
3. Upright handhelds (Game Boy, Neo Geo Pocket) stand so low that their ring touches the name.
4. Short hiccup the first time more fighters appear (44 FPS for a moment, then a steady 60).
5. Short black screen before the Kelvpad logo.
6. One library (`libandroidx.graphics.path.so`) fails the 16 KB check. It was there before the 3D screen. Fix before release.

## Not tested yet
1. Build 5 on a real phone: speed of the change between the two pages, the clicks (nobody has heard them yet), memory.
2. The new game list with real covers and a big library. The emulator check used made-up games without covers.
3. A real commercial-size game. Our own tiny Game Boy program plays and returns to the list (emulator, build 5).
4. A cheaper phone.
5. A controller on the 3D menu.

## Missing before release
1. Music on the menu: the switch and player are ready, the track is not chosen. First own track sent on 2026-12-26.
2. The lair, the dragon, the fight, the ads.
3. Settings and search have the new colors and lettering, but still Lemuroid's layout.
4. A simple 2D menu for weak phones.
5. A page in the app with the credits and licenses, including Godot's.
6. The N64 core's Angrylion renderer license is unconfirmed.

## Waiting for the owner
1. "PC Engine": keep it, change it to "TurboGrafx-16", or show both?
2. The menu music.

## Fixed
- Game Boy also shows Game Boy Color games (build 5).
- Tapping the host no longer makes him punch (build 5).
- Names sat too low and there was no room for the ad: new menu (build 5).
- The game list looked like Lemuroid and opened with a hard cut: new page, and the console glides over (build 5).
- The menu left a black strip at the top on phones with a camera hole (build 5).
- Speed: a steady 60 FPS on the owner's phone in every step of the test, upright, even with 14 fighters (build 4).
- Long names covered the console (build 3).
- Godot's opening picture (build 3).
- The 3D menu only worked sideways. It now has an upright layout, and the menu and game list turn with the phone (build 4).
- Taps just below a name were missed (build 4).
- Tapping a console did nothing on Android: two parts shared one name (build 1).
- The 3D screen closed when Android rebuilt its window while starting (build 1).
