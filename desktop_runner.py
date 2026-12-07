"""Desktop session and cooperative mission loop. No credentials are persisted."""
import csv
import json
import secrets
import time
from datetime import datetime
from pathlib import Path

from amf_client import AMFError, call, login_arguments
from check_login import login
from pet_rules import equipped_pet, rewarded_pet
from mission_catalog import EVENT_CATALOG, is_limited, load_catalog, load_room_catalog, unavailable_reason
from mission28 import (client_hash, confirmed_result, level_for_character_xp, mission_record,
                       play_mission, rank_level_cap, select_character, session_proof, update_arguments,
                       session_keys, s_mission_arguments, xp_for_level, xp_to_next_level)


LOG_COLUMNS = ["finishedAt", "mission", "name", "clear", "clearSeconds", "level",
               "xpGained", "goldGained", "xp", "gold", "xpRemaining"]
_EVENT_STATUS_RPCS = (
    ("christmas", "battle", "ChristmasEvent2014.getBattleStatus", "xmas2014_event_enabled", True),
    ("christmas", "minigame", "ChristmasEvent2015.getMiniGameStatus", "xmas2014_event_enabled", False),
    ("thanksgiving", "battle", "Thanksgiving2015.getBattleStatus", "thanksgiving_event_enabled", True),
    ("thanksgiving", "minigame", "Thanksgiving2015.getMiniGameStatus", "thanksgiving_minigame", False),
)


def boss_reward_salt(value, nonce=None):
    """Battle._br: 14-byte salted transform for ItemDAO.getBossReward."""
    key = (46, 71, 115, 53, 90, 36, 126, 50, 73, 58, 44, 110, 61, 75, 116, 91)
    nonce = secrets.token_bytes(14) if nonce is None else nonce
    if len(nonce) != 14:
        raise ValueError("Boss proof nonce must have 14 bytes.")
    output, rolling = bytearray(value.encode("utf-8")), 0
    for i, byte in enumerate(output):
        mask = (key[(i + rolling) % 16] ^ nonce[(i + 3) % 14]) & 255
        transformed = (((byte ^ mask) & 255) + key[(i * 5) % 16]) & 255
        output[i] = transformed
        rolling = (rolling + transformed + i * 9) & 255
    return (nonce + output).hex()


def event_session_proof(ivg, ivn):
    """Main._zrb: combine CharacterDAO.getExtraData z9t with event z9f."""
    if not isinstance(ivg, str) or not ivg or not isinstance(ivn, str) or not ivn:
        raise AMFError("State event (z9t/z9f) belum tersedia; masuk ulang.")
    step1 = [((b >> 3) | (b << 5)) & 255
             for i, ch in enumerate(ivg)
             for b in [(ord(ch) + ord(ivn[i % len(ivn)])) & 255]]
    step2 = [((byte ^ ord(ivn[(3 * i) % len(ivn)]) ^ (i & 255)) & 255)
             for i, byte in enumerate(step1)][::-1]
    step3 = [(((b & 15) << 4) | ((b & 240) >> 4)) & 255
             for i, byte in enumerate(step2)
             for b in [(byte - ord(ivn[(i + 2) % len(ivn)])) & 255]]
    return bytes(step3).hex()


def boss_reward_arguments(session, character, extra, boss_id, flow, sequence=0):
    battle_id = "1"
    flow_json = json.dumps(flow, separators=(",", ":"), ensure_ascii=True)
    signature = client_hash(session, f"{boss_id}|0|token,0")
    flow_hash = client_hash(session, "1" + battle_id + flow_json)
    battle_log = session_proof(session_keys(extra)[1] + "|" + extra["csf"], session) if sequence > 0 else None
    return [session, signature, boss_id, 0, ["token", 0], battle_log, "1", battle_id,
            flow_json, flow_hash, boss_reward_salt(f"{boss_id}~0~{battle_id}"),
            event_session_proof(extra.get("z9t"), extra.get("z9f"))]


def _parse_event_rewards(response):
    rows = response.get("reward_get") or response.get("reward") or []
    items = []
    for raw in rows if isinstance(rows, list) else []:
        text = str(raw)
        if text.startswith(("xp_", "gold_", "petxp_")):
            continue
        parts = text.split("_")
        items.append(parts[0] + parts[1] if len(parts) >= 2 and parts[0] in ("item", "pet", "skill", "wpn", "back", "set", "hair", "acsy") else text)
    return items


