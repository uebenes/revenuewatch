#!/usr/bin/env python3
"""Release-Konfiguration für Codemagic (codemagic.yaml, docs/SETUP.md „Release über Codemagic“).

Aufruf: python3 tool/ci/write_release_config.py android|ios

Liest die Umgebungsvariable APP_CONFIG_JSON (Inhalt der Release-`app.json`), prüft die für einen
Release der Plattform nötigen Schlüssel auf Vorhandensein, Format und Google-Test-IDs und schreibt
- `.secrets/app.json` (für `--dart-define-from-file`, Gradle liest ADMOB_APP_ID_ANDROID),
- bei iOS zusätzlich `ios/Flutter/Local.xcconfig` (GOOGLE_REVERSED_CLIENT_ID, ADMOB_APP_ID).
APP_VERSION wird aus dem Versionsnamen in `pubspec.yaml` gesetzt.

Ausgaben nennen nur Schlüsselnamen, nie Werte. Bei einem Fehler wird nichts geschrieben und das
Skript endet mit Exit-Code 1.
"""

from __future__ import annotations

import json
import os
import re
import sys
from pathlib import Path

APP = Path(__file__).resolve().parents[2]

# Googles Publisher-ID für offizielle Test-App-IDs und Test-Ad-Units.
GOOGLE_TEST_PUBLISHER = "3940256099942544"

CLIENT_ID = re.compile(r"\d+-[a-z0-9]+\.apps\.googleusercontent\.com")
ADMOB_APP_ID = re.compile(r"ca-app-pub-(\d{16})~\d{10}")
ADMOB_UNIT_ID = re.compile(r"ca-app-pub-(\d{16})/\d{10}")
HTTPS_URL = re.compile(r"https://[^\s<>\"]+")

# Schlüssel → (Formatbeschreibung, Prüfregel)
FORMATS: dict[str, tuple[str, re.Pattern[str]]] = {
    "GOOGLE_SERVER_CLIENT_ID": ("<Nummer>-<id>.apps.googleusercontent.com", CLIENT_ID),
    "GOOGLE_IOS_CLIENT_ID": ("<Nummer>-<id>.apps.googleusercontent.com", CLIENT_ID),
    "ADMOB_APP_ID_ANDROID": ("ca-app-pub-<16 Ziffern>~<10 Ziffern>", ADMOB_APP_ID),
    "ADMOB_APP_ID_IOS": ("ca-app-pub-<16 Ziffern>~<10 Ziffern>", ADMOB_APP_ID),
    "ADMOB_BANNER_ANDROID": ("ca-app-pub-<16 Ziffern>/<10 Ziffern>", ADMOB_UNIT_ID),
    "ADMOB_BANNER_IOS": ("ca-app-pub-<16 Ziffern>/<10 Ziffern>", ADMOB_UNIT_ID),
    "RC_SDK_KEY_ANDROID": ("goog_…", re.compile(r"goog_[A-Za-z0-9]+")),
    "RC_SDK_KEY_IOS": ("appl_…", re.compile(r"appl_[A-Za-z0-9]+")),
    "PRIVACY_URL": ("https://…", HTTPS_URL),
    "TERMS_URL": ("https://…", HTTPS_URL),
    "APP_STORE_ID": ("numerische Apple-ID der App", re.compile(r"\d{6,}")),
}

COMMON = ["GOOGLE_SERVER_CLIENT_ID", "PRIVACY_URL", "TERMS_URL"]
REQUIRED = {
    "android": COMMON + ["ADMOB_APP_ID_ANDROID", "ADMOB_BANNER_ANDROID", "RC_SDK_KEY_ANDROID"],
    "ios": COMMON
    + ["GOOGLE_IOS_CLIENT_ID", "ADMOB_APP_ID_IOS", "ADMOB_BANNER_IOS", "RC_SDK_KEY_IOS", "APP_STORE_ID"],
}

