import random
import threading
import time
import tkinter as tk
import unittest
from unittest.mock import patch

from amf_client import AMFError
from battle_engine import BUFFS, DEBUFFS
from combat_rules import DATA
from desktop_runner import (GameSession, boss_reward_arguments, boss_reward_salt,
                            event_session_proof, run_loop)
from mission_app import MissionApp
from mission_catalog import EVENT_CATALOG, dropdown_reason, unavailable_reason
from mission28 import client_hash, play_mission, xp_for_level
from test_mission28 import fixture


def event_account():
    character, extra = fixture()
    character.update(character_level=50, character_rank=4, character_xp=xp_for_level(50),
                     character_equipped_weapon=1411, character_mission="11:1:0:1")
    extra.update(
        xmas2014_event_enabled=True,
        thanksgiving_event_enabled=True,
        thanksgiving_minigame=True,
        z9t="fixture-z9t-48hex",
        z9f="fixture-z9f-nonce",
        _event_status={
            "christmas_battle": {"remain_heart": 5, "heart_max": 5, "key_number": 0, "area": [5]},
            "christmas_minigame": {"remain_heart": 5, "heart_max": 5},
            "thanksgiving_battle": {"remain_heart": 5, "heart_max": 5},
            "thanksgiving_minigame": {"remain_heart": 5, "heart_max": 5},
        },
    )
    return character, extra


class EventProofAndCombatTests(unittest.TestCase):
    def test_event_proofs_match_independent_javascript_vectors(self):
        self.assertEqual(
            boss_reward_salt("enemy385~0~1", bytes(range(14))),
            "000102030405060708090a0b0c0d767c57b4a682b699858dca4f",
        )
        self.assertEqual(
            event_session_proof("fixture-z9t-48hex", "fixture-z9f-nonce"),
            "d47c9391bb8f4c8e55c08cb89c4c419c69",
        )
        character, extra = event_account()
        args = boss_reward_arguments("fixture-session", character, extra, "enemy385", {"battles": []})
        self.assertEqual(args[1:9], [
            client_hash("fixture-session", "enemy385|0|token,0"),
            "enemy385", 0, ["token", 0], None, "1", "1", '{"battles":[]}',
        ])
        self.assertEqual(args[9], client_hash("fixture-session", '11{"battles":[]}'))
        self.assertEqual(args[11], "d47c9391bb8f4c8e55c08cb89c4c419c69")
        args_seq = boss_reward_arguments("fixture-session", character, extra, "enemy385", {"battles": []}, sequence=1)
        self.assertIsInstance(args_seq[5], str)

    def test_all_11_event_enemies_are_exported_and_simulatable(self):
        character, _ = event_account()
        expected_ids = {f"ene_{n}" for n in (382, 383, 384, 385, 386, 387, 477, 478, 479, 480, 481)}
        self.assertTrue(expected_ids.issubset(DATA["enemies"]))
        for eid in sorted(expected_ids):
            for action in DATA["enemies"][eid].get("actions", []):
                for effect in action.get("effect") or []:
                    self.assertIn(effect["type"], BUFFS | DEBUFFS)
            mission = {"id": eid, "level": 50, "battle": {"encounters": [[{"id": eid, "type": 1}]]}}
            with self.subTest(enemy=eid):
                try:
                    flow, _, stats = play_mission(character, random.Random(7), mission)
                except AMFError as error:
                    self.assertTrue("kalah" in str(error) or "Batas durasi" in str(error), str(error))
                else:
                    self.assertGreater(stats["hp"], 0)
                    self.assertEqual(flow["battles"][0]["enemyid"], [eid])

    def test_new_event_effects_affect_hp_skills_and_buffs(self):
        character, _ = event_account()
        character["character_equipped_skills"] = ["75"]
        row = {"id": "fx", "level": 10, "battle": {"encounters": [[{"id": "ene_04", "type": 1, "hp": 2500}]]}}
        with patch("battle_engine.enemy_action", side_effect=[
            {"damage": 10, "target": "self", "action": "special", "effect": [{"type": "among_rocks", "duration": 2, "amount": 100}]},
            {"damage": 10, "effect": [{"type": "burn_hp", "amount": 10}, {"type": "add_cooldown", "amount": 2}]},
            {"damage": 10, "effect": [{"type": "drain_hp", "amount": 500}]},
            {"damage": 10, "effect": [{"type": "clear_buff_no_random"}]},
        ] + [{"damage": 10}] * 30):
            flow, _, stats = play_mission(character, random.Random(7), row)
        steps = flow["battles"][0]["step_log"]
        self.assertTrue(any(s.get("effect") == "burn_hp" and s["dmg"] < 0 for s in steps))
        self.assertTrue(any(s.get("effect") == "drain_hp" and s["side"] == "enemy" and s["dmg"] > 0 for s in steps))
        self.assertGreater(stats["hp"], 0)


