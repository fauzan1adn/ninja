"""Resolve supported Grade C missions; the CLI defaults to Escort the Merchant.

Sources: public mission/enemy SWFs + EnemyBase, BattleProcessor, Mission,
Character.updateDB, DataParser and ClientLibrary (build latest).
"""

import getpass
from datetime import datetime, timedelta, timezone
import hashlib
import json
import math
import random
import secrets
import sys
import time

from amf_client import AMFError, call, login_arguments
from check_login import LoginError, login
from combat_rules import SKILLS, choose_skill, enemy_stats, equipment, rounded
from battle_engine import play as resolve_battle
from pet_rules import equipped_pet, rewarded_pet


SALT = "Vmn34aAciYK00Hen26nT01"
CHARACTER_ID = "00087712"
# shortcut: other passive gear effects and talents require additional combat rules.
KEY_FIELDS = ["69612e383d3a0e2e043d3e3636052c3e3138302b", "6a61352e192d012a33353e",
              "6f6124303f2c526a6a680e2e3a033b32300f3b2801283f", "6b612f293f2b09292f353e013d012e2f3038",
              "6e61313c2e000b3f22", "68613d313200052c3e322901330f3d3232023a3e143b"]


def client_string(value):
    if isinstance(value, list):
        return ",".join(client_string(x) if x is not None else "" for x in value)
    if isinstance(value, bool):
        return "true" if value else "false"
    return str(value)


def client_hash(session, value):
    return hashlib.sha1((client_string(value) + SALT + session).encode()).hexdigest()


def session_keys(extra):
    result = {}
    alphabet = "GhKmNpRtVwYzJqSx"
    translation = str.maketrans(alphabet, "0123456789abcdef")
    for encoded in KEY_FIELDS:
        decoded = "".join(chr(byte ^ (90 + i % 7)) for i, byte in enumerate(bytes.fromhex(encoded)))
        index, field = decoded.split(":", 1)
        value = extra.get(field)
        if not isinstance(value, str) or not value:
            raise AMFError("Required gameplay state is missing; no result submitted.")
        result[int(index)] = value.translate(translation)
    return result


def session_proof(value, key):
    if not value or not key:
        raise AMFError("Missing gameplay state for proof.")
    first = []
    for i, char in enumerate(value):
        byte = (ord(char) + ord(key[(i + 7) % len(key)])) & 255
        first.append(((byte << 6) | (byte >> 2)) & 255)
    second = [byte ^ ord(key[4 * i % len(key)]) ^ ((7 * i) & 255)
              for i, byte in enumerate(reversed(first))]
    output, cumulative = [], len(second) & 255
    for i, byte in enumerate(second):
        changed = (byte - ord(key[len(key) - 1 - i % len(key)]) - cumulative) & 255
        output.append(((changed << 7) | (changed >> 1)) & 255)
        cumulative = (cumulative + byte) & 255
    return bytes(output).hex()


def s_rank_proof(value, key):
    """Main._srk: the separate Grade S proof, bound to the startMission nonce."""
    if not isinstance(value, str) or not value or not isinstance(key, str) or not key:
        raise AMFError("State Grade S tidak lengkap; masuk ulang.")
    first = []
    for i, char in enumerate(value):
        byte = ord(char) ^ ord(key[(i + 4) % len(key)])
        first.append(((byte << 6) | (byte >> 2)) & 255)
    second = []
    for i, byte in enumerate(reversed(first)):
        changed = (byte + ord(key[(2 * i + 1) % len(key)]) + i) & 255
        second.append(((changed & 15) << 4) | ((changed & 240) >> 4))
    output, previous = [], ord(key[0]) & 255
    for i, byte in enumerate(second):
        changed = byte ^ ord(key[(i + 11) % len(key)]) ^ previous ^ (i & 255)
        previous = ((changed >> 1) | (changed << 7)) & 255
        output.append(previous)
    return bytes(output).hex()


def s_mission_arguments(session, extra, mission_id, nonce):
    return [session, mission_id, s_rank_proof(session_keys(extra)[5], nonce), [], 0,
            client_hash(session, mission_id + "0"), s_rank_proof(extra.get("slx"), nonce)]


