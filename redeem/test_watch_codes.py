import tempfile
import unittest
from pathlib import Path

from watch_codes import extract_codes, mark_baseline, needs_baseline, open_ledger, pause, remember


class WatcherChecks(unittest.TestCase):
    def test_gift_codes_from_real_message_formats(self):
        text = "Hello @Ninjas **GCDV-2CJM-GR3Y-X8M5** https://ninjasaga.cc/redeem"
        self.assertEqual(extract_codes(text), ["GCDV-2CJM-GR3Y-X8M5"])
        self.assertEqual(extract_codes("Redeem Code: dbbf-kc8p-uf93-f567"), ["DBBF-KC8P-UF93-F567"])

    def test_stamina_and_malformed_codes_are_ignored(self):
        for text in ("YUDAICARE25STS10", "NSCCFREE100ROLLS", "AGCDV-2CJM-GR3Y-X8M5", "GCDV-2CJM-GR3Y-X8M5-ABCD"):
            self.assertEqual(extract_codes(text), [])

    def test_repeated_code_is_extracted_once(self):
        self.assertEqual(extract_codes("GCDV-2CJM-GR3Y-X8M5 gcdv-2cjm-gr3y-x8m5"), ["GCDV-2CJM-GR3Y-X8M5"])

    def test_claim_intent_survives_restart_and_is_account_specific(self):
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder) / "claims.sqlite3"
            database = open_ledger(path)
            self.assertTrue(remember(database, "one", "GCDV-2CJM-GR3Y-X8M5", "attempting"))
            database.close()
            database = open_ledger(path)
            self.assertFalse(remember(database, "one", "GCDV-2CJM-GR3Y-X8M5", "attempting"))
            self.assertTrue(remember(database, "two", "GCDV-2CJM-GR3Y-X8M5", "attempting"))
            self.assertEqual(database.execute("SELECT state FROM codes WHERE account='one'").fetchone()[0], "attempting")
            database.close()

    def test_baseline_runs_once_then_new_codes_can_be_claimed_after_restart(self):
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder) / "claims.sqlite3"
            database = open_ledger(path)
            self.assertTrue(needs_baseline(database, "one"))
            mark_baseline(database, "one")
            database.close()
            database = open_ledger(path)
            self.assertFalse(needs_baseline(database, "one"))
            self.assertTrue(remember(database, "one", "AAAA-BBBB-CCCC-DDDD", "attempting"))
            database.close()

    def test_existing_installation_keeps_its_baseline(self):
        database = open_ledger(":memory:")
        remember(database, "one", "AAAA-BBBB-CCCC-DDDD", "existing_at_start")
        self.assertFalse(needs_baseline(database, "one"))
        self.assertTrue(needs_baseline(database, "another-account"))
        database.close()

    def test_pause_survives_restart(self):
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder) / "claims.sqlite3"
            database = open_ledger(path)
            pause(database, "one", "rejected once")
            database.close()
            database = open_ledger(path)
            self.assertEqual(database.execute("SELECT reason FROM control WHERE account='one'").fetchone()[0], "rejected once")
            database.close()


if __name__ == "__main__":
    unittest.main()