# Nur für Testgeräte gedacht; in einem Release verboten.
DEBUG_ONLY = ["UMP_DEBUG_EEA", "UMP_TEST_DEVICE"]


def fail(errors: list[str]) -> None:
    print("✖ Release-Konfiguration unvollständig (APP_CONFIG_JSON, docs/SETUP.md):", file=sys.stderr)
    for e in errors:
        print(f"  - {e}", file=sys.stderr)
    sys.exit(1)


def version_name() -> str:
    text = (APP / "pubspec.yaml").read_text(encoding="utf-8")
    m = re.search(r"^version:\s*([0-9A-Za-z.\-]+)", text, re.MULTILINE)
    if not m:
        fail(["pubspec.yaml: Zeile 'version:' fehlt"])
    return m.group(1)


def validate(config: dict[str, object], platform: str) -> list[str]:
    errors = []
    for key in REQUIRED[platform]:
        value = config.get(key)
        if not isinstance(value, str) or not value.strip():
            errors.append(f"{key}: fehlt oder ist leer")
            continue
        value = value.strip()
        desc, pattern = FORMATS[key]
        m = pattern.fullmatch(value)
        if not m:
            errors.append(f"{key}: ungültiges Format (erwartet {desc})")
        elif key.startswith("ADMOB_") and m.group(1) == GOOGLE_TEST_PUBLISHER:
            errors.append(f"{key}: ist eine Google-Test-ID – Release würde nur Testanzeigen zeigen")
    for key in DEBUG_ONLY:
        value = config.get(key)
        if value not in (None, "", False, "false"):
            errors.append(f"{key}: nur für Testgeräte, in einem Release nicht erlaubt")
    return errors


def main() -> None:
    if len(sys.argv) != 2 or sys.argv[1] not in REQUIRED:
        print("Aufruf: write_release_config.py android|ios", file=sys.stderr)
        sys.exit(2)
    platform = sys.argv[1]

    raw = os.environ.get("APP_CONFIG_JSON", "")
    if not raw.strip():
        fail(["APP_CONFIG_JSON: Variable fehlt (Variablengruppe revenuewatch_release)"])
    try:
        config = json.loads(raw)
    except json.JSONDecodeError as e:
        # Nur die Position melden, keinen Ausschnitt des Inhalts.
        fail([f"APP_CONFIG_JSON: kein gültiges JSON (Zeile {e.lineno}, Spalte {e.colno})"])
    if not isinstance(config, dict):
        fail(["APP_CONFIG_JSON: muss ein JSON-Objekt sein"])

    errors = validate(config, platform)
    if errors:
        fail(errors)

    config = {k: v.strip() if isinstance(v, str) else v for k, v in config.items()}
    config["APP_VERSION"] = version_name()

    old_umask = os.umask(0o077)
    try:
        secrets = APP / ".secrets"
        secrets.mkdir(exist_ok=True)
        (secrets / "app.json").write_text(json.dumps(config, indent=2) + "\n", encoding="utf-8")
        written = [".secrets/app.json"]
        if platform == "ios":
            client = config["GOOGLE_IOS_CLIENT_ID"].removesuffix(".apps.googleusercontent.com")
            xcconfig = (
                "// Erzeugt von tool/ci/write_release_config.py – nicht bearbeiten.\n"
                f"GOOGLE_REVERSED_CLIENT_ID = com.googleusercontent.apps.{client}\n"
                f"ADMOB_APP_ID = {config['ADMOB_APP_ID_IOS']}\n"
            )
            (APP / "ios" / "Flutter" / "Local.xcconfig").write_text(xcconfig, encoding="utf-8")
            written.append("ios/Flutter/Local.xcconfig")
    finally:
        os.umask(old_umask)

    print(f"✔ Release-Konfiguration für {platform} geprüft: {', '.join(REQUIRED[platform])}")
    print(f"  geschrieben: {', '.join(written)}; APP_VERSION aus pubspec.yaml")


if __name__ == "__main__":
    main()
