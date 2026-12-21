#!/bin/bash
# Captures the fictional sample app on the pixel_fold emulator profile: unfolded inner screen at 1:1 and 4:3 and the
# folded outer screen at 10:16 (Google Play foldable screenshot set). Raw screencaps + the display size used are kept.
set -u
OUT=${1:-shots}; LOC=${2:-ar-SA}; mkdir -p "$OUT"
PKG=sa.sample.mawid
log() { echo "$*" | tee -a "$OUT/log.txt"; }
adb install -r app/build/outputs/apk/debug/app-debug.apk
adb shell am start -W -n $PKG/.MainActivity --es locale "$LOC" >/dev/null; sleep 5
log "app locales: $(adb shell cmd locale get-app-locales $PKG 2>&1 | tr -d '\r')"
adb shell settings put system user_rotation 0
shot() {  # shot <name> <w> <h>
  local n=$1 w=$2 h=$3
  adb shell wm size reset; sleep 2
  log "$n physical: $(adb shell wm size | tr -d '\r' | head -1)"
  adb shell wm size ${w}x${h}; sleep 3
  adb shell am force-stop $PKG; adb shell am start -W -n $PKG/.MainActivity >/dev/null; sleep 6
  adb exec-out screencap -p > "$OUT/$n-raw.png"
  log "$n override ${w}x${h} -> $OUT/$n-raw.png"
  adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1 && adb exec-out cat /sdcard/ui.xml > "$OUT/$n-ui.xml"
  adb shell dumpsys window displays | grep -E "cur=|app=" | head -2 | tee -a "$OUT/log.txt"
}
adb emu fold 2>/dev/null; sleep 3; adb emu unfold; sleep 6
log "unfolded: $(adb shell wm size | tr -d '\r' | head -1)"
adb shell wm size reset; sleep 2
adb shell am start -W -n $PKG/.MainActivity >/dev/null; sleep 6
adb exec-out screencap -p > "$OUT/inner-native.png"
shot inner-1x1 1840 1840
shot inner-4x3 2208 1656
adb shell wm size reset
adb emu fold; sleep 8
log "folded: $(adb shell wm size | tr -d '\r' | head -1)"
adb shell am force-stop $PKG; adb shell am start -W -n $PKG/.MainActivity >/dev/null; sleep 6
adb exec-out screencap -p > "$OUT/outer-native.png"
shot outer-10x16 1080 1728
adb shell wm size reset
adb shell dumpsys activity activities | grep -i -E "mResumedActivity|topResumedActivity" | head -2 | tee -a "$OUT/log.txt"
ls -la "$OUT"
