"""Export inspected exam definitions; reads public SWF sources only."""
import hashlib
import json
import re
from pathlib import Path
from tempfile import gettempdir

from tools.export_battle_rules import balanced

ROOT = Path(__file__).resolve().parent.parent
CACHE = Path(gettempdir()) / "ns-missions"
EXAMS = {"Chunin": [55, 56, 57, 58, 59], "Jounin": [132, 133, 134, 135, 136]}


def build():
    data_path = ROOT / "combat_data.json"
    data = json.loads(data_path.read_text(encoding="utf-8"))
    constants = dict(re.findall(r'public static const (\w+):String\s*=\s*"([^"]*)"',
        (Path(gettempdir()) / "ns-code/scripts/ninjasaga/data/BattleData.as").read_text(encoding="utf-8")))
    numbers = [45, 59, 63, 65, 66, 67, 68, 95, 96, 97, 98, 99, 100, 101]
    for n in numbers:
        source = (CACHE / f"ene_{n}/scripts/Ene_{n}.as").read_text(encoding="utf-8")
        stats = dict(re.findall(r'this\._dbCharacter\.character_(\w+)\s*=\s*(\d+);', source))
        model = {"type": int(re.search(r'this\._enemyType = (\d+)', source)[1]),
                 "fixed": {k: int(v) for k, v in stats.items() if k in
                           ("level", "speed", "max_hp", "fire", "water", "earth", "wind", "lightning")}}
        if "SkillArray = [" in source:
            pos = source.index("[", source.index("SkillArray = ["))
            block = balanced(source, pos)
            block = re.sub(r'BattleData\.(\w+)', lambda m: json.dumps(constants[m[1]]), block)
            block = re.sub(r'PositionType\.\w+', '"position"', block)
            rows = json.loads(block)
            model["actions"] = [{"damage": row.get("dmg", 0), "cooldown": row["Cooldown"],
                                 **{key: row[key] for key in ("priority", "action", "target", "lock", "effect", "heal") if key in row}}
                                for row in rows]
            if n == 96:
                model["actions"][3]["hp_limit"] = .5
            if n == 101:
                for i, limit in ((5, .8), (3, .48), (6, .48), (7, .25)):
                    model["actions"][i]["hp_limit"] = limit
        data["enemies"][f"ene_{n}"] = model
    # Legacy classes choose actions directly; preserve their priority and cooldowns.
    def action(damage, cooldown=0, effect=None, target="enemy", **kw):
        return {"damage": damage, "cooldown": cooldown, "target": target,
                **({"effect": [effect]} if effect else {}), **kw}
    def effect(kind, duration, amount=0, **kw):
        return {"type": kind, "duration": duration, "amount": amount, **kw}
    legacy = {
        45: [action(259, 15), action(329, 18, effect("fear", 4)),
             action(0, 20, effect("soul_chains_bundle", 3, 226)), action(146)],
        59: [action(252, 12, also_cooldown=1), action(156, 8), action(40)],
        63: [action(96, 12, effect("parasite", 3, 10)),
             action(0, 16, effect("damage_reduction", 6, 10), "self"),
             action(32, effect=effect("chakra_sucker", 0, 5, chance=15))],
        65: [action(56, 8, effect("stun", 2)), action(0, 12, effect("gate_opening", 4), "self"), action(24)],
        66: [action(0, 14, effect("dodge_bonus", 3, 20), "self", missing_hp_chance=True),
             action(34, 14, effect("bleeding", 4, 15)), action(11)],
        67: [action(11, 12, effect("poison", 3, 4)), action(45, 12), action(20)],
        68: [action(0, 14, effect("damage_reduction", 4, 20), "self", missing_hp_chance=True),
             action(56, 16, effect("stun", 3)), action(11, 10), action(17)],
    }
    for n, actions in legacy.items():
        for i, row in enumerate(actions):
            row["priority"] = i
        data["enemies"][f"ene_{n}"]["actions"] = actions
    data_path.write_text(json.dumps(data, ensure_ascii=False, separators=(",", ":")) + "\n", encoding="utf-8")

    def group(*numbers):
        return [{"id": f"ene_{n}", "type": data["enemies"][f"ene_{n}"]["type"]} for n in numbers]
    rules = {
        55: {"encounters": [], "puzzle": "written"},
        56: {"encounters": [group(36, 36, 36), group(32, 31, 31)]},
        57: {"encounters": [group(65), group(63), group(64)]},
        58: {"encounters": [group(68, 67, 66)]},
        59: {"encounters": [group(45, 59)]},
        132: {"encounters": [], "puzzle": "hand_seals"},
        133: {"encounters": [group(96), group(95), group(97)], "self_battle": True},
        134: {"encounters": [], "puzzle": "kekkai"},
        135: {"encounters": [group(98, 98, 98)], "elements": True},
        136: {"encounters": [group(101), group(101, 99, 100)], "orochi": True},
    }
    rules[57]["encounters"][2][0].update(hp=1720, speed=34)
    rows = json.loads((ROOT / "mission_room.json").read_text(encoding="utf-8"))
    for name, ids in EXAMS.items():
        for i, n in enumerate(ids):
            row = next(r for r in rows if r["id"] == f"msn{n}")
            row.update(exam=name, exam_stage=i + 1, battle=rules[n],
                       sourceSha256=hashlib.sha256((CACHE / f"mission_{n}.swf").read_bytes()).hexdigest())
    (ROOT / "mission_room.json").write_text(json.dumps(rows, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


if __name__ == "__main__":
    build()
