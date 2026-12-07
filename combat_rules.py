"""Portable public mission, equipment and enemy rules; no account data is stored."""
import json
import math
from pathlib import Path

from amf_client import AMFError

DATA = json.loads(Path(__file__).with_name("combat_data.json").read_text(encoding="utf-8"))
SKILLS = {int(key): (row["damage"], row["cp"], row["type"]) for key, row in DATA["skills"].items()}
SKILL_COOLDOWNS = {int(key): row["cooldown"] for key, row in DATA["skills"].items()}


def rounded(value):
    return math.floor(value + .5)


def equipment(character):
    result = {"damage": 0, "bonus": 0, "agility": 0, "dodge": 0, "critical": 0, "startLog": []}
    body = "BODY_SET_GIRL" if int(character.get("character_gender", 0)) == 1 else "BODY_SET_BOY"
    for field, table, prefix in (("weapon", "WEAPON", "wpn"), ("back_item", "BACK_ITEM", "back"),
                                  ("body_set", body, "set"), ("accessory", "ACCESSORY", "acsy")):
        value = str(character.get("character_equipped_" + field, 0))
        identifier = prefix + value.removeprefix(prefix)
        if identifier == prefix + "0":
            continue
        row = DATA[table].get(identifier)
        if row is None:
            raise AMFError(f"Data perlengkapan {identifier} belum tersedia.")
        effects = row.get("effect") or []
        if isinstance(effects, dict):
            effects = [effects]
        effects = [effect for effect in effects if effect.get("type") not in (None, "", "0", 0)]
        extra = row.get("extra_effect") or {}
        if extra.get("type") not in (None, "", "0", 0):
            raise AMFError(f"Efek tambahan perlengkapan {identifier} belum didukung.")
        for effect in effects:
            kind = effect.get("type")
            if (table == "WEAPON" and effect.get("chance", 100) == 100
                    and effect.get("hit_num", 0) == 0):
                if kind == "add_dodge_reduction" and effect.get("duration", 0) == 0:
                    result["accuracy"] = result.get("accuracy", 0) + effect["amount"]
                    continue
                if kind == "blood_feed" and effect.get("duration", 0) > 1:
                    result["blood_feed"] = dict(effect)
                    continue
            if (table != "BACK_ITEM" or effect.get("type") != "dmgbonus_fix_num"
                    or effect.get("chance", 100) != 100 or effect.get("hit_num", 0) != 0):
                raise AMFError(f"Efek {effect.get('type')} pada {identifier} belum didukung.")
            result["bonus"] += effect["amount"]
        if table == "WEAPON":
            result["damage"] = row.get("damage", 0)
            result["weapon"] = identifier
        if table in ("WEAPON", "BACK_ITEM"):
            result["startLog"].append(identifier)
        for key in ("agility", "dodge", "critical"):
            result[key] += row.get(key, 0)
    # shortcut: combined gear set bonuses (relate_set) are not modeled; base item stats still apply.
    if "weapon" not in result:
        raise AMFError("Pasang senjata untuk menjalankan mission.")
    return result


def encounters(rule, rng):
    if "routes" in rule:
        return encounters(rng.choice(rule["routes"]), rng)
    if "stages" in rule:
        return [group for stage in rule["stages"] for group in encounters(stage, rng)]
    groups = rule["encounters"]
    if "collect" in rule:
        target = rule["collect"]["target"]
        count, collected = 0, 0
        while collected < target:
            count += 1
            if count > 100:
                raise AMFError("Batas pencarian item mission tercapai; hasil tidak dikirim.")
            collected += rng.random() >= 1 - rule["collect"]["chance"]
        return groups * count
    if "engage" not in rule:
        return groups
    engage = rule["engage"]
    count = rng.randint(engage["min"], engage["max"])
    if "size" not in engage:
        return groups * count
    pool = groups[0]
    result = []
    for _ in range(count):
        size = rng.randint(*engage["size"])
        result.append(rng.sample(pool, size) if engage.get("unique") else [rng.choice(pool) for _ in range(size)])
    return result


