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
adb logcat -c; adb logcat -G 8M
adb shell am start -n "$PKG/$ACT"
for t in 1 2 3; do sleep 3; show "0-opening-$t"; done
wait_log "KelvpadPerf" 180 || fail "the 3D screen did not start drawing"
sleep 5
unblock
show 1-home
# Is a console really drawn? The NES is light grey-pink; nothing else in its place is that bright.
drawn() { python3 -c "
import sys; from PIL import Image
i=Image.open(sys.argv[1]).convert('RGB'); w,h=i.size; i=i.crop((0,int(h*.55),w,int(h*.75))); p=i.tobytes()
n=len(p)//3; print(sum(p[k*3]>130 and p[k*3+1]>110 and p[k*3+2]>110 for k in range(n))*100//n)" "smoke/$1.png"; }
echo "console drawn: $(drawn 1-home) percent"
adb logcat -d | grep -qE "Program linking failed|shader failed" && { adb logcat -d | grep -A2 "linking failed" | cut -c1-200 | head -6; echo "NOTE: a shader does not work here"; }
if [ "$(drawn 1-home)" -lt 4 ]; then
  echo "THE 3D PICTURE IS MISSING. Trying other settings:"
  adb logcat -d | grep -i "godot" | grep -vE "KelvpadPerf" | cut -c1-260 | head -40
  tap() { adb shell input tap $(($1 * 360 / 740)) $(($2 * 360 / 740)); }
  tap 129 210; sleep 50; show try-light; echo "console drawn with light graphics: $(drawn try-light) percent"
  fail "the fighter and consoles are not drawn"
fi
# The menu's canvas is 740 wide when the phone is held upright (see menu.gd); 360 real dots here.
at() { python3 -c "print(round(($1)*360/740))"; }
tap() { adb shell input tap "$(at "$1")" "$(at "$2")"; }        # canvas positions
bottom=1540                                                      # canvas height (1644) without the ad space
front | grep -q Home3DActivity || fail "the 3D screen is not in front: $(front)"

open_console() { # what to wait for in the log
  # tried a few times: without a graphics chip the emulator draws only a few pictures a second
  for try in 1 2 3 4 5; do
    echo "tap $try"; unblock
    tap 256 $((bottom - 97))       # OPEN
    wait_log "$1" 15 && return 0
  done; return 1; }
back_to_menu() { adb shell input keyevent KEYCODE_BACK; sleep 8
  front | grep -q Home3DActivity || fail "Back did not return to the 3D screen: $(front)"; }

music() { adb logcat -d -s KelvpadMusic | grep -o 'playing: .*' | tail -1; }
wait_log "music playing: true" 60 || echo "NOTE: the music does not play"
wait_log "app ready behind the menu: true" 60 || echo "NOTE: the app was not started early"
open_console "openSystem nes -> NES" || fail "OPEN did nothing"
show 2a-opening; show 2b-opening
sleep 8
show 2-no-games-yet
echo "music in the game list: $(music), stopped $(adb logcat -d -s KelvpadMusic | grep -c 'playing: false') times"
front | grep -q MainActivity || fail "the game list did not open: $(front)"
back_to_menu
show 3-back
adb shell pidof "$PKG:home3d" || fail "the 3D screen stopped running"

# Put some made-up games in the list: one that really plays (our own little program) and some that are only names.
python3 scripts/make-test-game.py /tmp/test.gb
adb push /tmp/test.gb /data/local/tmp/test.gb
adb shell run-as $PKG cp /data/local/tmp/test.gb files/test.gb
NOW=$(($(date +%s) * 1000))
echo "cover library answers: $(curl -s -o /dev/null -m 20 -w '%{http_code}' 'http://thumbnails.libretro.com/Nintendo%20-%20Game%20Boy/')"
{ echo ".timeout 5000"
  i=0
  for g in "Pattern Test|gb|NULL|0" "Moon Ridge (USA)|gb|$((NOW - 3600000))|1" "Night Blocks|gbc|$((NOW - 259200000))|0" \
      "Long Road to the Far Harbor|gbc|NULL|0" "Harbor Run|gb|NULL|1" "volt_chaser_final_2022_massive_update|gbc|NULL|0" "Brick Parade|gb|NULL|0"; do
    i=$((i + 1)); IFS='|' read -r title system played favorite <<< "$g"
    file="made-up-$i.gb"; [ $i = 1 ] && file=test.gb
    echo "INSERT INTO games (fileName, fileUri, title, systemId, lastIndexedAt, lastPlayedAt, isFavorite) VALUES
      ('$file', 'file:///data/data/$PKG/files/$file', '$title', '$system', $NOW, $played, $favorite);"
  done
  # one with a cover from the internet (our own picture) and one whose cover does not exist
  echo "UPDATE games SET coverFrontUrl='https://raw.githubusercontent.com/kelvpad/kelvpad-app/test-3d-home/kelvpad-home/art/brand/splash.png' WHERE title LIKE 'Moon%';"
  echo "UPDATE games SET coverFrontUrl='http://thumbnails.libretro.com/Nintendo - Game Boy/Named_Boxarts/Kelvpad has no such game.png' WHERE title LIKE 'Harbor%';"
  echo "SELECT count(*) || ' made-up games in the list' FROM games;"; } > /tmp/games.sql
adb shell run-as $PKG sqlite3 databases/retrograde < /tmp/games.sql

for i in 1 2 3 4 5; do tap 682 $((bottom - 274)); sleep 4; done      # right arrow, five times: NES to Game Boy
show 3a-game-boy
open_console "openSystem gb -> GB" || fail "Game Boy did not open"
sleep 8
show 3b-games
adb shell input swipe 180 600 180 250 400; sleep 3; show 3c-games-scrolled
adb shell input swipe 180 250 180 700 400; sleep 2
adb shell input tap 114 200; sleep 2; show 3d-favorites          # the Favorites tab

# play the little program (NOTE instead of FAILED: this part is new and depends on slow software drawing)
tap_text() { adb shell uiautomator dump /sdcard/ui.xml > /dev/null 2>&1
  read -r X Y <<< "$(adb exec-out cat /sdcard/ui.xml | python3 -c "
import re,sys
m=re.search(r'(?:text|content-desc)=\"[^\"]*'+re.escape(sys.argv[1])+r'[^\"]*\"[^>]*bounds=\"\[(\d+),(\d+)\]\[(\d+),(\d+)\]', sys.stdin.read())
print(*(((int(m[1])+int(m[3]))//2, (int(m[2])+int(m[4]))//2) if m else ('','')))" "$1")"
  [ -n "$X" ] && adb shell input tap "$X" "$Y"; }
tap_text "All"; sleep 2
if tap_text "Pattern Test"; then
  sleep 45; unblock; show 3e-playing; echo "music during a game: $(music)"; echo "in front: $(front)"
  adb shell input keyevent KEYCODE_BACK; sleep 8; show 3f-game-menu
  tap_text "Quit" || echo "NOTE: no Quit button found"
  sleep 12; show 3g-after-game; echo "music after the game: $(music)"; echo "in front: $(front)"
else echo "NOTE: could not find the test game"; fi
adb logcat -d | grep -E "FATAL|SIGSEGV|SIGABRT" | head
front | grep -q MainActivity || { adb shell am force-stop $PKG; sleep 3; adb shell am start -n "$PKG/$ACT"; sleep 40; }
front | grep -q MainActivity && back_to_menu
show 3h-menu-again

# the two round buttons
tap 674 94; wait_log "openScreen settings" 15 || echo "NOTE: the settings button did nothing"
sleep 8; show 4a-settings
adb logcat -c
tap_text "Music" || echo "NOTE: no Music switch in Settings"; sleep 2
tap_text "Clicks" || echo "NOTE: no Clicks switch in Settings"
sleep 3; show 4a-settings-clicks-off; back_to_menu
wait_log "music playing: false" 10 && echo "Music switch turns the music off" || echo "NOTE: the music did not stop"
wait_log "clicksOn false" 10 && echo "Clicks switch reaches the 3D menu" || echo "NOTE: Clicks switch not seen by the 3D menu"
tap 596 94; wait_log "openScreen search" 15 || echo "NOTE: the search button did nothing"
sleep 8; show 4b-search
adb shell input keyevent KEYCODE_BACK; sleep 4          # the first Back may only close the keyboard
front | grep -q Home3DActivity || back_to_menu

# turn the phone: the 3D screen must turn with it and keep running
PID=$(adb shell pidof "$PKG:home3d")
adb shell settings put system accelerometer_rotation 0
adb shell settings put system user_rotation 1; sleep 15; show 5a-sideways
adb logcat -c
tap 330 539; wait_log "openSystem" 20 || echo "NOTE: OPEN did nothing sideways"
sleep 8; show 5b-games-sideways; back_to_menu
adb shell settings put system user_rotation 0; sleep 15; show 5c-turned-back
[ "$PID" = "$(adb shell pidof "$PKG:home3d")" ] || fail "the 3D screen restarted when the phone turned"

# Games must stay in the list: choose a folder, play, close the app, open it again, add a second folder.
adb shell mkdir -p /sdcard/KelvOne /sdcard/KelvTwo
adb push /tmp/test.gb /sdcard/KelvOne/alpha.gb; adb push /tmp/test.gb /sdcard/KelvTwo/beta.gb
games() { echo 'SELECT fileName FROM games ORDER BY fileName;' | adb shell run-as $PKG sqlite3 databases/retrograde | tr '\r\n' '  '; }
tap_exact() { adb shell uiautomator dump /sdcard/ui.xml > /dev/null 2>&1
  read -r X Y <<< "$(adb exec-out cat /sdcard/ui.xml | python3 -c "
import re,sys
m=re.search(r'(?i)(?:text|content-desc)=\"'+re.escape(sys.argv[1])+r'\"[^>]*bounds=\"\[(\d+),(\d+)\]\[(\d+),(\d+)\]', sys.stdin.read())
print(*(((int(m[1])+int(m[3]))//2, (int(m[2])+int(m[4]))//2) if m else ('','')))" "$1")"
  [ -n "$X" ] && adb shell input tap "$X" "$Y"; }
add_folder() { # name of a folder at the top of the phone's storage
  tap_text "Add a games folder" || { echo "NOTE: no folder button"; return 1; }
  sleep 8
  if ! tap_exact "$1"; then
    tap_exact "Show roots"; sleep 4; tap_text "sdk_gphone"; sleep 5
    tap_exact "$1" || { show "folder-$1-missing"; echo "NOTE: folder $1 not found in Android's picker"; return 1; }
  fi
  sleep 5; tap_exact "Use this folder"; sleep 5; tap_exact "Allow"; sleep 20; }
open_settings() { tap 674 94; wait_log "openScreen settings" 15; sleep 8; }
adb logcat -c; open_settings
if add_folder KelvOne; then
  show 5d-folder; echo "games after the first folder: $(games)"
  games | grep -q alpha.gb || fail "the game in the first folder was not found"
  if games | grep -q made-up; then echo "NOTE: games that are not there were not forgotten"; fi
  back_to_menu; sleep 5; echo "games after leaving: $(games)"
  games | grep -q alpha.gb || fail "the game vanished after leaving"
  adb shell am force-stop $PKG; sleep 3; adb logcat -c; adb shell am start -n "$PKG/$ACT"; wait_log "KelvpadPerf" 180; sleep 20
  echo "games after closing and opening the app: $(games)"
  games | grep -q alpha.gb || fail "the game vanished after closing the app"
  open_settings; add_folder KelvTwo || true
  show 5e-two-folders; echo "games after the second folder: $(games)"
  games | grep -q alpha.gb || fail "the second folder made the first one's game vanish"
  games | grep -q beta.gb || fail "the game in the second folder was not found"
  # a scan that cannot read a folder must not empty the list
  adb shell mv /sdcard/KelvOne /sdcard/KelvGone; tap_text "Rescan" || true; sleep 20
  echo "games after a scan that could not read the first folder: $(games)"
  games | grep -q alpha.gb || fail "a failed scan made the game vanish"
  adb shell mv /sdcard/KelvGone /sdcard/KelvOne; tap_text "Rescan" || true; sleep 20
  back_to_menu
  open_console "openSystem gb -> GB" || echo "NOTE: Game Boy did not open"
  sleep 8; show 5f-games-from-folders
  if tap_text "alpha"; then
    sleep 45; show 5g-playing-from-folder; echo "in front: $(front)"
    adb shell input keyevent KEYCODE_BACK; sleep 20; echo "games after playing: $(games)"
    games | grep -q alpha.gb || fail "the game vanished after playing"
  fi
  if front | grep -q MainActivity; then back_to_menu; fi
fi
if ! front | grep -q Home3DActivity; then
  adb shell am force-stop $PKG; sleep 3; adb logcat -c; adb shell am start -n "$PKG/$ACT"; wait_log "KelvpadPerf" 180; sleep 20
fi

# the test button: run the whole test, look at the results page, open the share menu
for try in 1 2 3; do
  unblock
  tap 129 100
  wait_log "KelvpadTest. 1 fighter:" 40 && break
done
show 6-testing
wait_log "results page shown" 400 || fail "the test did not finish"
sleep 5
show 7-results
adb logcat -d | grep "KelvpadReport" | sed 's/.*KelvpadReport/REPORT/'
# Share is the first of the two buttons at the top right
tap "740-34-190-20-95" 128
wait_log "shareText" 40 || fail "Share did nothing"
sleep 8
show 8-share
adb shell pidof "$PKG:home3d" || fail "the 3D screen stopped during the test"
adb shell input keyevent KEYCODE_BACK; sleep 4
tap "740-34-95" 128; sleep 4                 # Close the results page
show 9-results-closed
tap 129 210; wait_log "switchGraphics light=true" 20 || echo "NOTE: the Graphics button did nothing"
sleep 45; unblock; show 9-light-graphics; echo "console drawn with light graphics: $(drawn 9-light-graphics) percent"
adb logcat -d | grep -E "Vulkan|OpenGL API|ERROR" | cut -c1-200 | tail -8
log
if grep -qE "FATAL EXCEPTION|SCRIPT ERROR" smoke/logcat.txt; then fail "errors in the log"; fi
grep "KelvpadPerf" smoke/logcat.txt | tail -5
echo "PASSED"
