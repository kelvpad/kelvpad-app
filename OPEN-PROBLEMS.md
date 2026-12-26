# Kelvpad app: open problems

Running list for the app, broken things first. Updated with every test build. The fighter has his own list in the
owner's private `HANDOFF.md`; never put his files or pictures here.

Last updated: 2026-12-25, after test build 4 (commit 6ac4918).

## Broken or wrong
1. "Game Boy" on the 3D menu opens only Game Boy games, not Game Boy Color.
2. The 3D screen used about 1 GB of memory on the owner's phone (Galaxy S23 Ultra). Find out why and bring it down.
3. Short hiccup the first time more fighters appear (44 FPS for a moment, then a steady 60).
4. Short black screen before the Kelvpad logo.
5. One library (`libandroidx.graphics.path.so`) fails the 16 KB check. It was there before the 3D screen. Fix before release.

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
- Long names covered the console (build 3).
- Godot's opening picture (build 3).
- The 3D menu only worked sideways. It now has an upright layout, and the menu and game list turn with the phone (build 4).
- Taps just below a name were missed (build 4).
- Tapping a console did nothing on Android: two parts shared one name (build 1).
- The 3D screen closed when Android rebuilt its window while starting (build 1).
