import csv
import io
import os
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch
import app
from admob_analytics import build_admob, read_months


class AdMobTests(unittest.TestCase):
    def test_real_24_months_all_metrics(self):
        data = build_admob(24)
        self.assertEqual(len(data["rows"]), 24)
        self.assertEqual(len(data["metrics"]), 9)
        self.assertEqual(data["aggregation"], "m")
        self.assertEqual(data["period"]["end"], "2026-07-31")
        self.assertTrue(data["coverage"]["complete"])
        for m in data["metrics"]:
            self.assertEqual(len(m["points"]), 24)
            self.assertEqual(len({p["date"] for p in m["points"]}), 24)
        s = data["summary"]
        self.assertAlmostEqual(
            s["revenue"], s["android_revenue"] + s["ios_revenue"], places=2
        )
        self.assertAlmostEqual(
            s["ecpm"], s["revenue"] / s["impressions"] * 1000, places=7
        )
        self.assertAlmostEqual(
            s["match_rate"], s["matched_requests"] / s["requests"] * 100, places=7
        )
        self.assertAlmostEqual(
            s["show_rate"], s["impressions"] / s["matched_requests"] * 100, places=7
        )
        self.assertAlmostEqual(s["ctr"], s["clicks"] / s["impressions"] * 100, places=7)

    def test_last_import_month(self):
        d = build_admob("1")
        self.assertEqual(len(d["rows"]), 1)
        self.assertEqual(d["summary"]["revenue"], 39.53)
        self.assertEqual(d["summary"]["impressions"], 12531)

    def test_invalid_months(self):
        for value in (0, 25, "day", "-1", "1.5", True):
            with self.assertRaises(ValueError):
                build_admob(value)

    def test_no_import(self):
        with tempfile.TemporaryDirectory() as directory:
            d = build_admob(24, Path(directory) / "not-found.csv")
            self.assertEqual(d["status"], "unavailable")
            self.assertEqual(d["metrics"], [])

    def test_http_and_export(self):
        with patch.dict(os.environ, {"MONETA_LAN_NO_AUTH": "1"}):
            client = app.app.test_client()
            response = client.get("/api/admob-analytics?months=24")
            self.assertEqual(response.status_code, 200)
            self.assertEqual(response.json["status"], "historical")
            export = client.get("/api/admob-export.csv?months=24")
            rows = list(csv.DictReader(io.StringIO(export.text.lstrip("\ufeff"))))
            self.assertEqual(len(rows), 24)
            self.assertAlmostEqual(
                sum(float(r["revenue_eur"]) for r in rows),
                response.json["summary"]["revenue"],
                places=2,
            )
            self.assertEqual(
                client.get("/api/admob-analytics?months=25").status_code, 400
            )
            self.assertEqual(
                client.get(
                    "/api/admob-analytics", environ_base={"REMOTE_ADDR": "8.8.8.8"}
                ).status_code,
                403,
            )
        with patch.dict(os.environ, {"MONETA_LAN_NO_AUTH": "0"}):
            self.assertEqual(
                app.app.test_client().get("/api/admob-analytics").status_code, 401
            )


if __name__ == "__main__":
    unittest.main()
