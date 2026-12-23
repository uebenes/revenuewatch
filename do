#!/usr/bin/env bash
# RevenueWatch – Entwicklerbefehle für die Flutter-App (app/) und die Website (website/).
#
#   ./do test [--live] [Flutter-Test-Argumente …]
#                     Unit-/Widget-Tests mit Coverage (app/coverage/lcov.info)
#                     --live: zusätzlich Live-Tests gegen echte APIs
#                     (Zugangsdaten aus app/.secrets/live_test.json)
#   ./do install      Release-APK für den Emulator bauen und installieren
#   ./do run [--release] [Flutter-Run-Argumente …]
#                     App im Android-Emulator starten (Debug mit Hot Reload)
#   ./do emulator reset
#                     Emulator schließen und kalt starten, ohne den gespeicherten
#                     Schnellstart-Zustand (hilft bei schwarzem Bildschirm; App-Daten bleiben)
#   ./do build        Release-APK bauen (alle ABIs)
#   ./do bundle       App Bundle (.aab) für den Play Store bauen, signiert mit dem
#                     Upload-Schlüssel aus app/.secrets/upload.properties
#
#   ./do release ios|android|all
#                     Signierte Release-Builds in Codemagic starten (gepushter Stand von
#                     main) → TestFlight bzw. Play „Interner Test“; verfolgt den Status
#                     bis zum Ende (Token: app/.secrets/codemagic.env, siehe SETUP.md)
#   ./do check-credits
#                     Verbrauchte und verbleibende Codemagic-Freiminuten im laufenden
#                     Monat (Schätzung aus der Build-Liste, je Build aufgerundet)
#
#   ./do web dev      Website-Entwicklungsserver (website/, Astro) mit Neuladen
#   ./do web test     Website bauen und prüfen (Unit-Tests, Ausgabe, HTML)
#   ./do web build    Statische Website nach website/dist/ bauen
#   ./do web deploy local
#                     test + build, dann im Docker-Apache unter http://localhost:8090
#                     starten und Weiterleitungen beider Domains prüfen
#   ./do web deploy prod [--dry-run]
#                     test + build, dann per rsync/SSH auf den Webspace übertragen
#                     (Zugangsdaten: website/deploy.env, Vorlage deploy.env.example)
#
# Emulator: läuft keiner, wird der erste verfügbare gestartet
# (anderer per RW_EMULATOR=<id>). Lokale Konfiguration (Google-Client-IDs,
# AdMob-App-ID) kommt aus app/.secrets/app.json, siehe app/docs/SETUP.md.
# Flutter: natives `flutter`; unter WSL ohne Linux-Flutter das Windows-Flutter.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP="$ROOT/app"
WEB="$ROOT/website"
APP_CONFIG=".secrets/app.json"
LIVE_CONFIG=".secrets/live_test.json"

info() { printf '\033[1;36m▶ %s\033[0m\n' "$*"; }
fail() { printf '\033[1;31m✖ %s\033[0m\n' "$*" >&2; exit 1; }

# --- Flutter-Aufruf (nativ oder Windows-Flutter aus WSL) --------------------
is_wsl() { grep -qi microsoft /proc/version 2>/dev/null; }

if [[ "${1:-}" == web || "${1:-}" == release ]]; then
  : # Website- und Release-Befehle brauchen kein lokales Flutter
