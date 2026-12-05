#!/bin/bash
# Independent macOS launcher for an already-installed Maidong KTV APK.
set -euo pipefail
export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"
SDK="${ANDROID_SDK_ROOT:-${ANDROID_HOME:-$HOME/Library/Android/sdk}}"
ADB="$SDK/platform-tools/adb"
EMULATOR="$SDK/emulator/emulator"
AVD="${KTV_AVD:-Luna_KTV}"
PORT=8765
BOOT_TIMEOUT="${KTV_BOOT_TIMEOUT:-180}"
DEVICE=""
EMU_PID=""
PROXY_PID=""
FORWARDED=0
fail() { echo "Error: $*" >&2; exit 1; }
cleanup() {
  trap - EXIT INT TERM
  if [ -n "$PROXY_PID" ]; then kill "$PROXY_PID" 2>/dev/null || true; fi
  if [ "$FORWARDED" = 1 ]; then "$ADB" -s "$DEVICE" forward --remove "tcp:$PORT" >/dev/null 2>&1 || true; fi
  if [ -n "$EMU_PID" ]; then kill "$EMU_PID" 2>/dev/null || true; fi
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
[ "$(uname -s)" = Darwin ] || fail "macOS required."
[ -x "$ADB" ] && [ -x "$EMULATOR" ] || fail "Android SDK not found: $SDK"
command -v socat >/dev/null || fail "Install socat: brew install socat"
[[ "$BOOT_TIMEOUT" =~ ^[1-9][0-9]*$ ]] || fail "Invalid boot timeout."
"$EMULATOR" -list-avds | grep -Fxq "$AVD" || fail "AVD not found: $AVD (create it in Android Studio or set KTV_AVD)."
IFACE="${KTV_INTERFACE:-$(route -n get default 2>/dev/null | awk '/interface:/{print $2; exit}' || true)}"
IP="$(ipconfig getifaddr "$IFACE" 2>/dev/null || true)"
[ -n "$IP" ] || fail "No local IPv4 address. Connect to a trusted LAN or set KTV_INTERFACE=en0."
case "$IP" in 10.*|192.168.*|172.1[6-9].*|172.2[0-9].*|172.3[01].*) ;; *) fail "Refusing to expose the service on a non-private IPv4 address.";; esac
if lsof -nP -iTCP:"$PORT" -sTCP:LISTEN >/dev/null 2>&1; then
  fail "Port $PORT is already in use. Stop the previous launcher or forwarding session first."
fi
"$ADB" start-server >/dev/null
while IFS= read -r candidate; do
  [ -n "$candidate" ] || continue
  name="$("$ADB" -s "$candidate" emu avd name 2>/dev/null | head -n 1 | tr -d '\r' || true)"
  if [ "$name" = "$AVD" ]; then DEVICE="$candidate"; break; fi
done < <("$ADB" devices | awk '$1 ~ /^emulator-/ && $2 == "device" {print $1}')
if [ -z "$DEVICE" ]; then
  for p in $(seq 5554 2 5584); do
    if ! "$ADB" devices | awk '{print $1}' | grep -Fxq "emulator-$p" &&
       ! lsof -nP -iTCP:"$p" -sTCP:LISTEN >/dev/null 2>&1 &&
       ! lsof -nP -iTCP:"$((p+1))" -sTCP:LISTEN >/dev/null 2>&1; then
      DEVICE="emulator-$p"; break
    fi
  done
  [ -n "$DEVICE" ] || fail "No free emulator port."
  echo "Starting $AVD..."
  "$EMULATOR" -avd "$AVD" -port "${DEVICE#emulator-}" -no-snapshot-load > "${TMPDIR:-/tmp}/maidong-ktv-emulator.log" 2>&1 &
  EMU_PID=$!
fi
echo "Waiting for Android..."
deadline=$((SECONDS+BOOT_TIMEOUT))
until [ "$("$ADB" -s "$DEVICE" shell getprop sys.boot_completed 2>/dev/null | tr -d '\r' || true)" = 1 ]; do
  [ "$SECONDS" -lt "$deadline" ] || fail "Android boot timed out. Check the emulator log."
  if [ -n "$EMU_PID" ]; then kill -0 "$EMU_PID" 2>/dev/null || fail "Emulator exited. Check the emulator log."; fi
  sleep 2
done
"$ADB" -s "$DEVICE" shell am start -n com.local.ktv/.MainActivity || fail "Install Maidong KTV in this AVD first."
"$ADB" -s "$DEVICE" forward --no-rebind "tcp:$PORT" "tcp:$PORT"
FORWARDED=1
deadline=$((SECONDS+60))
until curl -fsS --max-time 2 "http://127.0.0.1:$PORT/" >/dev/null 2>&1; do
  [ "$SECONDS" -lt "$deadline" ] || fail "KTV web service did not become ready. Complete first-run setup in the app."
  sleep 2
done
socat "TCP-LISTEN:$PORT,bind=$IP,reuseaddr,fork" "TCP:127.0.0.1:$PORT" &
PROXY_PID=$!
sleep 1
kill -0 "$PROXY_PID" 2>/dev/null || fail "LAN forwarding failed."
curl -fsS --max-time 3 "http://$IP:$PORT/" >/dev/null || fail "LAN service check failed."
echo
echo "LUNA KTV READY"
echo "Mac:   http://localhost:$PORT"
echo "Phone: http://$IP:$PORT"
echo "Trusted LAN only. Keep this window open. Ctrl+C to stop."
if command -v qrencode >/dev/null; then qrencode -t ANSIUTF8 "http://$IP:$PORT" || true; fi
open "http://localhost:$PORT" || true
wait "$PROXY_PID"
