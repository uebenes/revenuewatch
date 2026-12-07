import os

"""Synthetic unit fixtures, never customer data. Run python -m unittest -v test_transactions."""
import datetime as dt
import json
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch
import transactions as tx
import sync_transactions as sync


class TransactionTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.patch = patch.object(tx, "ROOT", Path(self.temp.name) / "private")
        self.patch.start()
        import net_model

        self.modelpatch = patch.object(
            net_model, "CONFIG_PATH", Path(self.temp.name) / "net-model.json"
        )
        self.modelpatch.start()
        self.addCleanup(self.modelpatch.stop)
        self.stamp = tx.now_iso()
        self.sub = {
            "id": "sub-fixture",
            "store": "app_store",
            "environment": "production",
            "ownership": "purchased",
            "status": "active",
            "gives_access": True,
            "auto_renewal_status": "will_renew",
            "current_period_ends_at": 1798761600000,
        }
        self.transaction = {
            "id": "test-sale",
            "purchased_at": int(dt.datetime.now(dt.timezone.utc).timestamp() * 1000),
            "product_store_identifier": "annual-fixture",
            "revenue_in_local_currency": {
                "currency": "EUR",
                "gross": 119,
                "tax": 19,
                "commission": 15,
                "proceeds": 85,
            },
            "revenue_in_usd": {"currency": "USD", "gross": 999},
        }
        self.event = {
            "type": "PURCHASES_INITIAL_PURCHASE",
            "body": {
                "transaction_id": "test-sale",
                "store": "APP_STORE",
                "environment": "PRODUCTION",
                "country_code": "DE",
                "period_type": "NORMAL",
                "renewal_number": 1,
                "subscriber_attributes": {"email": "not-for-output@example.test"},
            },
        }

    def tearDown(self):
        self.patch.stop()
        self.temp.cleanup()

    def row(self, events=None):
        return tx.normalize_transaction(
            self.transaction,
            self.sub,
            [self.event] if events is None else events,
            "fixture-private-customer",
            self.stamp,
        )

    def publish(self, rows):
        tx.private_write(
            tx.ROOT / "index.json",
            {
                "items": tx.dedupe(rows),
                "updated_at": self.stamp,
                "indexed_customers": 1,
                "known_customers": 9,
            },
        )

    def test_exact_local_eur_net_provider_separate(self):
        r = self.row()
        self.assertEqual(r["amount_eur"], 119)
        self.assertEqual(r["net_model_eur"], 85)
        self.assertEqual(r["original_currency_revenue"]["proceeds"], 85)
        self.assertEqual(r["type"], "INITIAL_PURCHASE")
        self.assertEqual(r["country"], "DE")
        self.assertFalse(r["subscription"]["historical"])
        text = json.dumps(r)
        self.assertNotIn("fixture-private-customer", text)
        self.assertNotIn("subscriber_attributes", text)
        self.assertNotIn("not-for-output", text)
        self.assertEqual(len(r["id"]), 64)

    def test_no_usd_relabel_or_fx(self):
        self.transaction["revenue_in_local_currency"] = {"currency": "CHF", "gross": 39}
        r = self.row()
        self.assertEqual((r["amount"], r["currency"]), (39, "CHF"))
        self.assertIsNone(r["amount_eur"])
        self.assertIsNone(r["net_model_eur"])
        self.transaction.pop("revenue_in_local_currency")
        r = self.row([])
        self.assertIsNone(r["amount"])
        self.assertIsNone(r["amount_eur"])

    def test_exact_event_historical_eur_fallback(self):
        self.transaction.pop("revenue_in_local_currency")
        self.event["body"].update(
            currency="EUR", price_in_purchased_currency=19.99, price=800
        )
        self.assertEqual(self.row()["amount_eur"], 19.99)

    def test_unmatched_and_cancellation_not_renewal_or_refund(self):
        self.event["type"] = "PURCHASES_CANCELLATION"
        self.event["body"]["cancel_reason"] = "CUSTOMER_SUPPORT"
        r = self.row()
        self.assertEqual(r["type"], "UNKNOWN")
        self.assertEqual(r["status"], "paid")
        self.assertIsNone(r["country"])
        self.assertIsNone(r["event"])
        self.event["type"] = "PURCHASES_RENEWAL"
        self.event["body"]["transaction_id"] = "different-sale"
        self.assertEqual(self.row()["type"], "UNKNOWN")

    def test_refund_exact_only(self):
        refund = {"type": "PURCHASES_REFUND", "body": dict(self.event["body"])}
        r = self.row([self.event, refund])
        self.assertEqual(r["status"], "refunded")
        refund["body"]["transaction_id"] = "different-sale"
        self.assertEqual(self.row([self.event, refund])["status"], "paid")

    def test_exclusions(self):
        for field, value in [
            ("environment", "sandbox"),
            ("ownership", "family_shared"),
            ("store", "promotional"),
        ]:
            with self.subTest(field=field):
                original = self.sub[field]
                self.sub[field] = value
                self.assertIsNone(self.row())
                self.sub[field] = original
        self.event["body"]["is_family_share"] = True
        self.assertIsNone(self.row())

    def test_dedup_transfer_enriches_and_refund_preserved(self):
        missing = self.row([])
        full = self.row()
        missing["status"] = "refunded"
        result = tx.dedupe([missing, full])
        self.assertEqual(len(result), 1)
        self.assertEqual(result[0]["type"], "INITIAL_PURCHASE")
        self.assertEqual(result[0]["status"], "refunded")
        self.sub["store"] = "play_store"
        self.assertNotEqual(self.row([])["id"], full["id"])

    def test_no_index(self):
        result = tx.list_transactions()
        self.assertEqual(result["total"], 0)
        self.assertIsNone(result["summary"]["amount_eur"])
        self.assertFalse(result["coverage"]["complete"])
        self.assertEqual(tx.sync_status()["status"], "no_index")
        self.assertIsNone(tx.get_transaction("missing"))

    def test_pagination_groups_filters_and_privacy(self):
        rows = []
        for index in range(31):
            self.transaction["id"] = "sale-" + str(index)
            rows.append(self.row([]))
        self.publish(rows)
        result = tx.list_transactions({"limit": 25, "page": 1})
        self.assertEqual(
            (result["total"], len(result["items"]), result["has_more"]), (31, 25, True)
        )
        self.assertEqual(result["groups"][0]["count"], 31)
        self.assertEqual(result["summary"]["amount_eur"], 3689)
        self.assertEqual(len(tx.list_transactions({"page": 2})["items"]), 6)
        self.assertEqual(tx.list_transactions({"q": "annual-fixture"})["total"], 31)
        self.assertEqual(tx.list_transactions({"store": "play_store"})["total"], 0)
        self.assertEqual(tx.list_transactions({"type": "RENEWAL"})["total"], 0)
        self.assertEqual(tx.list_transactions({"country": "DE"})["total"], 0)
        self.assertEqual(tx.list_transactions({"limit": 999})["page_size"], 100)
        detail = tx.get_transaction(rows[0]["id"])
        self.assertIn("original_currency_revenue", detail["item"])
        self.assertFalse(detail["coverage"]["complete"])
        self.assertNotIn("fixture-private-customer", json.dumps(detail))
        self.assertEqual(
            (
                tx.ROOT.stat().st_mode & 0o777,
                (tx.ROOT / "index.json").stat().st_mode & 0o777,
            ),
            (0o700, 0o600),
        )

    def test_bounds_and_mixed_currencies(self):
        a = self.row()
        a["date"], a["purchased_at"] = "2026-10-01", "2026-10-01T12:00:00+00:00"
        self.transaction["id"] = "chf-sale"
        self.transaction["revenue_in_local_currency"] = {"currency": "CHF", "gross": 45}
        b = self.row([])
        b["date"], b["purchased_at"] = "2026-10-01", "2026-10-01T13:00:00+00:00"
        self.publish([a, b])
        self.assertEqual(tx.list_transactions()["total"], 0)
        result = tx.list_transactions(
            {"start": "2026-10-01", "end": "2026-10-01", "period": "1m"}
        )
        self.assertEqual(result["total"], 2)
        self.assertEqual(result["summary"]["amount_eur"], 119)
        self.assertTrue(result["groups"][0]["other_currencies"])
        self.assertEqual(
            tx.list_transactions({"start": "2026-10-02", "end": "2026-10-03"})["total"],
            0,
        )
        with self.assertRaises(ValueError):
            tx.list_transactions({"start": "2026-11-02", "end": "2026-10-03"})

    def test_secure_pagination(self):
        for valid in (
            "/projects/proj/customers?limit=100",
            "/v2/projects/proj/customers?after=abc",
            "https://api.revenuecat.com/v2/projects/proj/customers?after=abc",
        ):
            self.assertTrue(sync.safe_path(valid, "proj").startswith("/projects/proj/"))
        for invalid in (
            "https://evil.test/v2/projects/proj/customers",
            "//evil.test/projects/proj/customers",
            "http://api.revenuecat.com/v2/projects/proj/customers",
            "/projects/other/customers",
            "/projects/proj/../customers",
            "https://***@evil.test/v2/projects/proj/customers",
        ):
            with self.subTest(url=invalid), self.assertRaises(ValueError):
                sync.safe_path(invalid, "proj")

    def test_api_only_get_no_redirects_budget_and_loop(self):
        from types import SimpleNamespace

        client = SimpleNamespace(project_id="proj", api_key="synthetic-key")
        reader = sync.Reader(client, max_calls=1)
        response = SimpleNamespace(
            status_code=200,
            json=lambda: {"items": [], "next_page": None},
            close=lambda: None,
        )
        with patch.object(sync.requests, "get", return_value=response) as request:
            self.assertEqual(reader.pages("/projects/proj/customers"), [])
            self.assertFalse(request.call_args.kwargs["allow_redirects"])
            self.assertEqual(reader.calls, 1)
            with self.assertRaises(RuntimeError):
                reader.get("/projects/proj/customers")
            self.assertEqual(request.call_count, 1)
        reader = sync.Reader(client)
        with patch.object(
            reader,
            "get",
            return_value={"items": [], "next_page": "/projects/proj/customers"},
        ):
            with self.assertRaises(RuntimeError):
                reader.pages("/projects/proj/customers")
        with patch.object(
            reader,
            "get",
            return_value={
                "items": [],
                "next_page": "https://evil.test/v2/projects/proj/customers",
            },
        ) as request:
            with self.assertRaises(ValueError):
                reader.pages("/projects/proj/customers")
            self.assertEqual(request.call_count, 1)

    def test_status_partial(self):
        tx.private_write(
            tx.ROOT / "status.json",
            {"status": "partial", "errors": 2, "customer_listing_complete": False},
        )
        self.assertEqual(tx.sync_status()["status"], "partial")
        self.assertEqual(tx.sync_status()["errors"], 2)
        self.assertFalse(tx.sync_status()["complete"])


if __name__ == "__main__":
    unittest.main()
