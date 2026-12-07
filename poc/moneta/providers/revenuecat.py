"""Read-only RevenueCat v2 client and complete chart reductions."""

from __future__ import annotations

import datetime as dt
import json
import os
import pathlib
import time
from collections import defaultdict
from typing import Any

BASE_URL = "https://api.revenuecat.com/v2"
RESOLUTION = {"day": 0, "week": 1, "month": 2, "quarter": 3, "year": 4}
import threading

_CHART_LOCK = threading.Lock()
_LAST_CHART_REQUEST = 0.0


def pace_chart_request():
    """Share the 25/min chart budget across overview and selected-chart callers."""
    global _LAST_CHART_REQUEST
    with _CHART_LOCK:
        delay = 2.6 - (time.monotonic() - _LAST_CHART_REQUEST)
        if delay > 0:
            time.sleep(delay)
        _LAST_CHART_REQUEST = time.monotonic()


class RevenueCatError(RuntimeError):
    pass


def load_env_file(path: pathlib.Path) -> None:
    """Load a simple KEY=VALUE file without overriding existing variables."""
    if not path.exists():
        return
    for raw in path.read_text(encoding="utf-8").splitlines():
        line = raw.strip()
        if not line or line.startswith("#") or "=" not in line:
            continue
        key, value = line.split("=", 1)
        os.environ.setdefault(key.strip(), value.strip().strip('"').strip("'"))


class RevenueCatClient:
    def __init__(
        self, api_key: str, project_id: str | None = None, currency: str = "EUR"
    ) -> None:
        self.api_key = api_key
        self.project_id = project_id
        self.currency = currency

    def request(
        self, path: str, params: dict[str, Any] | None = None
    ) -> dict[str, Any]:
        import requests
        from urllib.parse import urlsplit

        u = urlsplit(path)
        if u.scheme or u.netloc:
            if u.scheme != "https" or u.netloc != "api.revenuecat.com":
                raise RevenueCatError("Unsafe pagination origin")
        path = u.path.removeprefix("/v2")
        if (
            not (path == "/projects" or path.startswith("/projects/"))
            or ".." in path
            or "\\" in path
            or u.fragment
        ):
            raise RevenueCatError("Unsafe API path")
        if (
            self.project_id
            and path != "/projects"
            and not path.startswith("/projects/" + self.project_id + "/")
        ):
            raise RevenueCatError("Unsafe project path")
        url = BASE_URL + path + ("?" + u.query if u.query else "")
        for attempt in range(4):
            try:
                if "/charts/" in path or "/metrics/" in path:
                    pace_chart_request()
                with requests.get(
                    url,
                    params=params,
                    headers={
                        "Authorization": "Bearer " + self.api_key,
                        "Accept": "application/json",
                    },
                    timeout=45,
                    allow_redirects=False,
                ) as response:
                    if response.status_code == 200:
                        return response.json()
                    if (
                        response.status_code in (429, 500, 502, 503, 504)
                        and attempt < 3
                    ):
                        try:
                            delay = min(
                                60,
                                max(
                                    1,
                                    float(
                                        response.headers.get("Retry-After", 2**attempt)
                                    ),
                                ),
                            )
                        except ValueError:
                            delay = 2**attempt
                    else:
                        raise RevenueCatError(
                            "RevenueCat HTTP " + str(response.status_code)
                        )
                time.sleep(delay)
            except requests.RequestException:
                if attempt == 3:
                    raise RevenueCatError("RevenueCat network error") from None
                time.sleep(2**attempt)
        raise RevenueCatError("RevenueCat retries exhausted")

    def pages(self, path):
        seen = set()
        while path:
            if path in seen:
                raise RevenueCatError("Pagination loop")
            seen.add(path)
            page = self.request(path)
            yield from page.get("items", [])
            path = page.get("next_page")

    def discover_project(self) -> tuple[str, str]:
        items = list(self.pages("/projects"))
        if not items:
            raise RevenueCatError("The API key can access no RevenueCat projects")
        if len(items) > 1:
            choices = ", ".join(
                f"{item.get('id')} ({item.get('name')})" for item in items
            )
            raise RevenueCatError(
                f"Multiple projects found; set REVENUECAT_PROJECT_ID: {choices}"
            )
        self.project_id = items[0]["id"]
        return items[0]["id"], items[0].get("name", items[0]["id"])

    def project_path(self, suffix: str) -> str:
        if not self.project_id:
            self.discover_project()
        return f"/projects/{self.project_id}{suffix}"

    def overview(self) -> dict[str, Any]:
        return self.request(
            self.project_path("/metrics/overview"), {"currency": self.currency}
        )

    def chart(
        self,
        name: str,
        start: dt.date,
        end: dt.date,
        *,
        resolution: str = "day",
        segment: str | None = None,
    ) -> dict[str, Any]:
        params: dict[str, Any] = {
            "start_date": start.isoformat(),
            "end_date": end.isoformat(),
            "resolution": RESOLUTION[resolution],
            "currency": self.currency,
        }
        if segment:
            params["segment"] = segment
        return self.request(self.project_path(f"/charts/{name}"), params)


def measure_names(chart: dict[str, Any]) -> list[str]:
    return [
        measure.get("display_name", f"measure_{index}")
        for index, measure in enumerate(chart.get("measures", []))
    ]


def complete_values(chart: dict[str, Any]) -> list[dict[str, Any]]:
    return [
        value for value in chart.get("values", []) if not value.get("incomplete", False)
    ]


def totals(chart: dict[str, Any], *, segment: int | None = None) -> dict[str, float]:
    names = measure_names(chart)
    result: dict[str, float] = defaultdict(float)
    for value in complete_values(chart):
        if segment is not None and value.get("segment") != segment:
            continue
        if segment is None and chart.get("segments") and value.get("segment", 0) != 0:
            continue  # segmented responses use segment 0 as Total
        index = int(value.get("measure", 0))
        if index < len(names):
            result[names[index]] += float(value.get("value", 0.0))
    return dict(result)


def last_values(
    chart: dict[str, Any], *, segment: int | None = None
) -> dict[str, float]:
    names = measure_names(chart)
    latest: dict[int, tuple[int, float]] = {}
    for value in complete_values(chart):
        if segment is not None and value.get("segment") != segment:
            continue
        if segment is None and chart.get("segments") and value.get("segment", 0) != 0:
            continue
        index = int(value.get("measure", 0))
        cohort = int(value.get("cohort", 0))
        if index not in latest or cohort > latest[index][0]:
            latest[index] = (cohort, float(value.get("value", 0.0)))
    return {
        names[index]: pair[1] for index, pair in latest.items() if index < len(names)
    }


def store_breakdown(chart: dict[str, Any]) -> list[dict[str, Any]]:
    segments = chart.get("segments") or []
    rows = []
    for index, segment in enumerate(segments):
        if segment.get("is_total"):
            continue
        values = totals(chart, segment=index)
        rows.append(
            {
                "store": segment.get("display_name", f"Segment {index}"),
                "revenue": values.get("Revenue", 0.0),
                "transactions": int(round(values.get("Transactions", 0.0))),
            }
        )
    return rows
