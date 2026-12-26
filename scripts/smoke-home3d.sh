#!/usr/bin/env bash
# Tries the 3D home screen test app on a running emulator: does it draw, does tapping a console open its
# games, and does Back return to the 3D screen?  Usage: scripts/smoke-home3d.sh <apk>
set -u  # no pipefail: "adb logcat | grep -q" stops adb early on a match, which is fine
PKG=site.kelvpad.app.debug
ACT=com.swordfish.lemuroid.app.mobile.feature.home3d.Home3DActivity
mkdir -p smoke
log() { adb logcat -d > smoke/logcat.txt; }
# Pictures also go into the log as small JPEGs, because not everyone can download build files.
show() { adb exec-out screencap -p > "smoke/$1.png"; echo "PICTURE $1"
  python3 -c "import sys,io,base64;from PIL import Image;i=Image.open(sys.argv[1]).convert('RGB');i.thumbnail((800,800));b=io.BytesIO();i.save(b,'JPEG',quality=60);print('IMG64 '+base64.b64encode(b.getvalue()).decode())" "smoke/$1.png"; }
fail() { echo "FAILED: $1"; log; show failed; adb shell dumpsys window | grep -E "mCurrentFocus|mFocusedApp"
  grep -vE "StrictMode|KelvpadPerf" smoke/logcat.txt | grep -E "godot|Godot|KelvpadHome3D|AndroidRuntime|FATAL|onfig changes|elaunch|DEBUG  " | tail -80; exit 1; }
wait_log() { # text seconds
  for _ in $(seq "$2"); do adb logcat -d | grep -q "$1" && return 0; sleep 1; done; return 1; }
# The emulator's launcher sometimes freezes and leaves a "not responding" box on top. Close only that one.
unblock() { adb shell dumpsys window | grep -q "Application Not Responding: com.google.android.apps.nexuslauncher" &&
  { echo "closing the frozen launcher's box"; adb shell am force-stop com.google.android.apps.nexuslauncher; sleep 3; }; return 0; }
front() { adb shell dumpsys activity activities | grep -m1 -E "topResumedActivity|mResumedActivity"; }

# A small screen, because the emulator draws without a graphics chip. No "full screen" tip over the app.
adb shell wm size 360x800; adb shell wm density 150
adb shell settings put secure immersive_mode_confirmations confirmed
# The emulator's own launcher is often too slow and puts a "not responding" box over the app. Our app is still
# checked: every step below waits for its log lines.
adb shell settings put global hide_error_dialogs 1
sleep 60   # let Android finish applying the new screen size
unblock
adb install -r "$1" || fail "install"
adb shell pm grant $PKG android.permission.POST_NOTIFICATIONS || true
adb logcat -c
adb shell am start -n "$PKG/$ACT"
for t in 1 2 3; do sleep 3; show "0-opening-$t"; done
wait_log "KelvpadPerf" 180 || fail "the 3D screen did not start drawing"
sleep 5
unblock
show 1-home
W=360; H=800      # the emulator is held upright; the canvas is then 740 wide (see list_menu.gd)
at() { python3 -c "print(round(($1)*$W/740))"; }
front | grep -q Home3DActivity || fail "the 3D screen is not in front: $(front)"

# the selected name (NES) sits below the middle on the left
# (tried a few times: without a graphics chip the emulator draws only a few pictures a second)
for try in 1 2 3 4 5; do
  echo "tap $try"; unblock
  adb shell input tap "$(at 150)" $((H * 74 / 100))
  wait_log "openSystem nes -> NES" 15 && break
done
wait_log "openSystem nes -> NES" 1 || fail "tapping the console did nothing"
sleep 10
show 2-games
front | grep -q MainActivity || fail "the game list did not open: $(front)"

adb shell input keyevent KEYCODE_BACK
sleep 8
show 3-back
front | grep -q Home3DActivity || fail "Back did not return to the 3D screen: $(front)"
adb shell pidof "$PKG:home3d" || fail "the 3D screen stopped running"

# turn the phone: the 3D screen must turn with it and keep running
PID=$(adb shell pidof "$PKG:home3d")
adb shell settings put system accelerometer_rotation 0
adb shell settings put system user_rotation 1; sleep 15; show 3b-turned-sideways
adb shell settings put system user_rotation 0; sleep 15; show 3c-turned-back
[ "$PID" = "$(adb shell pidof "$PKG:home3d")" ] || fail "the 3D screen restarted when the phone turned"

# the test button: run the whole test, look at the results page, open the share menu
for try in 1 2 3; do
  unblock
  adb shell input tap "$(at "740-34-95")" "$(at "90+38")"
  wait_log "KelvpadTest. 1 fighter:" 40 && break
done
show 4-testing
wait_log "results page shown" 400 || fail "the test did not finish"
sleep 5
show 5-results
adb logcat -d | grep "KelvpadReport" | sed 's/.*KelvpadReport/REPORT/'
# Share is the first of the two buttons at the top right
adb shell input tap "$(at "740-34-190-20-95")" "$(at "90+38")"
wait_log "shareText" 40 || fail "Share did nothing"
sleep 8
show 6-share
adb shell pidof "$PKG:home3d" || fail "the 3D screen stopped during the test"
log
if grep -qE "FATAL EXCEPTION|SCRIPT ERROR" smoke/logcat.txt; then fail "errors in the log"; fi
grep "KelvpadPerf" smoke/logcat.txt | tail -5
echo "PASSED"
