"""HTTP contract tests; provider/index tests live in test_transactions.py."""

import datetime as dt
import os
import sys
import types
import unittest
from unittest.mock import patch, Mock
from werkzeug.datastructures import MultiDict
import app


class TransactionRouteTests(unittest.TestCase):
    def setUp(self):
        self.env = patch.dict(os.environ, {"MONETA_LAN_NO_AUTH": "1"})
        self.env.start()
        self.stub = types.ModuleType("transactions")
        self.stub.list_transactions = Mock(
            return_value={"items": [], "total": 0, "has_more": False}
        )
        self.stub.get_transaction = Mock(return_value=None)
        self.stub.sync_status = Mock(return_value={"complete": False})
        self.modules = patch.dict(sys.modules, {"moneta.transactions": self.stub})
        self.modules.start()
        self.client = app.app.test_client()

    def tearDown(self):
        self.modules.stop()
        self.env.stop()

    def test_recent_includes_today(self):
        params = app.transaction_params(MultiDict())
        self.assertEqual(
            params["end"], dt.datetime.now(dt.timezone.utc).date().isoformat()
        )
        self.assertEqual(
            (
                dt.date.fromisoformat(params["end"])
                - dt.date.fromisoformat(params["start"])
            ).days,
            29,
        )

    def test_bounds_and_validation(self):
        for query in ("page=0", "limit=101", "period=25m", "page=NaN"):
            self.assertEqual(
                self.client.get("/api/transactions?" + query).status_code, 400, query
            )
        self.assertEqual(self.client.get("/api/transactions/unknown").status_code, 404)
        self.assertEqual(
            self.client.get("/api/transactions/" + "a" * 129).status_code, 400
        )

    def test_list_params(self):
        response = self.client.get(
            "/api/transactions?period=24m&page=2&limit=10&store=app_store&type=RENEWAL&country=DE&q=monthly"
        )
        self.assertEqual(response.status_code, 200)
        params = self.stub.list_transactions.call_args.args[0]
        self.assertEqual(params["page"], 2)
        self.assertEqual(params["limit"], 10)
        self.assertEqual(params["q"], "monthly")
        self.assertEqual(params["country"], "DE")
        self.assertEqual(response.headers["Cache-Control"], "no-store")

    def test_status(self):
        self.assertEqual(
            self.client.get("/api/transactions/status").json, {"complete": False}
        )

    def test_access_policy(self):
        self.assertEqual(
            self.client.get(
                "/api/transactions", environ_base={"REMOTE_ADDR": "8.8.8.8"}
            ).status_code,
            403,
        )
        with patch.dict(os.environ, {"MONETA_LAN_NO_AUTH": "0"}):
            self.assertEqual(self.client.get("/api/transactions").status_code, 401)
            self.assertEqual(
                self.client.get("/api/transactions/status").status_code, 401
            )
            self.assertEqual(self.client.get("/api/transactions/any").status_code, 401)


if __name__ == "__main__":
    unittest.main()
