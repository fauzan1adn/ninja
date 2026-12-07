import copy
import random
import unittest
from unittest.mock import patch

from amf_client import AMFError
from mission28 import client_hash, play_mission, update_arguments, validate_character
from pet_rules import equipped_pet, pet_action, pet_level
from test_mission28 import fixture


def pet_fixture():
    return {'id': 123, 'name': 'Leiko', 'swfName': 'snake_1', 'clsName': 'Snake_1',
            'xp': 4540, 'level': 13, 'skills': [0, 1], 'equipped': True}


class FirstSkillRandom(random.Random):
    def choice(self, rows):
        return rows[0]


class PetTests(unittest.TestCase):
    def test_validation_keeps_supported_pet_active_and_rejects_unknown_skills(self):
        char, extra = fixture()
        char['character_level'] = 30
        extra['player_pet'] = [pet_fixture()]
        original = copy.deepcopy(extra)
        validate_character(char, extra, require_sasule=False)
        self.assertEqual(equipped_pet(char, extra)['level'], 13)
        self.assertEqual(extra, original)
        extra['player_pet'][0]['skills'] = [0, 4]
        with self.assertRaisesRegex(AMFError, 'skill pet'):
            validate_character(char, extra, require_sasule=False)

    def test_damage_and_cooldowns_match_snake_petbase(self):
        pet, cooldowns = pet_fixture(), {}
        pet['skills'] = [1, 0]
        rng = FirstSkillRandom(7)
        self.assertEqual([pet_action(pet, cooldowns, rng)['damage'] for _ in range(7)],
                         [9, 8, 8, 8, 8, 8, 9])
        pet['skills'] = [2, 0]
        action = pet_action(pet, {}, rng)
        self.assertEqual(action['damage'], 10)
        self.assertEqual(action['effect'], [{'type': 'poison', 'duration': 3, 'amount': 3}])

    def test_pet_participates_in_each_encounter_without_becoming_enemy(self):
        char, extra = fixture()
        char.update(character_level=30, character_equipped_skills=[])
        extra['player_pet'] = [pet_fixture()]
        mission = {'level': 30, 'battle': {'encounters': [[{'id': 'ene_04', 'type': 1}]] * 2}}
        gear = {'weapon': 'wpn3', 'damage': 1, 'bonus': 0, 'agility': 0,
                'dodge': 0, 'critical': 0, 'startLog': ['wpn3']}
        original = copy.deepcopy(extra)
        with patch('battle_engine.equipment', return_value=gear), \
                patch('battle_engine.enemy_stats', return_value=(120, 20, 1)), \
                patch('battle_engine.enemy_action', return_value={'damage': 1}):
            flow, actions, stats = play_mission(char, random.Random(7), mission, extra=extra)
        self.assertEqual(extra, original)
        self.assertGreater(stats['hp'], 0)
        self.assertEqual(len(flow['battles']), 2)
        for battle in flow['battles']:
            self.assertEqual(battle['enemyid'], ['ene_04'])
            pets = [step for step in battle['step_log'] if step['type'] == 'pet_attack']
            self.assertTrue(pets)
            self.assertTrue(all(step['src'] == 'pet123' and step['petLevel'] == 13 for step in pets))
            self.assertTrue(all(6 <= -step['dmg'] <= 11 for step in pets))
            self.assertEqual(battle['step_log'][-1]['hpAfter'], 0)

    def test_reward_signature_includes_pet_and_resulting_pet_level(self):
        char, extra = fixture()
        pet = {**pet_fixture(), 'xp': 27, 'level': 1}
        extra['player_pet'] = [pet]
        args = update_arguments('fixture-session', char, extra, {'battles': []})
        self.assertEqual(args[6:8], [123, pet_level(27 + 67)])
        self.assertEqual(args[9], client_hash(args[0], args[:9] + [0, args[12]]))
        self.assertEqual(pet['xp'], 27)
        pet.update(xp=4540, level=13)
        char['character_level'] = 13
        args = update_arguments('fixture-session', char, extra, {'battles': []})
        self.assertEqual(args[6:8], [123, 13])

    def test_clear_advances_pet_without_reselecting_character(self):
        from desktop_runner import GameSession
        from mission_catalog import load_catalog
        char, extra = fixture()
        extra['player_pet'] = [{**pet_fixture(), 'xp': 0, 'level': 1}]
        game = GameSession('fixture-session', 'fixture-token', [[char['character_id'], 'SaSule', 10]])
        game.character, game.extra, game.base_gold, game.usable = char, extra, 20000, True
        mission = next(m for m in load_catalog() if m['id'] == 'msn28')
        responses = [
            {'status': 1, 'csf': 'next', 'update_inventory': {'xp': 11795, 'gold': 20000}},
            {'status': 1, 'result': [[char['character_id'], 'SaSule', 10]]},
        ]
        with patch('desktop_runner.call', side_effect=responses) as rpc, \
                patch.object(game, 'load_character', side_effect=AssertionError('No reselection during clear')):
            game.clear(mission)
        self.assertEqual(rpc.call_count, 2)
        self.assertEqual(rpc.call_args_list[0].args[1][6:8], [123, pet_level(67)])
        self.assertEqual(equipped_pet(game.character, game.extra)['xp'], 67)
        self.assertTrue(game.usable)
        self.assertEqual(game.sequence, 1)

    def test_final_verification_rejects_pet_xp_mismatch(self):
        from desktop_runner import GameSession
        char, extra = fixture()
        char['character_level'] = 30
        extra['player_pet'] = [pet_fixture()]
        game = GameSession('fixture-session', 'fixture-token', [[char['character_id'], 'SaSule', 30]])
        game.character, game.extra, game.usable = char, extra, True
        after = {**char, 'character_mission': '28:3:0:3'}

        def reload_character(identifier):
            game.extra = {**extra, 'player_pet': [{**pet_fixture(), 'xp': 4541}]}
            return after

        with patch.object(game, 'load_character', side_effect=reload_character):
            with self.assertRaisesRegex(AMFError, 'Profil akhir'):
                game.verify(char, 3)
        self.assertFalse(game.usable)


if __name__ == '__main__':
    unittest.main()