def result_proof(value, nonce=None):
    key = [58, 126, 44, 73, 50, 36, 46, 110, 75, 53, 91, 116, 61, 115, 90, 71]
    nonce = secrets.token_bytes(12) if nonce is None else nonce
    if len(nonce) != 12:
        raise ValueError("Result proof nonce must have 12 bytes.")
    output = bytearray(value.encode())
    for i, byte in enumerate(output):
        mask = ((key[i % 16] ^ nonce[i % 12]) + i * 7) & 255
        output[i] = ((byte ^ mask) + key[(i + 5) % 16]) & 255
    return (nonce + output).hex()


def level_for_xp(xp):
    total, level = 0, 0
    while total <= xp:
        level += 1
        total += rounded(level * 130 * 50 ** (level / 50))
    return level


def rank_level_cap(character):
    # RankData: promotion exams unlock the next level range.
    return {1: 20, 2: 40, 3: 40, 4: 60, 5: 60, 6: 80, 7: 80,
            8: 100, 9: 100}.get(int(character.get("character_rank", 0)))


def level_for_character_xp(character, xp):
    cap = rank_level_cap(character)
    if cap is not None and int(character["character_level"]) >= cap:
        return cap
    level = level_for_xp(xp)
    return min(level, cap) if cap is not None else level


def xp_for_level(level):
    return sum(rounded(n * 130 * 50 ** (n / 50)) for n in range(1, level))


def xp_to_next_level(xp, character=None):
    if character is not None:
        cap = rank_level_cap(character)
        if cap is not None and int(character["character_level"]) >= cap:
            return 0
    level = level_for_xp(xp)
    return xp_for_level(level + 1) - xp


def mission_record(character, mission_id="msn28"):
    for row in character.get("character_mission", "").split(","):
        parts = row.split(":")
        if parts[0] == mission_id.removeprefix("msn"):
            if len(parts) != 4:
                raise AMFError("Unexpected mission record format.")
            return tuple(map(int, parts[1:]))
    return (0, 0, 0)


def validate_character(character, extra, require_sasule=True):
    wrong_identity = require_sasule and (
        str(character.get("character_id")) != CHARACTER_ID
        or str(character.get("character_name", "")).casefold() != "sasule")
    minimum, maximum = (10, 19) if require_sasule else (1, 100)
    if wrong_identity or not minimum <= int(character.get("character_level", 0)) <= maximum:
        raise AMFError(f"Level karakter harus {minimum}-{maximum}.")
    equipment(character)
    equipped_pet(character, extra)
    if (character.get("bloodline") or character.get("senjutsu")
            or str(character.get("character_hair")) in ("763", "764")):
        raise AMFError("Efek bloodline/senjutsu atau bonus rambut aktif belum didukung.")
    if any(int(character.get("character_" + element, 0)) < 0
           for element in ("fire", "water", "wind", "earth", "lightning")):
        raise AMFError("Invalid character attributes.")
    if any(not isinstance(extra.get(k), str) or not extra[k] for k in ("csf", "q7t")):
        raise AMFError("State gameplay belum lengkap; masuk ulang.")
    session_keys(extra)


def play_mission(character, rng=None, mission=None, extra=None):
    if mission is None:
        mission = {"id": "msn28", "level": 10, "battle": {"encounters": [
            [{"id": "ene_04", "type": 1}], [{"id": "ene_05", "type": 3}],
            [{"id": "ene_05", "type": 3}]]}}
    return resolve_battle(character, mission, rng, pet=equipped_pet(character, extra or {}))


