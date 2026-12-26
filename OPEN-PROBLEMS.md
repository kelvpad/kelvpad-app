# Kelvpad app: open problems

Running list for the app, broken things first. Updated with every test build. The fighter has his own list in the
owner's private `HANDOFF.md`; never put his files or pictures here.

Last updated: 2026-12-25, after test build 4 (commit 6ac4918).

## Broken or wrong
1. "Game Boy" on the 3D menu opens only Game Boy games, not Game Boy Color.
2. The 3D screen uses too much memory on the owner's phone (Galaxy S23 Ultra): 942 MB in build 4. Graphics takes 449 to
   704 MB of it, but our own 3D pictures and shapes only 156 MB. The rest of the engine takes about 330 MB. Bring it down.
3. Tapping the host on the menu makes him punch. The owner wants it gone: fighting belongs behind the FIGHT button.
4. Upright menu: the names sit too low, and there is no room kept for the ad banner at the bottom. Move the names up,
   and keep every button well clear of the ad.
5. Short hiccup the first time more fighters appear (44 FPS for a moment, then a steady 60).
6. Short black screen before the Kelvpad logo.
7. One library (`libandroidx.graphics.path.so`) fails the 16 KB check. It was there before the 3D screen. Fix before release.

## Not tested yet
1. Playing a real game opened from the 3D menu, then coming back.
2. Build 4 on the owner's phone: the upright menu, turning the phone back and forth, and the size of the two-line names.
3. A cheaper phone.
4. A controller on the 3D menu.

## Missing before release
1. The game list and settings still look like Lemuroid.
2. A simple 2D menu for weak phones.
3. A page in the app with the credits and licenses, including Godot's.
4. The N64 core's Angrylion renderer license is unconfirmed.

## Waiting for the owner
1. "PC Engine": keep it, change it to "TurboGrafx-16", or show both?
2. Go-ahead for the 3D lair, and for writing the new menu, fight and ad decisions into `CLAUDE.md`.

## Fixed
- Speed: a steady 60 FPS on the owner's phone in every step of the test, upright, even with 14 fighters (build 4).
- Long names covered the console (build 3).
- Godot's opening picture (build 3).
- The 3D menu only worked sideways. It now has an upright layout, and the menu and game list turn with the phone (build 4).
- Taps just below a name were missed (build 4).
- Tapping a console did nothing on Android: two parts shared one name (build 1).
- The 3D screen closed when Android rebuilt its window while starting (build 1).
