"""Private, sanitized RevenueCat transaction index; no app imports or network reads."""

from __future__ import annotations
import datetime as dt
import hashlib
import json
import math
import os
from pathlib import Path
from .net_model import current_model, modeled_net

from .config import data_dir

ROOT = data_dir() / "transactions"
_INITIAL_ROOT = ROOT


def index_root():
    if ROOT != _INITIAL_ROOT:
        return ROOT
    return Path(
        os.getenv(
            "MONETA_TRANSACTIONS_DIR",
            str(
                Path(os.getenv("MONETA_DATA_DIR", str(ROOT.parent))).expanduser()
                / ROOT.name
            ),
        )
    ).expanduser()


MESSAGE = (
    "Index bekannter/neuer/aktiver Kunden, nicht vollständiger Projekt-Transaktionsfeed"
)
UTC = dt.timezone.utc


def now_iso():
    return dt.datetime.now(UTC).isoformat()


def private_write(path, data):
    path = Path(path)
    path.parent.mkdir(parents=True, exist_ok=True, mode=0o700)
    path.parent.chmod(0o700)
    temporary = path.with_suffix(path.suffix + ".tmp")
    fd = os.open(temporary, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600)
    with os.fdopen(fd, "w") as stream:
        json.dump(data, stream, ensure_ascii=False, allow_nan=False)
    temporary.chmod(0o600)
    os.replace(temporary, path)


def read_json(path, default):
    try:
        return json.loads(Path(path).read_text())
    except (FileNotFoundError, json.JSONDecodeError, OSError):
        return default


def iso(value):
    if value is None:
        return None
    try:
        if isinstance(value, (int, float)):
            return dt.datetime.fromtimestamp(value / 1000, UTC).isoformat()
        return (
            dt.datetime.fromisoformat(str(value).replace("Z", "+00:00"))
            .astimezone(UTC)
            .isoformat()
        )
    except (ValueError, TypeError, OverflowError, OSError):
        return None


def number(value):
    if isinstance(value, bool):
        return None
    try:
        n = float(value)
        return n if math.isfinite(n) else None
    except (ValueError, TypeError):
        return None


