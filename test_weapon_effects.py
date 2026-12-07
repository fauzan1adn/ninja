import random
import unittest
from unittest.mock import patch

from amf_client import AMFError
from battle_engine import play
from combat_rules import DATA, equipment, rounded
from mission28 import validate_character
from test_mission28 import fixture


class FixedRandom(random.Random):
    def random(self):
        return .1

    def uniform(self, low, high):
        return (low + high) / 2


class WeaponEffectsTests(unittest.TestCase):
    def test_tachi_accuracy_and_blood_feed_apply_to_weapon_and_jutsu(self):
        character, extra = fixture()
        character.update(character_level=30, character_equipped_weapon=1501)
        gear = equipment(character)
        self.assertEqual(gear['accuracy'], 20)
        self.assertEqual(gear['blood_feed']['amount'], 10)
        validate_character(character, extra, require_sasule=False)
        mission = {'level': 30, 'battle': {'encounters': [[{'id': 'ene_04', 'type': 1}]]}}
        attributes = dict.fromkeys(('fire', 'water', 'wind', 'earth', 'lightning'), 0)
        attributes['wind'] = 50
        for skills in ([], ['53']):
            with self.subTest(skills=skills), \
                    patch('battle_engine.enemy_stats', return_value=(400, 60, 100)), \
                    patch('battle_engine.enemy_attributes', return_value=attributes), \
                    patch('battle_engine.enemy_action', return_value={'damage': 100}):
                character['character_equipped_skills'] = skills
                flow, _, stats = play(character, mission, FixedRandom())
                steps = flow['battles'][0]['step_log']
                hits = [s for s in steps if s['side'] == 'enemy' and s['dmg'] < 0]
                heals = [s for s in steps if s['effect'] == 'blood_feed']
                self.assertTrue(hits)  # .1 would miss the enemy's 25% dodge without accuracy.
                self.assertEqual([s['dmg'] for s in heals],
                                 [rounded(abs(s['dmg']) * .1) for s in hits])
                self.assertTrue(all(s['hpAfter'] <= s['tgtMaxHP'] for s in heals))
                self.assertGreater(stats['hp'], 0)
                with patch('battle_engine.equipment', return_value={**gear, 'accuracy': 0}):
                    with self.assertRaisesRegex(AMFError, 'kalah'):
                        play(character, mission, FixedRandom())

    def test_unknown_weapon_effect_is_still_rejected(self):
        character, _ = fixture()
        character['character_equipped_weapon'] = 1501
        row = DATA['WEAPON']['wpn1501']
        with patch.dict(row, effect=row['effect'] + [{'type': 'unknown_effect'}]):
            with self.assertRaisesRegex(AMFError, 'unknown_effect'):
                equipment(character)

    def test_only_equipped_unknown_pets_block_missions(self):
        character, extra = fixture()
        extra['player_pet'] = [{'name': 'Unknown', 'equipped': False}]
        validate_character(character, extra)
        extra['player_pet'][0]['equipped'] = True
        with self.assertRaisesRegex(AMFError, 'belum didukung'):
            validate_character(character, extra)


if __name__ == '__main__':
    unittest.main()
