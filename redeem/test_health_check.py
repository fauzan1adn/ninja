import json
import unittest
from unittest.mock import MagicMock, patch

from health_check import daily_message, find_issues, report, send_notification


class HealthChecks(unittest.TestCase):
    def test_healthy_watching_and_bounded_claim_wait(self):
        states = {"browser": "active", "watcher": "active"}
        self.assertEqual(find_issues(states, {"status": "watching", "updated_at": 950}, 1000), [])
        self.assertEqual(find_issues(states, {"status": "claiming", "updated_at": 850}, 1000), [])

    def test_dead_service_and_stalled_heartbeat(self):
        issues = find_issues({"browser": "failed", "watcher": "inactive"}, {"status": "watching", "updated_at": 800}, 1000)
        self.assertEqual(len(issues), 3)
        self.assertIn("heartbeat pemantau macet", issues)

    def test_paused_reason_is_reported(self):
        self.assertIn("pemantau berhenti: CAPTCHA", find_issues({}, {"status": "paused", "reason": "CAPTCHA", "updated_at": 999}, 1000))

    def test_missing_webhook_is_explicit_and_sends_nothing(self):
        sender = MagicMock()
        state = report(["watcher mati"], {}, "", sender)
        self.assertEqual(state["delivery"], "unconfigured")
        self.assertNotIn("notified", state)
        sender.assert_not_called()

    def test_alert_dedup_and_recovery(self):
        sender = MagicMock()
        state = report(["watcher mati"], {}, "configured", sender)
        state = report(["watcher mati"], state, "configured", sender)
        self.assertEqual(sender.call_count, 1)
        state = report([], state, "configured", sender)
        self.assertEqual(sender.call_count, 2)
        self.assertEqual(state["notified"], [])
        self.assertIn("kembali sehat", sender.call_args.args[1])

    def test_failed_delivery_is_not_marked_sent_and_secret_is_not_logged(self):
        sender = MagicMock(side_effect=RuntimeError("webhook-secret"))
        with self.assertLogs(level="ERROR") as logs:
            state = report(["watcher mati"], {}, "webhook-secret", sender)
        self.assertEqual(state["delivery"], "failed")
        self.assertNotIn("notified", state)
        self.assertNotIn("webhook-secret", str(logs.output))
        sender.side_effect = None
        report(["watcher mati"], state, "webhook-secret", sender)
        self.assertEqual(sender.call_count, 2)

    def test_webhook_payload_blocks_mentions(self):
        response = MagicMock()
        response.status = 204
        manager = MagicMock()
        manager.__enter__.return_value = response
        with patch("health_check.urllib.request.urlopen", return_value=manager) as opener:
            send_notification("https://discord.com/api/webhooks/123/test-token", "watcher mati")
        request = opener.call_args.args[0]
        self.assertEqual(json.loads(request.data)["allowed_mentions"], {"parse": []})
        self.assertEqual(opener.call_args.kwargs["timeout"], 10)

    def test_daily_report_is_sent_as_a_healthy_status_with_wib_time(self):
        message = daily_message([])
        self.assertIn("WIB", message)
        self.assertIn("Browser dan pemantau aktif", message)

    def test_daily_report_includes_inactive_service(self):
        message = daily_message(["ns-redeem-watcher tidak aktif"])
        self.assertIn("Perlu bantuan", message)
        self.assertIn("ns-redeem-watcher tidak aktif", message)

    def test_non_discord_and_insecure_urls_are_rejected_before_network(self):
        with patch("health_check.urllib.request.urlopen") as opener:
            for url in ("http://discord.com/api/webhooks/123/test", "https://example.com/api/webhooks/123/test", "https://discord.com.evil.test/api/webhooks/x", "https://discord.com/api/users/@me"):
                with self.assertRaises(ValueError):
                    send_notification(url, "test")
            opener.assert_not_called()


if __name__ == "__main__":
    unittest.main()
