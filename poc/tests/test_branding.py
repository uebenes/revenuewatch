"""RevenueWatch brand regressions; provider fixtures are offline test data."""
import importlib.util
import os
from pathlib import Path
import tempfile
import tomllib
import unittest
from unittest.mock import patch

from moneta import config, web


class BrandingTests(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        environment = patch.dict(os.environ, {
            "MONETA_DATA_DIR": temporary.name,
            "MONETA_ENV_FILE": str(Path(temporary.name) / "absent.env"),
            "MONETA_LAN_NO_AUTH": "1",
            "MONETA_ALLOWED_HOSTS": "localhost,127.0.0.1",
            "MONETA_TRUSTED_NETWORKS": "127.0.0.0/8",
        })
        environment.start()
        self.addCleanup(environment.stop)
        self.client = web.create_app({"TESTING": True}).test_client()

    def test_ui_and_login_brand(self):
        for path in ("/", "/login"):
            with self.subTest(path=path), patch.dict(os.environ, {
                "MONETA_LAN_NO_AUTH": "0" if path == "/login" else "1"
            }), self.client.get(path) as response:
                self.assertEqual(response.status_code, 200)
                self.assertIn("RevenueWatch", response.text)
                self.assertNotIn("Moneta", response.text)
                self.assertNotIn(">moneta<", response.text)
        with self.client.get("/") as response:
            self.assertIn('aria-label="RevenueWatch"', response.text)

    def test_admob_export_filename(self):
        response = self.client.get("/api/admob-export.csv?months=2")
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.headers["Content-Disposition"],
                         'attachment; filename="revenuewatch-admob-monthly.csv"')
        self.assertIn("revenue_eur", response.text)

    def test_revenuecat_export_filename(self):
        fixture = {"aggregation": "m", "metrics": [{"id": "gross", "unit": "EUR",
            "description": "offline fixture", "points": [{"date": "2026-01-01", "value": 10}]}]}
        with patch.object(web, "analytics_data", return_value=fixture):
            response = self.client.get("/api/analytics-export.csv")
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.headers["Content-Disposition"],
                         'attachment; filename="revenuewatch-revenuecat-chart.csv"')
        self.assertIn("2026-01-01,gross,10,EUR,m,offline fixture", response.text)

    def test_combined_export_filename(self):
        fixture = {"period": {"start": "2026-01-01", "end": "2026-01-31"},
                   "revenuecat": {"daily": []}, "admob": {"revenue": None},
                   "combined": {"value": None}}
        with patch.object(web, "cached_dashboard", return_value=fixture):
            response = self.client.get("/api/export.csv")
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.headers["Content-Disposition"],
                         'attachment; filename="revenuewatch-2026-01-01.csv"')

    def test_logo_gallery_read_only_and_bounded(self):
        with self.client.get("/logo-options", follow_redirects=True) as response:
            self.assertEqual(response.status_code, 200)
            self.assertEqual(response.request.path, "/logo-options/")
            self.assertIn("RevenueWatch", response.text)
        with self.client.get("/logo-options/01-signal.svg") as response:
            self.assertEqual(response.status_code, 200)
            self.assertIn("<svg", response.text)
        with self.client.get("/logo-options/options.json") as response:
            self.assertEqual(response.status_code, 200)
            self.assertEqual(len(response.json), 5)
        for path in ("/assets/branding/revenuewatch/index.html",
                     "/logo-options/../../pyproject.toml",
                     "/logo-options/%2e%2e/%2e%2e/index.html"):
            with self.client.get(path) as response:
                self.assertEqual(response.status_code, 404)
        self.assertEqual(self.client.post("/logo-options/").status_code, 405)

    def test_selected_observer_logo(self):
        brand = config.ROOT / "static" / "branding" / "revenuewatch"
        import json
        selected = json.loads((brand / "selected-logo.json").read_text())
        self.assertEqual(selected["selection"], "04A")
        self.assertEqual((brand / "logo.svg").read_text().strip(),
                         (brand / "observer-variations" / "04a-pure.svg").read_text().strip())
        self.assertEqual((brand / "app-icon.png").read_bytes(),
                         (brand / "observer-variations" / "04a-pure.png").read_bytes())
        for path in ("/assets/branding/revenuewatch/logo.svg",
                     "/assets/branding/revenuewatch/logo-mark.svg",
                     "/logo-options/app-icon.png"):
            with self.subTest(path=path), self.client.get(path) as response:
                self.assertEqual(response.status_code, 200)
        with self.client.get("/") as response:
            self.assertIn('rel="icon"', response.text)
            self.assertIn('rel="apple-touch-icon"', response.text)
            self.assertEqual(response.text.count('class="brand-icon"'), 2)
        self.assertIn("04A · Observer Pure", (config.ROOT / "SPEC.md").read_text())

    def test_metadata_and_release_prefix(self):
        metadata = tomllib.loads((config.ROOT / "pyproject.toml").read_text())
        self.assertEqual(metadata["project"]["name"], "revenuewatch-poc")
        self.assertEqual(metadata["project"]["scripts"]["revenuewatch-sync"], "moneta.sync:main")
        # Preserve the old CLI alias and namespace for installed integrations.
        self.assertEqual(metadata["project"]["scripts"]["moneta-sync"], "moneta.sync:main")
        spec = importlib.util.spec_from_file_location("release_builder", config.ROOT / "scripts/build_package.py")
        builder = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(builder)
        self.assertEqual(builder.PREFIX, "revenuewatch-poc/")


if __name__ == "__main__":
    unittest.main()
