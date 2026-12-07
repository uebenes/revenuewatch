"""Completed UTC calendar periods and historical advertising coverage."""

import calendar
import csv
import datetime as dt
import os
from .config import admob_csv

CSV_PATH = admob_csv()


def ad_rows():
    path = admob_csv() if os.getenv("MONETA_ADMOB_CSV") else CSV_PATH
    if not path.exists():
        return []
    with path.open() as f:
        raw = list(csv.DictReader(f))
    result = []
    seen = set()
    for r in raw:
        date = dt.date.fromisoformat(r["month"] + "-01")
        if date in seen:
            raise ValueError("Duplicate AdMob month")
        seen.add(date)
        if (
            date.replace(day=calendar.monthrange(date.year, date.month)[1])
            >= dt.date.today()
        ):
            continue
        result.append(
            {
                "date": date.isoformat(),
                "revenue": float(r["revenue_eur"]),
                "impressions": int(r["impressions"]),
                "ecpm": float(r["ecpm_eur"]),
            }
        )
    return sorted(result, key=lambda r: r["date"])


def period_range(period):
    today = dt.datetime.now(dt.timezone.utc).date()
    yesterday = today - dt.timedelta(days=1)
    if period == "shared":
        rows = ad_rows()
        if not rows:
            raise ValueError("Kein gemeinsamer Monat vorhanden")
        start = dt.date.fromisoformat(rows[-1]["date"])
        return (
            start,
            start.replace(day=calendar.monthrange(start.year, start.month)[1]),
            "Letzter gemeinsamer Monat",
        )
    if period == "last_month":
        end = today.replace(day=1) - dt.timedelta(days=1)
        return end.replace(day=1), end, "Letzter Monat"
    if period == "month":
        if today.day == 1:
            raise ValueError("Der laufende Monat hat noch keinen abgeschlossenen Tag")
        return today.replace(day=1), yesterday, "Dieser Monat bis gestern"
    if period.endswith("m") and period[:-1].isdigit():
        months = int(period[:-1])
        if not 1 <= months <= 24:
            raise ValueError("Zeitraum muss zwischen 1 und 24 Monaten liegen")
        end = today.replace(day=1) - dt.timedelta(days=1)
        index = end.year * 12 + end.month - 1 - (months - 1)
        start = dt.date(index // 12, index % 12 + 1, 1)
        return start, end, "Letzte " + str(months) + " vollständige Monate"
    if period in ("30d", "90d"):
        days = int(period[:-1])
        return (
            yesterday - dt.timedelta(days=days - 1),
            yesterday,
            "Letzte " + str(days) + " abgeschlossene Tage",
        )
    raise ValueError("Unbekannter Zeitraum")
