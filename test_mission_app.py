import tempfile
import threading
import time
import tkinter as tk
import unittest
from pathlib import Path
from unittest.mock import patch

from mission_app import MissionApp
from test_mission28 import fixture


class UITests(unittest.TestCase):
    def setUp(self):
        self.root = tk.Tk()
        self.root.withdraw()
        self.release = threading.Event()
        character, extra = fixture()

        class Game:
            characters = [["00087712", "SaSule", 10]]
            usable = True
        self.game = Game()
        self.game.character, self.game.extra = character, extra
        self.entered = threading.Event()
        self.stop_observed = False
        self.started_mission = None

        def loop(game, mission, count, stop, emit, log_path):
            self.started_mission = mission
            self.entered.set()
            if not self.release.wait(3):
                raise AssertionError("UI test was not released")
            self.stop_observed = stop.is_set()
            return {"completed": 1, "stopped": stop.is_set(), "logPath": str(log_path)}

        self.app = MissionApp(self.root, connector=lambda user, password: self.game, loop_runner=loop)
        self.directory = tempfile.TemporaryDirectory()
        self.app.log_dir = Path(self.directory.name)

    def tearDown(self):
        self.release.set()
        if hasattr(self.app, "worker"):
            self.app.worker.join(3)
        self.root.after_cancel(self.app.poll_id)
        self.root.destroy()
        self.directory.cleanup()

    def pump_until(self, predicate):
        end = time.monotonic() + 3
        while time.monotonic() < end:
            self.root.update()
            if predicate():
                return
            time.sleep(0.01)
        self.fail("UI event did not arrive")

    def login(self):
        self.app.username.set("fixture-user")
        self.app.password.set("fixture-password")
        self.app.login_button.invoke()
        self.pump_until(lambda: not self.app.busy)
        self.assertEqual(self.app.password.get(), "")

    def test_login_populates_dropdown_and_greys_locked_missions(self):
        from mission_catalog import dropdown_reason
        self.login()
        self.assertEqual(self.app.selected_id, "msn2")
        self.assertFalse(self.app.start_button.instate(["disabled"]))
        self.assertTrue(self.app.grade_choice.instate(["readonly"]))
        entries = [self.app.mission_menu.entrycget(i, "state")
                   for i in range(self.app.mission_menu.index("end") + 1)]
        expected = sum(row["grade"] == "C" and not dropdown_reason(row, self.game.character, self.game.extra)
                       for row in self.app.catalog)
        self.assertEqual(entries.count("normal"), expected)
        self.assertGreater(entries.count("disabled"), 0)
        self.app.grade.set("S")
        self.app.refresh_missions()
        self.assertIsNone(self.app.selected_id)
        self.assertTrue(self.app.start_button.instate(["disabled"]))

    def test_level15_can_select_all_lower_missions_and_unlocks_level16_after_levelup(self):
        from mission_catalog import dropdown_reason
        self.game.character.update(character_level=15, character_mission="11:1:0:1")
        self.login()
        for grade in ("C", "B", "A", "S"):
            self.app.grade.set(grade)
            self.app.refresh_missions()
            rows = [row for row in self.app.catalog if row["grade"] == grade]
            for index, mission in enumerate(rows):
                expected = "disabled" if dropdown_reason(mission, self.game.character, self.game.extra) else "normal"
                self.assertEqual(self.app.mission_menu.entrycget(index, "state"), expected)
                if expected == "normal":
                    self.app.mission_menu.invoke(index)
                    self.assertEqual(self.app.selected_id, mission["id"])
                    self.assertFalse(self.app.start_button.instate(["disabled"]), mission["id"])
        self.app.grade.set("C")
        self.app.refresh_missions()
        lower = next(row for row in self.app.catalog if row["grade"] == "C" and row["level"] == 1)
        self.app.choose_mission(lower)
        self.assertEqual(self.app.selected_id, lower["id"])
        self.assertFalse(self.app.start_button.instate(["disabled"]))
        self.assertIn("siap dijalankan", self.app.reason.get())
        higher = next(row for row in self.app.catalog if row["grade"] == "C" and row["level"] == 16)
        self.app.choose_mission(higher)
        self.assertEqual(self.app.selected_id, lower["id"])
        self.game.character["character_level"] = 16
        self.app.render_profile()
        rows = [row for row in self.app.catalog if row["grade"] == "C"]
        index = rows.index(higher)
        self.assertEqual(self.app.mission_menu.entrycget(index, "state"), "normal")
        self.app.mission_menu.invoke(index)
        self.assertEqual(self.app.selected_id, higher["id"])

    def test_special_daily_and_tp_can_select_and_start_supported_missions(self):
        from test_all_grades import high_character
        self.game.character, self.game.extra = high_character()
        self.game.character['character_mission'] = ''
        self.game.extra.update(_account_type=2, bp_mission_id=list(range(170, 175)))
        self.login()
        for grade, identifier in (('Special', 'msn105'), ('Daily', 'msn224'), ('TP', 'msn170')):
            self.app.grade.set(grade)
            self.app.refresh_missions()
            mission = next(row for row in self.app.catalog if row['id'] == identifier)
            self.app.choose_mission(mission)
            self.assertEqual(self.app.selected_id, identifier)
            self.assertFalse(self.app.start_button.instate(['disabled']))
            self.release.clear()
            self.entered.clear()
            self.app.start_button.invoke()
            self.assertTrue(self.entered.wait(2))
            self.assertEqual(self.started_mission['id'], identifier)
            self.release.set()
            self.pump_until(lambda: not self.app.busy)

    def test_profile_and_clear_log_show_remaining_xp(self):
        self.game.character.update(character_level=15, character_xp=34377)
        self.login()
        self.assertIn("Sisa 2,000 XP ke Lv 16", self.app.profile_text.get())
        self.assertEqual(self.app.table.heading("xpRemaining", "text"), "Sisa XP")
        self.game.character["character_xp"] = 34677
        self.app.emit("clear", {"clear": 1, "name": "Fixture mission", "clearSeconds": 1.0,
                                "xpGained": 300, "goldGained": 150, "level": 15,
                                "xp": 34677, "gold": 20150})
        self.pump_until(lambda: len(self.app.table.get_children()) == 1)
        row = self.app.table.get_children()[0]
        self.assertEqual(self.app.table.set(row, "xpRemaining"), "1,700")
        self.assertIn("Sisa 1,700 XP ke Lv 16", self.app.profile_text.get())
        self.game.character.update(character_level=16, character_xp=36377)
        self.app.render_profile()
        self.assertIn("XP ke Lv 17", self.app.profile_text.get())
        self.assertNotIn("Sisa 0 XP", self.app.profile_text.get())

    def test_start_runs_the_selected_non_escort_mission(self):
        self.game.character["character_level"] = 15
        self.login()
        mission = next(row for row in self.app.catalog if row["id"] == "msn13")
        self.app.choose_mission(mission)
        self.assertFalse(self.app.start_button.instate(["disabled"]))
        self.app.start_button.invoke()
        self.assertTrue(self.entered.wait(2))
        self.assertEqual(self.started_mission["id"], "msn13")
        self.release.set()
        self.pump_until(lambda: not self.app.busy)

    def test_level20_genin_can_start_stop_and_restart_with_zero_remaining_xp(self):
        self.game.character.update(character_level=20, character_rank=1, character_xp=72670)
        self.login()
        self.assertIn("Sisa 0 XP", self.app.profile_text.get())
        self.assertIn("Menunggu ujian", self.app.profile_text.get())
        self.assertFalse(self.app.start_button.instate(["disabled"]))
        self.app.mode.set("until")
        self.app.start_button.invoke()
        self.assertTrue(self.entered.wait(2))
        self.app.stop_button.invoke()
        self.assertTrue(self.app.stop_event.is_set())
        self.assertTrue(self.app.busy)
        self.release.set()
        self.pump_until(lambda: not self.app.busy)
        self.assertFalse(self.app.running)
        self.assertIn("Dihentikan", self.app.status.get())
        self.assertFalse(self.app.start_button.instate(["disabled"]))
        self.assertTrue(self.app.stop_button.instate(["disabled"]))
        self.app.emit("clear", {"clear": 1, "name": "Fixture mission", "clearSeconds": 1.0,
                                "xpGained": 0, "goldGained": 150, "level": 20,
                                "xp": 72670, "gold": 20150, "xpRemaining": 0})
        self.pump_until(lambda: len(self.app.table.get_children()) == 1)
        row = self.app.table.get_children()[0]
        self.assertEqual(self.app.table.set(row, "xpRemaining"), "0")

    def test_display_error_requests_stop_and_keeps_polling_for_completion(self):
        self.login()
        self.app.busy = self.app.running = True
        self.app.update_controls()
        self.app.emit("clear", {"clear": 1, "name": "Fixture mission", "clearSeconds": 1.0,
                                "xpGained": 300, "goldGained": 150, "level": 10,
                                "xp": 11760, "gold": 20150})
        self.app.emit("finished", {"completed": 1, "stopped": True, "logPath": "fixture.csv"})
        with patch.object(self.app, "render_profile", side_effect=[RuntimeError("fixture display failure"), None]):
            self.pump_until(lambda: not self.app.busy)
        self.assertTrue(self.app.stop_event.is_set())
        self.assertFalse(self.app.running)
        self.assertIn("Dihentikan", self.app.status.get())
        self.assertTrue(self.app.stop_button.instate(["disabled"]))

    def test_all_grades_enable_start_and_keep_selected_mission_through_stop(self):
        from mission28 import xp_for_level
        self.game.character.update(character_level=100, character_rank=9, character_xp=xp_for_level(100),
                                   character_mission="11:1:0:1")
        self.game.extra["slx"] = "fixture-slx"
        self.login()
        for grade in ("C", "B", "A", "S"):
            self.app.grade.set(grade)
            self.app.refresh_missions()
            rows = [row for row in self.app.catalog if row["grade"] == grade]
            for index, mission in enumerate(rows):
                self.assertEqual(self.app.mission_menu.entrycget(index, "state"), "normal")
                self.app.mission_menu.invoke(index)
                self.assertEqual(self.app.selected_id, mission["id"])
                self.assertFalse(self.app.start_button.instate(["disabled"]), mission["id"])
            self.release.clear()
            self.entered.clear()
            self.app.start_button.invoke()
            self.assertTrue(self.entered.wait(2))
            self.assertEqual(self.started_mission["id"], rows[-1]["id"])
            self.app.stop_button.invoke()
            self.assertTrue(self.app.busy)
            self.assertIn("pending", self.app.status.get())
            self.release.set()
            self.pump_until(lambda: not self.app.busy)
            self.assertTrue(self.stop_observed)
            self.assertFalse(self.app.start_button.instate(["disabled"]))

    def test_invalid_session_and_mode_show_specific_start_blockers(self):
        self.login()
        self.game.usable = False
        self.app.update_controls()
        self.assertTrue(self.app.start_button.instate(["disabled"]))
        self.assertIn("Sesi perlu login ulang", self.app.reason.get())
        self.game.usable = True
        self.app.mode.set("")
        self.app.update_controls()
        self.assertIn("Pilih loop", self.app.reason.get())
        self.app.mode_buttons[0].invoke()
        self.assertFalse(self.app.start_button.instate(["disabled"]))

    def test_loop_checkboxes_are_exclusive_and_stop_stays_pending(self):
        self.login()
        self.app.mode_buttons[0].invoke()
        self.assertEqual(self.app.mode.get(), "3")
        self.assertFalse(self.app.start_button.instate(["disabled"]))
        self.app.mode_buttons[1].invoke()
        self.assertEqual(self.app.mode.get(), "10")
        self.assertFalse(self.app.mode_buttons[0].instate(["selected"]))
        self.app.mode_buttons[2].invoke()
        self.assertEqual(self.app.mode.get(), "until")
        self.app.start_button.invoke()
        self.assertTrue(self.entered.wait(2))
        self.assertTrue(self.app.busy)
        self.app.stop_button.invoke()
        self.assertTrue(self.app.stop_event.is_set())
        self.assertTrue(self.app.busy)
        self.assertIn("pending", self.app.status.get())
        self.assertTrue(self.app.start_button.instate(["disabled"]))
        self.release.set()
        self.pump_until(lambda: not self.app.busy)
        self.assertTrue(self.stop_observed)
        self.assertIn("Dihentikan", self.app.status.get())
        self.assertFalse(self.app.start_button.instate(["disabled"]))
