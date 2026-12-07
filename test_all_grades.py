import random
import unittest
from unittest.mock import patch

from amf_client import AMFError
from battle_engine import BUFFS, DEBUFFS
from combat_rules import DATA, SKILLS, encounters, enemy_action, equipment
from desktop_runner import GameSession
from mission28 import (play_mission, s_mission_arguments, s_rank_proof, update_arguments,
                       validate_character, xp_for_level)
from mission_catalog import CATEGORIES, dropdown_reason, load_catalog, load_room_catalog, room_lock_reason, unavailable_reason
from test_mission28 import fixture


def high_character():
    character, extra = fixture()
    character.update(character_level=100, character_rank=9, character_xp=xp_for_level(100),
                     character_equipped_weapon=1411, character_mission="11:1:0:1")
    extra["slx"] = "fixture-slx"
    return character, extra


class AllGradeRulesTests(unittest.TestCase):
    def test_all_81_configurations_are_executable_when_level_and_state_allow(self):
        character, extra = high_character()
        rows = load_catalog()
        self.assertEqual(len(rows), 81)
        self.assertEqual({row["grade"] for row in rows}, {"C", "B", "A", "S"})
        for row in rows:
            with self.subTest(mission=row["id"]):
                self.assertEqual(unavailable_reason(row, character, extra), "")
                self.assertEqual(len(row["sourceSha256"]), 64)
                expected = "SLevelMission.finishMission" if row["grade"] == "S" else "CharacterService.updateCharacter"
                self.assertEqual(row["completionService"], expected)
                for seed in (1, 7, 99):
                    groups = encounters(row["battle"], random.Random(seed))
                    self.assertTrue(groups)
                    self.assertTrue(all(1 <= len(group) <= 3 for group in groups))
                    for group in groups:
                        for enemy in group:
                            self.assertIn(enemy["id"], DATA["enemies"])
                below = {**character, "character_level": row["level"] - 1}
                self.assertEqual(unavailable_reason(row, below, extra), f"Butuh level {row['level']}")

    def test_stage_order_collection_and_s_boss_selection(self):
        rows = {row["id"]: row for row in load_catalog()}
        groups = encounters(rows["msn60"]["battle"], random.Random(7))
        self.assertTrue(all(len(group) in (1, 2) for group in groups[:-2]))
        self.assertEqual([e["id"] for e in groups[-2]], ["ene_51", "ene_56", "ene_47"])
        self.assertEqual([e["id"] for e in groups[-1]], ["ene_56", "ene_56", "ene_60"])
        groups = encounters(rows["msn62"]["battle"], random.Random(7))
        self.assertGreaterEqual(len(groups), 5)
        self.assertTrue(all([e["id"] for e in g] == ["ene_69", "ene_69"] for g in groups))
        for mission_id in ("msn47", "msn74", "msn75"):
            rule = rows[mission_id]["battle"]
            engage_groups = encounters(rule["stages"][0] if "stages" in rule else rule, random.Random(7))
            self.assertTrue(all(len(group) == 2 for group in engage_groups))
        groups = encounters(rows["msn82"]["battle"], random.Random(7))
        self.assertTrue(all(group[0]["hp"] == 1200 for group in groups[:-1]))
        self.assertNotIn("hp", groups[-1][0])
        groups = encounters(rows["msn143"]["battle"], random.Random(7))
        self.assertEqual([len(group) for group in groups], [1, 2, 2, 3])
        for seed in range(10):
            groups = encounters(rows["msn274"]["battle"], random.Random(seed))
            self.assertEqual(len(groups), 1)
            self.assertEqual(len({e["id"] for e in groups[0]}), 3)
            groups = encounters(rows["msn277"]["battle"], random.Random(seed))
            self.assertIn(len(groups), (3, 4, 5))
            self.assertEqual([e["id"] for e in groups[-1]], ["ene_454"])
            groups = encounters(rows["msn278"]["battle"], random.Random(seed))
            self.assertEqual(len(groups), 4)
            self.assertEqual([e["id"] for e in groups[-1]], ["ene_459", "ene_458", "ene_456"])

    def test_combat_resolves_every_configured_stage_without_wrong_enemy_ids(self):
        character, _ = high_character()
        # Zero enemy damage isolates path/HP accounting; this is not a live win claim.
        with patch("battle_engine.enemy_action", return_value={"damage": 0}):
            for row in load_catalog():
                with self.subTest(mission=row["id"]):
                    flow, _, stats = play_mission(character, random.Random(7), row)
                    self.assertGreater(stats["hp"], 0)
                    self.assertGreaterEqual(stats["cp"], 0)
                    for battle in flow["battles"]:
                        kills = [step for step in battle["step_log"] if step["side"] == "enemy" and step["hpAfter"] == 0]
                        self.assertEqual(len(kills), len(battle["enemyid"]))
                        self.assertTrue(all(step["tgt"] in battle["enemyid"] for step in kills))

    def test_actual_enemy_models_finish_or_stop_as_a_local_defeat(self):
        character, _ = high_character()
        for row in load_catalog():
            with self.subTest(mission=row["id"]):
                try:
                    _, _, stats = play_mission(character, random.Random(7), row)
                except AMFError as error:
                    self.assertTrue("kalah" in str(error) or "Batas durasi battle" in str(error), str(error))
                else:
                    self.assertGreater(stats["hp"], 0)

    def test_fire_whirl_and_normal_attack_do_not_need_the_old_six_jutsu(self):
        character, extra = fixture()
        character.update(character_level=20, character_rank=1, character_xp=72670,
                         character_equipped_skills=["75"])
        row = next(row for row in load_catalog() if row["id"] == "msn3")
        self.assertEqual(SKILLS[75], (192, 170, "fire"))
        self.assertEqual(unavailable_reason(row, character, extra), "")
        flow, actions, _ = play_mission(character, random.Random(7), row)
        self.assertEqual(actions[0]["action"], "skill75")
        self.assertTrue(flow["battles"])
        character["character_equipped_skills"] = []
        self.assertEqual(unavailable_reason(row, character, extra), "")
        _, actions, _ = play_mission(character, random.Random(7), row)
        self.assertTrue(all(action["action"] == "wpn3" for action in actions))

    def test_plain_equipment_is_supported_and_passive_blocker_is_specific(self):
        character, extra = high_character()
        self.assertEqual(equipment(character)["damage"], 814)
        validate_character(character, extra, require_sasule=False)
        character["character_equipped_accessory"] = 1
        reason = unavailable_reason(load_catalog()[0], character, extra)
        self.assertNotIn("10-20", reason)
        self.assertNotIn("No supported damage jutsu", reason)
        self.assertIn("acsy1", DATA["ACCESSORY"])

    def test_poison_ticks_use_real_hp_logs_and_stun_cannot_report_a_false_win(self):
        character, _ = fixture()
        row = {"id": "fixture", "level": 10, "battle": {"encounters": [[{"id": "ene_04", "type": 1, "hp": 800}]]}}
        action = {"damage": 5, "effect": [{"type": "poison", "duration": 2, "amount": 2}]}
        with patch("battle_engine.enemy_action", return_value=action):
            flow, _, stats = play_mission(character, random.Random(7), row)
        ticks = [step for step in flow["battles"][0]["step_log"] if step["type"] == "debuff"]
        self.assertTrue(ticks)
        self.assertTrue(all(step["effect"] == "poison" and step["dmg"] == -9 for step in ticks))
        self.assertTrue(all(step["hpAfter"] == step["hpBefore"] + step["dmg"] for step in ticks))
        self.assertGreater(stats["hp"], 0)
        action["effect"].append({"type": "stun", "duration": 2})
        with patch("battle_engine.enemy_action", return_value=action), self.assertRaisesRegex(AMFError, "kalah"):
            play_mission(character, random.Random(7), row)

    def test_priority_cooldowns_and_hp_unlock_persist_after_healing(self):
        enemy = {"id": "ene_440", "type": 1}
        cooldowns, unlocked = {}, set()
        action = enemy_action(enemy, 80, 100, .5, cooldowns, random.Random(7), unlocked)
        self.assertEqual(action["action"], "special")
        self.assertEqual(action["effect"][0]["type"], "damage_bonus")
        cooldowns.clear()
        action = enemy_action(enemy, 80, 100, 1.0, cooldowns, random.Random(7), unlocked)
        self.assertEqual(action["action"], "special")
        effects = {effect["type"] for row in DATA["enemies"].values() for action in row.get("actions", [])
                   for effect in (action.get("effect", []) if isinstance(action.get("effect", []), list) else [action["effect"]])}
        self.assertFalse(effects - BUFFS - DEBUFFS)


