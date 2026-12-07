import datetime as dt
import os
import unittest
from unittest.mock import patch
import app
from analytics import extract_points


class AnalyticsTests(unittest.TestCase):
    def test_month_ranges_1_to_24(self):
        for months in range(1, 25):
            start, end, _ = app.period_range(str(months) + "m")
            self.assertEqual(start.day, 1)
            self.assertEqual(
                (end.year - start.year) * 12 + end.month - start.month + 1, months
            )
        for period in ("0m", "25m", "999m"):
            with self.assertRaises(ValueError):
                app.period_range(period)

    def test_measure_mapping_and_incomplete(self):
        start = dt.date(2026, 1, 1)
        end = dt.date(2026, 1, 31)
        stamp = lambda day: int(
            dt.datetime(2026, 1, day, tzinfo=dt.timezone.utc).timestamp()
        )
        chart = {
            "measures": [{"display_name": "Not Churn"}, {"display_name": "Churn Rate"}],
            "values": [
                {"cohort": stamp(1), "measure": 0, "value": 99},
                {"cohort": stamp(1), "measure": 1, "value": 7.5},
                {"cohort": stamp(2), "measure": 1, "value": 8, "incomplete": True},
            ],
        }
        p, n = extract_points(chart, "Churn Rate", start, end)
        self.assertEqual(p, [{"date": "2026-01-01", "value": 7.5}])
        self.assertEqual(n, 1)

    def test_invalid_aggregation(self):
        with self.assertRaises(ValueError):
            app.analytics_data("24m", "year")

    def test_lan_no_password(self):
        with patch.dict(os.environ, {"MONETA_LAN_NO_AUTH": "1"}):
            client = app.app.test_client()
            with client.get("/") as response:
                self.assertEqual(response.status_code, 200)
            self.assertEqual(
                client.get(
                    "/api/analytics", environ_base={"REMOTE_ADDR": "8.8.8.8"}
                ).status_code,
                403,
            )
            self.assertEqual(
                client.get("/api/analytics?aggregation=bad").status_code, 400
            )

    @unittest.skipUnless(
        os.getenv("MONETA_LIVE_TESTS") == "1",
        "live API: opt in with MONETA_LIVE_TESTS=1",
    )
    def test_live_all_resolutions_24months(self):
        expected = {
            "gross",
            "net",
            "new_users",
            "mrr",
            "subscriptions",
            "churn_rate",
            "revenue_per_user",
        }
        for aggregation in ("m", "w", "d"):
            data = app.analytics_data("24m", aggregation)
            metrics = {m["id"]: m for m in data["metrics"]}
            self.assertEqual(set(metrics), expected)
            for ident, m in metrics.items():
                self.assertEqual(m["status"], "live", ident)
                self.assertGreater(len(m["points"]), 0, ident)
                self.assertEqual(
                    len(m["points"]), len({p["date"] for p in m["points"]})
                )
            if aggregation == "m":
                for ident in expected - {"revenue_per_user"}:
                    self.assertEqual(len(metrics[ident]["points"]), 24)
            gross = {p["date"]: p["value"] for p in metrics["gross"]["points"]}
            for p in metrics["net"]["points"]:
                self.assertAlmostEqual(
                    p["value"], app.modeled_net(gross[p["date"]]), places=8
                )
            # Unit and source scale: a percentage-point rate must not get multiplied by100 again.
            self.assertEqual(metrics["churn_rate"]["unit"], "percent")
            print(
                "verified",
                aggregation,
                {k: len(v["points"]) for k, v in metrics.items()},
            )


if __name__ == "__main__":
    unittest.main()