class EventCatalogAndSessionTests(unittest.TestCase):
    def test_event_availability_checks_flags_areas_keys_hearts_and_combat(self):
        character, extra = event_account()
        by_id = {row["id"]: row for row in EVENT_CATALOG}
        self.assertIn("Area 1 belum terbuka", dropdown_reason(by_id["xmas_area1_normal"], character, extra))
        self.assertEqual(dropdown_reason(by_id["xmas_area5_normal"], character, extra), "")
        self.assertEqual(dropdown_reason(by_id["xmas_area5_hard"], character, extra), "")
        self.assertIn("Secret Key", dropdown_reason(by_id["xmas_boss"], character, extra))
        extra["_event_status"]["christmas_battle"]["key_number"] = 1
        self.assertEqual(dropdown_reason(by_id["xmas_boss"], character, extra), "")

        blocked_char = {**character, "bloodline": [{"skill_id": 1}]}
        self.assertIn("bloodline", unavailable_reason(by_id["tg_enemy477"], blocked_char, extra))
        self.assertEqual(unavailable_reason(by_id["tg_minigame"], blocked_char, extra), "")

        no_z9t = {**extra, "z9t": ""}
        self.assertIn("z9t", unavailable_reason(by_id["xmas_area5_normal"], character, no_z9t))
        self.assertEqual(unavailable_reason(by_id["xmas_minigame"], character, no_z9t), "")

        extra["_event_status"]["thanksgiving_minigame"]["remain_heart"] = 0
        self.assertIn("habis", unavailable_reason(by_id["tg_minigame"], character, extra))

    def make_game(self):
        character, extra = event_account()
        game = GameSession("fixture-session", "fixture-token", [["00087712", "SaSule", 50]])
        game.character, game.extra, game.base_gold, game.usable = character, extra, int(character["character_gold"]), True
        return game

    def test_christmas_and_thanksgiving_battle_and_minigame_rpcs(self):
        by_id = {row["id"]: row for row in EVENT_CATALOG}
        cases = [
            ("xmas_area5_hard", "ChristmasEvent2014.getBattleStatus", "ChristmasEvent2014.startBattle", "385,385",
             "ItemDAO.getBossReward", "enemy385,enemy385"),
            ("tg_enemy477", "Thanksgiving2015.getBattleStatus", "Thanksgiving2015.startBattle", "enemy477",
             "ItemDAO.getBossReward", "enemy477"),
        ]
        for task_id, status_rpc, start_rpc, start_arg, finish_rpc, boss_id in cases:
            with self.subTest(task=task_id):
                game = self.make_game()
                after = {**game.character, "character_xp": game.character["character_xp"] + 500,
                         "character_gold": game.character["character_gold"] + 400}
                replies = [
                    {"status": 1, "result": {"remain_heart": 5, "heart_max": 5, "key_number": 0, "area": [5]}, "z9f": "z9f-1"},
                    {"status": 1, "result": 1, "z9f": "z9f-2"},
                    {"status": 1, "z9f": "z9f-3", "reward_get": ["xp_500", "gold_400", "item_855"]},
                ]
                with patch("desktop_runner.play_mission", return_value=({"battles": []}, [], {})), \
                     patch("desktop_runner.call", side_effect=replies) as rpc, \
                     patch.object(game, "load_character", side_effect=lambda _: setattr(game, "character", after) or setattr(game, "usable", True) or after):
                    res = game.clear(by_id[task_id])
                self.assertEqual([c.args[0] for c in rpc.call_args_list], [status_rpc, start_rpc, finish_rpc])
                self.assertEqual(rpc.call_args_list[1].args[1][1], start_arg)
                self.assertEqual(rpc.call_args_list[2].args[1][2], boss_id)
                self.assertEqual(res["xpGained"], 500)
                self.assertEqual(res["goldGained"], 400)
                self.assertEqual(res["rewards"], ["item855"])
                self.assertTrue(game.usable)

        for task_id, status_rpc, start_rpc, finish_rpc, expected_args in (
            ("xmas_minigame", "ChristmasEvent2015.getMiniGameStatus", "ChristmasEvent2015.startMiniGame",
             "ChristmasEvent2015.finishMiniGame", ["fixture-session", 0, "1", client_hash("fixture-session", "01")]),
            ("tg_minigame", "Thanksgiving2015.getMiniGameStatus", "Thanksgiving2015.startMiniGame",
             "Thanksgiving2015.finishMiniGame", ["fixture-session", 0, 3, client_hash("fixture-session", "03")]),
        ):
            with self.subTest(task=task_id):
                game = self.make_game()
                replies = [
                    {"status": 1, "result": {"remain_heart": 5, "heart_max": 5}},
                    {"status": 1, "result": 1},
                    {"status": 1, "reward_get": ["item_930"]},
                ]
                with patch("desktop_runner.call", side_effect=replies) as rpc, \
                     patch.object(game, "load_character", side_effect=lambda _: setattr(game, "usable", True) or game.character):
                    res = game.clear(by_id[task_id])
                self.assertEqual([c.args[0] for c in rpc.call_args_list], [status_rpc, start_rpc, finish_rpc])
                self.assertEqual(rpc.call_args_list[2].args[1], expected_args)
                self.assertEqual(res["rewards"], ["item930"])

    def test_local_defeat_prevents_start_and_loop_stops_when_hearts_reach_zero(self):
        by_id = {row["id"]: row for row in EVENT_CATALOG}
        game = self.make_game()
        with patch("desktop_runner.call", return_value={"status": 1, "result": {"remain_heart": 5, "heart_max": 5, "area": [5]}, "z9f": "z9f-1"}) as rpc, \
             patch("desktop_runner.play_mission", side_effect=AMFError("Battle lokal kalah")):
            with self.assertRaisesRegex(AMFError, "kalah"):
                game.clear(by_id["xmas_area5_normal"])
        self.assertEqual(rpc.call_count, 1)

        game = self.make_game()
        hearts = [2]

        def fake_clear(task):
            hearts[0] -= 1
            game.extra["_event_status"]["thanksgiving_minigame"]["remain_heart"] = hearts[0]
            return {"finishedAt": "2026-12-04T12:00:00+07:00", "mission": task["id"], "name": task["name"],
                    "clearSeconds": 0.1, "level": 50, "xpGained": 0, "goldGained": 0,
                    "xp": game.character["character_xp"], "gold": game.character["character_gold"],
                    "xpRemaining": 0, "rewards": ["item923"]}

        stop = threading.Event()
        with patch.object(game, "clear", side_effect=fake_clear), \
             patch.object(game, "verify", return_value=game.character) as verify:
            out = run_loop(game, by_id["tg_minigame"], 10, stop, lambda *_: None)
        self.assertEqual(out["completed"], 2)
        self.assertFalse(out["stopped"])
        self.assertIn("habis", out["stopReason"])
        verify.assert_called_once()

    def test_uncertain_event_write_locks_session_without_retry(self):
        by_id = {row["id"]: row for row in EVENT_CATALOG}
        game = self.make_game()
        with patch("desktop_runner.call", side_effect=[
            {"status": 1, "result": {"remain_heart": 5, "heart_max": 5}, "z9f": "z9f-1"},
            AMFError("timeout"),
        ]) as rpc:
            with self.assertRaises(AMFError):
                game.clear(by_id["tg_minigame"])
        self.assertFalse(game.usable)
        self.assertEqual(rpc.call_count, 2)


