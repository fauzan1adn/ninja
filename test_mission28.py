import copy
import json
import random
import unittest
from unittest.mock import patch

from amf_client import AMFError
from mission28 import (KEY_FIELDS, choose_skill, client_hash, client_string,
                       level_for_xp, mission_record, play_mission, result_proof,
                       run_once, run_to_level, select_character, session_keys, session_proof, update_arguments,
                       validate_character, xp_to_next_level, xp_for_level,
                       level_for_character_xp)


def fixture():
    character = {"character_id": "00087712", "character_name": "SaSule", "character_level": 10,
                 "character_xp": 11460, "character_gold": 20000, "character_mission": "",
                 "character_equipped_weapon": 3, "character_equipped_back_item": 687,
                 "character_equipped_accessory": "0", "character_equipped_body_set": 7,
                 "character_fire": 5, "character_equipped_skills": ["53", "47", "21", "18", "56", "51"]}
    extra = {"csf": "fixture-csf", "q7t": "fixture-q7t", "player_pet": [], "emblem_xp_bonus_times": 0}
    for value in KEY_FIELDS:
        decoded = "".join(chr(byte ^ (90 + i % 7)) for i, byte in enumerate(bytes.fromhex(value)))
        _, field = decoded.split(":", 1)
        extra[field] = "GhKmNpRtVwYzJqSx"
    return character, extra


