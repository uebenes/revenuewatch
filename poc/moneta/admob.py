"""AdMob historical monthly charts; never invent daily/weekly values."""

import calendar
import csv
import datetime as dt
import math
import os
from pathlib import Path

from .config import admob_csv

CSV_PATH = admob_csv()
METRICS = [
    (
        "revenue",
        "Werbeeinnahmen",
        "EUR",
        "revenue_eur",
        "Geschätzte AdMob-Einnahmen in EUR. Keine Abo-Store-Gebühren oder pauschale MwSt.-Abzüge.",
    ),
    (
        "ecpm",
        "eCPM",
        "EUR",
        "ecpm_eur",
        "Einnahmen je 1.000 ausgelieferte Impressionen. Zeitraumwert nach Impressionen gewichtet.",
    ),
    (
        "impressions",
        "Impressionen",
        "count",
        "impressions",
        "Tatsächlich ausgelieferte Anzeigenimpressionen im Monat.",
    ),
    (
        "requests",
        "Anzeigenanfragen",
        "count",
        "requests",
        "Anzahl der Anzeigenanfragen im Monat.",
    ),
    (
        "match_rate",
        "Match Rate",
        "percent",
        "match_rate_pct",
        "Passende Anzeigenantworten / Anzeigenanfragen × 100. Keine ungewichtete Mittelung über Monate.",
    ),
    (
        "show_rate",
        "Auslieferungsrate",
        "percent",
        "show_rate_pct",
        "Impressionen / passende Anzeigenantworten × 100.",
    ),
    (
        "ctr",
        "Klickrate · CTR",
        "percent",
        "ctr_pct",
        "Anzeigenklicks / Impressionen × 100.",
    ),
    (
        "android_revenue",
        "Android · Einnahmen",
        "EUR",
        "android_revenue_eur",
        "Geschätzte AdMob-Einnahmen der Android-App im Monat.",
    ),
    (
        "ios_revenue",
        "iOS · Einnahmen",
        "EUR",
        "ios_revenue_eur",
        "Geschätzte AdMob-Einnahmen der iOS-App im Monat.",
    ),
]


def read_months(path=None):
    path = Path(path or os.getenv("MONETA_ADMOB_CSV", str(CSV_PATH)))
    if not path.exists():
        return []
    with path.open() as f:
        raw = list(csv.DictReader(f))
    result = []
    seen = set()
    today = dt.datetime.now(dt.timezone.utc).date()
    for r in raw:
        date = dt.date.fromisoformat(r["month"] + "-01")
        if date in seen:
            raise ValueError("Doppelter AdMob-Monat im Import")
        seen.add(date)
        end = date.replace(day=calendar.monthrange(date.year, date.month)[1])
        if end >= today:
            continue
        parsed = {k: float(v) for k, v in r.items() if k != "month"}
        if not all(math.isfinite(v) and v >= 0 for v in parsed.values()):
            raise ValueError("Ungültiger Wert im AdMob-Import")
        if (
            abs(
                parsed["revenue_eur"]
                - parsed["android_revenue_eur"]
                - parsed["ios_revenue_eur"]
            )
            > 0.02
        ):
            raise ValueError("AdMob-Plattformsumme stimmt nicht")
        result.append({"date": date.isoformat(), **parsed})
    return sorted(result, key=lambda r: r["date"])


def ratio(n, d, multiplier=100):
    return n / d * multiplier if d else None


def build_admob(months=24, path=None, metric=None):
    if metric is not None and metric not in {d[0] for d in METRICS}:
        raise ValueError("Unbekannte AdMob-Kennzahl")
    definitions = [d for d in METRICS if metric is None or d[0] == metric]
    if isinstance(months, bool) or str(months) not in [str(i) for i in range(1, 25)]:
        raise ValueError("AdMob-Zeitraum muss 1 bis 24 Monate sein")
    months = int(months)
    all_rows = read_months(path)
    if not all_rows:
        return {
            "status": "unavailable",
            "aggregation": "m",
            "metrics": [],
            "rows": [],
            "summary": {},
            "period": None,
            "coverage": None,
            "message": "Kein vollständiger AdMob-Monatsimport vorhanden.",
        }
    latest = dt.date.fromisoformat(all_rows[-1]["date"])
    index = latest.year * 12 + latest.month - 1 - (months - 1)
    start = dt.date(index // 12, index % 12 + 1, 1)
    end = latest.replace(day=calendar.monthrange(latest.year, latest.month)[1])
    rows = [r for r in all_rows if r["date"] >= start.isoformat()]
    revenue = sum(r["revenue_eur"] for r in rows)
    impressions = sum(r["impressions"] for r in rows)
    requests = sum(r["requests"] for r in rows)
    matched = sum(r["matched_requests"] for r in rows)
    clicks = sum(r["clicks"] for r in rows)
    summary = {
        "revenue": round(revenue, 2),
        "android_revenue": round(sum(r["android_revenue_eur"] for r in rows), 2),
        "ios_revenue": round(sum(r["ios_revenue_eur"] for r in rows), 2),
        "impressions": int(impressions),
        "requests": int(requests),
        "matched_requests": int(matched),
        "clicks": int(clicks),
        "ecpm": ratio(revenue, impressions, 1000),
        "match_rate": ratio(matched, requests),
        "show_rate": ratio(impressions, matched),
        "ctr": ratio(clicks, impressions),
    }
    metrics = [
        {
            "id": ident,
            "label": label,
            "unit": unit,
            "description": description,
            "status": "live",
            "message": "Historischer AdMob-CSV-Import · ausschließlich vollständige Monatswerte.",
            "points": [{"date": r["date"], "value": r[key]} for r in rows],
            "incomplete_points": 0,
        }
        for ident, label, unit, key, description in definitions
    ]
    return {
        "status": "historical",
        "aggregation": "m",
        "requested_months": months,
        "available_months": len(rows),
        "period": {
            "start": start.isoformat(),
            "end": end.isoformat(),
            "label": "Letzte " + str(months) + " Importmonate",
        },
        "coverage": {
            "start": all_rows[0]["date"],
            "end": end.isoformat(),
            "complete": len(rows) == months,
            "missing_months": months - len(rows),
        },
        "summary": summary,
        "metrics": metrics,
        "rows": rows if metric is None else [],
        "message": "Historischer Monatsimport bis "
        + latest.strftime("%m/%Y")
        + ". Kein AdMob-Livezugang. Eigener Archivzeitraum, unabhängig vom RevenueCat-Zeitraum. Tages- und Wochenwerte sind nicht verfügbar; fehlende Monate bleiben Lücken.",
    }