class EventUITests(unittest.TestCase):
    def test_event_dropdowns_show_battle_suboptions_and_minigame(self):
        root = tk.Tk()
        root.withdraw()
        character, extra = event_account()

        class Game:
            characters = [["00087712", "SaSule", 50]]
            usable = True
        game = Game()
        game.character, game.extra = character, extra
        started = []

        def fake_loop(g, mission, count, stop, emit, log_path):
            started.append((mission["id"], count))
            emit("clear", {"clear": 1, "name": mission["name"], "clearSeconds": 0.2,
                           "xpGained": 0, "goldGained": 0, "level": 50, "xp": character["character_xp"],
                           "gold": character["character_gold"], "rewards": ["item925"]})
            return {"completed": 1, "stopped": False, "stopReason": "", "logPath": ""}

        app = MissionApp(root, connector=lambda u, p: game, loop_runner=fake_loop)

        def pump_until(predicate):
            end = time.monotonic() + 3
            while time.monotonic() < end:
                root.update()
                if predicate():
                    return
                time.sleep(0.01)
            self.fail("UI event did not arrive")

        try:
            app.username.set("u")
            app.password.set("p")
            app.login_button.invoke()
            pump_until(lambda: not app.busy)
            self.assertFalse(app.event_mode_choice.winfo_ismapped())

            app.grade.set("Christmas")
            app.event_mode.set("Battle")
            app.refresh_missions()
            self.assertIn("Heart 5/5 · Key 0", app.reason.get())
            self.assertEqual(app.selected_id, "xmas_area5_normal")
            self.assertEqual(app.mission_menu.entrycget(0, "state"), "disabled")
            self.assertEqual(app.mission_menu.entrycget(8, "state"), "normal")
            self.assertEqual(app.mission_menu.entrycget(9, "state"), "normal")
            self.assertEqual(app.mission_menu.entrycget(10, "state"), "disabled")

            app.event_mode.set("Minigame")
            app.refresh_missions()
            self.assertEqual(app.selected_id, "xmas_minigame")
            self.assertFalse(app.start_button.instate(["disabled"]))

            app.grade.set("Thanksgiving")
            app.event_mode.set("Battle")
            app.refresh_missions()
            self.assertEqual(app.selected_id, "tg_enemy477")
            app.mission_menu.invoke(2)
            self.assertEqual(app.selected_id, "tg_enemy479")
            app.mode.set("10")
            app.start_button.invoke()
            pump_until(lambda: not app.busy)
            app.worker.join(2)
            self.assertEqual(started, [("tg_enemy479", 10)])
            row = app.table.get_children()[0]
            self.assertIn("item925", app.table.set(row, "mission"))
        finally:
            if hasattr(app, "worker"):
                app.worker.join(2)
            root.after_cancel(app.poll_id)
            root.destroy()


if __name__ == "__main__":
    unittest.main()