def normalize_transaction(transaction, subscription, events, customer_id, updated_at):
    """Only exact store/transaction event joins. No FX and no inferred renewals."""
    s, t = subscription, transaction
    store = str(s.get("store", "")).lower()
    if s.get("environment") != "production" or store not in ("app_store", "play_store"):
        return None
    if str(s.get("ownership", "")).lower() in ("family_shared", "family_share"):
        return None
    if t.get("environment", "production") != "production":
        return None
    if (
        str(t.get("ownership", "")).lower() in ("family_shared", "family_share")
        or t.get("is_family_share") is True
    ):
        return None
    if str(t.get("store", store)).lower() == "promotional":
        return None
    tid = str(
        t.get("store_transaction_identifier")
        or t.get("transaction_id")
        or t.get("id")
        or ""
    )
    purchased = iso(t.get("purchased_at"))
    if not tid or not purchased:
        return None
    matching = []
    for event in events:
        body = event.get("body") or {}
        event_store = str(body.get("store", store)).lower()
        if (
            str(body.get("transaction_id", "")) == tid
            and event_store == store
            and str(body.get("environment", "production")).lower() == "production"
        ):
            matching.append(event)
    sales = [
        e
        for e in matching
        if e.get("type", "").removeprefix("PURCHASES_")
        in ("INITIAL_PURCHASE", "RENEWAL")
    ]
    sale = max(sales, key=lambda e: e.get("occurred_at") or 0, default=None)
    body = (sale or {}).get("body") or {}
    if any((e.get("body") or {}).get("is_family_share") for e in matching):
        return None
    revenue = t.get("revenue_in_local_currency") or {}
    currency = revenue.get("currency")
    gross = number(revenue.get("gross"))
    # Event purchased-currency amounts are exact historical local prices, not USD estimates.
    if gross is None and body.get("currency"):
        currency = body["currency"]
        gross = number(body.get("price_in_purchased_currency"))
    currency = str(currency).upper() if currency else None
    eur = gross if currency == "EUR" else None
    refunded = bool(
        t.get("refunded_at")
        or t.get("refund_date")
        or t.get("is_refunded") is True
        or str(t.get("status", "")).lower() == "refunded"
        or any(
            e.get("type", "").removeprefix("PURCHASES_") == "REFUND" for e in matching
        )
    )
    status = (
        "refunded"
        if refunded
        else ("paid" if gross is not None and gross > 0 else "unknown")
    )
    typ = sale.get("type", "").removeprefix("PURCHASES_") if sale else "UNKNOWN"
    row = {
        "id": hashlib.sha256((store + "\0" + tid).encode()).hexdigest(),
        "transaction_id": tid,
        "customer_id": "customer_"
        + hashlib.sha256(str(customer_id).encode()).hexdigest()[:16],
        "product": t.get("product_store_identifier")
        or body.get("product_id")
        or s.get("product_id")
        or "",
        "purchased_at": purchased,
        "date": purchased[:10],
        "store": store,
        "type": typ,
        "country": body.get("country_code") or None,
        "amount": gross,
        "currency": currency,
        "amount_eur": eur,
        "status": status,
        "subscription_id": str(s.get("id") or ""),
        "expiration_at": iso(t.get("expiration_date")),
        "effective_expiration_at": iso(t.get("effective_expiration_date")),
        "original_currency_revenue": {
            "currency": currency,
            **{
                k: number(revenue.get(k))
                for k in ("gross", "tax", "commission", "proceeds")
            },
        },
        "net_model_eur": round(modeled_net(eur), 6) if eur is not None else None,
        "subscription": {
            **{k: s.get(k) for k in ("status", "auto_renewal_status", "gives_access")},
            "current_period_ends_at": iso(s.get("current_period_ends_at")),
            "snapshot_at": updated_at,
            "historical": False,
        },
        "event": (
            {
                "type": typ,
                "period_type": body.get("period_type"),
                "renewal_number": body.get("renewal_number"),
            }
            if sale
            else None
        ),
        "source": "RevenueCat API v2 · lokale Originalwährung; Abo-Metadaten aktueller Snapshot",
        "status_note": (
            "Erstattung eindeutig zugeordnet."
            if refunded
            else "Kündigung ist kein Refund; fehlende Refund-Zuordnung beweist keine Erstattungsfreiheit."
        ),
        "updated_at": updated_at,
    }
    return row


def dedupe(rows):
    result = {}
    for row in rows:
        previous = result.get(row["id"])
        if previous is None:
            result[row["id"]] = row
            continue
        # Transfers may expose a transaction without its event on the destination.
        best, other = (
            (row, previous)
            if (row["type"] != "UNKNOWN", row.get("updated_at", ""))
            > (previous["type"] != "UNKNOWN", previous.get("updated_at", ""))
            else (previous, row)
        )
        if other["status"] == "refunded":
            best = dict(best, status="refunded", status_note=other.get("status_note"))
        result[row["id"]] = best
    return sorted(
        result.values(), key=lambda r: (r["purchased_at"], r["id"]), reverse=True
    )


def sync_status():
    index = read_json(index_root() / "index.json", {})
    status = read_json(index_root() / "status.json", {})
    running = False
    try:
        import fcntl

        if (index_root() / "sync.lock").exists():
            with (index_root() / "sync.lock").open() as lock:
                try:
                    fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
                    fcntl.flock(lock, fcntl.LOCK_UN)
                except BlockingIOError:
                    running = True
    except OSError:
        pass
    return {
        "complete": bool(index.get("coverage_complete")),
        "updated_at": index.get("updated_at"),
        "message": (
            "Vollständiger Kunden-Scan (Produktions-Abonnements)"
            if index.get("coverage_complete")
            else MESSAGE
        ),
        "indexed_customers": index.get("indexed_customers", 0),
        "known_customers": index.get("known_customers", 0),
        "sync_running": running,
        "status": (
            "syncing"
            if running
            else (
                "partial"
                if status.get("status") == "syncing"
                else status.get("status", "no_index")
            )
        ),
        "errors": status.get("errors", 0),
        "mode": status.get("mode"),
        "started_at": status.get("started_at"),
        "finished_at": status.get("finished_at"),
        "customer_listing_complete": status.get("customer_listing_complete", False),
        "api_calls": status.get("api_calls", 0),
        "candidates": status.get("candidates", 0),
        "limitations": [
            "active_entitlements ist laut API nur am einzelnen Kunden verfügbar, nicht in der Kundenliste.",
            "Quick-Sync entdeckt keine alten zuvor unbekannten Kunden, die zwischenzeitlich gekauft und wieder gekündigt haben.",
            "Abo-Metadaten zeigen den aktuellen Snapshot; fehlende Event-Zuordnung bleibt UNKNOWN.",
            "Erstattungen nur bei eindeutiger Zuordnung; EUR-Teilsummen enthalten keine Fremdwährungsumsätze.",
        ],
    }


