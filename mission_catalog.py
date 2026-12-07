"""Mission-room catalog from the public game data, with honest availability reasons."""
import json
from datetime import datetime
from pathlib import Path

from amf_client import AMFError
from mission28 import mission_record, validate_character

CATEGORIES = ("C", "B", "A", "S", "Special", "Daily", "TP", "Event", "Senjutsu", "Lainnya", "Chunin", "Jounin")
EVENT_CATEGORIES = ("Christmas", "Thanksgiving")
UI_CATEGORIES = CATEGORIES + EVENT_CATEGORIES
EVENT_MODES = ("Battle", "Minigame")

_XMAS_AREAS = ((1, "Takeda", 386), (2, "Jin", 382), (3, "Hanzo", 383), (4, "Suzune", 384), (5, "Shin'ichi", 385))
_TG_BOSSES = ((477, "Giant Rainbow Turkey"), (478, "Monster Pumpkin"), (479, "Cranberry Fairy"),
              (480, "Human Face Yam"), (481, "Giant Corn Humanoid"))

EVENT_CATALOG = (
    [{"id": f"xmas_area{area}_{diff}", "grade": "Christmas", "event": "christmas", "kind": "battle",
      "area": area, "name": f"Area {area} · {name}" + (" x2 (Hard)" if hard else " (Normal)"),
      "enemies": [f"ene_{num}"] * (2 if hard else 1),
      "boss_id": f"enemy{num},enemy{num}" if hard else f"enemy{num}",
      "start_arg": f"{num},{num}" if hard else str(num), "requires_key": False}
     for area, name, num in _XMAS_AREAS
     for diff, hard in (("normal", False), ("hard", True))]
    + [{"id": "xmas_boss", "grade": "Christmas", "event": "christmas", "kind": "battle",
        "area": None, "name": "Boss · Vengeful Fury Jin (1 Key)",
        "enemies": ["ene_387"], "boss_id": "enemy387", "start_arg": "387", "requires_key": True},
       {"id": "xmas_minigame", "grade": "Christmas", "event": "christmas", "kind": "minigame",
        "name": "Christmas Minigame (1 Christmas Stocking)"}]
    + [{"id": f"tg_enemy{num}", "grade": "Thanksgiving", "event": "thanksgiving", "kind": "battle",
        "name": f"Boss {i} · {name}", "enemies": [f"ene_{num}"],
        "boss_id": f"enemy{num}", "start_arg": f"enemy{num}"}
       for i, (num, name) in enumerate(_TG_BOSSES, 1)]
    + [{"id": "tg_minigame", "grade": "Thanksgiving", "event": "thanksgiving", "kind": "minigame",
        "name": "Thanksgiving Minigame (1 Bullet)"}]
)


def event_status_key(task):
    return f"{task['event']}_{task['kind']}"


def event_dropdown_reason(task, character, extra):
    if task["event"] == "christmas":
        if not extra.get("xmas2014_event_enabled"):
            return "Event Christmas belum aktif di server"
    elif task["kind"] == "minigame":
        if not (extra.get("thanksgiving_event_enabled") and extra.get("thanksgiving_minigame")):
            return "Minigame Thanksgiving belum aktif di server"
    elif not extra.get("thanksgiving_event_enabled"):
        return "Event Thanksgiving belum aktif di server"
    status = (extra.get("_event_status") or {}).get(event_status_key(task))
    if isinstance(status, dict):
        if status.get("error"):
            return str(status["error"])
        areas = status.get("area")
        if task.get("area") is not None and isinstance(areas, list):
            open_areas = areas if len(areas) == 1 else list(range(1, len(areas) + 1))
            if task["area"] not in open_areas:
                return f"Area {task['area']} belum terbuka"
        if task.get("requires_key") and int(status.get("key_number", 0)) <= 0:
            return "Membutuhkan Secret Key (key_number: 0)"
        if int(status.get("remain_heart", 0)) < 1:
            return f"Heart / energi event habis (0/{status.get('heart_max', 5)})"
    return ""


def event_unavailable_reason(task, character, extra):
    reason = event_dropdown_reason(task, character, extra)
    if reason:
        return reason
    if task["kind"] == "battle":
        if not isinstance(extra.get("z9t"), str) or not extra["z9t"]:
            return "State event (z9t) belum tersedia; keluar akun lalu masuk ulang"
        try:
            validate_character(character, extra, require_sasule=False)
        except AMFError as error:
            return str(error)
    return ""


