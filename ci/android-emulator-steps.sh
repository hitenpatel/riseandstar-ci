#!/usr/bin/env bash
# Runs inside the Android emulator step of android.yml and android-release.yml.
# APK is the file to install (default: the debug build); APP_ID is its package name.
set -euo pipefail
echo "Emulator: $(adb shell getprop ro.product.model | tr -d '\r') on Android $(adb shell getprop ro.build.version.release | tr -d '\r')"
# A freshly booted CI emulator is slow: keep ANR dialogs from covering the app and let the launcher settle.
adb shell settings put global hide_error_dialogs 1
adb shell am broadcast -a android.intent.action.CLOSE_SYSTEM_DIALOGS >/dev/null || true
sleep 45
adb install -r -g "${APK:-$RUNNER_TEMP/app-debug.apk}"
adb shell pm list packages riseandstar
if ! maestro test -e APP_ID="$APP_ID" src/app/.maestro; then
  echo "::group::diagnostics"
  maestro hierarchy || true
  adb shell dumpsys window | grep -E 'mCurrentFocus|mFocusedApp' || true
  adb logcat -d -t 300 || true
  echo "::endgroup::"
  exit 1
fi
if [ "${SPEECH:-false}" = "true" ]; then
  adb uninstall "$APP_ID" >/dev/null 2>&1 || true
  adb install -r -g "$RUNNER_TEMP/speech-spike.apk"
  adb logcat -G 16M || true
  adb shell monkey -p "$APP_ID" -c android.intent.category.LAUNCHER 1 >/dev/null
  log=""
  for _ in $(seq 1 30); do
    sleep 2
    pid="$(adb shell pidof "$APP_ID" 2>/dev/null | tr -d '\r' || true)"
    [ -n "$pid" ] || continue
    log="$(adb logcat -d --pid="$pid" -s flutter 2>/dev/null || true)"
    case "$log" in *SPEECH-SPIKE-END*) break ;; esac
  done
  printf '%s\n' "$log" | sed -n '/SPEECH-SPIKE-BEGIN/,/SPEECH-SPIKE-END/p' | sed -E 's/^.*flutter *: //'
  case "$log" in *SPEECH-SPIKE-END*) ;; *) echo "speech output not found" >&2; exit 1 ;; esac
fi
