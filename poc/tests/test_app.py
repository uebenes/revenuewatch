import os

"""Run: python -m unittest -v test_app.py (one live API test)."""
import datetime as dt
import unittest
from unittest.mock import patch
import app as target


class DashboardTests(unittest.TestCase):
    def setUp(self):
        target.app.config["TESTING"] = True
        self.client = target.app.test_client()

    def authenticate(self):
        with self.client.session_transaction() as s:
            s["authenticated"] = True

    @patch.dict(os.environ, {"MONETA_LAN_NO_AUTH": "0"})
    def test_auth_required(self):
        self.assertEqual(self.client.get("/api/dashboard").status_code, 401)
        self.assertEqual(self.client.get("/api/export.csv").status_code, 401)
        self.assertEqual(self.client.get("/").status_code, 302)
        self.assertEqual(
            self.client.post("/login", data={"password": "invalid-test"}).status_code,
            200,
        )
        self.assertEqual(self.client.get("/api/dashboard").status_code, 401)

    def test_host_guard(self):
        self.assertEqual(
            self.client.get("/login", headers={"Host": "evil.example"}).status_code, 400
        )

    def test_ranges(self):
        for period in ("shared", "last_month", "month", "30d", "90d"):
            start, end, _ = target.period_range(period)
            self.assertLessEqual(start, end)
            self.assertLess(end, dt.datetime.now(dt.timezone.utc).date())
        with self.assertRaises(ValueError):
            target.period_range("../../bad")

    def test_admob_unique(self):
        rows = target.ad_rows()
        self.assertEqual(len(rows), len({r["date"] for r in rows}))
        self.assertTrue(all(r["revenue"] >= 0 for r in rows))

    def test_missing_admob_not_zero(self):
        fake = {
            "status": "live",
            "gross": 100,
            "net": round(100 / 1.19 * 0.85, 2),
            "incomplete_days": 0,
            "daily": [],
        }
        with (
            patch("moneta.services.overview.rc_data", return_value=fake),
            patch("moneta.services.overview.ad_rows", return_value=[]),
        ):
            d = target.build_dashboard("last_month")
        self.assertIsNone(d["admob"]["revenue"])
        self.assertFalse(d["combined"]["comparable"])
        self.assertIsNone(d["combined"]["value"])

    @unittest.skipUnless(
        os.getenv("MONETA_LIVE_TESTS") == "1",
        "live API: opt in with MONETA_LIVE_TESTS=1",
    )
    def test_live_combined(self):
        d = target.cached_dashboard("shared")
        self.assertEqual(d["revenuecat"]["status"], "live")
        self.assertTrue(d["combined"]["comparable"])
        self.assertAlmostEqual(
            d["combined"]["value"],
            d["revenuecat"]["gross"] + d["admob"]["revenue"],
            places=2,
        )
        self.assertAlmostEqual(
            d["revenuecat"]["net"],
            target.modeled_net(d["revenuecat"]["gross"]),
            places=2,
        )
        self.assertEqual(
            len({r["date"] for r in d["revenuecat"]["daily"]}),
            len(d["revenuecat"]["daily"]),
        )
        self.assertAlmostEqual(
            sum(r["value"] for r in d["revenuecat"]["daily"]),
            d["revenuecat"]["gross"],
            places=2,
        )
        self.authenticate()
        response = self.client.get("/api/dashboard?period=shared")
        self.assertEqual(response.status_code, 200)
        self.assertNotIn(target.os.environ["REVENUECAT_API_KEY"], response.text)
        export = self.client.get("/api/export.csv?period=shared")
        self.assertEqual(export.status_code, 200)
        self.assertIn("AdMob", export.text)
        self.assertIn("no-store", response.headers["Cache-Control"])
        self.assertEqual(
            self.client.get("/api/dashboard?period=bogus").status_code, 400
        )


if __name__ == "__main__":
    unittest.main()