def polynomial(rows, level):
    value = rows[0]
    return rounded(value["x"] + value["y"] * level * level + value["z"] * level)


def enemy_stats(enemy, level):
    coefficients = {
        1: (2, 2, 1.2, 2, .8, .8, 300, 10, 5, 10),
        2: (3, 2, 1.6, 1, .8, .7, 300, 15, 5, 12),
        3: (1, 2, 1, 2, .8, .9, 300, 10, 5, 9.8),
        4: (3, 2, 1.8, 3, .8, 1.3, 100, 10, 4, 8),
        5: (4, 4, 2.4, 4, 1.6, 1.6, 300, 60, 5, 60),
        6: (5, 1, 3, 4, 1, 1.4, 100, 100, 1, 60),
    }
    if enemy.get("type") not in coefficients:
        raise AMFError("Tipe musuh tidak dikenal; hasil tidak dikirim.")
    damage0, damage_power, damage_factor, speed0, speed_power, speed_factor, divisor, hp0, hp_power, hp_factor = coefficients[enemy["type"]]
    hp = hp0 if level < 2 else rounded(level * hp_factor * hp_power ** (level / 2000))
    speed = speed0 if level < 2 else rounded(level * speed_factor * speed_power ** (level / divisor) + 2)
    damage = damage0 if level < 2 else rounded(level * damage_factor * damage_power ** (level / 500))
    raw = DATA["enemies"].get(enemy.get("id"), {}).get("attributes", {})
    if raw:
        hp = polynomial(raw["max_hp"], level)
        value = raw["speed"][0]
        speed = rounded(value["x"] + level * value["y"] + value["z"])
    fixed = DATA["enemies"].get(enemy.get("id"), {}).get("fixed", {})
    return enemy.get("hp", fixed.get("max_hp", hp)), enemy.get("speed", fixed.get("speed", speed)) + 9, damage


def choose_skill(equipped, cooldowns, cp, attrs):
    usable = [n for n in equipped if cooldowns.get(n, 0) == 0 and SKILLS[n][1] <= cp]
    return max(usable, key=lambda n: SKILLS[n][0] * (1 + attrs[SKILLS[n][2]] / 100), default=None)


def enemy_attributes(enemy, level):
    raw = DATA["enemies"].get(enemy["id"], {}).get("attributes", {})
    fixed = DATA["enemies"].get(enemy["id"], {}).get("fixed", {})
    return {element: fixed.get(element, rounded(level * sum(raw[element][0].values())) if element in raw else 0)
            for element in ("fire", "water", "wind", "earth", "lightning")}


def enemy_action(enemy, level, base_damage, hp_ratio, cooldowns, rng, unlocked=None):
    actions = DATA["enemies"].get(enemy["id"], {}).get("actions")
    if not actions:
        return {"damage": base_damage}
    if any("weight" in row for row in actions):
        index = rng.choices(range(len(actions)), weights=[row.get("weight", 0) for row in actions])[0]
    else:
        unlocked = set() if unlocked is None else unlocked
        for i, row in enumerate(actions):
            if hp_ratio <= row.get("hp_limit", -1) or level >= row.get("lv_limit", 10000):
                unlocked.add(i)
        ready = [i for i, row in enumerate(actions) if cooldowns.get(i, 0) == 0
                 and (not row.get("lock") or i in unlocked or "element" in enemy)
                 and (not row.get("missing_hp_chance") or rng.random() <= 1 - hp_ratio)
                 and ("element" not in enemy or i // 3 == enemy["element"] - 1)]
        index = min(ready, key=lambda i: actions[i].get("priority", 100)) if ready else 0
    action = dict(actions[index])
    cooldowns[index] = action.get("cooldown", 0)
    other = action.get("also_cooldown")
    if other is not None and cooldowns.get(other, 0) == 0:
        cooldowns[other] = actions[other]["cooldown"]
    damage = action.get("damage", "base")
    action["damage"] = (polynomial(damage, level) if isinstance(damage, list)
                        else base_damage if damage == "base" else damage)
    effects = action.get("effect") or []
    action["effect"] = [effects] if isinstance(effects, dict) else effects
    return action
