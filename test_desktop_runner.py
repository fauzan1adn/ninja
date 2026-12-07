import csv
import tempfile
import threading
import unittest
from pathlib import Path
from unittest.mock import patch

from amf_client import AMFError
from desktop_runner import GameSession, run_loop
from mission_catalog import load_catalog, unavailable_reason
from test_mission28 import fixture
from mission28 import xp_for_level


class CatalogTests(unittest.TestCase):
    def test_public_catalog_contains_each_grade_and_correct_escort(self):
        catalog = load_catalog()
        self.assertEqual({m["grade"] for m in catalog}, {"C", "B", "A", "S"})
        escort = next(m for m in catalog if m["id"] == "msn28")
        self.assertEqual((escort["grade"], escort["level"], escort["name"]), ("C", 10, "Escort the Merchant"))
        character, extra = fixture()
        self.assertEqual(unavailable_reason(escort, character, extra), "")
        higher = next(m for m in catalog if m["level"] == 16)
        character["character_level"] = 15
        self.assertEqual(unavailable_reason(higher, character, extra), "Butuh level 16")
        character["character_level"] = 16
        self.assertEqual(unavailable_reason(higher, character, extra), "")

    def test_another_accounts_identity_is_not_hardcoded_for_supported_gear(self):
        character, extra = fixture()
        character.update(character_id="000999", character_name="Another")
        mission = next(m for m in load_catalog() if m["id"] == "msn28")
        self.assertEqual(unavailable_reason(mission, character, extra), "")


class BackendTests(unittest.TestCase):
    def make_game(self):
        character, extra = fixture()
        game = GameSession("fixture-session", "fixture-token", [["00087712", "SaSule", 10]])
        game.character, game.extra, game.base_gold, game.usable = character, extra, 20000, True
        mission = next(m for m in load_catalog() if m["id"] == "msn28")
        return game, mission

    def test_clear_uses_server_reward_and_rolls_state(self):
        game, mission = self.make_game()
        responses = [{"status": 1, "csf": "next-state", "update_inventory": {"xp": 11795, "gold": 20000}},
                     {"status": 1, "result": [["00087712", "SaSule", 10]]}]
        with patch("desktop_runner.call", side_effect=responses) as rpc:
            result = game.clear(mission)
        self.assertEqual(result["xp"], 11795)
        self.assertEqual(result["gold"], 20150)
        self.assertEqual(game.extra["csf"], "next-state")
        self.assertEqual(game.sequence, 1)
        self.assertTrue(game.usable)
        self.assertEqual(rpc.call_count, 2)

    def test_crossing_to20_then_gold_only_clear_keeps_session_usable(self):
        mission = next(m for m in load_catalog() if m["id"] == "msn44")
        for server_xp in (72670, xp_for_level(20)):
            with self.subTest(server_xp=server_xp):
                game, _ = self.make_game()
                game.character.update(character_level=19, character_rank=1, character_xp=72220)
                responses = [{"status": 1, "csf": "state20", "update_inventory": {"xp": server_xp, "gold": 20000}},
                             {"status": 1, "result": [["00087712", "SaSule", 20]]},
                             {"status": 1, "csf": "state20-next", "update_inventory": {"xp": server_xp, "gold": 20000}},
                             {"status": 1, "result": [["00087712", "SaSule", 20]]}]
                with patch("desktop_runner.call", side_effect=responses) as rpc:
                    first = game.clear(mission)
                    second = game.clear(mission)
                self.assertEqual(first["level"], 20)
                self.assertEqual(first["xpGained"], server_xp - 72220)
                self.assertEqual(second["xpGained"], 0)
                self.assertEqual(second["xpRemaining"], 0)
                self.assertEqual(second["gold"], 20450)
                self.assertEqual(second["goldGained"], 225)
                self.assertEqual(rpc.call_args_list[2].args[1][2], 20)
                self.assertTrue(game.usable)
                self.assertEqual(game.sequence, 2)

    def test_zero_xp_before_rank_cap_is_still_rejected_without_retry(self):
        game, mission = self.make_game()
        game.character["character_rank"] = 1
        response = {"status": 1, "csf": "next-state", "update_inventory": {"xp": 11460, "gold": 20000}}
        with patch("desktop_runner.call", return_value=response) as rpc:
            with self.assertRaisesRegex(AMFError, "Reward belum terkonfirmasi"):
                game.clear(mission)
        self.assertEqual(rpc.call_count, 1)
        self.assertFalse(game.usable)

    def test_until_stop_at_level20_logs_zero_xp_gold_and_verifies_final_clear(self):
        game, mission = self.make_game()
        game.character.update(character_level=20, character_rank=1, character_xp=72670)
        stop = threading.Event()
        writes = []

        def server(method, args):
            if method == "CharacterService.updateCharacter":
                writes.append(args)
                return {"status": 1, "csf": f"state-{len(writes)}",
                        "update_inventory": {"xp": 72670, "gold": 20000}}
            self.assertEqual(method, "CharacterDAO.getCharactersList")
            return {"status": 1, "result": [["00087712", "SaSule", 20]]}

        def emit(kind, data):
            if kind == "clear" and data["clear"] == 2:
                stop.set()

        final = {**game.character, "character_gold": 20300, "character_mission": "28:2:0:2"}
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "cap.csv"
            with patch("desktop_runner.call", side_effect=server), patch.object(game, "load_character", return_value=final) as verify:
                result = run_loop(game, mission, None, stop, emit, path)
            with path.open(newline="") as stream:
                rows = list(csv.DictReader(stream))
        self.assertTrue(result["stopped"])
        self.assertEqual(result["completed"], 2)
        self.assertEqual(len(writes), 2)
        self.assertEqual([row["xpGained"] for row in rows], ["0", "0"])
        self.assertEqual([row["xpRemaining"] for row in rows], ["0", "0"])
        self.assertEqual([row["gold"] for row in rows], ["20150", "20300"])
        verify.assert_called_once_with("00087712")
        self.assertTrue(game.usable)

    def test_unknown_result_invalidates_session_and_is_never_retried(self):
        game, mission = self.make_game()
        with patch("desktop_runner.call", side_effect=AMFError("outcome unknown")) as rpc:
            with self.assertRaises(AMFError):
                game.clear(mission)
            with self.assertRaisesRegex(AMFError, "login ulang"):
                game.clear(mission)
        self.assertFalse(game.usable)
        self.assertEqual(rpc.call_count, 1)

    def test_unsupported_mission_never_submits_result(self):
        game, _ = self.make_game()
        mission = dict(next(m for m in load_catalog() if m["grade"] == "B"))
        game.character["character_level"] = mission["level"]
        del mission["battle"]
        with patch("desktop_runner.call") as rpc:
            with self.assertRaises(AMFError):
                game.clear(mission)
        rpc.assert_not_called()