class MissionTests(unittest.TestCase):
    def test_proof_vectors_from_independent_javascript_port(self):
        self.assertEqual(session_proof("fixture-state|abc", "fixture-session"),
                         "2a1f7789249d48c69c3e80eba1d67c2e66")
        self.assertEqual(result_proof("000104|335|150|msn28|12345", bytes(range(12))),
                         "000102030405060708090a0b2ee47ab997cba2e6bba8323722290ff201ca0836ef4c00723a30")

    def test_xp_remaining_decreases_and_switches_to_the_next_level(self):
        self.assertEqual(xp_to_next_level(34377), 2000)
        self.assertEqual(xp_to_next_level(34677), 1700)
        self.assertEqual(xp_to_next_level(36376), 1)
        self.assertEqual(level_for_xp(36377), 16)
        self.assertEqual(xp_to_next_level(36377), xp_to_next_level(36378) + 1)
        self.assertGreater(xp_to_next_level(36377), 2000)
        self.assertEqual(xp_to_next_level(0), 141)
        self.assertEqual(xp_to_next_level(140), 1)
        self.assertEqual(xp_to_next_level(141), 304)

    def test_genin_level_cap_keeps_level20_and_zero_remaining_xp(self):
        character, extra = fixture()
        character.update(character_level=19, character_rank=1, character_xp=72220)
        self.assertEqual(level_for_character_xp(character, 72670), 20)
        character.update(character_level=20, character_xp=xp_for_level(21) - 100)
        validate_character(character, extra, require_sasule=False)
        with self.assertRaises(AMFError):
            validate_character(character, extra)
        args = update_arguments("fixture-session", character, extra, {"battles": []})
        self.assertEqual(args[2], 20)
        self.assertEqual(args[3], 335)  # The client signs nominal reward; server confirms actual XP.
        self.assertEqual(xp_to_next_level(character["character_xp"], character), 0)
        character["character_rank"] = 2
        self.assertGreater(xp_to_next_level(character["character_xp"], character), 0)
        self.assertEqual(level_for_character_xp(character, character["character_xp"] + 335), 21)

    def test_key_decoding_and_missing_state(self):
        _, extra = fixture()
        self.assertEqual(session_keys(extra), {n: "0123456789abcdef" for n in range(6)})
        del extra["statistic_battle"]
        with self.assertRaises(AMFError):
            session_keys(extra)

    def test_jutsu_selection_requires_chakra_and_ready_cooldown(self):
        attrs = {"fire": 5, "water": 0}
        self.assertEqual(choose_skill([53, 18], {}, 110, attrs), 53)
        self.assertEqual(choose_skill([53, 18], {53: 10}, 110, attrs), 18)
        self.assertIsNone(choose_skill([53, 18], {}, 79, attrs))
        self.assertIsNone(choose_skill([53], {53: 1}, 1000, attrs))

    def test_three_encounters_consume_chakra_and_log_real_hp(self):
        character, extra = fixture()
        validate_character(character, extra)
        original = copy.deepcopy(character)
        flow, actions, stats = play_mission(character, random.Random(7))
        self.assertEqual(character, original)
        self.assertEqual([b["enemyid"] for b in flow["battles"]], [["ene_04"], ["ene_05"], ["ene_05"]])
        self.assertGreater(stats["hp"], 0)
        self.assertGreaterEqual(stats["cp"], 0)
        self.assertEqual(stats["cp"], 460 - sum({"skill53":110, "skill47":100, "skill21":90,
                                               "skill18":80, "skill56":110, "skill51":100,
                                               "wpn3":0}[a["action"]] for a in actions))
        for battle in flow["battles"]:
            damage = [step for step in battle["step_log"] if step["side"] == "enemy"]
            self.assertEqual(damage[-1]["hpAfter"], 0)
            for step in battle["step_log"]:
                self.assertEqual(step["hpAfter"], max(0, step["hpBefore"] + step["dmg"]))
                self.assertEqual(step["deducted"], 1)

    def test_changed_gear_or_passive_is_rejected(self):
        for field, value in (("character_equipped_weapon", 1500), ("bloodline", [{"skill_id": 1}])):
            character, extra = fixture()
            character[field] = value
            with self.assertRaises(AMFError):
                validate_character(character, extra)

    def test_completion_payload_uses_actual_flow_and_client_hash_order(self):
        character, extra = fixture()
        flow, _, _ = play_mission(character, random.Random(7))
        args = update_arguments("fixture-session", character, extra, flow)
        self.assertEqual(len(args), 20)
        self.assertEqual(args[:9], ["fixture-session", "00087712", 10, 335, 150, [], 0, 0, "msn28"])
        self.assertEqual(args[9], client_hash(args[0], args[:9] + [0, args[12]]))
        self.assertEqual(args[10], client_hash(args[0], "1"))
        self.assertEqual(json.loads(args[16]), flow)
        self.assertEqual(args[17], client_hash(args[0], "1" + args[15] + args[16]))
        self.assertEqual(client_string([1, [], 2]), "1,,2")
        self.assertEqual(level_for_xp(12465), 10)

    def test_rejected_completion_stops_without_retry(self):
        character, extra = fixture()
        responses = [{"status": 1, "result": [1, 1, 0, "fixture-session"]},
                     {"status": 1, "result": [["00087712", "SaSule", 10]]},
                     {"status": 1, "result": character, "gk": "fixture-key"},
                     {"status": 1, "result": extra}, {"status": 0, "error": 123}]
        with patch("mission28.login", return_value={"player_id": 1, "signature": "fixture", "token": "fixture"}):
            with patch("mission28.call", side_effect=responses) as rpc:
                with self.assertRaisesRegex(AMFError, "Mission result rejected"):
                    run_once("example", "fixture")
        self.assertEqual(rpc.call_count, 5)

    def test_level_loop_stops_at_target_and_carries_server_state(self):
        character, extra = fixture()
        character["character_xp"] = 12200
        after = {**character, "character_level": 11, "character_xp": 12870,
                 "character_gold": 20300, "character_mission": "28:2:0:2"}
        responses = [{"status": 1, "csf": "next1", "update_inventory": {"xp": 12535, "gold": 20000}},
                     {"status": 1, "result": [["00087712", "SaSule", 10]]},
                     {"status": 1, "csf": "next2", "update_inventory": {"xp": 12870, "gold": 20000}},
                     {"status": 1, "result": [["00087712", "SaSule", 11]]},
                     {"status": 1, "result": after}]
        progress = []
        with patch("mission28.open_game", return_value=("fixture-session", character, extra)):
            with patch("mission28.call", side_effect=responses) as rpc:
                result = run_to_level("example", "fixture", target_level=11, progress=progress.append)
        self.assertEqual(result["completed"], 2)
        self.assertEqual(result["level"], 11)
        self.assertEqual(len(progress), 2)
        self.assertEqual(progress[-1]["xpRemaining"], 0)
        self.assertEqual(progress[-1]["estimatedMissionsRemaining"], 0)
        self.assertEqual(progress[-1]["gold"], 20300)
        self.assertEqual(progress[-1]["xpGained"], 335)
        self.assertGreaterEqual(progress[-1]["clearSeconds"], 0)
        self.assertTrue(progress[-1]["finishedAt"].endswith("+07:00"))
        updates = [c.args[1] for c in rpc.call_args_list if c.args[0] == "CharacterService.updateCharacter"]
        self.assertEqual(len(updates), 2)
        self.assertEqual(updates[1][10], client_hash("fixture-session", "2"))
        self.assertEqual(updates[1][19], session_proof(extra["q7t"] + "|next1", "fixture-session"))

    def test_already_at_target_does_not_start_mission(self):
        character, extra = fixture()
        character.update(character_level=15, character_xp=30335)
        with patch("mission28.open_game", return_value=("fixture-session", character, extra)):
            with patch("mission28.call", return_value={"status": 1, "result": character}) as rpc:
                result = run_to_level("example", "fixture")
        self.assertEqual(result["completed"], 0)
        self.assertEqual(rpc.call_args.args[0], "CharacterDAO.getCharacterById")
        self.assertEqual(rpc.call_count, 1)

    def test_level_loop_stops_on_missing_server_reward(self):
        character, extra = fixture()
        with patch("mission28.open_game", return_value=("fixture-session", character, extra)):
            with patch("mission28.call", return_value={"status": 1}) as rpc:
                with self.assertRaisesRegex(AMFError, "expected XP/gold"):
                    run_to_level("example", "fixture")
        self.assertEqual(rpc.call_count, 1)

    def test_selection_obeys_explicit_server_cooldown(self):
        character, _ = fixture()
        with patch("mission28.call", side_effect=[{"status": 0, "cooldown": 12},
                                                 {"status": 1, "result": character}]) as rpc:
            with patch("mission28.time.sleep") as sleep:
                self.assertEqual(select_character("fixture-session")["result"], character)
        sleep.assert_called_once_with(12.2)
        self.assertEqual(rpc.call_count, 2)
        self.assertTrue(all(c.args[0] == "CharacterDAO.getCharacterById" for c in rpc.call_args_list))

    def test_only_read_back_mission_count_confirms_win(self):
        character, extra = fixture()
        after = {**character, "character_mission": "28:1:0:1", "character_xp": 11795, "character_gold": 20150}
        for verified, succeeds in ((character, False), (after, True)):
            with self.subTest(succeeds=succeeds):
                responses = [{"status": 1, "result": [1, 1, 0, "fixture-session"]},
                             {"status": 1, "result": [["00087712", "SaSule", 10]]},
                             {"status": 1, "result": character, "gk": "fixture-key"},
                             {"status": 1, "result": extra}, {"status": 1},
                             {"status": 1, "result": verified}]
                with patch("mission28.login", return_value={"player_id": 1, "signature": "fixture", "token": "fixture"}):
                    with patch("mission28.call", side_effect=responses) as rpc:
                        if succeeds:
                            result = run_once("example", "fixture")
                            self.assertEqual(result["xpGained"], 335)
                            self.assertEqual(result["goldGained"], 150)
                        else:
                            with self.assertRaisesRegex(AMFError, "did not confirm"):
                                run_once("example", "fixture")
                        self.assertEqual(rpc.call_count, 6)
        self.assertEqual(mission_record(after), (1, 0, 1))


if __name__ == "__main__":
    unittest.main()
