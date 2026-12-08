#!/usr/bin/env bash
# RevenueWatch – Entwicklerbefehle für die Flutter-App unter app/.
#
#   ./do test [--live] [Flutter-Test-Argumente …]
#                     Unit-/Widget-Tests mit Coverage (app/coverage/lcov.info)
#                     --live: zusätzlich Live-Tests gegen echte APIs
#                     (Zugangsdaten aus app/.secrets/live_test.json)
#   ./do install      Release-APK für den Emulator bauen und installieren
#   ./do run [--release] [Flutter-Run-Argumente …]
#                     App im Android-Emulator starten (Debug mit Hot Reload)
#   ./do build        Release-APK bauen (alle ABIs)
#
# Emulator: läuft keiner, wird der erste verfügbare gestartet
# (anderer per RW_EMULATOR=<id>). Lokale Konfiguration (Google-Client-IDs,
# AdMob-App-ID) kommt aus app/.secrets/app.json, siehe app/docs/SETUP.md.
# Flutter: natives `flutter`; unter WSL ohne Linux-Flutter das Windows-Flutter.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP="$ROOT/app"
APP_CONFIG=".secrets/app.json"
LIVE_CONFIG=".secrets/live_test.json"

info() { printf '\033[1;36m▶ %s\033[0m\n' "$*"; }
fail() { printf '\033[1;31m✖ %s\033[0m\n' "$*" >&2; exit 1; }

# --- Flutter-Aufruf (nativ oder Windows-Flutter aus WSL) --------------------
is_wsl() { grep -qi microsoft /proc/version 2>/dev/null; }

