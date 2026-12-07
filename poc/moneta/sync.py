#!/usr/bin/env python3
"""Read-only bounded candidate sync. --full explicitly scans every customer.

Private checkpoint resumes ONLY the same live run with --resume. A normal invocation
always starts a new customer enumeration. No stale bootstrap transactions are published.
"""

from __future__ import annotations
import argparse
import concurrent.futures
import datetime as dt
import fcntl
import json
import os
from pathlib import Path
import sys
import threading
import time
from urllib.parse import quote, urlsplit
import requests
from . import transactions as tx

from .config import load_environment
from .providers.revenuecat import RevenueCatClient

BOOTSTRAP = None
API = "https://api.revenuecat.com/v2"


def safe_path(value, project):
    """Never pass bearer credentials outside the API or another project."""
    u = urlsplit(value)
    if u.scheme or u.netloc:
        if u.scheme != "https" or u.netloc != "api.revenuecat.com":
            raise ValueError("Unsafe pagination origin")
    if u.fragment or u.username or u.password:
        raise ValueError("Unsafe pagination URL")
    path = u.path
    if path.startswith("/v2/"):
        path = path[3:]
    prefix = "/projects/" + project + "/"
    if not path.startswith(prefix) or ".." in path or "\\" in path:
        raise ValueError("Unsafe pagination path")
    return path + ("?" + u.query if u.query else "")


class Reader:
    def __init__(self, client, max_calls=1500):
        self.client = client
        self.max_calls = max_calls
        self.calls = 0
        self.lock = threading.Lock()
        self.next_request = 0

    def get(self, path):
        path = safe_path(path, self.client.project_id)
        for attempt in range(4):
            with self.lock:
                if self.calls >= self.max_calls:
                    raise RuntimeError("API call budget reached")
                self.calls += 1
                delay = max(0, self.next_request - time.monotonic())
                self.next_request = max(time.monotonic(), self.next_request) + 0.18
            if delay:
                time.sleep(delay)
            # Requests never follows redirects, which could forward the bearer token.
            response = requests.get(
                API + path,
                headers={
                    "Authorization": "Bearer " + self.client.api_key,
                    "Accept": "application/json",
                },
                timeout=45,
                allow_redirects=False,
            )
            if response.status_code in (429, 500, 502, 503, 504) and attempt < 3:
                try:
                    delay = min(
                        60,
                        max(1, float(response.headers.get("Retry-After", 2**attempt))),
                    )
                except ValueError:
                    delay = 2**attempt
                response.close()
                time.sleep(delay)
                continue
            if response.status_code != 200:
                code = response.status_code
                response.close()
                raise RuntimeError("API HTTP " + str(code))
            try:
                return response.json()
            finally:
                response.close()
        raise RuntimeError("API retries exhausted")

    def pages(self, path):
        seen, items = set(), []
        while path:
            path = safe_path(path, self.client.project_id)
            if path in seen:
                raise RuntimeError("Pagination loop")
            seen.add(path)
            data = self.get(path)
            items.extend(data.get("items", []))
            path = data.get("next_page")
        return items


def bootstrap_candidates():
    candidates = set()
    bootstrap = os.getenv("MONETA_BOOTSTRAP_DIR")
    path = Path(bootstrap).expanduser() / "subscriptions.jsonl" if bootstrap else None
    if path is not None and path.exists():
        with path.open() as stream:
            for line in stream:
                row = json.loads(line)
                if row.get("items"):
                    candidates.add(row["customer_id"])
    # Preserve discovered payers from previous quick runs, not old monetary data.
    candidates.update(tx.read_json(tx.index_root() / "known_payers.json", []))
    return candidates


