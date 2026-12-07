import unittest
from unittest.mock import patch

from amf_client import AMFError
from inspect_character import inspect_character


class CharacterTests(unittest.TestCase):
    web = {"player_id": 123, "signature": "fixture", "token": "fixture"}
    account = {"status": 1, "result": [123, 1, 0, "fixture-session"]}

    def test_selects_only_requested_character_and_preserves_id(self):
        listing = {"status": 1, "result": [["000104", "SaSule", 10], ["105", "Other", 20]]}
        profile = {"status": 1, "result": {"character_id": "000104"}}
        with patch("inspect_character.login", return_value=self.web):
            with patch("inspect_character.call", side_effect=[self.account, listing, profile]) as rpc:
                result = inspect_character("example", "fixture", "sasule")
        self.assertEqual(result["name"], "SaSule")
        self.assertEqual(result["level"], 10)
        self.assertEqual(rpc.call_args.args, ("CharacterDAO.getCharacterById", ["fixture-session", "000104"]))
        self.assertEqual(rpc.call_count, 3)

    def test_ambiguous_or_missing_character_is_not_selected(self):
        for rows in ([], [["104", "SaSule", 10], ["105", "sasule", 10]]):
            with self.subTest(rows=rows):
                with patch("inspect_character.login", return_value=self.web):
                    with patch("inspect_character.call", side_effect=[self.account, {"status": 1, "result": rows}]) as rpc:
                        with self.assertRaisesRegex(AMFError, "uniquely"):
                            inspect_character("example", "fixture")
                self.assertEqual(rpc.call_count, 2)

    def test_mismatched_selected_id_is_rejected(self):
        responses = [self.account, {"status": 1, "result": [["104", "SaSule", 10]]},
                     {"status": 1, "result": {"character_id": "105"}}]
        with patch("inspect_character.login", return_value=self.web):
            with patch("inspect_character.call", side_effect=responses):
                with self.assertRaisesRegex(AMFError, "does not match"):
                    inspect_character("example", "fixture")


if __name__ == "__main__":
    unittest.main()
