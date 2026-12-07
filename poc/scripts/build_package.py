#!/usr/bin/env python3
"""Build and verify a source-only RevenueWatch archive from an explicit allowlist."""

from __future__ import annotations
import argparse
import datetime as dt
import hashlib
import json
from pathlib import Path
import re
import sys
import zipfile

ROOT = Path(__file__).resolve().parents[1]
PREFIX = "revenuewatch-poc/"
TOP_FILES = {
    "app.py",
    "analytics.py",
    "admob_analytics.py",
    "transactions.py",
    "net_model.py",
    "sync_transactions.py",
    "README.md",
    "SPEC.md",
    "CHANGELOG.md",
    "requirements.txt",
    "pyproject.toml",
    ".env.example",
    ".gitignore",
}
EXCLUDED_PARTS = {
    "__pycache__",
    ".git",
    ".venv",
    "node_modules",
    "design-archive",
    "dist",
}


def payload_files():
    found = []
    for path in ROOT.rglob("*"):
        rel = path.relative_to(ROOT)
        if any(part in EXCLUDED_PARTS for part in rel.parts):
            continue
        if path.is_symlink():
            raise ValueError("Symlink forbidden in release: " + str(rel))
        if not path.is_file():
            continue
        top = rel.parts[0]
        allowed = str(rel) in TOP_FILES
        if top == "moneta":
            allowed = path.suffix in {
                ".py",
                ".html",
                ".css",
                ".js",
                ".svg",
                ".md",
                ".json",
                ".csv",
            }
        elif top == "tests":
            allowed = path.suffix in {".py", ".js", ".mjs", ".json"}
        elif top == "static":
            allowed = (
                path.suffix in {".js", ".mjs", ".css", ".svg", ".html", ".md"}
                or path.name == "package.json"
            ) and path.name != "admob-charts.js"
        if rel.parts[:3] == ("static", "branding", "revenuewatch"):
            allowed = path.suffix in {".svg", ".png", ".html", ".json", ".md", ".zip"}
        if top == "docs":
            allowed = path.suffix in {".md", ".yaml", ".yml", ".json"}
        elif top == "data":
            allowed = str(rel) in {"data/admob_monthly.csv", "data/PROVENANCE.json"}
        elif top == "scripts":
            allowed = str(rel) in {"scripts/build_package.py", "scripts/verify_release.py", "scripts/design_revenuewatch_logos.py"}
        if allowed:
            found.append(path)
    return sorted(found, key=lambda p: str(p.relative_to(ROOT)))


def inspect_payload(path):
    data = path.read_bytes()
    # Never print a matched secret. Runtime files are excluded before inspection.
    if re.search(rb"\bsk_[A-Za-z0-9]{20,}\b", data):
        raise ValueError("Possible private token in " + str(path.relative_to(ROOT)))
    return data


def verify_archive(path):
    with zipfile.ZipFile(path) as archive:
        bad = archive.testzip()
        if bad:
            raise ValueError("ZIP CRC failure: " + bad)
        names = archive.namelist()
        if len(names) != len(set(names)):
            raise ValueError("Duplicate ZIP member")
        manifest = json.loads(archive.read(PREFIX + "MANIFEST.json"))
        if manifest.get("product") != "RevenueWatch":
            raise ValueError("Release product branding mismatch")
        listed = {PREFIX + item["path"] for item in manifest["files"]}
        if set(names) != listed | {PREFIX + "MANIFEST.json"}:
            raise ValueError("Manifest membership mismatch")
        for item in manifest["files"]:
            member = PREFIX + item["path"]
            if ".." in Path(item["path"]).parts or Path(item["path"]).is_absolute():
                raise ValueError("Unsafe archive path")
            content = archive.read(member)
            if (
                len(content) != item["bytes"]
                or hashlib.sha256(content).hexdigest() != item["sha256"]
            ):
                raise ValueError("Manifest digest mismatch: " + member)
    return len(manifest["files"])


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=ROOT / "dist" / "revenuewatch-poc.zip")
    parser.add_argument("--verify", type=Path, help="Only verify an existing archive")
    args = parser.parse_args()
    if args.verify:
        print(
            json.dumps(
                {
                    "verified": str(args.verify),
                    "payload_files": verify_archive(args.verify),
                }
            )
        )
        return 0
    files = payload_files()
    required = [
        "app.py",
        "README.md",
        "SPEC.md",
        "requirements.txt",
        "static/index.html",
        "static/app.js",
        "docs/VERIFICATION.md",
    ]
    relative = {str(p.relative_to(ROOT)) for p in files}
    missing = set(required) - relative
    if missing:
        raise ValueError("Required payload missing: " + ", ".join(sorted(missing)))
    manifest = {
        "product": "RevenueWatch",
        "kind": "refactored source PoC",
        "created_at": dt.datetime.now(dt.timezone.utc).isoformat(),
        "private_runtime_data_included": False,
        "files": [],
    }
    args.output.parent.mkdir(parents=True, exist_ok=True)
    temporary = args.output.with_suffix(".zip.tmp")
    with zipfile.ZipFile(
        temporary, "w", zipfile.ZIP_DEFLATED, compresslevel=9
    ) as archive:
        for path in files:
            data = inspect_payload(path)
            rel = path.relative_to(ROOT).as_posix()
            archive.writestr(PREFIX + rel, data)
            manifest["files"].append(
                {
                    "path": rel,
                    "bytes": len(data),
                    "sha256": hashlib.sha256(data).hexdigest(),
                }
            )
        archive.writestr(
            PREFIX + "MANIFEST.json",
            json.dumps(manifest, ensure_ascii=False, indent=2) + "\n",
        )
    count = verify_archive(temporary)
    temporary.replace(args.output)
    digest = hashlib.sha256(args.output.read_bytes()).hexdigest()
    checksum = args.output.with_suffix(args.output.suffix + ".sha256")
    checksum.write_text(digest + "  " + args.output.name + "\n")
    print(
        json.dumps(
            {
                "archive": str(args.output),
                "payload_files": count,
                "bytes": args.output.stat().st_size,
                "sha256": digest,
                "manifest_verified": True,
                "checksum_file": str(checksum),
            },
            indent=2,
        )
    )
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except (ValueError, OSError, zipfile.BadZipFile) as exc:
        print("Package error: " + str(exc), file=sys.stderr)
        raise SystemExit(1)