if command -v flutter >/dev/null 2>&1 && ! [[ "$(command -v flutter)" == /mnt/* ]]; then
  flutter_cmd() { (cd "$APP" && flutter "$@"); }
elif is_wsl && command -v cmd.exe >/dev/null 2>&1; then
  WIN_APP="$(wslpath -w "$APP")"
  [[ "$WIN_APP" != *" "* ]] || fail "Projektpfad mit Leerzeichen wird unter WSL nicht unterstützt: $WIN_APP"
  flutter_cmd() {
    # Aus WSL gehen innere Anführungszeichen als \" an cmd.exe verloren →
    # Argumente unquotiert übergeben (Leerzeichen und cmd-Sonderzeichen ablehnen).
    local a
    for a in "$@"; do
      [[ "$a" != *[[:space:]\&\|\<\>\^\"]* ]] || fail "Argument unter WSL nicht unterstützt: $a"
    done
    cmd.exe /c "cd /d $WIN_APP && flutter $*" 2> >(tr -d '\r' >&2) | tr -d '\r'
    return "${PIPESTATUS[0]}"
  }
else
  fail "flutter nicht gefunden (PATH prüfen)"
fi

# adb: PATH, sonst Android-SDK (ANDROID_HOME bzw. Standardpfad; unter WSL das Windows-SDK).
adb_cmd() {
  if command -v adb >/dev/null 2>&1; then adb "$@"; return; fi
  local sdk="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-}}"
  if [[ -n "$sdk" && -x "$sdk/platform-tools/adb" ]]; then "$sdk/platform-tools/adb" "$@"; return; fi
  if [[ -x "$HOME/Library/Android/sdk/platform-tools/adb" ]]; then "$HOME/Library/Android/sdk/platform-tools/adb" "$@"; return; fi
  if [[ -x "$HOME/Android/Sdk/platform-tools/adb" ]]; then "$HOME/Android/Sdk/platform-tools/adb" "$@"; return; fi
  if is_wsl; then
    local win
    win="$(cmd.exe /c "if defined ANDROID_HOME (echo %ANDROID_HOME%) else (echo %LOCALAPPDATA%\\Android\\Sdk)" 2>/dev/null | tr -d '\r')"
    local exe
    exe="$(wslpath -u "$win")/platform-tools/adb.exe"
    if [[ -x "$exe" ]]; then "$exe" "$@"; return; fi
  fi
  fail "adb nicht gefunden (ANDROID_HOME setzen)"
}

config_args() {
  if [[ -f "$APP/$APP_CONFIG" ]]; then echo "--dart-define-from-file=$APP_CONFIG"; fi
}

# --- Emulator --------------------------------------------------------------
# Gibt "<id> <targetPlatform>" des ersten Android-Geräts aus.
android_device() {
  flutter_cmd devices --machine 2>/dev/null | python3 -c '
import json, sys
text = sys.stdin.read()
try:
    devices = json.loads(text[text.index("["):])
except ValueError:
    devices = []
for d in devices:
    if str(d.get("targetPlatform", "")).startswith("android") and d.get("isSupported", True):
        print(d["id"], d["targetPlatform"]); break
'
}

ensure_device() {
  local dev
  dev="$(android_device)"
  if [[ -n "$dev" ]]; then echo "$dev"; return; fi
  local emu="${RW_EMULATOR:-}"
  if [[ -z "$emu" ]]; then
    emu="$(flutter_cmd emulators 2>/dev/null | awk -F' • ' '/ • .*android/ {gsub(/ +$/, "", $1); print $1; exit}')"
  fi
  [[ -n "$emu" ]] || fail "Kein Android-Gerät und kein Emulator gefunden"
  info "Starte Emulator $emu …" >&2
  flutter_cmd emulators --launch "$emu" >&2
  for _ in $(seq 1 60); do
    sleep 3
    dev="$(android_device)"
    if [[ -n "$dev" ]]; then echo "$dev"; return; fi
  done
  fail "Emulator $emu ist nicht rechtzeitig gestartet"
}

# Wartet, bis das Gerät per adb erreichbar und Android fertig gebootet ist.
wait_ready() {
  local id="$1" state
  for _ in $(seq 1 60); do
    state="$(adb_cmd -s "$id" get-state 2>/dev/null | tr -d '\r' || true)"
    if [[ "$state" == device ]] &&
       [[ "$(adb_cmd -s "$id" shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" == 1 ]]; then
      return 0
    fi
    sleep 3
  done
  fail "Gerät $id ist nicht bereit (adb: ${state:-nicht gefunden}). Läuft der Emulator noch?"
}

# --- Befehle ----------------------------------------------------------------
cmd_test() {
  local live=0 args=()
  for a in "$@"; do
    if [[ "$a" == "--live" ]]; then live=1; else args+=("$a"); fi
  done
  if (( live )); then
    [[ -f "$APP/$LIVE_CONFIG" ]] || fail "$LIVE_CONFIG fehlt (siehe app/docs/SETUP.md)"
    args+=("--dart-define=LIVE_TESTS=true")
  fi
  info "Tests mit Coverage"
  local status=0
  flutter_cmd test --coverage "${args[@]}" || status=$?
  local lcov="$APP/coverage/lcov.info"
  if [[ -f "$lcov" ]]; then
    # Generierten Code nicht mitzählen.
    awk '
      /^SF:/ { skip = ($0 ~ /\.g\.dart$|l10n[\\\/]generated/) }
      /^LF:/ && !skip { split($0, a, ":"); lf += a[2] }
      /^LH:/ && !skip { split($0, a, ":"); lh += a[2] }
      END { if (lf > 0) printf "\033[1;32m✔ Zeilenabdeckung: %.1f %% (%d/%d, ohne generierten Code)\033[0m\n", 100 * lh / lf, lh, lf }
    ' "$lcov"
    echo "  Bericht: app/coverage/lcov.info"
  fi
  (( status == 0 )) || fail "Tests fehlgeschlagen (Exit-Code $status)"
}

cmd_install() {
  local dev id platform
  dev="$(ensure_device)"; id="${dev%% *}"; platform="${dev##* }"
  info "Release-APK für $platform bauen"
  # shellcheck disable=SC2046
  flutter_cmd build apk --release --target-platform "$platform" $(config_args)
  wait_ready "$id"
  info "Installiere auf $id (App-Daten bleiben erhalten)"
  local apk="$APP/build/app/outputs/flutter-apk/app-release.apk"
  if is_wsl && [[ "$(type -t flutter_cmd)" == function ]] && ! command -v adb >/dev/null 2>&1; then
    apk="$(wslpath -w "$apk")"
  fi
  adb_cmd -s "$id" install -r "$apk" | tr -d '\r' | tail -1
  echo "  Starten mit: ./do run   (oder App-Symbol im Emulator)"
}

cmd_run() {
  local dev id
  dev="$(ensure_device)"; id="${dev%% *}"
  wait_ready "$id"
  info "Starte App auf $id"
  # shellcheck disable=SC2046
  flutter_cmd run -d "$id" $(config_args) "$@"
}

cmd_build() {
  info "Release-APK bauen"
  # shellcheck disable=SC2046
  flutter_cmd build apk --release $(config_args)
  echo "  APK: app/build/app/outputs/flutter-apk/app-release.apk"
}

usage() { sed -n '2,16p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; }

cmd="${1:-}"; shift || true
case "$cmd" in
  test) cmd_test "$@" ;;
  install) cmd_install "$@" ;;
  run) cmd_run "$@" ;;
  build) cmd_build "$@" ;;
  ""|-h|--help|help) usage ;;
  *) usage; fail "Unbekannter Befehl: $cmd" ;;
esac