elif command -v flutter >/dev/null 2>&1 && ! [[ "$(command -v flutter)" == /mnt/* ]]; then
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

# Erster verfügbarer Emulator bzw. RW_EMULATOR.
default_emulator() {
  if [[ -n "${RW_EMULATOR:-}" ]]; then echo "$RW_EMULATOR"; return; fi
  flutter_cmd emulators 2>/dev/null | awk -F' • ' '/ • .*android/ {gsub(/ +$/, "", $1); print $1; exit}'
}

# Gibt "<adb-id> <Emulator-Name>" je laufendem Emulator aus (keine echten Geräte).
running_emulators() {
  local id
  for id in $(adb_cmd devices 2>/dev/null | tr -d '\r' | awk '/^emulator-/ {print $1}'); do
    echo "$id $(adb_cmd -s "$id" emu avd name </dev/null 2>/dev/null | tr -d '\r' | head -n 1 || true)"
  done
}

ensure_device() {
  local dev
  dev="$(android_device)"
  if [[ -n "$dev" ]]; then echo "$dev"; return; fi
  local emu
  emu="$(default_emulator)"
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
  # Debug-Schlüssel wie bei ./do run: Mit dem Upload-Schlüssel lehnt Android das Update ab.
  # shellcheck disable=SC2046
  flutter_cmd build apk --release --target-platform "$platform" -P debugSigning=true $(config_args)
  wait_ready "$id"
  info "Installiere auf $id (App-Daten bleiben erhalten)"
  local apk="$APP/build/app/outputs/flutter-apk/app-release.apk"
  if is_wsl && [[ "$(type -t flutter_cmd)" == function ]] && ! command -v adb >/dev/null 2>&1; then
    apk="$(wslpath -w "$apk")"
  fi
  local out
  out="$(adb_cmd -s "$id" install -r "$apk" 2>&1 | tr -d '\r')" || true
  if [[ "$out" == *INSTALL_FAILED_UPDATE_INCOMPATIBLE* ]]; then
    fail "Die installierte App ist anders signiert (z. B. aus dem Play Store oder ./do build). Android ersetzt sie nur nach Deinstallation – dabei gehen Verbindungen und Daten verloren."
  fi
  [[ "$out" == *Success* ]] || fail "Installation fehlgeschlagen: $out"
  echo "  Installiert"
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

cmd_emulator() {
  case "${1:-}" in
    reset) emulator_reset ;;
    *) usage; fail "Unbekannter Emulator-Befehl: ${1:-(keiner)} (./do emulator reset)" ;;
  esac
}

# Startet den Emulator ohne den gespeicherten Schnellstart-Zustand. Ist dessen
# Grafikzustand defekt, bleibt die App sonst bei jedem Start schwarz. Beim
# nächsten normalen Schließen überschreibt der Emulator den alten Zustand.
emulator_reset() {
  local emu id
  # Ohne RW_EMULATOR ist der laufende Emulator gemeint, sonst der erste verfügbare.
  emu="${RW_EMULATOR:-$(running_emulators | awk 'NR == 1 {print $2}')}"
  [[ -n "$emu" ]] || emu="$(default_emulator)"
  [[ -n "$emu" ]] || fail "Kein Emulator gefunden"

  id="$(running_emulators | awk -v e="$emu" '$2 == e {print $1; exit}')"
  if [[ -n "$id" ]]; then
    info "Schließe Emulator $emu ($id)"
    adb_cmd -s "$id" emu kill >/dev/null
    for _ in $(seq 1 30); do
      [[ -n "$(running_emulators | awk -v i="$id" '$1 == i')" ]] || break
      sleep 1
    done
    [[ -z "$(running_emulators | awk -v i="$id" '$1 == i')" ]] || fail "Emulator $emu lässt sich nicht schließen"
    sleep 5 # Der Prozess gibt seine Dateien erst kurz nach der adb-Abmeldung frei.
  fi

  info "Starte Emulator $emu kalt …"
  flutter_cmd emulators --launch "$emu" --cold
  id=""
  for _ in $(seq 1 60); do
    id="$(running_emulators | awk -v e="$emu" '$2 == e {print $1; exit}')"
    [[ -z "$id" ]] || break
    sleep 2
  done
  [[ -n "$id" ]] || fail "Emulator $emu ist nicht rechtzeitig gestartet"
  wait_ready "$id"
  info "Emulator $emu ist bereit ($id)"
  echo "  App starten mit: ./do run"
}

cmd_build() {
  info "Release-APK bauen"
  # shellcheck disable=SC2046
  flutter_cmd build apk --release $(config_args)
  echo "  APK: app/build/app/outputs/flutter-apk/app-release.apk"
}

cmd_bundle() {
  [[ -f "$APP/.secrets/upload.properties" ]] \
    || fail "app/.secrets/upload.properties fehlt – Upload-Schlüssel anlegen (app/docs/SETUP.md, Abschnitt Play Store)"
  [[ -f "$APP/$APP_CONFIG" ]] || fail "$APP_CONFIG fehlt (siehe app/docs/SETUP.md)"
  local version
  version="$(sed -n 's/^version: *//p' "$APP/pubspec.yaml")"
  info "App Bundle bauen (Version $version)"
  echo "  Hinweis: Jeder Upload braucht einen höheren Build-Code (Zahl nach dem + in pubspec.yaml)."
  # shellcheck disable=SC2046
  flutter_cmd build appbundle --release $(config_args)
  echo "  AAB: app/build/app/outputs/bundle/release/app-release.aab"
}

# --- Release über Codemagic (codemagic.yaml) --------------------------------
CM_ENV_FILE="$APP/.secrets/codemagic.env"
CM_API="${CM_API_URL:-https://codemagic.io}"
CM_POLL_SECONDS="${CM_POLL_SECONDS:-30}"

cm_load_env() {
  [[ -f "$CM_ENV_FILE" ]] || fail "app/.secrets/codemagic.env fehlt – Codemagic-API-Token einrichten (app/docs/SETUP.md, „Release über Codemagic“)"
  # shellcheck source=/dev/null
  source "$CM_ENV_FILE"
  [[ -n "${CM_API_TOKEN:-}" ]] || fail "CM_API_TOKEN fehlt in app/.secrets/codemagic.env (app/docs/SETUP.md, „Release über Codemagic“)"
  [[ -n "${CM_APP_ID:-}" ]] || fail "CM_APP_ID fehlt in app/.secrets/codemagic.env (app/docs/SETUP.md, „Release über Codemagic“)"
  command -v curl >/dev/null 2>&1 || fail "curl nicht gefunden"
  command -v python3 >/dev/null 2>&1 || fail "python3 nicht gefunden"
}

# Nur der gepushte Stand von main wird gebaut.
cm_check_git() {
  local branch dirty head remote
  branch="$(git -C "$ROOT" rev-parse --abbrev-ref HEAD)"
  [[ "$branch" == main ]] || fail "Ausgecheckt ist '$branch' – Releases werden nur von main gebaut (git switch main)"
  dirty="$(git -C "$ROOT" status --porcelain -- app codemagic.yaml)"
  if [[ -n "$dirty" ]]; then
    printf '%s\n' "$dirty" | head -10 >&2
    fail "Uncommittete Änderungen an der App – erst committen und pushen"
  fi
  info "Abgleich mit origin/main"
  git -C "$ROOT" fetch -q origin main || fail "git fetch origin main fehlgeschlagen"
  head="$(git -C "$ROOT" rev-parse HEAD)"
  remote="$(git -C "$ROOT" rev-parse origin/main)"
  if [[ "$head" != "$remote" ]]; then
    if git -C "$ROOT" merge-base --is-ancestor "$remote" "$head"; then
      fail "main enthält Commits, die auf origin/main fehlen – erst pushen (git push)"
    elif git -C "$ROOT" merge-base --is-ancestor "$head" "$remote"; then
      fail "origin/main ist weiter als main – erst aktualisieren (git pull)"
    else
      fail "main und origin/main sind auseinandergelaufen – erst zusammenführen und pushen"
    fi
  fi
  echo "  Stand: $(git -C "$ROOT" log -1 --format='%h %s')"
}

# cm_api <METHODE> <Pfad> [JSON-Body] → Antwort auf stdout; Exit ≠ 0 bei HTTP-Fehler.
cm_api() {
  local method="$1" path="$2" body="${3:-}" out code
  out="$(mktemp)"
  local args=(-sS -o "$out" -w '%{http_code}' -X "$method" -H "x-auth-token: $CM_API_TOKEN"
              -H 'Accept: application/json' --max-time 30)
  [[ -z "$body" ]] || args+=(-H 'Content-Type: application/json' --data "$body")
  code="$(curl "${args[@]}" "$CM_API$path")" || { rm -f "$out"; return 1; }
  if [[ "$code" != 2?? ]]; then
    printf 'HTTP %s: %s\n' "$code" "$(head -c 300 "$out")" >&2
    rm -f "$out"
    return 1
  fi
  cat "$out"; rm -f "$out"
}

# Liest ein Feld (Punkt-Pfad, z. B. data.id) aus JSON auf stdin.
json_field() {
  python3 -c '
import json, sys
try:
    v = json.load(sys.stdin)
except ValueError:
    v = None  # leere/ungültige Antwort → leerer Wert
for k in sys.argv[1].split("."):
    v = v.get(k) if isinstance(v, dict) else None
print("" if v is None else v)
' "$1"
}

# Freiminuten des laufenden Monats. Codemagic bietet dafür keinen API-Endpunkt;
# geschätzt wird aus der Build-Liste des Kontos (alle Apps): Dauer started_at →
# finished_at, je Build auf volle Minuten aufgerundet. Die Freiminuten gelten nur
# für macOS M2 und werden am 1. jedes Monats zurückgesetzt. Maßgeblich bleibt
# die Abrechnung in der Codemagic-Oberfläche.
CM_FREE_MINUTES="${CM_FREE_MINUTES:-250}"

cmd_check_credits() {
  cm_load_env
  local team cursor="" n=0 resp
  info "Codemagic-Builds des laufenden Monats abrufen"
  team="$(cm_api GET "/api/v3/apps/$CM_APP_ID" | json_field data.team_id)" \
    || fail "App konnte nicht abgefragt werden (CM_APP_ID/CM_API_TOKEN prüfen)"
  [[ -n "$team" ]] || fail "Antwort ohne team_id"
  CM_PAGES="$(mktemp)"
  trap 'rm -f "$CM_PAGES"' EXIT
  while :; do
    resp="$(cm_api GET "/api/v3/teams/$team/builds?page_size=100${cursor:+&cursor=$(python3 -c 'import sys,urllib.parse;print(urllib.parse.quote(sys.argv[1]))' "$cursor")}")" \
      || fail "Build-Liste konnte nicht abgefragt werden"
    printf '%s\n' "$resp" >> "$CM_PAGES"
    n=$((n + 1))
    # Weiter nur, solange es eine nächste Seite gibt und diese Seite noch im Monat liegt.
    cursor="$(printf '%s' "$resp" | python3 -c '
import json, sys
from datetime import datetime, timezone
d = json.load(sys.stdin)
start = datetime.now(timezone.utc).strftime("%Y-%m-01")
items = d.get("data") or []
older = any((b.get("created_at") or "")[:10] < start for b in items)
print("" if older or not items else (d.get("cursor") or ""))
')"
    [[ -n "$cursor" && $n -lt 50 ]] || break
  done
  python3 - "$CM_PAGES" "$CM_FREE_MINUTES" <<'PY'
import json, math, sys
from datetime import datetime, timezone

def ts(s):
    return datetime.fromisoformat(s.replace("Z", "+00:00")) if s else None

now = datetime.now(timezone.utc)
start = now.replace(day=1, hour=0, minute=0, second=0, microsecond=0)
free = int(sys.argv[2])
seen, per_type, counts, running = set(), {}, {}, 0
with open(sys.argv[1]) as f:
    for line in f:
        for b in json.loads(line).get("data") or []:
            if b["id"] in seen:
                continue
            seen.add(b["id"])
            s, e = ts(b.get("started_at")), ts(b.get("finished_at"))
            if not s or s < start:
                continue  # nie gestartet (z. B. abgebrochen in der Warteschlange) oder Vormonat
            if not e:
                running += 1
                e = now
            kind = b.get("instance_type") or "unbekannt"
            per_type[kind] = per_type.get(kind, 0) + math.ceil((e - s).total_seconds() / 60)
            counts[kind] = counts.get(kind, 0) + 1

used = per_type.get("mac_mini_m2", 0)
left = max(free - used, 0)
print(f"  Monat:          {start:%m/%Y} (Zurücksetzung am 1., UTC)")
print(f"  macOS M2:       {used} von {free} Freiminuten verbraucht ({counts.get('mac_mini_m2', 0)} Builds)")
print(f"  Verbleibend:    {left} Minuten")
if used > free:
    print(f"  WARNUNG: {used - free} Minuten über dem Freikontingent – werden berechnet")
for kind, mins in sorted(per_type.items()):
    if kind != "mac_mini_m2":
        print(f"  {kind}: {mins} Minuten ({counts[kind]} Builds, ohne Freiminuten)")
if running:
    print(f"  Hinweis: {running} Build(s) laufen noch, bis jetzt mitgezählt")
print("  Schätzung aus der Build-Liste; maßgeblich ist die Abrechnung in Codemagic.")
PY
}

cmd_release() {
  local target="${1:-}" workflows=()
  case "$target" in
    ios) workflows=(ios-release) ;;
    android) workflows=(android-release) ;;
    all) workflows=(ios-release android-release) ;;
    *) usage; fail "Plattform angeben: ./do release ios|android|all (nicht '${target:-}')" ;;
  esac
  (( $# <= 1 )) || { usage; fail "Zu viele Argumente für release"; }
  cm_load_env
  cm_check_git

  local ids=() wf resp id
  for wf in "${workflows[@]}"; do
    info "Starte $wf"
    resp="$(cm_api POST "/api/v3/apps/$CM_APP_ID/builds" "{\"workflow_id\": \"$wf\", \"branch\": \"main\"}")" \
      || fail "Start von $wf fehlgeschlagen${ids[*]:+ (bereits gestartet: ${ids[*]})}"
    id="$(printf '%s' "$resp" | json_field data.id)"
    [[ -n "$id" ]] || fail "Codemagic hat für $wf keine Build-ID geliefert"
    ids+=("$id")
    echo "  $wf: https://codemagic.io/app/$CM_APP_ID/build/$id"
  done

  info "Verfolge Status (alle ${CM_POLL_SECONDS}s; Strg+C beendet nur die Anzeige, nicht die Builds)"
  local n=${#ids[@]} i status errors last=() result=() reason=() done_count=0
  for ((i = 0; i < n; i++)); do last[i]=""; result[i]=""; reason[i]=""; done
  errors=0
  while (( done_count < n )); do
    for ((i = 0; i < n; i++)); do
      [[ -z "${result[i]}" ]] || continue
      if ! resp="$(cm_api GET "/api/v3/builds/${ids[i]}" 2>&1)"; then
        (( ++errors <= 10 )) || fail "Status von Codemagic wiederholt nicht abrufbar: $resp"
        continue
      fi
      status="$(printf '%s' "$resp" | json_field data.status)"
      if [[ -z "$status" ]]; then
        (( ++errors <= 10 )) || fail "Codemagic liefert wiederholt keinen Status für ${workflows[i]}"
        continue
      fi
      errors=0
      if [[ "$status" != "${last[i]}" ]]; then
        printf '  %s  %-16s %s\n' "$(date +%H:%M:%S)" "${workflows[i]}" "$status"
        last[i]="$status"
      fi
      case "$status" in
        finished)
          done_count=$((done_count + 1))
          # Ohne Artefakte überspringt Codemagic das Hochladen still – dann kein Erfolg melden.
          if [[ "$(printf '%s' "$resp" | json_field data.artifacts | tr -d '[] ')" ]]; then
            result[i]=ok
          else
            result[i]="ohne Artefakte"
            reason[i]="Build fertig, aber keine Artefakte gefunden – nichts hochgeladen (artifacts-Pfade in codemagic.yaml prüfen)"
          fi ;;
        failed|canceled|timeout|skipped)
          result[i]="$status"; done_count=$((done_count + 1))
          reason[i]="$(printf '%s' "$resp" | json_field data.failure_message)" ;;
      esac
    done
    (( done_count < n )) && sleep "$CM_POLL_SECONDS"
  done

  local failed=0
  for ((i = 0; i < n; i++)); do
    local link="https://codemagic.io/app/$CM_APP_ID/build/${ids[i]}"
    if [[ "${result[i]}" == ok ]]; then
      printf '  \033[1;32m✔\033[0m %s erfolgreich  %s\n' "${workflows[i]}" "$link"
    else
      printf '  \033[1;31m✖\033[0m %s: %s  %s\n' "${workflows[i]}" "${result[i]}" "$link"; failed=1
      [[ -z "${reason[i]}" ]] || printf '    %s\n' "${reason[i]}"
    fi
  done
  (( failed == 0 )) || fail "Mindestens ein Release-Build war nicht erfolgreich"
  info "Fertig – Builds in TestFlight bzw. Play „Interner Test“ (Verarbeitung im Store kann dauern)"
}