def update_arguments(session, character, extra, flow, sequence=1, mission=None):
    keys = session_keys(extra)
    mission = {"id": "msn28", "xp": 335, "gold": 150} if mission is None else mission
    if mission.get("grade") == "S":
        raise AMFError("Grade S harus diselesaikan melalui SLevelMission.finishMission.")
    mission_id = mission["id"]
    state_hash = client_hash(session, "loadSwf")
    state_hash = client_hash(session, "1_setMission_[object Mission_" + mission_id[3:] + "]_" + state_hash)
    state_hash = client_hash(session, "2_setEventData_" + state_hash)
    state_hash = client_hash(session, "3_completeMission_" + state_hash)
    bonus_times = extra.get("emblem_xp_bonus_times", 0)
    xp = rounded(mission["xp"] * 1.3) if bonus_times and float(bonus_times) > 0 else mission["xp"]
    gold = mission["gold"]
    level = (int(character["character_level"]) if int(character.get("character_rank", 0)) >= 8 else
             level_for_character_xp(character, int(character["character_xp"]) + xp))
    battle_id = str(secrets.randbelow(2_000_000_000) + 1)
    flow_json = json.dumps(flow, separators=(",", ":"), ensure_ascii=True)
    pet = rewarded_pet(character, extra, xp)
    args = [session, character["character_id"], level, xp, gold, [],
            pet["id"] if pet else 0, pet["level"] if pet else 0, mission_id]
    signature = client_hash(session, args + [0, state_hash])
    battle_log = session_proof(keys[1] + "|" + extra["csf"], session)
    proof = result_proof(f"{character['character_id']}|{xp}|{gold}|{mission_id}|{battle_id}")
    return args + [signature, client_hash(session, str(sequence)), 0, state_hash,
                   "1", battle_log, battle_id, flow_json,
                   client_hash(session, "1" + battle_id + flow_json), proof,
                   session_proof(extra["q7t"] + "|" + extra["csf"], session)]


def confirmed_result(response, label):
    if str(response.get("status")) != "1":
        code = response.get("error", response.get("error_code"))
        safe_code = str(code) if isinstance(code, (int, float)) else "not provided"
        raise AMFError(f"{label} rejected (error code {safe_code}); stopped, not retried.")
    return response.get("result")


def select_character(session, character_id=CHARACTER_ID):
    response = call("CharacterDAO.getCharacterById", [session, character_id])
    cooldown = response.get("cooldown", 0)
    if isinstance(cooldown, (int, float)) and 0 < cooldown <= 30:
        # Follow the client's explicit selection countdown; never retry battle results.
        time.sleep(cooldown + 0.2)
        response = call("CharacterDAO.getCharacterById", [session, character_id])
    confirmed_result(response, "Character selection")
    if not isinstance(response.get("result"), dict):
        raise AMFError("Character selection returned no profile.")
    return response


def open_game(username, password):
    web = login(username, password)
    account = confirmed_result(call("SystemService.snsLogin", login_arguments(web)), "Gameplay login")
    if not isinstance(account, list) or len(account) != 4 or not account[3]:
        raise AMFError("Unexpected gameplay session.")
    session = account[3]
    listing = confirmed_result(call("CharacterDAO.getCharactersList", [session]), "Character list")
    if not isinstance(listing, list) or not any(str(row[0]) == CHARACTER_ID and str(row[1]).casefold() == "sasule" for row in listing):
        raise AMFError("SaSule not found on the authenticated account.")
    selection = select_character(session)
    character = confirmed_result(selection, "Character selection")
    xp_hash = client_hash(session, str(character["character_xp"]))
    extra = confirmed_result(call("CharacterDAO.getExtraData", [session, xp_hash, web["token"], selection.get("gk", "")]), "Gameplay state")
    validate_character(character, extra)
    return session, character, extra


def run_once(username, password):
    session, character, extra = open_game(username, password)
    flow, actions, stats = play_mission(character, extra=extra)
    before_record = mission_record(character)
    arguments = update_arguments(session, character, extra, flow)
    response = call("CharacterService.updateCharacter", arguments)
    confirmed_result(response, "Mission result")
    after = select_character(session)["result"]
    after_record = mission_record(after)
    if after_record[0] != before_record[0] + 1 or after_record[1] != before_record[1]:
        raise AMFError("Server mission record did not confirm exactly one win; stopped, not retried.")
    return {"character": after["character_name"], "level": after["character_level"],
            "mission": "msn28", "recordBefore": before_record, "recordAfter": after_record,
            "xpGained": int(after["character_xp"]) - int(character["character_xp"]),
            "goldGained": int(after["character_gold"]) - int(character["character_gold"]),
            "actions": actions, "battleStats": stats}


