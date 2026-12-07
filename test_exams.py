import copy
import random
import threading
import tkinter as tk
import unittest
from unittest.mock import patch

from amf_client import AMFError
from battle_engine import BUFFS, DEBUFFS, exam_elements
from combat_rules import DATA, enemy_action, enemy_stats
from desktop_runner import GameSession, run_loop
from mission_app import MissionApp
from mission_catalog import dropdown_reason, is_limited, load_room_catalog, unavailable_reason
from mission28 import play_mission, xp_for_level
from test_mission28 import fixture


EXAMS = {r['id']: r for r in load_room_catalog() if r.get('exam')}


def account(level=20, rank=1, previous=()):
    char, extra = fixture()
    char.update(character_level=level, character_rank=rank, character_xp=xp_for_level(level),
                character_equipped_weapon=1411,
                character_mission=','.join(f'{n}:1:0:1' for n in previous))
    return char, extra


class ExamTests(unittest.TestCase):
    def test_level_rank_order_and_completion(self):
        self.assertEqual(len(EXAMS), 10)
        for family, ids, level, rank in [('Chunin', range(55, 60), 20, 1),
                                         ('Jounin', range(132, 137), 40, 2)]:
            for i, n in enumerate(ids):
                row = EXAMS[f'msn{n}']
                char, extra = account(level - 1, rank, list(ids)[:i])
                self.assertIn('Butuh level', dropdown_reason(row, char, extra))
                char['character_level'] = level
                self.assertEqual(row['grade'], family)
                self.assertEqual(dropdown_reason(row, char, extra), '')
                self.assertTrue(is_limited(row))
                char['character_rank'] = 2 if family == 'Chunin' else 4
                self.assertIn('sudah diperoleh', dropdown_reason(row, char, extra))
                char['character_rank'] = rank
                char['character_mission'] += f',{n}:1:0:1'
                self.assertIn('sudah selesai', dropdown_reason(row, char, extra))
                if i:
                    char['character_mission'] = ''
                    self.assertIn('Selesaikan', dropdown_reason(row, char, extra))
        char, extra = account(40, 1)
        self.assertIn('rank sebelumnya', dropdown_reason(EXAMS['msn132'], char, extra))

    def test_quiz_does_not_require_combat_equipment_or_disable_other_guards(self):
        char, extra = account()
        char['bloodline'] = [1]
        self.assertEqual(unavailable_reason(EXAMS['msn55'], char, extra), '')
        char['character_mission'] = '55:1:0:1'
        self.assertIn('bloodline', unavailable_reason(EXAMS['msn56'], char, extra))
        extra['q7t'] = ''
        self.assertTrue(unavailable_reason(EXAMS['msn55'], char, extra))

    def test_sources_and_enemy_effects_are_present(self):
        for row in EXAMS.values():
            self.assertEqual(len(row['sourceSha256']), 64)
            self.assertEqual((row['xp'], row['gold']), (0, 0))
        self.assertEqual([[e['id'] for e in g] for g in EXAMS['msn56']['battle']['encounters']],
                         [['ene_36'] * 3, ['ene_32', 'ene_31', 'ene_31']])
        self.assertEqual(EXAMS['msn57']['battle']['encounters'][2][0]['hp'], 1720)
        for n in [45, 59, 63, 65, 66, 67, 68, 95, 96, 97, 98, 99, 100, 101]:
            model = DATA['enemies'][f'ene_{n}']
            self.assertGreater(model['fixed']['max_hp'], 0)
            for a in model['actions']:
                effects = a.get('effect') or []
                for e in ([effects] if isinstance(effects, dict) else effects):
                    self.assertIn(e['type'], BUFFS | DEBUFFS)
        self.assertEqual(enemy_stats({'id': 'ene_45', 'type': 5}, 20)[:2], (10464, 109))
        for mode in range(1, 6):
            a = enemy_action({'id': 'ene_98', 'element': mode}, 40, 100, 1, {}, random.Random(3))
            self.assertIn(a['damage'], [r['damage'] for r in DATA['enemies']['ene_98']['actions'][(mode-1)*3:mode*3]])
        _, deal, suffer = exam_elements(1, 1, 2)
        self.assertEqual((deal, suffer), (1.25, .5))
        self.assertAlmostEqual(exam_elements(5, 1, 1)[1], .3)
        self.assertEqual(exam_elements(5, 1, 1)[2], 1.5)

    def test_all_exam_battle_paths_and_puzzles_run_locally(self):
        char, _ = account(40, 2)
        char['character_earth'] = 1000
        clone = copy.deepcopy(char)
        clone['character_equipped_skills'] = []
        clone['character_earth'] = 0
        for row in EXAMS.values():
            with self.subTest(mission=row['id']):
                configured = {**row, '_clone': clone}
                # Exercise encounter routing independently from character strength.
                with patch('battle_engine.enemy_action', return_value={'damage': 0}), \
                     patch('battle_engine.equipment', return_value={'weapon': 'wpn1411', 'damage': 50000,
                           'agility': 0, 'bonus': 0, 'dodge': 0, 'critical': 0, 'startLog': []}):
                    flow, _, stats = play_mission(char, random.Random(3), configured)
                expected = len(row['battle']['encounters']) + int(row['battle'].get('self_battle', False))
                self.assertNotIn('element', row['battle']['encounters'][0][0] if row['battle']['encounters'] else {})
                self.assertEqual(len(flow['battles']), expected)
                self.assertGreater(stats['hp'], 0)
                if row['id'] == 'msn133':
                    self.assertEqual(flow['battles'][-1]['enemyid'], [0])
                if row['id'] == 'msn136':
                    # Phase two finishes on Orochi; Mudo/Kyotaro need not be killed.
                    self.assertFalse(any(s['tgt'] in ('ene_99', 'ene_100')
                                         for s in flow['battles'][1]['step_log']))

    def test_exam_write_is_verified_and_rankup_is_only_for_chunin_final(self):
        for n in [55, 56, 57, 58, 59, 132, 133, 134, 135, 136]:
            with self.subTest(mission=n):
                row = EXAMS[f'msn{n}']
                ids = list(range(55, n)) if n < 100 else list(range(132, n))
                char, extra = account(20 if n < 100 else 40, 1 if n < 100 else 2, ids)
                game = GameSession('fixture-session', 'fixture-token', [])
                game.character, game.extra, game.usable = char, extra, True
                after = {**char, 'character_mission': char['character_mission'] + f',{n}:1:0:1',
                         'character_rank': 2 if n == 59 else 4 if n == 136 else char['character_rank']}
                replies = []
                if n == 133:
                    replies.append({'status': 1, 'result': {**char, 'character_equipped_skills': [],
                                                           'character_skill_profiles': {'hokage': ['75']}}})
                if n == 59:
                    replies.append({'status': 1})
                replies.append({'status': 1})
                def load(_):
                    game.character = after
                    game.usable = True
                    return after
                with patch('desktop_runner.call', side_effect=replies) as rpc, \
                     patch('desktop_runner.play_mission', return_value=({'battles': []}, [], {})), \
                     patch.object(game, 'load_character', side_effect=load):
                    result = game.clear(row)
                methods = [c.args[0] for c in rpc.call_args_list]
                self.assertEqual('CharacterDAO.rankup' in methods, n == 59)
                self.assertEqual(methods[-1], 'CharacterService.updateCharacter')
                self.assertEqual(rpc.call_args_list[-1].args[1][8], row['id'])
                self.assertEqual(result['xpGained'], 0)
                self.assertTrue(game.usable)

    def test_failure_does_not_retry_or_unlock_next_exam(self):
        char, extra = account()
        game = GameSession('fixture-session', '', [])
        game.character, game.extra, game.usable = char, extra, True
        with patch('desktop_runner.call', side_effect=AMFError('timeout')) as rpc:
            with self.assertRaisesRegex(AMFError, 'timeout'):
                game.clear(EXAMS['msn55'])
        self.assertFalse(game.usable)
        self.assertEqual(rpc.call_count, 1)
        self.assertIn('Selesaikan', dropdown_reason(EXAMS['msn56'], char, extra))
        game.usable = True
        with patch('desktop_runner.call', return_value={'status': 1}), \
             patch.object(game, 'load_character', return_value=char):
            with self.assertRaisesRegex(AMFError, 'belum terkonfirmasi'):
                game.clear(EXAMS['msn55'])
        self.assertFalse(game.usable)

    def test_local_defeat_prevents_rankup(self):
        char, extra = account(20, 1, [55, 56, 57, 58])
        game = GameSession('fixture-session', '', [])
        game.character, game.extra, game.usable = char, extra, True
        with patch('desktop_runner.play_mission', side_effect=AMFError('Battle lokal kalah')), \
             patch('desktop_runner.call') as rpc:
            with self.assertRaisesRegex(AMFError, 'kalah'):
                game.clear(EXAMS['msn59'])
        rpc.assert_not_called()
        self.assertTrue(game.usable)

    def test_unmodeled_clone_skill_blocks_before_any_write(self):
        char, extra = account(40, 2, [132])
        game = GameSession('fixture-session', '', [])
        game.character, game.extra, game.usable = char, extra, True
        clone = {**char, 'character_skill_profiles': {'hokage': ['skill596']}}
        with patch('desktop_runner.call', return_value={'status': 1, 'result': clone}) as rpc:
            with self.assertRaisesRegex(AMFError, 'Jutsu salinan'):
                game.clear(EXAMS['msn133'])
        self.assertEqual(rpc.call_count, 1)
        self.assertTrue(game.usable)

    def test_final_exam_requires_persistent_rank(self):
        char, extra = account(40, 2, [132, 133, 134, 135])
        game = GameSession('fixture-session', '', [])
        game.character, game.extra, game.usable = char, extra, True
        after = {**char, 'character_mission': char['character_mission'] + ',136:1:0:1'}
        with patch('desktop_runner.play_mission', return_value=({'battles': []}, [], {})), \
             patch('desktop_runner.call', return_value={'status': 1}), \
             patch.object(game, 'load_character', return_value=after):
            with self.assertRaisesRegex(AMFError, 'rank ujian belum terkonfirmasi'):
                game.clear(EXAMS['msn136'])
        self.assertFalse(game.usable)

    def test_real_enemy_models_resolve_or_report_local_defeat(self):
        char, _ = account(40, 2)
        for row in EXAMS.values():
            with self.subTest(mission=row['id']):
                configured = {**row, '_clone': {**char, 'character_equipped_skills': []}}
                original = copy.deepcopy(row['battle'])
                try:
                    play_mission(char, random.Random(7), configured)
                except AMFError as error:
                    self.assertTrue('kalah' in str(error) or 'Batas durasi' in str(error), str(error))
                self.assertEqual(row['battle'], original)

    def test_exam_stops_after_one_clear_even_in_until_stop_mode(self):
        char, extra = account()
        game = GameSession('fixture-session', '', [])
        game.character, game.extra, game.usable = char, extra, True
        with patch.object(game, 'clear', return_value={}) as clear, \
             patch.object(game, 'verify') as verify:
            result = run_loop(game, EXAMS['msn55'], None, threading.Event(), lambda *_: None)
        self.assertEqual(result['completed'], 1)
        clear.assert_called_once()
        verify.assert_called_once()

    def test_ui_exposes_chunin_and_jounin_with_progress_locks(self):
        root = tk.Tk()
        root.withdraw()
        app = MissionApp(root)
        char, extra = account()
        game = GameSession('', '', [])
        game.character, game.extra, game.usable = char, extra, True
        app.game = game
        try:
            app.grade.set('Chunin')
            app.refresh_missions()
            self.assertEqual(app.selected_id, 'msn55')
            self.assertEqual(app.mission_menu.index('end'), 4)
            self.assertEqual(app.mission_menu.entrycget(1, 'state'), 'disabled')
            self.assertFalse(app.start_button.instate(['disabled']))
            char['character_mission'] = '55:1:0:1'
            app.refresh_missions()
            self.assertEqual(app.selected_id, 'msn56')
            app.grade.set('Jounin')
            app.refresh_missions()
            self.assertIsNone(app.selected_id)
            char.update(character_level=40, character_rank=2)
            app.refresh_missions()
            self.assertEqual(app.selected_id, 'msn132')
            self.assertFalse(app.start_button.instate(['disabled']))
        finally:
            root.after_cancel(app.poll_id)
            root.destroy()


if __name__ == '__main__':
    unittest.main()
