#!/usr/bin/env bash
set -euo pipefail

# Base applicationId. The debug build appends `.debug` (see android/app/build.gradle).
BASE_PACKAGE="com.kuenlun.renameme"
ACTIVITY="${BASE_PACKAGE}.MainActivity"

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ANDROID_DIR="$REPO_ROOT/android"

usage() {
  cat <<EOF
Usage: $(basename "$0") [--release] [--logs] [--no-launch] [-s SERIAL]

  --release       Build and install the release variant (default: debug).
  --logs          Tail logcat for the app's PID after launching.
  --no-launch     Install but don't start the activity.
  -s SERIAL       Forward to adb -s to target a specific device.
  -h, --help      Show this help.
EOF
}

VARIANT="debug"
TAIL_LOGS=0
LAUNCH=1
ADB_SERIAL=()

while [ $# -gt 0 ]; do
  case "$1" in
    --release) VARIANT="release" ;;
    --logs) TAIL_LOGS=1 ;;
    --no-launch) LAUNCH=0 ;;
    -s) shift; ADB_SERIAL=(-s "$1") ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage; exit 2 ;;
  esac
  shift
done

if ! command -v adb >/dev/null 2>&1; then
  echo "error: adb not found in PATH" >&2
  exit 1
fi

DEVICE_COUNT=$(adb "${ADB_SERIAL[@]}" devices | awk 'NR>1 && $2=="device"' | wc -l)
if [ "$DEVICE_COUNT" -eq 0 ]; then
  echo "error: no Android device detected. Connect via USB with debugging enabled." >&2
  echo "       run 'adb devices' to verify." >&2
  exit 1
fi

case "$VARIANT" in
  debug)
    GRADLE_TASK="installDebug"
    PACKAGE="${BASE_PACKAGE}.debug"
    ;;
  release)
    GRADLE_TASK="installRelease"
    PACKAGE="${BASE_PACKAGE}"
    ;;
esac

echo "==> Building and installing ($VARIANT)"
( cd "$ANDROID_DIR" && ./gradlew "$GRADLE_TASK" )

if [ "$LAUNCH" -eq 1 ]; then
  echo "==> Launching $PACKAGE/$ACTIVITY"
  adb "${ADB_SERIAL[@]}" shell am start -n "$PACKAGE/$ACTIVITY"
fi

if [ "$TAIL_LOGS" -eq 1 ]; then
  echo "==> Tailing logcat (Ctrl-C to stop)"
  PID=""
  for _ in $(seq 1 20); do
    PID=$(adb "${ADB_SERIAL[@]}" shell pidof "$PACKAGE" 2>/dev/null | tr -d '\r' || true)
    [ -n "$PID" ] && break
    sleep 0.25
  done
  if [ -n "$PID" ]; then
    adb "${ADB_SERIAL[@]}" logcat --pid="$PID"
  else
    echo "warning: could not resolve PID for $PACKAGE; falling back to filtered logcat" >&2
    adb "${ADB_SERIAL[@]}" logcat | grep -i renameme
  fi
fi