LIST_FIELDS = (
    "id",
    "transaction_id",
    "customer_id",
    "product",
    "purchased_at",
    "date",
    "store",
    "type",
    "country",
    "amount",
    "currency",
    "amount_eur",
    "status",
    "subscription_id",
)


def aggregate(rows):
    values = [r["amount_eur"] for r in rows if r.get("amount_eur") is not None]
    return {
        "count": len(rows),
        "amount_eur": round(sum(values), 6) if values else None,
        "other_currencies": any(r.get("currency") not in (None, "EUR") for r in rows),
    }


def list_transactions(params=None):
    params = params or {}
    page = max(1, int(params.get("page", 1)))
    limit = min(100, max(1, int(params.get("limit", 25))))
    rows = read_json(index_root() / "index.json", {}).get("items", [])
    filters = {
        "stores": sorted({r["store"] for r in rows}),
        "countries": sorted({r["country"] for r in rows if r.get("country")}),
        "types": sorted({r["type"] for r in rows}),
    }
    today = dt.datetime.now(UTC).date()
    start, end = params.get("start"), params.get("end")
    if not start and not end and params.get("period", "recent") == "recent":
        start, end = (today - dt.timedelta(days=29)).isoformat(), today.isoformat()
    for bound in (start, end):
        if bound:
            dt.date.fromisoformat(bound)
    if start and end and start > end:
        raise ValueError("start must not exceed end")
    q = str(params.get("q", "")).strip().lower()
    selected = []
    for row in rows:
        if start and row["date"] < start or end and row["date"] > end:
            continue
        if any(
            params.get(k, "all") not in ("all", "", None, row.get(field))
            for k, field in (
                ("store", "store"),
                ("type", "type"),
                ("country", "country"),
            )
        ):
            continue
        if q and not any(
            q in str(row.get(k, "")).lower()
            for k in ("customer_id", "product", "transaction_id", "id")
        ):
            continue
        selected.append(row)
    days = {}
    for row in selected:
        days.setdefault(row["date"], []).append(row)
    groups = [
        {"date": day, **aggregate(values)}
        for day, values in sorted(days.items(), reverse=True)
    ]
    offset = (page - 1) * limit
    coverage = sync_status()
    return {
        "items": [
            {k: row.get(k) for k in LIST_FIELDS}
            for row in selected[offset : offset + limit]
        ],
        "total": len(selected),
        "page": page,
        "page_size": limit,
        "has_more": offset + limit < len(selected),
        "groups": groups,
        "filters": filters,
        "coverage": coverage,
        "summary": aggregate(selected),
        "message": (
            MESSAGE
            if coverage["updated_at"]
            else "Noch kein Transaktionsindex. Read-only Sync erforderlich. " + MESSAGE
        ),
    }


def get_transaction(public_id):
    for row in read_json(index_root() / "index.json", {}).get("items", []):
        if row["id"] == public_id:
            item = dict(row)
            model = current_model()
            item["net_model_eur"] = (
                round(modeled_net(item.get("amount_eur"), model), 6)
                if item.get("amount_eur") is not None
                else None
            )
            return {"item": item, "coverage": sync_status(), "net_model": model}
    return None
