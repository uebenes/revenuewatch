import datetime as dt
import os
import unittest
from unittest.mock import patch
import app
import analytics


class ActiveCustomerTests(unittest.TestCase):
    def test_chart_is_recent_daily_not_fake_24months(self):
        today = dt.datetime.now(dt.timezone.utc).date()
        start = today - dt.timedelta(days=28)
        end = today - dt.timedelta(days=1)
        fixture = {
            "measures": [{"display_name": "Active Customers"}],
            "values": [
                {
                    "cohort": int(
                        dt.datetime.combine(
                            start, dt.time(), dt.timezone.utc
                        ).timestamp()
                    ),
                    "measure": 0,
                    "value": 42,
                    "incomplete": False,
                }
            ],
        }
        with patch.object(analytics, "chart_cache", return_value=fixture) as fetch:
            data = analytics.build_analytics(
                None,
                dt.date(2024, 1, 1),
                dt.date(2026, 1, 1),
                "24m",
                "m",
                "active_customers",
            )
        self.assertEqual(fetch.call_count, 1)
        self.assertEqual(
            fetch.call_args.args[1:], ("customers_active", start, end, "d")
        )
        self.assertEqual(data["aggregation"], "d")
        self.assertEqual(data["period"]["start"], start.isoformat())
        self.assertEqual(data["period"]["end"], end.isoformat())
        self.assertEqual(data["metrics"][0]["points"][0]["value"], 42)

    def test_current_distinct_overview_metric_cached(self):
        from moneta.services import overview

        old = overview.CURRENT_ACTIVE_CACHE
        overview.CURRENT_ACTIVE_CACHE = None
        fixture = {
            "metrics": [
                {"id": "active_subscriptions", "period": "P0D", "value": 71},
                {"id": "active_users", "period": "P28D", "value": 1134},
            ]
        }
        try:
            with (
                patch.dict(
                    os.environ,
                    {
                        "REVENUECAT_API_KEY": "unit-test-key",
                        "REVENUECAT_PROJECT_ID": "unit-project",
                    },
                ),
                patch.object(
                    app.RevenueCatClient, "request", return_value=fixture
                ) as fetch,
            ):
                for _ in range(2):
                    self.assertEqual(app.current_active_customers()["value"], 1134)
                self.assertEqual(fetch.call_count, 1)
        finally:
            overview.CURRENT_ACTIVE_CACHE = old

    def test_assets_and_summary_contract(self):
        fake = {
            "status": "live",
            "gross": 100,
            "net": 80,
            "mrr": 50,
            "active_subscriptions": 5,
            "transactions": 10,
            "daily": [],
            "stores": [],
        }
        with (
            patch.dict(os.environ, {"MONETA_LAN_NO_AUTH": "1"}),
            patch.object(app, "rc_data", return_value=fake),
            patch.object(
                app,
                "current_active_customers",
                return_value={"value": 123, "period": "P28D", "status": "live"},
            ),
        ):
            app.CACHE.pop(("rc_overview", "last_month"), None)
            client = app.app.test_client()
            d = client.get("/api/revenuecat-overview?period=last_month").json
            self.assertEqual(d["revenuecat"]["active_customers"], 123)
            self.assertEqual(d["revenuecat"]["active_customers_period"], "P28D")
            for name in ("apple", "android"):
                with client.get("/assets/platform/" + name + ".svg") as response:
                    self.assertEqual(response.status_code, 200)
                    self.assertIn("<svg", response.text)
            self.assertEqual(
                client.get("/assets/platform/unknown.svg").status_code, 404
            )
        app.CACHE.pop(("rc_overview", "last_month"), None)

    @unittest.skipUnless(
        os.getenv("MONETA_LIVE_TESTS") == "1",
        "live API: opt in with MONETA_LIVE_TESTS=1",
    )
    def test_live_active_customer_data(self):
        data = app.analytics_data("24m", "m", "active_customers")
        metric = data["metrics"][0]
        self.assertEqual(metric["status"], "live")
        self.assertEqual(metric["unit"], "count")
        self.assertEqual(data["aggregation"], "d")
        self.assertGreater(len(metric["points"]), 0)
        self.assertLessEqual(len(metric["points"]), 28)
        self.assertTrue(
            all(
                data["period"]["start"] <= p["date"] <= data["period"]["end"]
                for p in metric["points"]
            )
        )
        current = app.current_active_customers()
        self.assertEqual(current["status"], "live")
        self.assertIsNotNone(current["value"])
        print(
            "Live active customer metric:",
            current["value"],
            "daily points:",
            len(metric["points"]),
        )


if __name__ == "__main__":
    unittest.main()
