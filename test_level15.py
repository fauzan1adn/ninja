import csv
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from level15 import run_logged


class LogTests(unittest.TestCase):
    def test_log_appends_timings_balances_and_remaining_xp_without_credentials(self):
        row = {"finishedAt": "2026-12-03T17:00:00+07:00", "mission": "msn28", "missionWinTotal": 8,
               "levelBefore": 11, "level": 11, "clearSeconds": 1.25, "xpGained": 335,
               "goldGained": 150, "xp": 14140, "gold": 25915, "xpRemaining": 15931,
               "estimatedMissionsRemaining": 48}

        def play(username, password, target_level, progress):
            progress(row)
            return {"completed": 1, "level": target_level}

        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "missions.csv"
            with patch("level15.run_to_level", side_effect=play), patch("builtins.print"):
                run_logged("fixture-user", "fixture-password", path)
                run_logged("fixture-user", "fixture-password", path)
            with path.open(newline="", encoding="utf-8") as stream:
                rows = list(csv.DictReader(stream))
            self.assertEqual(len(rows), 2)
            self.assertEqual(rows[0]["clearSeconds"], "1.25")
            self.assertEqual(rows[0]["xpRemaining"], "15931")
            self.assertEqual(rows[1]["gold"], "25915")
            self.assertNotIn("fixture-password", path.read_text())
            self.assertNotIn("fixture-user", path.read_text())


if __name__ == "__main__":
    unittest.main()
