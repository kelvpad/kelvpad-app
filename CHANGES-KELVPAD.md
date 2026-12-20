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