# --- Website (website/, Astro) ---------------------------------------------
WEB_NODE_MIN="22.23.4"
WEB_LOCAL_NAME="${RW_WEB_NAME:-rw-web}"
WEB_LOCAL_PORT="${RW_WEB_PORT:-8090}"
WEB_ENV="$WEB/deploy.env"

web_node() {
  local node
  node="$(command -v node 2>/dev/null || true)"
  [[ -n "$node" && "$node" != /mnt/* ]] || fail "Node.js ≥ $WEB_NODE_MIN fehlt (z. B. nvm install 22, siehe website/.nvmrc)"
  node -e '
    const [a, b] = [process.versions.node, process.argv[1]].map((v) => v.split(".").map(Number));
    const ok = a[0] - b[0] || a[1] - b[1] || a[2] - b[2];
    process.exit(ok >= 0 ? 0 : 1);
  ' "$WEB_NODE_MIN" || fail "Node.js $(node --version) ist zu alt, benötigt ≥ $WEB_NODE_MIN (website/.nvmrc)"
}

# Installiert npm-Abhängigkeiten, wenn sie fehlen oder die Lock-Datei neuer ist.
web_deps() {
  web_node
  local marker="$WEB/node_modules/.package-lock.json"
  if [[ ! -f "$marker" || "$WEB/package-lock.json" -nt "$marker" ]]; then
    info "npm ci (website)"
    (cd "$WEB" && npm ci --no-audit --no-fund)
  fi
}

web_npm() { (cd "$WEB" && npm run --silent "$@"); }

web_build() {
  web_deps
  info "Website bauen"
  web_npm build
  echo "  Ausgabe: website/dist/"
}

web_test() {
  web_build
  info "Website-Tests"
  web_npm test || fail "Website-Tests fehlgeschlagen"
  printf '\033[1;32m✔ Website-Tests bestanden\033[0m\n'
}

web_dev() {
  web_deps
  info "Entwicklungsserver – Sprachen unter /de/, /en/, /fr/ … (Domains gibt es nur nach dem Deployment)"
  web_npm dev -- "$@"
}

web_deploy_local() {
  command -v docker >/dev/null 2>&1 || fail "docker nicht gefunden"
  web_test
  info "Docker-Image $WEB_LOCAL_NAME:local bauen"
  docker build -q -t "$WEB_LOCAL_NAME:local" -f "$WEB/docker/Dockerfile" "$WEB/dist" >/dev/null
  info "Container $WEB_LOCAL_NAME starten"
  docker rm -f "$WEB_LOCAL_NAME" >/dev/null 2>&1 || true
  docker run -d --name "$WEB_LOCAL_NAME" -p "$WEB_LOCAL_PORT:80" "$WEB_LOCAL_NAME:local" >/dev/null
  local url="http://localhost:$WEB_LOCAL_PORT" i
  for i in $(seq 1 20); do
    curl -fsS -o /dev/null "$url/" 2>/dev/null && break
    sleep 0.5
  done
  info "Weiterleitungen und Statuscodes prüfen"
  if ! (cd "$WEB" && node scripts/smoke.mjs --local "$url"); then
    docker logs --tail 20 "$WEB_LOCAL_NAME" >&2 || true
    fail "Smoke-Tests gegen $url fehlgeschlagen"
  fi
  info "Läuft: $url  (Englisch; Deutsch unter $url/de/, andere Sprachen unter $url/<sprache>/)"
  echo "  Logs: docker logs -f $WEB_LOCAL_NAME   Stopp: docker rm -f $WEB_LOCAL_NAME"
}

web_load_env() {
  [[ -f "$WEB_ENV" ]] || fail "website/deploy.env fehlt – 'cp website/deploy.env.example website/deploy.env' und Werte eintragen"
  # shellcheck source=/dev/null
  source "$WEB_ENV"
  : "${DEPLOY_HOST:?DEPLOY_HOST in website/deploy.env setzen}"
  : "${DEPLOY_USER:?DEPLOY_USER in website/deploy.env setzen}"
  : "${DEPLOY_PATH:?DEPLOY_PATH in website/deploy.env setzen}"
  DEPLOY_PORT="${DEPLOY_PORT:-22}"
  DEPLOY_PATH="${DEPLOY_PATH%/}"
  # rsync --delete räumt das Zielverzeichnis auf: nur einen eigenen Unterordner zulassen.
  case "$DEPLOY_PATH" in
    ""|"/"|"."|".."|"~"|*..*) fail "DEPLOY_PATH '$DEPLOY_PATH' ist kein eigener Website-Ordner" ;;
  esac
  [[ "$(basename "$DEPLOY_PATH")" != grusszauber ]] || fail "DEPLOY_PATH zeigt auf den wishspark-Ordner"
  SSH_CMD=(ssh -p "$DEPLOY_PORT")
  if [[ -n "${DEPLOY_SSH_KEY:-}" ]]; then
    local key="${DEPLOY_SSH_KEY/#\~/$HOME}"
    [[ -f "$key" ]] || fail "SSH-Schlüssel $key nicht gefunden"
    SSH_CMD+=(-i "$key" -o IdentitiesOnly=yes)
  fi
  REMOTE="$DEPLOY_USER@$DEPLOY_HOST"
}

web_deploy_prod() {
  local dry_run=()
  case "${1:-}" in
    "") ;;
    --dry-run|-n) dry_run=(--dry-run) ;;
    *) fail "Unbekannte Option '$1' für web deploy prod (erlaubt: --dry-run)" ;;
  esac
  web_load_env
  command -v rsync >/dev/null 2>&1 || fail "rsync nicht gefunden"
  web_test
  info "Übertragung nach $REMOTE:$DEPLOY_PATH/${dry_run:+ (Probelauf)}"
  rsync -az --delete --itemize-changes "${dry_run[@]}" \
    -e "$(printf '%q ' "${SSH_CMD[@]}")" \
    --chmod=D755,F644 \
    "$WEB/dist/" "$REMOTE:$DEPLOY_PATH/"
  if (( ${#dry_run[@]} )); then
    info "Probelauf beendet – nichts übertragen"
    return
  fi
  info "Startseiten abrufen"
  local u status=0 code
  for u in https://revenuewatch.smartdeer.de/ https://revenuewatch.smartdeer.org/; do
    code="$(curl -s -o /dev/null -w '%{http_code}' --max-time 20 "$u" || true)"
    if [[ "$code" == 200 ]]; then
      printf '  \033[1;32m✔\033[0m %s → %s\n' "$u" "$code"
    else
      printf '  \033[1;31m✖\033[0m %s → %s\n' "$u" "${code:-keine Antwort}"; status=1
    fi
  done
  (( status == 0 )) || fail "Mindestens eine Startseite antwortet nicht mit 200 (Subdomain, SSL und DEPLOY_PATH prüfen)"
  info "Fertig"
}

cmd_web() {
  local sub="${1:-}"; shift || true
  case "$sub" in
    dev) web_dev "$@" ;;
    test) web_test ;;
    build) web_build ;;
    deploy)
      case "${1:-}" in
        local) shift; web_deploy_local ;;
        prod) shift; web_deploy_prod "$@" ;;
        *) usage; fail "Ziel angeben: ./do web deploy local | ./do web deploy prod [--dry-run]" ;;
      esac ;;
    *) usage; fail "Unbekannter Web-Befehl: ${sub:-(keiner)}" ;;
  esac
}

usage() { sed -n '2,39p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; }

cmd="${1:-}"; shift || true
case "$cmd" in
  test) cmd_test "$@" ;;
  install) cmd_install "$@" ;;
  run) cmd_run "$@" ;;
  emulator) cmd_emulator "$@" ;;
  build) cmd_build "$@" ;;
  bundle) cmd_bundle "$@" ;;
  release) cmd_release "$@" ;;
  check-credits) cmd_check_credits "$@" ;;
  web) cmd_web "$@" ;;
  ""|-h|--help|help) usage ;;
  *) usage; fail "Unbekannter Befehl: $cmd" ;;
esac
