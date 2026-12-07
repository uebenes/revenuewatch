import csv
import datetime as dt
import io
import json
import os
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch
import app
import analytics
import net_model as nm
import transactions as tx


class NetModelTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.config = Path(self.temp.name) / "net-model.json"
        self.pathpatch = patch.object(nm, "CONFIG_PATH", self.config)
        self.pathpatch.start()
        self.env = patch.dict(
            os.environ,
            {"MONETA_LAN_NO_AUTH": "1", "REVENUECAT_API_KEY": "unit-test-key"},
        )
        self.env.start()
        self.client = app.app.test_client()
        app.CACHE.clear()

    def tearDown(self):
        app.CACHE.clear()
        self.env.stop()
        self.pathpatch.stop()
        self.temp.cleanup()

    def test_defaults_and_edges(self):
        self.assertAlmostEqual(nm.modeled_net(119), 85)
        nm.save_model({"vat_percent": 0, "store_fee_percent": 0})
        self.assertEqual(nm.modeled_net(119), 119)
        nm.save_model({"vat_percent": 20, "store_fee_percent": 30})
        self.assertEqual(nm.modeled_net(120), 70)
        self.assertIsNone(nm.modeled_net(None))
        nm.save_model({"vat_percent": 0, "store_fee_percent": 100})
        self.assertEqual(nm.modeled_net(100), 0)

    def test_validation(self):
        for bad in (-1, 101, float("nan"), float("inf"), True, "19", None):
            with self.assertRaises(ValueError):
                nm.save_model({"vat_percent": bad, "store_fee_percent": 15})
        for payload in (
            {},
            {"vat_percent": 19},
            {"vat_percent": 19, "store_fee_percent": 15, "extra": 1},
        ):
            with self.assertRaises(ValueError):
                nm.save_model(payload)

    def test_save_readback_permissions_and_cache_invalidation(self):
        app.CACHE["old"] = (0, {})
        r = self.client.post(
            "/api/settings/net-model",
            json={"vat_percent": 7.5, "store_fee_percent": 12.5},
        )
        self.assertEqual(r.status_code, 200)
        self.assertEqual(app.CACHE, {})
        settings = self.client.get("/api/settings").json
        self.assertEqual(settings["net_model"]["vat_percent"], 7.5)
        self.assertEqual(settings["net_model"]["store_fee_percent"], 12.5)
        self.assertEqual(json.loads(self.config.read_text())["vat_percent"], 7.5)
        self.assertEqual(self.config.stat().st_mode & 0o777, 0o600)

    def test_write_security(self):
        payload = {"vat_percent": 19, "store_fee_percent": 15}
        self.assertEqual(
            self.client.post(
                "/api/settings/net-model",
                json=payload,
                headers={"Origin": "https://evil.example"},
            ).status_code,
            403,
        )
        self.assertEqual(
            self.client.post("/api/settings/net-model", data=payload).status_code, 415
        )
        self.assertEqual(
            self.client.post(
                "/api/settings/net-model",
                json=payload,
                environ_base={"REMOTE_ADDR": "8.8.8.8"},
            ).status_code,
            403,
        )
        with patch.dict(os.environ, {"MONETA_LAN_NO_AUTH": "0"}):
            self.assertEqual(
                self.client.post("/api/settings/net-model", json=payload).status_code,
                401,
            )
        self.assertFalse(self.config.exists())

    def test_chart_and_csv_use_saved_percent(self):
        nm.save_model({"vat_percent": 20, "store_fee_percent": 30})
        fixture = {
            "measures": [{"display_name": "Revenue"}],
            "values": [{"cohort": 1782864000, "measure": 0, "value": 120}],
        }
        with patch.object(analytics, "chart_cache", return_value=fixture):
            d = analytics.build_analytics(
                None, dt.date(2026, 7, 1), dt.date(2026, 7, 31), "July", "m", "net"
            )
            self.assertEqual(d["metrics"][0]["points"][0]["value"], 70)
            self.assertIn("30 %", d["metrics"][0]["description"])
            with patch.object(
                app,
                "period_range",
                return_value=(dt.date(2026, 7, 1), dt.date(2026, 7, 31), "July"),
            ):
                response = self.client.get(
                    "/api/analytics-export.csv?period=last_month&aggregation=m&metric=net"
                )
            row = list(csv.DictReader(io.StringIO(response.text.lstrip("\ufeff"))))[0]
            self.assertEqual(float(row["value"]), 70)
            self.assertIn("30 %", row["basis"])

    def test_existing_detail_recomputed_not_provider_values(self):
        folder = Path(self.temp.name) / "transactions"
        folder.mkdir()
        item = {
            "id": "testid",
            "amount_eur": 120,
            "net_model_eur": 999,
            "original_currency_revenue": {"gross": 120, "proceeds": 77},
        }
        (folder / "index.json").write_text(json.dumps({"items": [item]}))
        with patch.object(tx, "ROOT", folder):
            nm.save_model({"vat_percent": 20, "store_fee_percent": 30})
            detail = tx.get_transaction("testid")
        self.assertEqual(detail["item"]["net_model_eur"], 70)
        self.assertEqual(detail["item"]["original_currency_revenue"]["proceeds"], 77)
        self.assertEqual(
            json.loads((folder / "index.json").read_text())["items"][0][
                "net_model_eur"
            ],
            999,
        )


if __name__ == "__main__":
    unittest.main()

