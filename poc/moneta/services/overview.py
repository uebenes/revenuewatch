"""Independent subscription summaries and legacy comparable dashboard service."""

import datetime as dt
import math
import os
import threading
import time
import calendar
from concurrent.futures import ThreadPoolExecutor
from ..net_model import modeled_net, model_description
from ..providers.revenuecat import (
    RevenueCatClient,
    totals,
    last_values,
    store_breakdown,
    complete_values,
)
from ..periods import period_range, ad_rows
import logging

CACHE = {}
LOCK = threading.Lock()


def rc_data(start, end):
    base = {
        "status": "error",
        "message": "RevenueCat nicht erreichbar.",
        "gross": None,
        "net": None,
        "transactions": None,
        "mrr": None,
        "active_subscriptions": None,
        "daily": [],
        "stores": [],
        "incomplete_days": 0,
    }
    if not os.environ.get("REVENUECAT_API_KEY"):
        return base
    client = RevenueCatClient(
        os.environ["REVENUECAT_API_KEY"], os.environ.get("REVENUECAT_PROJECT_ID"), "EUR"
    )
    try:
        with ThreadPoolExecutor(max_workers=3) as pool:
            fs = {
                n: pool.submit(
                    client.chart,
                    n,
                    start,
                    end,
                    resolution="day",
                    **({"segment": "store"} if n == "revenue" else {}),
                )
                for n in ("revenue", "mrr", "actives")
            }
            charts = {n: f.result() for n, f in fs.items()}
        chart = charts["revenue"]
        measures = chart.get("measures", [])
        rev_index = next(
            i for i, m in enumerate(measures) if m.get("display_name") == "Revenue"
        )
        incomplete = {
            v["cohort"]
            for v in chart.get("values", [])
            if v.get("incomplete")
            and int(v.get("measure", 0)) == rev_index
            and (not chart.get("segments") or int(v.get("segment", 0)) == 0)
        }
        daily = []
        for v in complete_values(chart):
            if int(v.get("measure", 0)) != rev_index:
                continue
            if chart.get("segments") and int(v.get("segment", 0)) != 0:
                continue
            date = dt.datetime.fromtimestamp(int(v["cohort"]), dt.timezone.utc).date()
            if start <= date <= end:
                daily.append({"date": date.isoformat(), "value": float(v["value"])})
        daily.sort(key=lambda r: r["date"])
        values = totals(chart)
        gross = values.get("Revenue")
        if gross is None:
            raise ValueError("Revenue measure missing")
        active = last_values(charts["actives"])
        base.update(
            status="live",
            message="Read-only API · EUR · abgeschlossene Tage. MRR und aktive Abos zum Periodenende.",
            gross=round(gross, 2),
            net=round(modeled_net(gross), 2),
            transactions=int(values.get("Transactions", 0)),
            mrr=last_values(charts["mrr"]).get("MRR"),
            active_subscriptions=active.get(
                "Active Subscriptions", active.get("Actives")
            ),
            daily=daily,
            stores=store_breakdown(chart),
            incomplete_days=len(incomplete),
        )
    except Exception as exc:
        # Do not log provider response bodies or credentials.
        logging.getLogger(__name__).warning(
            "RevenueCat fetch failed (%s)", type(exc).__name__
        )
    return base


def build_dashboard(period):
    start, end, label = period_range(period)
    rows = ad_rows()
    covered = []
    cursor = start.replace(day=1)
    while cursor <= end:
        covered.append(cursor.isoformat())
        cursor = (cursor.replace(day=28) + dt.timedelta(days=4)).replace(day=1)
    is_full = start.day == 1 and end.day == calendar.monthrange(end.year, end.month)[1]
    lookup = {r["date"]: r for r in rows}
    available = is_full and all(d in lookup for d in covered)
    ads_total = (
        round(sum(lookup[d]["revenue"] for d in covered), 2) if available else None
    )
    ads = {
        "status": "historical" if rows else "unavailable",
        "message": "CSV-Import · geschätzte Werbeeinnahmen. Kein Live-OAuth-Zugang. Monatswerte werden nicht auf Tage verteilt.",
        "revenue": ads_total,
        "period": (
            {"start": start.isoformat(), "end": end.isoformat()} if available else None
        ),
        "monthly": rows,
    }
    rc = rc_data(start, end)
    comparable = available and rc["gross"] is not None and rc["incomplete_days"] == 0
    return {
        "app": "SmartDeer",
        "currency": "EUR",
        "period": {"start": start.isoformat(), "end": end.isoformat(), "label": label},
        "updated_at": dt.datetime.now(dt.timezone.utc).isoformat(),
        "revenuecat": rc,
        "admob": ads,
        "combined": {
            "value": round(rc["gross"] + ads_total, 2) if comparable else None,
            "net_value": round(rc["net"] + ads_total, 2) if comparable else None,
            "comparable": comparable,
            "message": (
                "Management-Summe: Abo-Brutto nach Refunds plus geschätzte Werbung. "
                + model_description()
                + " Werbung unverändert."
                if comparable
                else "Keine vollständige gemeinsame Datenbasis für diesen Zeitraum. Fehlende Werbung wird nicht als 0 € gerechnet."
            ),
        },
    }


def cached_dashboard(period):
    period_range(period)
    with LOCK:
        cached = CACHE.get(period)
        if cached and time.time() - cached[0] < 300:
            return cached[1]
        data = build_dashboard(period)
        if data["revenuecat"]["status"] == "live":
            CACHE[period] = (time.time(), data)
        return data


CURRENT_ACTIVE_CACHE = None
CURRENT_ACTIVE_LOCK = threading.Lock()


def current_active_customers():
    global CURRENT_ACTIVE_CACHE
    with CURRENT_ACTIVE_LOCK:
        if CURRENT_ACTIVE_CACHE and time.time() - CURRENT_ACTIVE_CACHE[0] < 300:
            return CURRENT_ACTIVE_CACHE[1]
        result = {
            "value": None,
            "period": "P28D",
            "status": "error",
            "updated_at": None,
        }
        try:
            client = RevenueCatClient(
                os.environ["REVENUECAT_API_KEY"],
                os.environ.get("REVENUECAT_PROJECT_ID"),
                "EUR",
            )
            overview = client.request(
                client.project_path("/metrics/overview"), {"currency": "EUR"}
            )
            item = next(
                m
                for m in overview.get("metrics", [])
                if m.get("id") == "active_users" and m.get("period") == "P28D"
            )
            value = item.get("value")
            if (
                isinstance(value, bool)
                or not isinstance(value, (int, float))
                or not math.isfinite(value)
            ):
                raise ValueError("Active user metric invalid")
            result.update(
                value=value,
                status="live",
                updated_at=dt.datetime.now(dt.timezone.utc).isoformat(),
            )
            CURRENT_ACTIVE_CACHE = (time.time(), result)
        except Exception as exc:
            logging.getLogger(__name__).warning(
                "Current active customer fetch failed (%s)", type(exc).__name__
            )
        return result

