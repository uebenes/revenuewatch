"""Offline architecture, configuration, transport and factory contracts."""

import json
import os
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch, Mock
from moneta import config, transactions, net_model, web
from moneta.providers.revenuecat import (
    RevenueCatClient,
    RevenueCatError,
    load_env_file,
    totals,
    last_values,
    store_breakdown,
)


class PortabilityTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.directory = Path(self.temp.name)
        self.env = patch.dict(
            os.environ,
            {
                "MONETA_DATA_DIR": str(self.directory),
                "MONETA_ENV_FILE": str(self.directory / "missing.env"),
                "MONETA_LAN_NO_AUTH": "1",
                "MONETA_ALLOWED_HOSTS": "localhost,127.0.0.1",
                "MONETA_TRUSTED_NETWORKS": "127.0.0.0/8,192.0.2.0/24",
                "REVENUECAT_API_KEY": "",
            },
        )
        self.env.start()
        self.addCleanup(self.env.stop)

    def test_dynamic_paths_and_private_modes(self):
        self.assertEqual(config.data_dir(), self.directory)
        net_model.save_model({"vat_percent": 20, "store_fee_percent": 30})
        self.assertEqual(net_model.modeled_net(120), 70)
        transactions.private_write(
            transactions.index_root() / "index.json", {"items": []}
        )
        for path in [
            self.directory / "net-model.json",
            self.directory / "transactions/index.json",
        ]:
            self.assertEqual(path.stat().st_mode & 0o777, 0o600)
            self.assertEqual(path.parent.stat().st_mode & 0o777, 0o700)

    def test_factory_without_credentials_and_local_settings(self):
        application = web.create_app({"TESTING": True})
        with patch.object(
            RevenueCatClient,
            "request",
            side_effect=AssertionError("unexpected network"),
        ):
            client = application.test_client()
            self.assertEqual(client.get("/api/settings").status_code, 200)
            self.assertFalse(
                client.get("/api/settings").json["revenuecat"]["configured"]
            )
            response = client.get("/api/analytics?period=last_month&metric=gross")
            self.assertEqual(response.status_code, 503)
            self.assertEqual(response.json["status"], "unavailable")

    def test_explicit_peer_policy(self):
        client = web.create_app({"TESTING": True}).test_client()
        self.assertEqual(
            client.get(
                "/api/settings", environ_base={"REMOTE_ADDR": "192.0.2.7"}
            ).status_code,
            200,
        )
        self.assertEqual(
            client.get(
                "/api/settings",
                environ_base={"REMOTE_ADDR": "192.168.188.7"},
                headers={"X-Forwarded-For": "127.0.0.1"},
            ).status_code,
            403,
        )
        self.assertEqual(
            client.get("/api/settings", headers={"Host": "evil.example"}).status_code,
            400,
        )

    def test_assets_restrict_extensions_and_traversal(self):
        client = web.create_app({"TESTING": True}).test_client()
        for path in ("/assets/../app.py", "/assets/index.html", "/assets/no-such.js"):
            with client.get(path) as response:
                self.assertEqual(response.status_code, 404)
        with client.get("/assets/app.js") as response:
            self.assertEqual(response.status_code, 200)

    def test_env_file_never_overrides_environment(self):
        path = self.directory / "test.env"
        path.write_text("REVENUECAT_API_KEY=not-a-real-key\nMONETA_PORT='9876'\n")
        with patch.dict(
            os.environ, {"REVENUECAT_API_KEY": "explicit", "MONETA_PORT": "8791"}
        ):
            load_env_file(path)
            self.assertEqual(os.environ["REVENUECAT_API_KEY"], "explicit")
            self.assertEqual(config.port(), 8791)

    def test_provider_rejects_external_and_other_project_pages(self):
        client = RevenueCatClient("unit-key", "project")
        with patch("requests.get", side_effect=AssertionError("must not fetch")):
            for path in (
                "https://evil.example/projects/project/customers",
                "/projects/other/customers",
                "/projects/project/../other",
                "http://api.revenuecat.com/v2/projects/project/customers",
            ):
                with self.assertRaises(RevenueCatError):
                    client.request(path)

    def test_provider_get_eur_no_redirect_and_closes(self):
        response = Mock(status_code=200)
        response.json.return_value = {"values": []}
        response.__enter__ = Mock(return_value=response)
        response.__exit__ = Mock(return_value=False)
        import datetime as dt

        with patch("requests.get", return_value=response) as get:
            RevenueCatClient("unit-key", "project").chart(
                "revenue", dt.date(2026, 1, 1), dt.date(2026, 1, 31)
            )
        self.assertEqual(get.call_args.kwargs["params"]["currency"], "EUR")
        self.assertFalse(get.call_args.kwargs["allow_redirects"])
        response.__exit__.assert_called_once()

    def test_chart_reductions_exclude_incomplete_and_segments(self):
        chart = {
            "measures": [{"display_name": "Revenue"}],
            "segments": [{"is_total": True}, {"display_name": "App Store"}],
            "values": [
                {"cohort": 1, "segment": 0, "value": 10},
                {"cohort": 2, "segment": 0, "value": 20},
                {"cohort": 3, "segment": 0, "value": 99, "incomplete": True},
                {"cohort": 1, "segment": 1, "value": 30},
            ],
        }
        self.assertEqual(totals(chart), {"Revenue": 30})
        self.assertEqual(last_values(chart), {"Revenue": 20})
        self.assertEqual(store_breakdown(chart)[0]["revenue"], 30)

    def test_interrupted_full_sync_keeps_index_and_resumes(self):
        from moneta import sync
        from types import SimpleNamespace
        from contextlib import redirect_stdout
        import io

        args = SimpleNamespace(
            full=True,
            quick=False,
            resume=False,
            max_calls=2,
            max_customers=100,
            since=None,
        )
        folder = transactions.index_root()
        transactions.private_write(
            folder / "index.json", {"items": [], "updated_at": "previous-publication"}
        )
        with (
            patch.dict(
                os.environ,
                {"REVENUECAT_API_KEY": "unit-key", "REVENUECAT_PROJECT_ID": "project"},
            ),
            patch.object(
                sync.Reader,
                "get",
                return_value={"items": [{"id": "customer"}], "next_page": None},
            ),
            patch.object(sync.Reader, "pages", side_effect=RuntimeError("interrupted")),
            redirect_stdout(io.StringIO()),
        ):
            self.assertEqual(sync.run(args), 1)
        self.assertEqual(
            transactions.read_json(folder / "index.json", {})["updated_at"],
            "previous-publication",
        )
        self.assertFalse(
            transactions.read_json(folder / "checkpoint.json", {})["finished"]
        )
        args.resume = True
        with (
            patch.dict(
                os.environ,
                {"REVENUECAT_API_KEY": "unit-key", "REVENUECAT_PROJECT_ID": "project"},
            ),
            patch.object(
                sync.Reader,
                "get",
                side_effect=AssertionError("listing already complete"),
            ),
            patch.object(sync.Reader, "pages", return_value=[]),
            redirect_stdout(io.StringIO()),
        ):
            self.assertEqual(sync.run(args), 0)
        self.assertTrue(
            transactions.read_json(folder / "index.json", {})["coverage_complete"]
        )
        self.assertTrue(transactions.sync_status()["complete"])

    def test_quick_sync_never_claims_full_coverage(self):
        from moneta import sync
        from types import SimpleNamespace
        from contextlib import redirect_stdout
        import io

        args = SimpleNamespace(
            full=False,
            quick=True,
            resume=False,
            max_calls=2,
            max_customers=100,
            since=None,
        )
        with (
            patch.dict(
                os.environ,
                {"REVENUECAT_API_KEY": "unit-key", "REVENUECAT_PROJECT_ID": "project"},
            ),
            patch.object(
                sync.Reader, "get", return_value={"items": [], "next_page": None}
            ),
            redirect_stdout(io.StringIO()),
        ):
            self.assertEqual(sync.run(args), 0)
        self.assertFalse(transactions.sync_status()["complete"])

    def test_compatibility_modules_are_real_implementations(self):
        import analytics, admob_analytics, transactions as facade, net_model as model_facade
        from moneta import analytics as implementation, admob

        self.assertIs(analytics, implementation)
        self.assertIs(admob_analytics, admob)
        self.assertIs(facade, transactions)
        self.assertIs(model_facade, net_model)


if __name__ == "__main__":
    unittest.main()