class LoopTests(unittest.TestCase):
    def fake_game(self):
        class FakeGame:
            character, _ = fixture()
            calls = 0
            verified = None

            def clear(self, mission):
                self.calls += 1
                return {"finishedAt": "fixture", "mission": "msn28", "name": "Escort the Merchant",
                        "clearSeconds": 1.5, "level": 10, "xpGained": 335, "goldGained": 150,
                        "xp": 11460 + self.calls * 335, "gold": 20000 + self.calls * 150}

            def verify(self, initial, completed, mission_id):
                self.verified = completed
                self.verified_mission = mission_id
        return FakeGame()

    def test_fixed_counts_and_csv_each_clear(self):
        for count in (3, 10):
            game = self.fake_game()
            with tempfile.TemporaryDirectory() as directory:
                path = Path(directory) / "log.csv"
                result = run_loop(game, {"id": "msn28"}, count, threading.Event(), lambda *args: None, path)
                with path.open(newline="") as stream:
                    rows = list(csv.DictReader(stream))
            self.assertEqual(game.calls, count)
            self.assertEqual(game.verified, count)
            self.assertEqual(game.verified_mission, "msn28")
            self.assertEqual(result["completed"], count)
            self.assertEqual(len(rows), count)
            self.assertEqual(rows[-1]["clear"], str(count))

    def test_stop_during_mission_waits_for_success_then_verification(self):
        game = self.fake_game()
        entered, release, stop = threading.Event(), threading.Event(), threading.Event()
        original = game.clear
        events, result = [], []

        def active(mission):
            entered.set()
            if not release.wait(3):
                raise AssertionError("Test battle was not released")
            return original(mission)

        game.clear = active
        with tempfile.TemporaryDirectory() as directory:
            thread = threading.Thread(target=lambda: result.append(run_loop(
                game, {"id": "msn28"}, None, stop, lambda *args: events.append(args), Path(directory) / "log.csv")))
            thread.start()
            try:
                self.assertTrue(entered.wait(2))
                stop.set()
                self.assertTrue(thread.is_alive())
                self.assertIsNone(game.verified)
            finally:
                release.set()
                thread.join(3)
            self.assertFalse(thread.is_alive())
        self.assertEqual(game.calls, 1)
        self.assertEqual(game.verified, 1)
        self.assertTrue(result[0]["stopped"])
        self.assertEqual(sum(kind == "clear" for kind, _ in events), 1)

    def test_stop_before_first_mission_does_not_start_one(self):
        game, stop = self.fake_game(), threading.Event()
        stop.set()
        with tempfile.TemporaryDirectory() as directory:
            result = run_loop(game, {}, None, stop, lambda *args: None, Path(directory) / "log.csv")
        self.assertEqual(result["completed"], 0)
        self.assertEqual(game.calls, 0)