class SProtocolTests(unittest.TestCase):
    def test_nonce_proof_matches_independent_javascript_vectors(self):
        self.assertEqual(s_rank_proof("fixture-slx", "fixture-nonce"), "ef7ac04b32dc46370b36c8")
        self.assertEqual(s_rank_proof("0123456789abcdef", "fixture-nonce"), "cb06f4e0812b3617a9e233d31fe25609")
        _, extra = high_character()
        args = s_mission_arguments("fixture-session", extra, "msn274", "fixture-nonce")
        self.assertEqual(args[1:5], ["msn274", "cb06f4e0812b3617a9e233d31fe25609", [], 0])
        self.assertNotEqual(args[-1], s_mission_arguments("fixture-session", extra, "msn274", "other-nonce")[-1])

    def make_game(self):
        character, extra = high_character()
        game = GameSession("fixture-session", "fixture-token", [])
        game.character, game.extra, game.base_gold, game.usable = character, extra, 20000, True
        return game

    def test_each_grade_routes_the_selected_mission_to_its_correct_rpc(self):
        for mission in load_catalog():
            with self.subTest(mission=mission["id"]):
                game = self.make_game()
                profile = {**game.character, "character_gold": 20000 + mission["gold"],
                           "character_mission": mission["id"][3:] + ":1:0:1"}

                def load(identifier):
                    self.assertEqual(identifier, game.character["character_id"])
                    game.character, game.usable = profile, True
                    return profile

                if mission["grade"] == "S":
                    responses = [{"status": 1, "slf": "fixture-nonce"}, {"status": 1, "update_inventory": {"add_item_id": ["item1"]}}]
                else:
                    responses = [{"status": 1, "csf": "next-state", "update_inventory": {"xp": game.character["character_xp"], "gold": 20000}},
                                 {"status": 1, "result": [["00087712", "SaSule", 100]]}]
                with patch("desktop_runner.play_mission", return_value=({"battles": []}, [], {})), \
                     patch("desktop_runner.call", side_effect=responses) as rpc, \
                     patch.object(game, "load_character", side_effect=load):
                    result = game.clear(mission)
                methods = [entry.args[0] for entry in rpc.call_args_list]
                if mission["grade"] == "S":
                    self.assertEqual(methods, ["SLevelMission.startMission", "SLevelMission.finishMission"])
                    self.assertEqual(rpc.call_args_list[1].args[1][1], mission["id"])
                    self.assertEqual(game.sequence, 0)
                else:
                    self.assertEqual(methods, ["CharacterService.updateCharacter", "CharacterDAO.getCharactersList"])
                    args = rpc.call_args_list[0].args[1]
                    self.assertEqual(args[8], mission["id"])
                    self.assertEqual(args[3:5], [mission["xp"], mission["gold"]])
                self.assertEqual(result["mission"], mission["id"])
                self.assertEqual(result["goldGained"], mission["gold"])
                self.assertEqual(result["xpGained"], 0)
                self.assertTrue(game.usable)

    def test_s_start_unknown_outcome_is_not_retried_or_finished(self):
        game = self.make_game()
        mission = next(row for row in load_catalog() if row["grade"] == "S")
        with patch("desktop_runner.play_mission", return_value=({}, [], {})), patch("desktop_runner.call", side_effect=AMFError("unknown outcome")) as rpc:
            with self.assertRaises(AMFError):
                game.clear(mission)
            with self.assertRaisesRegex(AMFError, "login ulang"):
                game.clear(mission)
        self.assertFalse(game.usable)
        self.assertEqual(rpc.call_count, 1)

    def test_s_finish_timeout_is_not_retried_and_does_not_load_a_false_success(self):
        game = self.make_game()
        mission = next(row for row in load_catalog() if row["grade"] == "S")
        replies = [{"status": 1, "slf": "fixture-nonce"}, AMFError("unknown finish outcome")]
        with patch("desktop_runner.play_mission", return_value=({}, [], {})), \
             patch("desktop_runner.call", side_effect=replies) as rpc, patch.object(game, "load_character") as load:
            with self.assertRaises(AMFError):
                game.clear(mission)
        self.assertEqual(rpc.call_count, 2)
        load.assert_not_called()
        self.assertFalse(game.usable)

    def test_s_accepts_its_own_reward_ack_when_ordinary_counter_stays_unchanged(self):
        game = self.make_game()
        initial = dict(game.character)
        mission = next(row for row in load_catalog() if row["grade"] == "S")
        profile = {**initial, "character_gold": initial["character_gold"] + 1000}

        def load(identifier):
            game.character, game.usable = profile, True
            return profile

        replies = [{"status": 1, "slf": "fixture-nonce"},
                   {"status": 1, "update_inventory": {"add_item_id": ["item1"]}}]
        with patch("desktop_runner.play_mission", return_value=({}, [], {})), \
             patch("desktop_runner.call", side_effect=replies), patch.object(game, "load_character", side_effect=load):
            result = game.clear(mission)
            self.assertEqual(game.verify(initial, 1, mission["id"]), profile)
        self.assertEqual(result["goldGained"], 1000)
        self.assertTrue(game.usable)

    def test_s_cannot_use_normal_completion_and_requires_s_state(self):
        character, extra = high_character()
        mission = next(row for row in load_catalog() if row["grade"] == "S")
        with self.assertRaisesRegex(AMFError, "SLevelMission"):
            update_arguments("fixture-session", character, extra, {}, mission=mission)
        del extra["slx"]
        self.assertIn("State Grade S", unavailable_reason(mission, character, extra))


