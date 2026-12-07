import csv
import datetime as dt
import io
import os
import unittest
from unittest.mock import patch
import app
import analytics
from admob_analytics import build_admob


class LazyLoadingTests(unittest.TestCase):
    def test_selected_metric_fetches_only_one_chart(self):
        start = dt.date(2026, 7, 1)
        end = dt.date(2026, 7, 31)
        for definition in analytics.DEFINITIONS:
            ident, _, _, chart_name, measure, _ = definition
            fixture = {
                "measures": [{"display_name": measure}],
                "values": [
                    {
                        "cohort": 1782864000,
                        "measure": 0,
                        "value": 10,
                        "incomplete": False,
                    }
                ],
            }
            with patch.object(analytics, "chart_cache", return_value=fixture) as fetch:
                d = analytics.build_analytics(
                    None, start, end, "July", "m", metric=ident
                )
            self.assertEqual(fetch.call_count, 1)
            self.assertEqual(fetch.call_args.args[1], chart_name)
            self.assertEqual([m["id"] for m in d["metrics"]], [ident])
            self.assertEqual(d["metrics"][0]["status"], "live")
        with patch.object(analytics, "chart_cache") as fetch:
            with self.assertRaises(ValueError):
                analytics.build_analytics(
                    None, start, end, "July", "m", metric="invalid"
                )
            fetch.assert_not_called()

    def test_admob_one_metric(self):
        for ident, *_ in __import__("admob_analytics").METRICS:
            d = build_admob(24, metric=ident)
            self.assertEqual([m["id"] for m in d["metrics"]], [ident])
            self.assertEqual(len(d["metrics"][0]["points"]), 24)
            self.assertEqual(d["rows"], [])
        with self.assertRaises(ValueError):
            build_admob(24, metric="invalid")

    def test_settings_is_local_only(self):
        with (
            patch.dict(os.environ, {"MONETA_LAN_NO_AUTH": "1"}),
            patch.object(
                app.RevenueCatClient,
                "request",
                side_effect=AssertionError("No provider access in settings"),
            ),
        ):
            client = app.app.test_client()
            r = client.get("/api/settings")
            self.assertEqual(r.status_code, 200)
            self.assertEqual(
                r.json["revenuecat"]["configured"],
                bool(os.getenv("REVENUECAT_API_KEY")),
            )
            self.assertFalse(r.json["security"]["password_required"])
            self.assertNotIn("REVENUECAT_API_KEY", r.text)

    def test_rc_summary_independent_and_cached(self):
        fake = {
            "status": "live",
            "gross": 100,
            "net": 100 / 1.19 * 0.85,
            "mrr": 50,
            "active_subscriptions": 5,
            "transactions": 10,
            "daily": [{"date": "2026-07-01", "value": 100}],
            "stores": [],
        }
        with (
            patch.dict(os.environ, {"MONETA_LAN_NO_AUTH": "1"}),
            patch.object(app, "rc_data", return_value=fake) as rc,
            patch.object(
                app,
                "current_active_customers",
                return_value={"value": 100, "period": "P28D", "status": "live"},
            ),
            patch.object(
                app, "ad_rows", side_effect=AssertionError("Unrelated AdMob reads")
            ),
        ):
            app.CACHE.pop(("rc_overview", "last_month"), None)
            client = app.app.test_client()
            for i in range(2):
                d = client.get("/api/revenuecat-overview?period=last_month").json
                self.assertEqual(d["revenuecat"]["gross"], 100)
                self.assertNotIn("daily", d["revenuecat"])
                self.assertNotIn("admob", d)
            self.assertEqual(rc.call_count, 1)
        app.CACHE.pop(("rc_overview", "last_month"), None)

    def test_chart_export_only_selected_metric(self):
        fake = {
            "aggregation": "m",
            "metrics": [
                {
                    "id": "gross",
                    "unit": "EUR",
                    "description": "test fixture",
                    "points": [{"date": "2026-07-01", "value": 1}],
                }
            ],
        }
        with (
            patch.dict(os.environ, {"MONETA_LAN_NO_AUTH": "1"}),
            patch.object(app, "analytics_data", return_value=fake) as fetch,
        ):
            response = app.app.test_client().get(
                "/api/analytics-export.csv?period=24m&aggregation=m&metric=gross"
            )
            self.assertEqual(response.status_code, 200)
            fetch.assert_called_once_with("24m", "m", "gross")
            rows = list(csv.DictReader(io.StringIO(response.text.lstrip("\ufeff"))))
            self.assertEqual(len(rows), 1)
            self.assertEqual(rows[0]["metric"], "gross")


if __name__ == "__main__":
    unittest.main()
