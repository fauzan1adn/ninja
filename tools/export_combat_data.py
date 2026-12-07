"""Read the public client's equipment, skill and enemy definitions."""
import json
import re
import sys
from pathlib import Path


def extract(path):
    source = Path(path).read_text(encoding="utf-8")
    source = re.sub(r'\\(?!["\\/bfnrtu])', '', source)
    data = {}
    for name in ("WEAPON", "BACK_ITEM", "BODY_SET_BOY", "BODY_SET_GIRL", "ACCESSORY", "SKILL", "ENEMY"):
        match = re.search(r'public static const ' + name + r':Object\s*=\s*', source)
        if not match:
            raise ValueError("Missing public data: " + name)
        data[name], _ = json.JSONDecoder().raw_decode(source[match.end():])
    return data


def build(path, cache, constants_path):
    data = extract(path)
    constants = dict(re.findall(r'public static const (\w+):String\s*=\s*"([^"]*)"',
                               Path(constants_path).read_text(encoding="utf-8")))
    models = {}
    for source_path in sorted(Path(cache).glob("ene_*/scripts/Ene_*.as")):
        source = source_path.read_text(encoding="utf-8")
        if len(source) < 100:
            continue
        identifier = source_path.stem.lower()
        numeric = int(identifier[4:])
        if numeric >= 440 or "setEnemyAttribute(enemyObj)" in source:
            raw = data["ENEMY"]["enemy" + str(numeric)]
            models[identifier] = {"type": raw["type"], "attributes": {
                key: raw[key] for key in ("max_hp", "max_cp", "speed", "fire", "water", "earth", "wind", "lightning")},
                "actions": [{"damage": row["damage"], "cooldown": row["cooldown"],
                             **{key: row[key] for key in ("priority", "action", "target", "lock", "hp_limit", "lv_limit", "effect") if key in row}}
                            for row in raw["skill"]]}
            continue
        match = re.search(r'this\._enemyType\s*=\s*(\d+);', source)
        if not match:
            raise ValueError("Missing enemy type: " + identifier)
        model = {"type": int(match[1])}
        hp = re.search(r'this\.dbChar\.character_max_hp\s*=\s*(\d+);', source)
        if hp:
            model["hp"] = int(hp[1])
        if "this.SkillArray = [" in source:
            block = "[" + source.split("this.SkillArray = [", 1)[1].split("];", 1)[0] + "]"
            block = block.replace("this._damage", '"base"')
            block = re.sub(r'BattleData\.(\w+)', lambda m: json.dumps(constants[m[1]]), block)
            block = re.sub(r'PositionType\.\w+', '"position"', block)
            actions = json.loads(block)
            model["actions"] = [{"damage": row["dmg"], "cooldown": row["Cooldown"],
                                 **{key: row[key] for key in ("priority", "action", "target", "lock", "effect") if key in row}}
                                for row in actions]
        models[identifier] = model
    # These legacy enemy classes implement their actions directly rather than SkillArray.
    for identifier, chance, effect in (("ene_39", .3, {"type": "blind", "duration": 2, "amount": 25}),
                                      ("ene_74", .5, {"type": "poison", "duration": 2, "amount": 2}),
                                      ("ene_77", .5, {"type": "blind", "duration": 2, "amount": 10})):
        models[identifier]["actions"] = [{"damage": "base", "weight": 1 - chance},
                                         {"damage": "base", "weight": chance, "effect": [effect]}]
    models["ene_75"]["actions"] = [{"damage": "base", "weight": .5}, {"damageScale": 2, "weight": .5}]
    models["ene_78"]["actions"] = [{"damageScale": 1.5, "weight": .5},
                                      {"damage": "base", "weight": .5, "effect": [{"type": "drain_chakra", "duration": 1, "amount": 100}]}]
    models["ene_64"]["actions"] = [{"damage": damage, "priority": i + 1, "cooldown": cooldown}
                                      for i, (damage, cooldown) in enumerate(((30, 12), (35, 14), (120, 14), (40, 0)))]
    gear_keys = ("id", "name", "damage", "agility", "dodge", "critical", "effect", "extra_effect", "relate_set", "level")
    result = {name: {key: {field: row[field] for field in gear_keys if field in row}
                     for key, row in data[name].items()}
              for name in ("WEAPON", "BACK_ITEM", "BODY_SET_BOY", "BODY_SET_GIRL", "ACCESSORY")}
    result["skills"] = {str(row["dbid"]): {key: row[key] for key in ("damage", "cp", "cooldown", "type", "level")}
                        for row in data["SKILL"].values()
                        if row.get("type") in ("fire", "water", "wind", "earth", "lightning")
                        and row.get("damage", 0) > 0 and row.get("target", 0) == 0
                        and not row.get("skill_cooldown_group")
                        and not (row.get("effect") or {}).get("type")
                        and not row.get("extra_effect")}
    result["enemies"] = models
    return result


if __name__ == "__main__":
    result = build(sys.argv[1], sys.argv[2], sys.argv[3])
    output = Path(__file__).resolve().parent.parent / "combat_data.json"
    output.write_text(json.dumps(result, ensure_ascii=False, separators=(",", ":")) + "\n", encoding="utf-8")
    print("Exported combat definitions:", len(result["enemies"]), "enemies,", len(result["skills"]), "plain jutsu")