class RoomCatalogTests(unittest.TestCase):
    def test_room_catalog_contains_all_232_ids_and_disables_completed_or_unavailable(self):
        rows = load_room_catalog()
        self.assertEqual(len(rows), 232)
        self.assertEqual(set(CATEGORIES), {row["grade"] for row in rows})
        character, extra = high_character()
        character["character_mission"] = "4:1:0:1,11:1:0:1"
        by_id = {row["id"]: row for row in rows}
        self.assertEqual(dropdown_reason(by_id["msn5"], character, extra), "")
        done = {**character, "character_mission": "5:1:0:1"}
        self.assertIn("Special sudah selesai", room_lock_reason(by_id["msn5"], done, extra))
        daily_done = {**character, "character_mission": "152:1:0:20261204"}
        self.assertIn("reset server", room_lock_reason(by_id["msn152"], daily_done, extra))
        self.assertIn("hari ini", room_lock_reason(by_id["msn152"], daily_done, {**extra, "current_date": 20261204}))
        self.assertEqual(room_lock_reason(by_id["msn152"], daily_done, {**extra, "current_date": 20261205}), "")
        self.assertIn("Tidak ditawarkan", room_lock_reason(next(r for r in rows if r["grade"] == "Event"), character, extra))
        self.assertIn("Mission TP", room_lock_reason(by_id["msn170"], character, extra))

    def test_limited_mission_stops_after_one_clear_and_locks_for_session(self):
        import tempfile, threading
        from pathlib import Path
        from desktop_runner import run_loop
        character, extra = high_character()
        character["character_mission"] = "4:1:0:1,11:1:0:1"
        game = GameSession("fixture-session", "fixture-token", [])
        game.character, game.extra, game.base_gold, game.usable = character, extra, 20000, True
        mission = next(row for row in load_room_catalog() if row["id"] == "msn5")
        profile = {**character, "character_xp": character["character_xp"] + mission["xp"],
                   "character_gold": character["character_gold"] + mission["gold"],
                   "character_mission": "4:1:0:1,11:1:0:1,5:1:0:1"}
        responses = [{"status": 1, "csf": "next-csf", "update_inventory": {"xp": profile["character_xp"], "gold": 20000}},
                     {"status": 1, "result": [["00087712", "SaSule", 100]]}]
        with tempfile.TemporaryDirectory() as directory:
            with patch("desktop_runner.play_mission", return_value=({"battles": []}, [], {})), \
                 patch("desktop_runner.call", side_effect=responses), \
                 patch.object(game, "load_character", return_value=profile):
                result = run_loop(game, mission, 10, threading.Event(), lambda *_: None, Path(directory) / "log.csv")
        self.assertEqual(result["completed"], 1)
        self.assertIn("msn5", game.extra["_completed_room_missions"])
        self.assertIn("sesi ini", dropdown_reason(mission, game.character, game.extra))
