import copy
import json
import random
import unittest
from unittest.mock import patch

from amf_client import AMFError
from desktop_runner import GameSession
from mission28 import client_hash, enemy_stats, level_for_xp, mission_record, play_mission, update_arguments
from mission_catalog import load_catalog, unavailable_reason
from test_mission28 import fixture
from tools.export_battle_rules import extract


class SelectedMissionTests(unittest.TestCase):
    def setUp(self):
        self.catalog = load_catalog()
        self.character, self.extra = fixture()
        self.character.update(character_level=15, character_xp=30220, character_earth=5,
                              character_mission="11:1:0:1")

    def test_all_thirty_missions_up_to_level15_have_real_battle_rules(self):
        eligible = [m for m in self.catalog if m["level"] <= 15]
        self.assertEqual(len(eligible), 30)
        for mission in eligible:
            with self.subTest(mission=mission["id"]):
                self.assertEqual(unavailable_reason(mission, self.character, self.extra), "")
                for seed in (0, 7, 99):
                    flow, actions, stats = play_mission(self.character, random.Random(seed), mission)
                    self.assertGreater(stats["hp"], 0)
                    self.assertGreaterEqual(stats["cp"], 0)
                    configured = mission["battle"]["encounters"]
                    if "engage" in mission["battle"]:
                        bounds = mission["battle"]["engage"]
                        self.assertGreaterEqual(len(flow["battles"]), bounds["min"])
                        self.assertLessEqual(len(flow["battles"]), bounds["max"])
                        configured = configured * len(flow["battles"])
                    self.assertEqual(len(flow["battles"]), len(configured))
                    for battle, enemies in zip(flow["battles"], configured):
                        self.assertEqual(battle["enemyid"], [e["id"] for e in enemies])
                        kills = [s for s in battle["step_log"] if s["side"] == "enemy" and s["hpAfter"] == 0]
                        self.assertEqual(len(kills), len(enemies))
                        for step in battle["step_log"]:
                            self.assertGreater(step["hpBefore"], 0)
                            self.assertEqual(step["hpAfter"], max(0, step["hpBefore"] + step["dmg"]))
                    self.assertTrue(actions)

    def test_each_mission_uses_its_own_identity_reward_state_and_proof(self):
        for mission in self.catalog:
            if not mission.get("battle") or mission["grade"] == "S":
                continue
            with self.subTest(mission=mission["id"]):
                with patch("mission28.result_proof", return_value="fixture-proof") as proof:
                    args = update_arguments("fixture-session", self.character, self.extra,
                                            {"battles": []}, 4, mission)
                self.assertEqual(args[8], mission["id"])
                self.assertEqual(args[3:5], [mission["xp"], mission["gold"]])
                state = client_hash(args[0], "loadSwf")
                for value in (f"1_setMission_[object Mission_{mission['id'][3:]}]_", "2_setEventData_", "3_completeMission_"):
                    state = client_hash(args[0], value + state)
                self.assertEqual(args[12], state)
                proof.assert_called_once_with(f"00087712|{mission['xp']}|{mission['gold']}|{mission['id']}|{args[15]}")
                self.assertEqual(args[9], client_hash(args[0], args[:9] + [0, state]))
                self.assertEqual(args[10], client_hash(args[0], "4"))
        self.extra["emblem_xp_bonus_times"] = 1
        mission = next(m for m in self.catalog if m["id"] == "msn3")
        args = update_arguments("fixture-session", self.character, self.extra, {}, mission=mission)
        self.assertEqual(args[3:5], [52, 30])

    def test_backend_submits_selected_mission_for_all_level15_choices(self):
        for mission in self.catalog:
            if mission["level"] > 15:
                continue
            with self.subTest(mission=mission["id"]):
                game = GameSession("fixture-session", "fixture-token", [])
                game.character, game.extra = copy.deepcopy(self.character), copy.deepcopy(self.extra)
                game.base_gold, game.usable = 20000, True
                xp = self.character["character_xp"] + mission["xp"]
                responses = [{"status": 1, "csf": "next-state", "update_inventory": {"xp": xp, "gold": 20000}},
                             {"status": 1, "result": [["00087712", "SaSule", level_for_xp(xp)]]}]
                rng = random.Random(7)
                with patch("mission28.random.Random", return_value=rng), patch("desktop_runner.call", side_effect=responses) as rpc:
                    result = game.clear(mission)
                method, args = rpc.call_args_list[0].args
                self.assertEqual(method, "CharacterService.updateCharacter")
                self.assertEqual(args[8], mission["id"])
                self.assertEqual(result["mission"], mission["id"])
                self.assertEqual((result["xpGained"], result["goldGained"]), (mission["xp"], mission["gold"]))
                self.assertTrue(json.loads(args[16])["battles"])
                self.assertEqual(game.extra["csf"], "next-state")

    def test_multi_enemy_battle_and_training_dummy_override(self):
        antidote = next(m for m in self.catalog if m["id"] == "msn15")
        flow, _, _ = play_mission(self.character, random.Random(7), antidote)
        self.assertEqual(len(flow["battles"]), 1)
        self.assertEqual(flow["battles"][0]["enemyid"], ["ene_08", "ene_08"])
        for enemy_type, expected in ((1, (10, 11, 2)), (2, (15, 10, 3)), (3, (10, 11, 1)),
                                     (4, (10, 12, 3)), (5, (60, 13, 4))):
            self.assertEqual(enemy_stats({"type": enemy_type}, 1), expected)
        self.assertEqual(enemy_stats({"type": 5}, 10), (605, 27, 25))
        self.assertEqual(enemy_stats({"type": 1, "hp": 10}, 15)[0], 10)

    def test_final_verification_rejects_an_escort_increment_for_a_different_mission(self):
        initial = {**self.character, "character_mission": "28:56:0:56,3:2:0:2"}
        game = GameSession("fixture-session", "fixture-token", [])
        game.character, game.usable = dict(initial), True
        wrong = {**initial, "character_mission": "28:59:0:59,3:2:0:2"}
        with patch.object(game, "load_character", return_value=wrong):
            with self.assertRaisesRegex(AMFError, "Profil akhir"):
                game.verify(initial, 3, "msn3")
        correct = {**initial, "character_mission": "28:56:0:56,3:5:0:5"}
        with patch.object(game, "load_character", return_value=correct):
            self.assertEqual(game.verify(initial, 3, "msn3"), correct)
        self.assertEqual(mission_record(correct, "msn3"), (5, 0, 5))
        self.assertEqual(mission_record(correct), (56, 0, 56))

    def test_local_loss_does_not_submit_a_victory(self):
        mission = next(m for m in self.catalog if m["id"] == "msn40")
        game = GameSession("fixture-session", "fixture-token", [])
        game.character, game.extra, game.usable = self.character, self.extra, True
        with patch("desktop_runner.play_mission", side_effect=AMFError("Local battle was lost")), patch("desktop_runner.call") as rpc:
            with self.assertRaisesRegex(AMFError, "lost"):
                game.clear(mission)
        rpc.assert_not_called()