class GameSession:
    def __init__(self, session, access_token, characters):
        self.session = session
        self.access_token = access_token
        self.characters = characters
        self.character = None
        self.extra = {}
        self.sequence = 0
        self.usable = False

    @classmethod
    def connect(cls, username, password):
        web = login(username, password)
        account = confirmed_result(call("SystemService.snsLogin", login_arguments(web)), "Login gameplay")
        if not isinstance(account, list) or len(account) != 4 or not account[3]:
            raise AMFError("Sesi gameplay tidak valid.")
        session = account[3]
        rows = confirmed_result(call("CharacterDAO.getCharactersList", [session]), "Daftar karakter")
        if (not isinstance(rows, list) or not rows
                or any(not isinstance(row, list) or len(row) < 3 for row in rows)):
            raise AMFError("Tidak ada karakter yang dapat dipilih.")
        game = cls(session, web["token"], rows)
        game.account_type = account[1]
        game.load_character(str(rows[0][0]))
        return game

    def load_character(self, identifier):
        if not any(str(row[0]) == str(identifier) for row in self.characters):
            raise AMFError("Karakter tidak ditemukan di akun ini.")
        self.usable = False
        response = select_character(self.session, identifier)
        character = response["result"]
        if str(character.get("character_id")) != str(identifier):
            raise AMFError("Identitas karakter tidak sesuai.")
        extra = confirmed_result(call("CharacterDAO.getExtraData", [
            self.session, client_hash(self.session, str(character["character_xp"])),
            self.access_token, response.get("gk", "")]), "Data gameplay")
        if not isinstance(extra, dict):
            raise AMFError("Data gameplay tidak tersedia.")
        self.character, self.extra = character, extra
        if hasattr(self, "account_type"):
            self.extra["_account_type"] = self.account_type
        self.base_gold = int(character["character_gold"])
        if any(self.extra.get(k) for k in ("xmas2014_event_enabled", "thanksgiving_event_enabled")):
            self.refresh_event_status()
        self.usable = True
        return character

    def refresh_event_status(self, event=None, kind=None, raise_on_error=False):
        statuses = self.extra.setdefault("_event_status", {})
        for ev, kd, method, flag, has_z9f in _EVENT_STATUS_RPCS:
            if (event and ev != event) or (kind and kd != kind) or not self.extra.get(flag):
                continue
            if ev == "thanksgiving" and kd == "minigame" and not self.extra.get("thanksgiving_event_enabled"):
                continue
            key = f"{ev}_{kd}"
            try:
                response = call(method, [self.session])
                result = confirmed_result(response, f"Status {ev} {kd}")
                if not isinstance(result, dict):
                    raise AMFError(f"Status {ev} {kd} tidak valid.")
                statuses[key] = result
                if has_z9f and response.get("z9f") is not None:
                    self.extra["z9f"] = str(response["z9f"])
            except AMFError as error:
                if raise_on_error:
                    raise
                statuses[key] = {"error": str(error)}
        return statuses

    def clear(self, mission):
        if not self.usable:
            raise AMFError("Sesi perlu login ulang sebelum menjalankan mission.")
        reason = unavailable_reason(mission, self.character, self.extra)
        if reason:
            raise AMFError(reason)
        start = time.monotonic()
        if mission.get("event"):
            if mission["kind"] == "battle":
                return self.clear_event_battle(mission, start)
            return self.clear_event_minigame(mission, start)
        if mission.get("exam"):
            return self.clear_exam(mission, start)
        if mission.get("battle", {}).get("puzzle"):
            flow = {"battles": []}
        else:
            flow, _, _ = play_mission(self.character, mission=mission, extra=self.extra)
        if mission["grade"] == "S":
            return self.clear_s_mission(mission, start)
        args = update_arguments(self.session, self.character, self.extra, flow, self.sequence + 1, mission=mission)
        # An unknown write outcome must never be retried with the same session/state.
        self.usable = False
        response = call("CharacterService.updateCharacter", args)
        confirmed_result(response, "Hasil mission")
        inventory = response.get("update_inventory", {})
        xp, reported_gold = inventory.get("xp"), inventory.get("gold")
        before_xp = int(self.character["character_xp"])
        allowed_xp = {before_xp + args[3]}
        cap = rank_level_cap(self.character)
        if int(self.character.get("character_rank", 0)) >= 8:
            allowed_xp.add(before_xp)
        if cap is not None:
            if int(self.character["character_level"]) >= cap:
                allowed_xp.add(before_xp)
            elif before_xp < xp_for_level(cap) <= before_xp + args[3]:
                allowed_xp.add(xp_for_level(cap))
        gold = int(self.character["character_gold"]) + args[4]
        if (not isinstance(xp, int) or xp not in allowed_xp
                or not isinstance(reported_gold, int)
                or reported_gold not in (self.base_gold, int(self.character["character_gold"]), gold)):
            raise AMFError("Reward belum terkonfirmasi; hasil tidak dikirim ulang. Login ulang untuk cek profil.")
        level = level_for_character_xp(self.character, xp)
        listing = confirmed_result(call("CharacterDAO.getCharactersList", [self.session]), "Verifikasi level")
        matches = [row for row in listing if str(row[0]) == str(self.character["character_id"])]
        if len(matches) != 1 or int(matches[0][2]) != level:
            raise AMFError("Level server belum terkonfirmasi. Login ulang untuk cek profil.")
        if not isinstance(response.get("csf"), str) or not response["csf"]:
            raise AMFError("State mission berikutnya tidak tersedia. Login ulang.")
        pet = rewarded_pet(self.character, self.extra, args[3])
        if pet:
            self.extra["player_pet"] = [pet if row.get("id") == pet["id"] else row
                                        for row in self.extra["player_pet"]]
        self.sequence += 1
        self.character = {**self.character, "character_xp": xp, "character_gold": gold, "character_level": level}
        self.extra["csf"] = response["csf"]
        if is_limited(mission):
            self.extra.setdefault("_completed_room_missions", []).append(mission["id"])
        if response.get("reduce_xp_bonus_time"):
            self.extra["emblem_xp_bonus_times"] = max(0, int(self.extra.get("emblem_xp_bonus_times", 0)) - 1)
        self.usable = True
        return {"finishedAt": datetime.now().astimezone().isoformat(timespec="seconds"),
                "mission": mission["id"], "name": mission["name"],
                "clearSeconds": round(time.monotonic() - start, 3), "level": level,
                "xpGained": xp - before_xp, "goldGained": args[4], "xp": xp, "gold": gold,
                "xpRemaining": xp_to_next_level(xp, self.character)}

    def clear_exam(self, mission, start):
        from combat_rules import SKILLS
        before = dict(self.character)
        configured = dict(mission)
        if mission["battle"].get("self_battle"):
            raw = confirmed_result(call("CharacterDAO.getCharacterProfileById", [
                self.session, str(before["character_id"]), True]), "Profil salinan ujian")
            if not isinstance(raw, dict) or str(raw.get("character_id")) != str(before["character_id"]):
                raise AMFError("Profil salinan ujian tidak valid; hasil tidak dikirim.")
            clone = dict(raw)
            profiles = raw.get("character_skill_profiles") or {}
            ids = profiles.get("hokage") or raw.get("character_equipped_skills", [])
            if not isinstance(ids, list):
                raise AMFError("Daftar jutsu salinan belum didukung; hasil tidak dikirim.")
            clone["character_equipped_skills"] = [str(n).removeprefix("skill") for n in ids]
            if any(not n.isdigit() or int(n) not in SKILLS for n in clone["character_equipped_skills"]):
                raise AMFError("Jutsu salinan ujian belum didukung; gunakan profil Hokage dengan jutsu elemental biasa.")
            from mission28 import validate_character
            validate_character(clone, self.extra, require_sasule=False)
            configured["_clone"] = clone
        if mission["battle"].get("puzzle"):
            # These SWFs finish locally, with no battle or separate answer RPC.
            flow = {"battles": []}
        else:
            flow, _, _ = play_mission(before, mission=configured, extra=self.extra)
        # The official Chunin final requests rankup after battle, before saving the mission.
        self.usable = False
        signing_character = before
        if mission["id"] == "msn59":
            confirmed_result(call("CharacterDAO.rankup", [self.session]), "Kenaikan rank Chunin")
            signing_character = {**before, "character_rank": 2}
        args = update_arguments(self.session, signing_character, self.extra, flow,
                                self.sequence + 1, mission=mission)
        response = call("CharacterService.updateCharacter", args)
        confirmed_result(response, "Hasil ujian")
        self.sequence += 1
        after = self.load_character(str(before["character_id"]))
        old = mission_record(before, mission["id"])
        new = mission_record(after, mission["id"])
        expected_rank = ((2, 3) if mission["id"] == "msn59" else
                         (4, 5) if mission["id"] == "msn136" else (int(before["character_rank"]),))
        if (new[0] != old[0] + 1 or new[1] != old[1]
                or int(after["character_rank"]) not in expected_rank
                or int(after["character_xp"]) != int(before["character_xp"])
                or int(after["character_gold"]) != int(before["character_gold"])):
            self.usable = False
            raise AMFError("Progres/rank ujian belum terkonfirmasi di profil server; masuk ulang, hasil tidak dikirim ulang.")
        return self._event_clear_summary(mission, before, after, start, [])

    def clear_s_mission(self, mission, start):
        before = dict(self.character)
        session_keys(self.extra)
        if not isinstance(self.extra.get("slx"), str) or not self.extra["slx"]:
            raise AMFError("State Grade S tidak lengkap; masuk ulang.")
        # Starting Grade S consumes server energy; neither start nor finish is retried.
        self.usable = False
        response = call("SLevelMission.startMission", [self.session, mission["id"],
                        client_hash(self.session, mission["id"])])
        confirmed_result(response, "Mulai Grade S")
        nonce = response.get("slf")
        if not isinstance(nonce, str) or not nonce:
            raise AMFError("Nonce Grade S tidak tersedia; hasil tidak dikirim. Masuk ulang.")
        args = s_mission_arguments(self.session, self.extra, mission["id"], nonce)
        finished = call("SLevelMission.finishMission", args)
        confirmed_result(finished, "Hasil Grade S")
        inventory = finished.get("update_inventory")
        rewards = inventory.get("add_item_id") if isinstance(inventory, dict) else None
        if not isinstance(rewards, list) or not rewards:
            raise AMFError("Respons reward Grade S belum lengkap; masuk ulang, jangan kirim hasil lagi.")
        after = self.load_character(str(before["character_id"]))
        old_record = mission_record(before, mission["id"])
        new_record = mission_record(after, mission["id"])
        xp_gain = int(after["character_xp"]) - int(before["character_xp"])
        gold_gain = int(after["character_gold"]) - int(before["character_gold"])
        # Grade S has its own reward service; ordinary mission counters may stay unchanged.
        wins = new_record[0] - old_record[0]
        if (wins not in (0, 1) or new_record[1] != old_record[1]
                or new_record[2] != old_record[2] + wins or xp_gain < 0 or gold_gain < 0):
            self.usable = False
            raise AMFError("Profil/reward Grade S belum cocok; hasil tidak dikirim ulang. Masuk ulang.")
        return {"finishedAt": datetime.now().astimezone().isoformat(timespec="seconds"),
                "mission": mission["id"], "name": mission["name"],
                "clearSeconds": round(time.monotonic() - start, 3), "level": int(after["character_level"]),
                "xpGained": xp_gain, "goldGained": gold_gain, "xp": int(after["character_xp"]),
                "gold": int(after["character_gold"]), "xpRemaining": xp_to_next_level(int(after["character_xp"]), after)}

    def clear_event_battle(self, task, start):
        before = dict(self.character)
        self.refresh_event_status(task["event"], "battle", raise_on_error=True)
        reason = unavailable_reason(task, self.character, self.extra)
        if reason:
            raise AMFError(reason)
        battle_mission = {
            "id": task["id"],
            "level": int(self.character["character_level"]),
            "battle": {"encounters": [[{"id": eid, "type": 1} for eid in task["enemies"]]]},
        }
        flow, _, _ = play_mission(self.character, mission=battle_mission, extra=self.extra)
        service = "ChristmasEvent2014.startBattle" if task["event"] == "christmas" else "Thanksgiving2015.startBattle"
        # Starting event battle consumes energy/key; neither start nor reward finish is retried.
        self.usable = False
        started = call(service, [self.session, task["start_arg"], client_hash(self.session, task["start_arg"])])
        confirmed_result(started, f"Mulai {task['name']}")
        if started.get("z9f") is not None:
            self.extra["z9f"] = str(started["z9f"])
        args = boss_reward_arguments(self.session, self.character, self.extra, task["boss_id"], flow, self.sequence)
        finished = call("ItemDAO.getBossReward", args)
        confirmed_result(finished, f"Hasil {task['name']}")
        if finished.get("z9f") is not None:
            self.extra["z9f"] = str(finished["z9f"])
        rewards = _parse_event_rewards(finished)
        after = self.load_character(str(before["character_id"]))
        return self._event_clear_summary(task, before, after, start, rewards)

    def clear_event_minigame(self, task, start):
        before = dict(self.character)
        self.refresh_event_status(task["event"], "minigame", raise_on_error=True)
        reason = unavailable_reason(task, self.character, self.extra)
        if reason:
            raise AMFError(reason)
        if task["event"] == "christmas":
            start_method, finish_method = "ChristmasEvent2015.startMiniGame", "ChristmasEvent2015.finishMiniGame"
            finish_args = [self.session, 0, "1", client_hash(self.session, "01")]
        else:
            start_method, finish_method = "Thanksgiving2015.startMiniGame", "Thanksgiving2015.finishMiniGame"
            finish_args = [self.session, 0, 3, client_hash(self.session, "03")]
        # Starting minigame consumes energy; neither start nor finish is retried.
        self.usable = False
        confirmed_result(call(start_method, [self.session]), f"Mulai {task['name']}")
        finished = call(finish_method, finish_args)
        confirmed_result(finished, f"Hasil {task['name']}")
        rewards = _parse_event_rewards(finished)
        after = self.load_character(str(before["character_id"]))
        return self._event_clear_summary(task, before, after, start, rewards)

    def _event_clear_summary(self, task, before, after, start, rewards):
        xp_gain = int(after["character_xp"]) - int(before["character_xp"])
        gold_gain = int(after["character_gold"]) - int(before["character_gold"])
        if xp_gain < 0 or gold_gain < 0:
            self.usable = False
            raise AMFError("Profil setelah event tidak sesuai; masuk ulang untuk memeriksa hasil.")
        return {"finishedAt": datetime.now().astimezone().isoformat(timespec="seconds"),
                "mission": task["id"], "name": task["name"],
                "clearSeconds": round(time.monotonic() - start, 3), "level": int(after["character_level"]),
                "xpGained": xp_gain, "goldGained": gold_gain, "xp": int(after["character_xp"]),
                "gold": int(after["character_gold"]),
                "xpRemaining": xp_to_next_level(int(after["character_xp"]), after),
                "rewards": rewards}

    def verify(self, initial, completed, mission_id="msn28"):
        identifier = str(self.character["character_id"])
        expected_xp, expected_gold = self.character["character_xp"], self.character["character_gold"]
        expected_pet = equipped_pet(self.character, self.extra)
        before_record = mission_record(initial, mission_id)
        expected_record = (before_record[0] + completed, before_record[1], before_record[2] + completed)
        room_mission = next((row for row in load_room_catalog() if row["id"] == mission_id), {})
        is_exam = bool(room_mission.get("exam"))
        expected_rank = int(self.character["character_rank"]) if is_exam else None
        if (is_exam or any(row["id"] == mission_id and row["grade"] == "S" for row in load_catalog())
                or any(row["id"] == mission_id for row in EVENT_CATALOG)):
            expected_record = mission_record(self.character, mission_id)
        after = self.load_character(identifier)
        after_record = mission_record(after, mission_id)
        actual_pet = equipped_pet(after, self.extra)
        pet_matches = ((actual_pet is None) if expected_pet is None else
                       actual_pet is not None and all(actual_pet[k] == expected_pet[k] for k in ("id", "xp", "level")))
        # Daily/TP records store the completion date in the third field.
        record_matches = (after_record[:2] == expected_record[:2] if room_mission.get("daily")
                          else after_record == expected_record)
        if (not pet_matches or not record_matches
                or (is_exam and int(after["character_rank"]) != expected_rank)
                or int(after["character_xp"]) != int(expected_xp)
                or int(after["character_gold"]) != int(expected_gold)):
            self.usable = False
            raise AMFError("Profil akhir belum cocok dengan log. Login ulang untuk memeriksa hasil.")
        return after


