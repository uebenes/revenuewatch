"""Native RevenueCat resolutions: never average rates or sum stock metrics."""

import datetime as dt
import hashlib
import json
import math
import os
from pathlib import Path
import threading
import time
from .net_model import current_model, modeled_net, model_description

AGGREGATIONS = {"d": "day", "w": "week", "m": "month"}
RESOLUTIONS = {"d": 0, "w": 1, "m": 2}
DEFINITIONS = [
    (
        "gross",
        "Brutto",
        "EUR",
        "revenue",
        "Revenue",
        "Abo-/Kauf-Brutto nach Refunds je Zeitraum. RevenueCat, ohne externen AdMob-CSV-Import.",
    ),
    (
        "net",
        "Netto · Modell",
        "EUR",
        "revenue",
        "Revenue",
        "Netto-Modell mit gespeicherten MwSt.- und Store-Prozentsätzen, keine Auszahlung.",
    ),
    (
        "new_users",
        "New User",
        "count",
        "customers_new",
        "New Customers",
        "Neu erfasste RevenueCat-Kunden nach Kohortendatum; keine Installationen und nicht nur zahlende Nutzer.",
    ),
    (
        "mrr",
        "MRR",
        "EUR",
        "mrr",
        "MRR",
        "Monatlich normalisierter wiederkehrender Umsatz am Ende jeder gewählten Periode. Bestandswert, keine Summe.",
    ),
    (
        "subscriptions",
        "Subscription",
        "count",
        "actives",
        "Actives",
        "Aktive zahlende Abos am Ende jeder Periode. Bestandswert, keine Summe; gekündigte Abos bleiben bis zum Zugangsende aktiv.",
    ),
    (
        "churn_rate",
        "Churn Rate",
        "percent",
        "churn",
        "Churn Rate",
        "Netto-Verlust zahlender Abos / aktive Abos zu Periodenbeginn × 100. Native RevenueCat-Rate je Tag, Woche oder Monat, kein Durchschnitt von Tagesraten. Recoveries können negative Raten bewirken.",
    ),
    (
        "revenue_per_user",
        "Revenue per User",
        "EUR",
        "ltv_per_customer",
        "Realized LTV (30 days) / Customer",
        "30-Tage-ARPU · Neukundenkohorten: RevenueCat-Umsatz an Tagen 0 bis 30 je neuem Kohorten-Kunden. Nach Refunds, einschließlich in RevenueCat erfasster Werbung, ohne externen AdMob-CSV-Import. Unreife Kohorten ausgeschlossen.",
    ),
]
ACTIVE_CUSTOMERS = (
    "active_customers",
    "Aktive Kunden",
    "count",
    "customers_active",
    "Active Customers",
    "Eindeutige Kunden mit RevenueCat-SDK-Aktivität je Tag, unabhängig vom Kauf. Nur die letzten 28 abgeschlossenen Tage sind zuverlässig verfügbar.",
)
from .config import data_dir, private_dir

CACHE_DIR = data_dir() / "analytics-cache"
FETCH_LOCK = threading.Lock()
LAST_REQUEST = 0.0


def chart_cache(client, name, start, end, aggregation):
    global LAST_REQUEST
    key = hashlib.sha256(
        f"{client.project_id}:{name}:{start}:{end}:{aggregation}:v2".encode()
    ).hexdigest()
    directory = (
        Path(os.getenv("MONETA_DATA_DIR", str(CACHE_DIR.parent))).expanduser()
        / "analytics-cache"
    )
    private_dir(directory)
    path = directory / (key + ".json")
    with FETCH_LOCK:
        if path.exists() and time.time() - path.stat().st_mtime < 900:
            return json.loads(path.read_text())
        delay = 2.6 - (time.monotonic() - LAST_REQUEST)
        if delay > 0:
            time.sleep(delay)
        LAST_REQUEST = time.monotonic()
        params = {
            "start_date": start.isoformat(),
            "end_date": end.isoformat(),
            "resolution": RESOLUTIONS[aggregation],
            "currency": "EUR",
            "expand_periods": "false",
        }
        if name == "ltv_per_customer":
            params["selectors"] = json.dumps({"customer_lifetime": "30_days"})
        chart = client.request(client.project_path("/charts/" + name), params)
        tmp = path.with_suffix(".tmp")
        tmp.write_text(json.dumps(chart))
        tmp.chmod(0o600)
        tmp.replace(path)
        return chart