class RuleExportTests(unittest.TestCase):
    def test_export_preserves_enemy_groups_and_resolves_positional_enemy(self):
        enemy = 'this._enemyType = 1; public function getBattleAction() {"action":"attack"} internal function frame1()'
        enemies = {"Ene_04": enemy, "Ene_05": enemy}
        source = '"type":"map_mission", "enemies":[{"enemies":[EnemyData.getInstance().getByClass("Ene_04"),EnemyData.getInstance().getByClass("Ene_05")]}]'
        battle = extract(source, enemies, ["Ene_05"])
        self.assertEqual(battle["encounters"], [[{"id": "ene_04", "type": 1}, {"id": "ene_05", "type": 1}]])
        engage = '"type":"engage"; this.minEngageNum = 1; this.maxEngageNum = 2; public function get enemies() { return [EnemyData.getInstance().getByPos(0)]; }'
        battle = extract(engage, enemies, ["Ene_05"])
        self.assertEqual(battle["encounters"], [[{"id": "ene_05", "type": 1}]])
        self.assertEqual(battle["engage"], {"min": 1, "max": 2})

    def test_export_rejects_an_enemy_with_effects(self):
        source = '"enemies":[EnemyData.getInstance().getByClass("Ene_04")]'
        enemy = 'this._enemyType = 1; public function getBattleAction() {"action":"attack","effect":[]} internal function frame1()'
        with self.assertRaisesRegex(ValueError, "Unsupported enemy action"):
            extract(source, {"Ene_04": enemy}, [])