def load_room_catalog():
    rows = json.loads(Path(__file__).with_name("mission_room.json").read_text(encoding="utf-8"))
    if (len({row["id"] for row in rows}) != len(rows)
            or any(row["grade"] not in CATEGORIES for row in rows)):
        raise ValueError("Katalog Mission Room tidak valid.")
    return [{**row, "grade": row["exam"]} if row.get("exam") else row for row in rows]


def is_limited(mission):
    return bool(mission.get("exam") or mission.get("special") or mission.get("daily"))


def calendar_day(value):
    try:
        return datetime.strptime(str(value), "%Y%m%d").date() if len(str(value)) == 8 else None
    except ValueError:
        return None


def room_lock_reason(mission, character, extra):
    reason = level_lock_reason(mission, character)
    if reason:
        return reason
    if mission.get("exam"):
        target = 2 if mission["exam"] == "Chunin" else 4
        rank = int(character.get("character_rank", 0))
        if rank >= target:
            return "Rank ujian ini sudah diperoleh"
        if rank not in ((1,) if target == 2 else (2, 3)):
            return "Selesaikan ujian rank sebelumnya terlebih dahulu"
        if mission_record(character, mission["id"])[0] > 0:
            return "Tahap ujian sudah selesai"
        for identifier in (mission.get("requirements") or {}).get("quests", []):
            if mission_record(character, identifier)[0] <= 0:
                return "Selesaikan " + identifier + " terlebih dahulu"
        return ""
    if not mission.get("vendor", True):
        return "Tidak ditawarkan Mission Room pada snapshot data game"
    if mission["id"] in extra.get("_completed_room_missions", []):
        return "Sudah diselesaikan pada sesi ini"
    wins, _, last = mission_record(character, mission["id"])
    if is_limited(mission) and wins:
        if not mission.get("daily"):
            return "Special sudah selesai"
        today, previous = calendar_day(extra.get("current_date")), calendar_day(last)
        if today is None or previous is None:
            return "Daily sudah selesai; reset server belum terkonfirmasi"
        if previous >= today:
            return "Daily sudah selesai hari ini"
    requirements = mission.get("requirements") or {}
    if any(key != "quests" for key in requirements):
        return "Prasyarat khusus mission belum didukung"
    for identifier in requirements.get("quests", []):
        if mission_record(character, identifier)[0] <= 0:
            return "Selesaikan " + identifier + " terlebih dahulu"
    if mission.get("premium") and extra.get("_account_type") != 2:
        return "Memerlukan akun Premium yang terkonfirmasi"
    if mission.get("tp", 0) and int(mission["id"][3:]) not in extra.get("bp_mission_id", []):
        return "Mission TP belum ditawarkan kepada karakter ini"
    return ""


def dropdown_reason(mission, character, extra):
    if mission.get("event"):
        return event_dropdown_reason(mission, character, extra)
    return room_lock_reason(mission, character, extra) or ("" if mission.get("battle") else "Runner belum mendukung alur mission ini")


def load_catalog():
    rows = json.loads(Path(__file__).with_name("missions.json").read_text(encoding="utf-8"))
    if (not isinstance(rows, list) or not rows
            or len({row["id"] for row in rows}) != len(rows)
            or any(row["grade"] not in "CBAS" or not isinstance(row["level"], int) for row in rows)):
        raise ValueError("Katalog mission tidak valid.")
    room = {row["id"]: row for row in load_room_catalog()}
    return [{**room.get(row["id"], {}), **row} for row in rows]


def level_lock_reason(mission, character):
    if int(character.get("character_level", 0)) < mission["level"]:
        return f"Butuh level {mission['level']}"
    return ""


def unavailable_reason(mission, character, extra):
    if mission.get("event"):
        return event_unavailable_reason(mission, character, extra)
    reason = dropdown_reason(mission, character, extra)
    if reason:
        return reason
    if mission.get("battle", {}).get("puzzle"):
        from mission28 import session_keys
        try:
            session_keys(extra)
        except AMFError as error:
            return str(error)
        if any(not isinstance(extra.get(k), str) or not extra[k] for k in ("csf", "q7t")):
            return "State gameplay belum lengkap; masuk ulang."
        return ""
    if mission["grade"] == "S" and (not isinstance(extra.get("slx"), str) or not extra["slx"]):
        return "State Grade S belum tersedia; keluar akun lalu masuk ulang"
    try:
        validate_character(character, extra, require_sasule=False)
    except AMFError as error:
        return str(error)
    return ""


def mission_label(mission):
    if mission.get("event"):
        return f"{mission['grade']} {mission['kind'].title()} · {mission['name']}"
    return f"LV {mission['level']:02d} - {mission['name']} [{mission['id']}]"