def run_loop(game, mission, count, stop_event, emit, log_path=None):
    """Stop is checked between missions; active result/verification always finishes."""
    if count not in (3, 10, None):
        raise ValueError("Pilih loop 3x, 10x, atau Until Stop.")
    initial = dict(game.character)
    completed = 0
    stop_reason = ""
    writer = stream = path = None
    if log_path is not None:
        path = Path(log_path)
        path.parent.mkdir(parents=True, exist_ok=True)
        # Open the log before any battle, so an unwritable destination cannot lose a clear log.
        stream = path.open("x", newline="", encoding="utf-8")
        writer = csv.DictWriter(stream, fieldnames=LOG_COLUMNS, extrasaction="ignore")
        writer.writeheader()
        stream.flush()
    try:
        while not stop_event.is_set() and (count is None or completed < count):
            emit("status", "Mission aktif — menunggu hasil server…")
            result = game.clear(mission)
            completed += 1
            result["clear"] = completed
            if writer is not None:
                writer.writerow(result)
                stream.flush()
            emit("clear", result)
            if is_limited(mission):
                break
            if mission.get("event"):
                stop_reason = unavailable_reason(mission, game.character, game.extra)
                if stop_reason:
                    break
        if completed:
            emit("status", "Memverifikasi profil akhir; Stop tetap menunggu hasil ini…")
            game.verify(initial, completed, mission["id"])
    finally:
        if stream is not None:
            stream.close()
    return {"completed": completed, "stopped": stop_event.is_set(), "stopReason": stop_reason,
            "logPath": str(path) if path else ""}