def run(args):
    tx.index_root().mkdir(parents=True, exist_ok=True, mode=0o700)
    tx.index_root().chmod(0o700)
    lockfd = os.open(tx.index_root() / "sync.lock", os.O_CREAT | os.O_RDWR, 0o600)
    lock = os.fdopen(lockfd, "w")
    try:
        fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
    except BlockingIOError:
        print("Sync already running", flush=True)
        return 2
    load_environment()
    if not os.getenv("REVENUECAT_API_KEY"):
        lock.close()
        print("REVENUECAT_API_KEY is required", file=sys.stderr)
        return 2
    client = RevenueCatClient(
        os.environ["REVENUECAT_API_KEY"], os.environ.get("REVENUECAT_PROJECT_ID")
    )
    if not client.project_id:
        client.discover_project()
    reader = Reader(client, args.max_calls if not args.full else 1000000)
    checkpoint = (
        tx.read_json(tx.index_root() / "checkpoint.json", {}) if args.resume else {}
    )
    if checkpoint.get("finished") or checkpoint.get("mode") != (
        "full" if args.full else "quick"
    ):
        checkpoint = {}
    if not checkpoint:
        checkpoint = {
            "started_at": tx.now_iso(),
            "mode": "full" if args.full else "quick",
            "customers": [],
            "next_page": client.project_path("/customers?limit=100"),
            "done": {},
            "failed": 0,
            "listing_complete": False,
        }
    status = {
        "started_at": checkpoint["started_at"],
        "status": "syncing",
        "mode": checkpoint["mode"],
        "errors": 0,
    }

    def persist():
        status.update(
            api_calls=reader.calls,
            errors=checkpoint["failed"],
            customer_listing_complete=checkpoint["listing_complete"],
            candidates=len(checkpoint.get("candidates", [])),
        )
        tx.private_write(tx.index_root() / "checkpoint.json", checkpoint)
        tx.private_write(tx.index_root() / "status.json", status)

    persist()
    try:
        seen = set()
        while checkpoint["next_page"]:
            path = safe_path(checkpoint["next_page"], client.project_id)
            if path in seen:
                raise RuntimeError("Customer pagination loop")
            seen.add(path)
            page = reader.get(path)
            for c in page.get("items", []):
                ent = c.get("active_entitlements") or {}
                active = bool(ent.get("items")) if isinstance(ent, dict) else bool(ent)
                checkpoint["customers"].append(
                    {
                        "id": c["id"],
                        "first_seen_at": c.get("first_seen_at"),
                        "active": active,
                    }
                )
            checkpoint["next_page"] = page.get("next_page")
            persist()
            if (
                len(checkpoint["customers"]) >= args.max_customers
                and checkpoint["next_page"]
                and not args.full
            ):
                break
        checkpoint["listing_complete"] = not bool(checkpoint["next_page"])
        old = bootstrap_candidates()
        cutoff = checkpoint.setdefault(
            "cutoff",
            args.since
            or tx.read_json(tx.index_root() / "index.json", {}).get("updated_at")
            or "",
        )
        customers = {c["id"]: c for c in checkpoint["customers"]}
        known = sorted(old)
        active = sorted(
            cid for cid, c in customers.items() if c["active"] and cid not in old
        )
        new = sorted(
            (
                cid
                for cid, c in customers.items()
                if (tx.iso(c.get("first_seen_at")) or "") >= cutoff
                and cid not in old
                and cid not in active
            ),
            key=lambda cid: tx.iso(customers[cid].get("first_seen_at")) or "",
            reverse=True,
        )
        candidate_ids = list(customers) if args.full else known + active + new
        checkpoint["candidates"] = list(dict.fromkeys(candidate_ids))
        persist()
        print(
            json.dumps(
                {
                    "stage": "customers",
                    "customers": len(customers),
                    "candidates": len(checkpoint["candidates"]),
                    "api_calls": reader.calls,
                }
            ),
            flush=True,
        )

        def worker(cid):
            prefix = client.project_path("/customers/" + quote(cid, safe=""))
            subscriptions = reader.pages(
                prefix + "/subscriptions?environment=production&limit=100"
            )
            subscriptions = [
                s
                for s in subscriptions
                if s.get("environment") == "production"
                and s.get("store") in ("app_store", "play_store")
                and s.get("ownership") != "family_shared"
            ]
            if not subscriptions:
                return {"items": [], "payer": False}
            events = reader.pages(prefix + "/events?environment=production&limit=100")
            rows = []
            stamp = tx.now_iso()
            for subscription in subscriptions:
                transactions = reader.pages(
                    client.project_path(
                        "/subscriptions/"
                        + quote(subscription["id"], safe="")
                        + "/transactions?limit=100&sort=purchased_at&direction=desc"
                    )
                )
                for transaction in transactions:
                    row = tx.normalize_transaction(
                        transaction, subscription, events, cid, stamp
                    )
                    if row:
                        rows.append(row)
            return {"items": rows, "payer": bool(rows)}

        checkpoint["failed"] = 0  # Missing customers are retried on resume.
        pending = [
            cid for cid in checkpoint["candidates"] if cid not in checkpoint["done"]
        ]
        # Batches prevent queuing tens of thousands of requests after the budget runs out.
        with concurrent.futures.ThreadPoolExecutor(max_workers=5) as pool:
            for offset in range(0, len(pending), 25):
                batch = pending[offset : offset + 25]
                futures = {pool.submit(worker, cid): cid for cid in batch}
                for future in concurrent.futures.as_completed(futures):
                    cid = futures[future]
                    try:
                        checkpoint["done"][cid] = future.result()
                    except Exception:
                        # Provider errors can contain customer IDs; do not log exception bodies.
                        checkpoint["failed"] += 1
                    persist()
                print(
                    json.dumps(
                        {
                            "stage": "indexing",
                            "indexed_customers": len(checkpoint["done"]),
                            "candidates": len(checkpoint["candidates"]),
                            "api_calls": reader.calls,
                            "errors": checkpoint["failed"],
                        }
                    ),
                    flush=True,
                )
                if reader.calls >= reader.max_calls:
                    break
        items = tx.dedupe(
            [row for result in checkpoint["done"].values() for row in result["items"]]
        )
        stamp = tx.now_iso()
        unfinished = len(checkpoint["done"]) < len(checkpoint["candidates"])
        completed_full = (
            args.full
            and checkpoint["listing_complete"]
            and not unfinished
            and not checkpoint["failed"]
        )
        # Never replace the published full index with an interrupted full scan.
        if not args.full or completed_full:
            if not args.full:
                previous = tx.read_json(tx.index_root() / "index.json", {}).get(
                    "items", []
                )
                items = tx.dedupe(previous + items)
            tx.private_write(
                tx.index_root() / "index.json",
                {
                    "updated_at": stamp,
                    "items": items,
                    "indexed_customers": len(checkpoint["done"]),
                    "known_customers": len(customers),
                    "started_at": checkpoint["started_at"],
                    "coverage_complete": completed_full,
                },
            )
        old.update(cid for cid, result in checkpoint["done"].items() if result["payer"])
        tx.private_write(tx.index_root() / "known_payers.json", sorted(old))
        unfinished = len(checkpoint["done"]) < len(checkpoint["candidates"])
        status["status"] = (
            "partial"
            if checkpoint["failed"] or unfinished or not checkpoint["listing_complete"]
            else "ready"
        )
        status["finished_at"] = stamp
        checkpoint["finished"] = (
            not unfinished
            and checkpoint["listing_complete"]
            and not checkpoint["failed"]
        )
        persist()
        print(
            json.dumps(
                {
                    "status": status["status"],
                    "transactions": len(items),
                    "updated_at": stamp,
                    "coverage_complete": completed_full,
                    "indexed_customers": len(checkpoint["done"]),
                    "known_customers": len(customers),
                    "api_calls": reader.calls,
                    "errors": checkpoint["failed"],
                }
            ),
            flush=True,
        )
        return 0 if status["status"] == "ready" else 1
    except Exception:
        checkpoint["failed"] += 1
        status.update(status="partial", finished_at=tx.now_iso())
        persist()
        print(
            json.dumps(
                {
                    "status": "partial",
                    "errors": checkpoint["failed"],
                    "api_calls": reader.calls,
                }
            ),
            flush=True,
        )
        return 1
    finally:
        lock.close()


def main():
    p = argparse.ArgumentParser(description=__doc__)
    mode = p.add_mutually_exclusive_group()
    mode.add_argument("--quick", action="store_true")
    mode.add_argument("--full", action="store_true")
    p.add_argument(
        "--since",
        type=lambda value: dt.datetime.combine(
            dt.date.fromisoformat(value), dt.time(), dt.timezone.utc
        ).isoformat(),
        help="Quick discovery cutoff YYYY-MM-DD; default last published index, or all customers",
    )
    p.add_argument("--resume", action="store_true")
    p.add_argument("--max-calls", type=int, default=1500)
    p.add_argument("--max-customers", type=int, default=50000)
    args = p.parse_args()
    if args.max_calls < 1 or args.max_customers < 1:
        p.error("budgets must be positive")
    return run(args)


if __name__ == "__main__":
    raise SystemExit(main())