def extract_points(chart, measure_name, start, end, cohort_maturity=False):
    measures = chart.get("measures") or []
    match = [i for i, m in enumerate(measures) if m.get("display_name") == measure_name]
    if not match:
        raise ValueError("Measure missing: " + measure_name)
    idx = match[0]
    points = []
    excluded = 0
    today = dt.datetime.now(dt.timezone.utc).date()
    seen = set()
    for value in chart.get("values") or []:
        if int(value.get("measure", 0)) != idx:
            continue
        if chart.get("segments") and int(value.get("segment", 0)) != 0:
            continue
        date = dt.datetime.fromtimestamp(int(value["cohort"]), dt.timezone.utc).date()
        if value.get("incomplete") or date < start or date > end:
            excluded += 1
            continue
        # API incomplete flag is authoritative, plus defensive minimum maturation.
        if cohort_maturity and date + dt.timedelta(days=31) >= today:
            excluded += 1
            continue
        number = value.get("value")
        if number is None or not math.isfinite(float(number)):
            continue
        if date in seen:
            raise ValueError("Duplicate metric point")
        seen.add(date)
        points.append({"date": date.isoformat(), "value": float(number)})
    return sorted(points, key=lambda p: p["date"]), excluded


def build_analytics(client, start, end, label, aggregation, metric=None):
    if aggregation not in AGGREGATIONS:
        raise ValueError("Aggregation muss d, w oder m sein")
    if metric is not None and metric not in {d[0] for d in DEFINITIONS} | {
        "active_customers"
    }:
        raise ValueError("Unbekannte RevenueCat-Kennzahl")
    model = current_model()
    if metric == "active_customers":
        today = dt.datetime.now(dt.timezone.utc).date()
        start = today - dt.timedelta(days=28)
        end = today - dt.timedelta(days=1)
        label = "Letzte 28 abgeschlossene Tage"
        aggregation = "d"
        definitions = [ACTIVE_CUSTOMERS]
    else:
        definitions = [d for d in DEFINITIONS if metric is None or d[0] == metric]
    charts = {}
    errors = {}
    for name in dict.fromkeys(d[3] for d in definitions):
        try:
            charts[name] = chart_cache(client, name, start, end, aggregation)
        except Exception as exc:
            errors[name] = type(exc).__name__
    metrics = []
    for ident, label_metric, unit, name, measure, description in definitions:
        item = {
            "id": ident,
            "label": label_metric,
            "unit": unit,
            "description": model_description(model) if ident == "net" else description,
            "status": "error",
            "message": "Kennzahl konnte nicht aus RevenueCat geladen werden.",
            "points": [],
            "incomplete_points": 0,
        }
        if name in charts:
            try:
                points, excluded = extract_points(
                    charts[name], measure, start, end, ident == "revenue_per_user"
                )
                if ident == "net":
                    points = [
                        {"date": p["date"], "value": modeled_net(p["value"], model)}
                        for p in points
                    ]
                item.update(
                    status="live",
                    points=points,
                    incomplete_points=excluded,
                    message="Native "
                    + AGGREGATIONS[aggregation]
                    + "-Auflösung · RevenueCat. Unvollständige Randperioden und unreife Kohorten werden nicht geschätzt.",
                )
            except (ValueError, TypeError, KeyError):
                pass
        metrics.append(item)
    return {
        "period": {"start": start.isoformat(), "end": end.isoformat(), "label": label},
        "aggregation": aggregation,
        "updated_at": dt.datetime.now(dt.timezone.utc).isoformat(),
        "metrics": metrics,
        "net_model": model,
        "message": "RevenueCat-Analysen ohne externen AdMob-Import. d/w/m ändern die native API-Auflösung. MRR/Abos: Periodenendbestand; Churn: Rate je Periode; Revenue per User: 30-Tage-Kohorten-ARPU. Lücken sind keine Nullwerte.",
    }
