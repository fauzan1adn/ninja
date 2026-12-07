import copy
import json
import random
import threading
import unittest
from unittest.mock import patch

from amf_client import AMFError
from desktop_runner import GameSession, run_loop
from mission28 import play_mission
from mission_catalog import dropdown_reason, load_room_catalog, unavailable_reason
from test_all_grades import high_character
from tools.export_extra_missions import BATTLES, PUZZLES


class ExtraMissionTests(unittest.TestCase):
    def setUp(self):
        self.rows = {row['id']: row for row in load_room_catalog()}
        self.character, self.extra = high_character()
        self.character['character_mission'] = ''
        self.extra.update(_account_type=2, bp_mission_id=list(range(170, 175)), current_date=20261206)

    def test_reviewed_catalog_and_battle_models(self):
        for number in BATTLES | PUZZLES:
            with self.subTest(mission=number):
                mission = self.rows[f'msn{number}']
                self.assertEqual(dropdown_reason(mission, self.character, self.extra), '')
                self.assertEqual(mission['completionService'], 'CharacterService.updateCharacter')
                self.assertEqual(len(mission['sourceSha256']), 64)
                if number in PUZZLES:
                    self.assertEqual(mission['battle'], {'puzzle': True})
                else:
                    flow, _, _ = play_mission(self.character, random.Random(7), mission, self.extra)
                    self.assertTrue(flow['battles'])

    def test_local_puzzles_submit_empty_battle_once_and_verify_server_date(self):
        for number in PUZZLES:
            with self.subTest(mission=number):
                mission = self.rows[f'msn{number}']
                game = GameSession('fixture-session', 'fixture-token', [])
                initial = copy.deepcopy(self.character)
                # Puzzle execution does not depend on combat gear/bloodline support.
                initial['bloodline'] = ['fixture-bloodline']
                game.character, game.extra = initial, copy.deepcopy(self.extra)
                game.base_gold, game.usable = int(initial['character_gold']), True
                xp = int(initial['character_xp']) + mission['xp']
                gold = game.base_gold + mission['gold']
                profile = {**initial, 'character_xp': xp, 'character_gold': gold,
                           'character_mission': f'{number}:1:0:20261206'}
                responses = [{'status': 1, 'csf': 'next-csf', 'update_inventory': {'xp': xp, 'gold': gold}},
                             {'status': 1, 'result': [[initial['character_id'], 'fixture', 100]]}]
                self.assertEqual(unavailable_reason(mission, initial, game.extra), '')
                with patch('desktop_runner.call', side_effect=responses) as rpc, \
                     patch('desktop_runner.play_mission') as battle, \
                     patch.object(game, 'load_character', return_value=profile):
                    result = run_loop(game, mission, 10, threading.Event(), lambda *_: None)
                self.assertEqual(result['completed'], 1)
                battle.assert_not_called()
                method, args = rpc.call_args_list[0].args
                self.assertEqual(method, 'CharacterService.updateCharacter')
                self.assertEqual(args[8], mission['id'])
                self.assertEqual(json.loads(args[16]), {'battles': []})
                self.assertIn('sesi ini', dropdown_reason(mission, game.character, game.extra))

    def test_daily_verification_still_rejects_missing_clear(self):
        game = GameSession('fixture-session', 'fixture-token', [])
        game.character, game.extra = self.character, self.extra
        for record in ('170:0:0:20261206', '170:1:1:20261206'):
            with patch.object(game, 'load_character', return_value={**self.character, 'character_mission': record}):
                with self.assertRaisesRegex(AMFError, 'Profil akhir'):
                    game.verify(self.character, 1, 'msn170')

    def test_daily_reset_and_tp_offer_remain_required(self):
        mission = self.rows['msn170']
        done = {**self.character, 'character_mission': '170:1:0:20261206'}
        self.assertIn('hari ini', dropdown_reason(mission, done, self.extra))
        self.assertEqual(dropdown_reason(mission, done, {**self.extra, 'current_date': 20261207}), '')
        self.assertIn('TP belum ditawarkan', dropdown_reason(mission, self.character,
                                                           {**self.extra, 'bp_mission_id': []}))


if __name__ == '__main__':
    unittest.main()
