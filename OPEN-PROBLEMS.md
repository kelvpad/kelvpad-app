# Kelvpad app: open problems

Running list for the app, broken things first. Updated with every test build. The fighter has his own list in the
owner's private `HANDOFF.md`; never put his files or pictures here.

Last updated: 2026-12-26, with test build 9.

## Broken or wrong
1. Godot's light renderer draws no fighter or consoles on the emulator (its shaders need more room than the chip there
   has). Only a "Graphics" switch in test builds.
2. Short hiccup the first time more fighters appear (44 FPS for a moment, then a steady 60).
3. Short black screen before the Kelvpad logo.
4. One library (`libandroidx.graphics.path.so`) fails the 16 KB check. It was there before the 3D screen. Fix before release.

## Not tested yet
1. On a real phone: how the change between the two pages feels, and how the music and clicks sound (the owner has not said yet).
2. The new game list with real covers and a big library. The emulator check used made-up games without covers.
3. A real commercial-size game. Our own tiny Game Boy program plays and returns to the list (emulator, build 5).
4. A cheaper phone.
5. A controller on the 3D menu.

## Missing before release
1. The lair, the dragon, the fight, the ads.
2. Settings and search have the new colors and lettering, but still Lemuroid's layout.
3. A simple 2D menu for weak phones.
4. A page in the app with the credits and licenses, including Godot's.
5. The N64 core's Angrylion renderer license is unconfirmed.

## Waiting for the owner
1. "PC Engine": keep it, change it to "TurboGrafx-16", or show both?

## Fixed
- Long game names were cut off, and games without a cover had no picture (build 9).
- Games vanished from the list: a second folder replaced the first, and failed scans emptied the list (build 8).
- Games refused to start without the notifications permission and pointed to a screen that is gone (build 8).
- Menu music with its own switch (build 6); softer, quieter and with vocal harmony, and it plays on
  through the game lists (build 7).
- The ring cut through most consoles, and some touched their name (build 7).
- Memory: 640 MB on the owner's phone in build 6, was 942 MB in build 4. Opens in 1.6 s, was 3.4 s. 60 FPS throughout.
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