def run_to_level(username, password, target_level=15, progress=None):
    if not 10 <= target_level <= 19:
        raise ValueError("Supported target level is 10-19.")
    session, character, extra = open_game(username, password)
    initial = dict(character)
    completed = 0
    target_xp = xp_for_level(target_level)
    while int(character["character_level"]) < target_level:
        if completed >= 100:
            raise AMFError("Mission limit reached before target level; stopped.")
        started = time.monotonic()
        level_before = int(character["character_level"])
        flow, actions, stats = play_mission(character, extra=extra)
        args = update_arguments(session, character, extra, flow, sequence=completed + 1)
        response = call("CharacterService.updateCharacter", args)
        confirmed_result(response, "Mission result")
        inventory = response.get("update_inventory", {})
        xp, reported_gold = inventory.get("xp"), inventory.get("gold")
        gold = int(character["character_gold"]) + args[4]
        # The live result can report the cached pre-reward gold; verify the final balance by profile.
        if (not isinstance(xp, int) or not isinstance(reported_gold, int)
                or xp != int(character["character_xp"]) + args[3]
                or reported_gold not in (int(initial["character_gold"]), int(character["character_gold"]), gold)):
            raise AMFError("Server did not confirm expected XP/gold; result not retried.")
        level = level_for_xp(xp)
        listing = confirmed_result(call("CharacterDAO.getCharactersList", [session]), "Level verification")
        matches = [row for row in listing if str(row[0]) == CHARACTER_ID]
        if len(matches) != 1 or int(matches[0][2]) != level:
            raise AMFError("Server character list did not confirm the resulting level; stopped.")
        pet = rewarded_pet(character, extra, args[3])
        if pet:
            extra["player_pet"] = [pet if row.get("id") == pet["id"] else row
                                   for row in extra["player_pet"]]
        completed += 1
        character = {**character, "character_xp": xp, "character_gold": gold, "character_level": level}
        if not isinstance(response.get("csf"), str) or not response["csf"]:
            raise AMFError("Server did not provide state for the next mission; stopped.")
        extra["csf"] = response["csf"]
        if response.get("reduce_xp_bonus_time"):
            extra["emblem_xp_bonus_times"] = max(0, int(extra.get("emblem_xp_bonus_times", 0)) - 1)
        if progress:
            remaining_xp = max(0, target_xp - xp)
            progress({"completed": completed, "missionWinTotal": mission_record(initial)[0] + completed,
                      "mission": "msn28", "levelBefore": level_before,
                      "level": level, "clearSeconds": round(time.monotonic() - started, 3),
                      "finishedAt": datetime.now(timezone(timedelta(hours=7))).isoformat(timespec="seconds"),
                      "xpGained": args[3], "goldGained": args[4], "xp": xp, "gold": gold,
                      "xpRemaining": remaining_xp, "estimatedMissionsRemaining": math.ceil(remaining_xp / 335),
                      "actions": actions, "battleStats": stats})
    after = select_character(session)["result"]
    before_record, after_record = mission_record(initial), mission_record(after)
    if (str(after.get("character_id")) != CHARACTER_ID
            or int(after.get("character_level", 0)) < target_level
            or after_record[0] != before_record[0] + completed
            or after_record[1] != before_record[1]
            or int(after.get("character_xp", 0)) != int(character["character_xp"])
            or int(after.get("character_gold", 0)) != int(character["character_gold"])):
        raise AMFError("Final profile did not confirm target level and mission count; stopped.")
    return {"completed": completed, "level": after["character_level"],
            "xp": after["character_xp"], "gold": after["character_gold"],
            "recordBefore": before_record, "recordAfter": after_record,
            "xpGained": int(after["character_xp"]) - int(initial["character_xp"]),
            "goldGained": int(after["character_gold"]) - int(initial["character_gold"])}


def main():
    completed = 0
    try:
        username, password = input("Username: "), getpass.getpass("Password: ")
        for _ in range(3):
            result = run_once(username, password)
            completed += 1
            print(json.dumps({"confirmed": completed, **result}), flush=True)
        return 0
    except (AMFError, LoginError) as error:
        print(f"Confirmed wins this run: {completed}/3. {error}", file=sys.stderr)
        return 1
    except (KeyboardInterrupt, EOFError):
        print(f"Stopped. Confirmed wins this run: {completed}/3.", file=sys.stderr)
        return 130


if __name__ == "__main__":
    sys.exit(main())
