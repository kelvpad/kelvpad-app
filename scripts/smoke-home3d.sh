#!/usr/bin/env bash
# Tries the 3D home screen test app on a running emulator: does it draw, does tapping a console open its
# games, and does Back return to the 3D screen?  Usage: scripts/smoke-home3d.sh <apk>
set -uo pipefail
PKG=site.kelvpad.app.debug
ACT=com.swordfish.lemuroid.app.mobile.feature.home3d.Home3DActivity
mkdir -p smoke
log() { adb logcat -d > smoke/logcat.txt; }
fail() { echo "FAILED: $1"; log; adb exec-out screencap -p > smoke/failed.png
  grep -E "godot|Godot|KelvpadHome3D|AndroidRuntime|FATAL|DEBUG  " smoke/logcat.txt | tail -80; exit 1; }
wait_log() { # text seconds
  for _ in $(seq "$2"); do adb logcat -d | grep -q "$1" && return 0; sleep 1; done; return 1; }
front() { adb shell dumpsys activity activities | grep -m1 -E "topResumedActivity|mResumedActivity"; }

adb install -r "$1" || fail "install"
adb shell pm grant $PKG android.permission.POST_NOTIFICATIONS || true
adb logcat -c
adb shell am start -W -n "$PKG/$ACT"
wait_log "KelvpadPerf" 120 || fail "the 3D screen did not start drawing"
sleep 5
adb exec-out screencap -p > smoke/1-home.png
python3 -c "import struct;d=open('smoke/1-home.png','rb').read(24);print(*struct.unpack('>II',d[16:24]))" > smoke/size
read -r W H < smoke/size
echo "screen: $W x $H"
front | grep -q Home3DActivity || fail "the 3D screen is not in front: $(front)"

# the selected name (NES) sits on the left, a little above the middle
adb shell input tap $((W * 11 / 100)) $((H * 42 / 100))
wait_log "openSystem nes -> NES" 20 || fail "tapping the console did nothing"
sleep 10
adb exec-out screencap -p > smoke/2-games.png
front | grep -q MainActivity || fail "the game list did not open: $(front)"

adb shell input keyevent KEYCODE_BACK
sleep 8
adb exec-out screencap -p > smoke/3-back.png
front | grep -q Home3DActivity || fail "Back did not return to the 3D screen: $(front)"
adb shell pidof "$PKG:home3d" || fail "the 3D screen stopped running"
log
if grep -qE "FATAL EXCEPTION|SCRIPT ERROR" smoke/logcat.txt; then fail "errors in the log"; fi
grep "KelvpadPerf" smoke/logcat.txt | tail -5
echo "PASSED"
