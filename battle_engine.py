"""Resolve configured mission encounters before any completion request is sent."""
import math
import random

from amf_client import AMFError
from pet_rules import pet_action
from combat_rules import (SKILLS, SKILL_COOLDOWNS, choose_skill, encounters, enemy_action,
                          enemy_attributes, enemy_stats, equipment, rounded)


BUFFS = {"damage_bonus", "critical_chance_bonus", "dodge_bonus", "damage_reduction", "pet_heal", "guard", "serene_mind",
         "bunny_frenzy", "reactive_force", "among_rocks", "gate_opening", "heal", "frenzy", "blood_feed"}
DEBUFFS = {"blind", "poison", "burning", "stun", "chaos", "bundle", "bleeding", "battle_internal_injury",
           "dismantle", "burn_cp", "fear_weaken", "drain_chakra", "add_cooldown", "burn_hp", "clear_buff_no_random",
           "colliding_wave", "dark_curse", "dodge_reduction", "drain_hp", "ecstatic_sound", "meridians_seal",
           "pet_burn", "pet_weaken", "fear", "sleep", "parasite", "chakra_sucker", "soul_chains_bundle"}


def exam_elements(background, mode, count):
    # Battle.Mission135_SetElementalMan_attribute, order: fire/wind/lightning/earth/water.
    elements = ("fire", "wind", "lightning", "earth", "water")
    normal = ((30, 0, 5, 5, 0), (0, 30, 0, 0, 5), (0, 5, 30, 0, 0),
              (5, 0, 0, 30, 0), (0, 0, 0, 5, 30))
    strong = ((60, 5, 30, 5, 5), (5, 60, 5, 5, 30), (5, 30, 60, 30, 30),
              (30, 5, 5, 60, 5), (5, 5, 5, 30, 60))
    weak_against = (5, 1, 4, 2, 3)
    scale = {3: 1, 2: 1.25, 1: 1.5}[count]
    if background == mode:
        return dict(zip(elements, strong[mode - 1])), scale, .5
    if background == weak_against[mode - 1]:
        return dict.fromkeys(elements, 0), .2 * scale, 1.5
    return dict(zip(elements, normal[mode - 1])), scale, 1


def play(character, mission, rng=None, pet=None):
    rng = random.Random() if rng is None else rng
    gear = equipment(character)
    level = int(character["character_level"])
    attrs = {element: int(character.get("character_" + element, 0))
             for element in ("fire", "water", "wind", "earth", "lightning")}
    max_hp = 100 + (level - 1) * 40 + attrs["earth"] * 30
    max_cp = 100 + (level - 1) * 40 + attrs["water"] * 30
    hp, cp = max_hp, max_cp
    agility = 10 + level - 1 + attrs["wind"] + gear["agility"]
    equipped = [n for n in SKILLS if str(n) in character.get("character_equipped_skills", [])]
    groups = [[dict(enemy) for enemy in group] for group in encounters(mission["battle"], rng)]
    if mission["battle"].get("puzzle"):
        return {"battles": []}, [], {"hp": hp, "maxHP": max_hp, "cp": cp, "maxCP": max_cp}
    if not groups or any(not group or len(group) > 3 for group in groups):
        raise AMFError("Konfigurasi encounter tidak valid; hasil tidak dikirim.")
    if mission["battle"].get("self_battle"):
        groups.append([{"id": 0, "type": 1, "clone": True}])
    main_id = int(character["character_id"])
    battles, actions = [], []
    for encounter, enemies in enumerate(groups, 1):
        clone = mission.get("_clone")
        clone_gear = equipment(clone) if clone else None
        clone_attrs = ({e: int(clone.get("character_" + e, 0)) for e in attrs} if clone else {})
        clone_level = int(clone["character_level"]) if clone else 0
        clone_cp = (100 + (clone_level - 1) * 40 + clone_attrs.get("water", 0) * 30) * 5
        clone_combustion = 0
        stats = [((100 + (clone_level - 1) * 40 + clone_attrs.get("earth", 0) * 30) * 5,
                  10 + clone_level - 1 + clone_attrs.get("wind", 0) + clone_gear["agility"], clone_gear["damage"])
                 if enemy.get("clone") and clone_gear else enemy_stats(enemy, mission["level"]) for enemy in enemies]
        if any(enemy.get("clone") for enemy in enemies) and not clone:
            raise AMFError("Profil salinan Shinobi Tower belum tersedia; hasil tidak dikirim.")
        maxima = [max_hp] + [row[0] for row in stats]
        health = [hp] + [row[0] for row in stats]
        attributes = [attrs] + [dict(clone_attrs) if enemy.get("clone") else enemy_attributes(enemy, mission["level"]) for enemy in enemies]
        identifiers = [main_id] + [rounded(rng.uniform(0, 1_000_000)) for _ in enemies]
        targets = [main_id] + [enemy["id"] for enemy in enemies]
        positions = [0] * len(health)
        speeds = [agility] + [row[1] for row in stats]
        if any(not 0 < speed < 480 for speed in speeds):
            raise AMFError("Kecepatan karakter/musuh di luar rentang battle.")
        pet_side = len(health) if pet else None
        enemy_sides = range(1, len(health))
        if pet:
            pet_hp = 100 + (pet["level"] - 1) * 40
            maxima.append(pet_hp)
            health.append(pet_hp)
            attributes.append(dict.fromkeys(attrs, 0))
            identifiers.append(pet["id"])
            targets.append(pet["id"])
            positions.append(0)
            speeds.append(10 + pet["level"] - 1)
        rates = [300 * 48 / (48 - speed / 10) for speed in speeds]
        pet_cooldowns = {}
        cooldowns = [{} for _ in health]
        unlocked = [set() for _ in health]
        statuses = [{} for _ in health]
        battle = {"start_log": ",".join(gear["startLog"]) + ",", "step_log": [], "enemyid": targets[1:1 + len(enemies)]}
        player_turns, last_action, combustion = 0, "", 0
        turns = 0
        background = 0
        element_deal, element_suffer = {}, {}

        def rotate_elements():
            nonlocal background
            alive_enemies = [i for i in enemy_sides if health[i] > 0]
            next_background = rng.randint(1, 5)
            background = next_background if next_background != background else background % 5 + 1
            modes = rng.sample([m for m in range(1, 6) if m != background], len(alive_enemies) - 1) + [background]
            rng.shuffle(modes)
            for i, mode in zip(alive_enemies, modes):
                attributes[i], element_deal[i], element_suffer[i] = exam_elements(background, mode, len(alive_enemies))
                enemies[i - 1] = {**enemies[i - 1], "element": mode}

        def won():
            if mission["battle"].get("orochi"):
                return health[1] <= (maxima[1] * .5 if encounter == 1 else 0)
            return not any(health[i] > 0 for i in enemy_sides)

        def amount(side, kind):
            effect = statuses[side].get(kind, {})
            return effect.get("amount", 0) if effect.get("duration", 0) > 0 else 0

        def active(side, kind):
            return statuses[side].get(kind, {}).get("duration", 0) > 0

        def update_hp(side, delta, effect=None, source=None):
            before = health[side]
            health[side] = max(0, min(maxima[side], before + int(delta)))
            if delta:
                battle["step_log"].append({"round": player_turns, "type": "debuff" if effect else "attack",
                    "side": "ally" if side in (0, pet_side) else "enemy", "src": source, "action": last_action,
                    "effect": effect, "tgt": targets[side], "dmg": int(delta), "tgtMaxHP": maxima[side],
                    "hpBefore": before, "hpAfter": health[side], "deducted": int(health[side] < before)})
            battle["step"] = player_turns - 1

        if mission["battle"].get("elements"):
            rotate_elements()
        while health[0] > 0 and not won():
            alive = [value > 0 for value in health]
            elapsed = min((600 - pos) / rate for i, (pos, rate) in enumerate(zip(positions, rates)) if alive[i])
            positions = [min(600, math.ceil(pos + rate * elapsed)) if alive[i] else 0
                         for i, (pos, rate) in enumerate(zip(positions, rates))]
            for side in range(len(health)):
                if positions[side] < 600 or health[side] <= 0 or health[0] <= 0 or won():
                    continue
                positions[side] = 0
                turns += 1
                if turns > 5000 or len(battle["step_log"]) >= 10000:
                    raise AMFError("Batas durasi battle tercapai; hasil tidak dikirim.")
                if side == 0:
                    player_turns += 1
                    alive_count = sum(health[i] > 0 for i in enemy_sides)
                    if mission["battle"].get("elements") and player_turns > 1 and (player_turns - 1) % (5 + alive_count) == 0:
                        rotate_elements()
                cooldowns[side] = {key: max(0, duration - 1) for key, duration in cooldowns[side].items()}
                turn_gear = gear if side == 0 else clone_gear if side != pet_side and enemies[side - 1].get("clone") else None
                # BattleProcessor.nextRound refreshes weapon blood feed before every action, including jutsu.
                if turn_gear and turn_gear.get("blood_feed"):
                    statuses[side]["blood_feed"] = {**turn_gear["blood_feed"], "source": identifiers[side]}
                turn_effects = [effect for effect in statuses[side].values() if effect.get("duration", 0) > 0]
                for effect in turn_effects:
                    kind = effect["type"]
                    if kind in ("poison", "burning", "pet_burn", "parasite"):
                        update_hp(side, -rounded(maxima[side] * effect.get("amount", 0) / 100), kind, effect["source"])
                    elif kind == "soul_chains_bundle":
                        update_hp(side, -int(effect["amount"]), kind, effect["source"])
                    elif kind == "colliding_wave" and effect.get("amount"):
                        update_hp(side, -rounded(maxima[side] * effect["amount"] / 100), kind, effect["source"])
                        if side == 0:
                            cp = max(0, cp - rounded(max_cp * effect["amount"] / 100))
                    elif kind == "pet_heal" and not active(side, "battle_internal_injury"):
                        update_hp(side, rounded(maxima[side] * effect.get("amount", 0) / 100), kind, effect["source"])
                    elif kind == "burn_cp" and side == 0:
                        cp = max(0, cp - rounded(max_cp * effect.get("amount", 0) / 100))
                try:
                    if health[side] <= 0 or any(active(side, k) for k in ("stun", "chaos", "fear", "sleep")):
                        continue
                    if side == 0:
                        combustion = max(0, combustion - 1)
                        if not combustion and rng.random() <= attrs["fire"] * .004:
                            combustion = 2
                        chosen = choose_skill([] if any(active(0, k) for k in ("bundle", "meridians_seal", "ecstatic_sound", "soul_chains_bundle")) else equipped,
                                              cooldowns[0], cp, attrs)
                        if chosen is None:
                            if active(0, "dismantle"):
                                continue
                            last_action, base = gear["weapon"], gear["damage"]
                        else:
                            damage, cost, element = SKILLS[chosen]
                            cp -= cost
                            cooldowns[0][chosen] = SKILL_COOLDOWNS[chosen]
                            base = damage + rounded(damage * attrs[element] / 100) + rounded(damage * attrs["fire"] * .004)
                            if combustion:
                                base += rounded(damage * .3)
                            last_action = "skill" + str(chosen)
                        actions.append({"encounter": encounter, "action": last_action, "cpAfter": cp})
                        target_side = next(i for i in enemy_sides if health[i] > 0)
                        action = {"damage": base}
                    elif side == pet_side:
                        last_action = "pet"
                        target_side = next(i for i in enemy_sides if health[i] > 0)
                        if active(target_side, "sleep") or active(side, "bundle"):
                            continue
                        action = pet_action(pet, pet_cooldowns, rng)
                    elif enemies[side - 1].get("clone"):
                        target_side = 0
                        clone_skills = [n for n in SKILLS if str(n) in clone.get("character_equipped_skills", [])]
                        clone_combustion = max(0, clone_combustion - 1)
                        if not clone_combustion and rng.random() <= clone_attrs["fire"] * .004:
                            clone_combustion = 2
                        chosen = choose_skill([] if any(active(side, k) for k in
                            ("bundle", "meridians_seal", "ecstatic_sound", "soul_chains_bundle")) else clone_skills,
                            cooldowns[side], clone_cp, clone_attrs)
                        if chosen is None:
                            if active(side, "dismantle"):
                                continue
                            action = {"damage": clone_gear["damage"]}
                        else:
                            damage, cost, element = SKILLS[chosen]
                            clone_cp -= cost
                            cooldowns[side][chosen] = SKILL_COOLDOWNS[chosen]
                            action = {"damage": damage + rounded(damage * clone_attrs[element] / 100)
                                      + rounded(damage * clone_attrs["fire"] * .004)
                                      + (rounded(damage * .3) if clone_combustion else 0)}
                    else:
                        target_side = 0
                        if enemies[side - 1]["id"] == "ene_65" and active(side, "gate_opening") and statuses[side]["gate_opening"]["duration"] == 1:
                            action = {"damage": 24}
                        else:
                            action = enemy_action(enemies[side - 1], mission["level"], stats[side - 1][2],
                                              health[side] / maxima[side], cooldowns[side], rng, unlocked[side])
                    effects = action.get("effect") or []
                    if any(effect.get("type") not in BUFFS | DEBUFFS for effect in effects):
                        raise AMFError("Efek musuh belum dikenali; hasil tidak dikirim.")
                    self_action = action.get("target") == "self" or (action.get("action") == "special"
                        and not action.get("target") and all(e["type"] in BUFFS for e in effects))
                    if self_action:
                        target_side = side
                    base = rounded(rng.uniform(action["damage"] * .8, action["damage"] * 1.2)) * action.get("damageScale", 1)
                    if side == pet_side:
                        base = max(1, base)
                        battle["step_log"].append({"round": player_turns, "type": "pet_attack", "side": "enemy",
                            "src": "pet" + str(pet["id"]), "action": "pet", "petLevel": pet["level"], "dmg": -base})
                    base = rounded(base * (1 + amount(side, "damage_bonus") / 100) * (1 - amount(side, "fear_weaken") / 100)
                                   * (1 - amount(side, "pet_weaken") / 100) * (1 - amount(side, "ecstatic_sound") / 100))
                    if active(side, "bunny_frenzy"):
                        base = rounded(base * 1.2)
                    if active(side, "gate_opening"):
                        base = rounded(base * 1.5)
                    if active(side, "frenzy"):
                        base = rounded(base * 1.2)
                    if active(side, "dark_curse"):
                        base = rounded(base * .9)
                    attacker_gear = gear if side == 0 else clone_gear if side != pet_side and enemies[side - 1].get("clone") else None
                    defender_gear = gear if target_side == 0 else clone_gear if target_side != pet_side and enemies[target_side - 1].get("clone") else None
                    dodge = max(0.0, (.05 + attributes[target_side]["wind"] * .004 + amount(target_side, "dodge_bonus") / 100
                                      + amount(side, "blind") / 100 + (defender_gear["dodge"] / 100 if defender_gear else 0)
                                      - amount(target_side, "dodge_reduction") / 100
                                      - (attacker_gear.get("accuracy", 0) / 100 if attacker_gear else 0)))
                    if not self_action and rng.random() <= min(1, dodge):
                        battle["step"] = player_turns - 1
                        continue
                    critical_chance = .05 + attributes[side]["lightning"] * .004 + amount(side, "critical_chance_bonus") / 100
                    if attacker_gear:
                        critical_chance += attacker_gear["critical"] / 100
                    multiplier = 1.5 + attributes[side]["lightning"] * .008
                    damage = int(base * multiplier) if not self_action and rng.random() <= critical_chance else base
                    if attacker_gear:
                        damage += attacker_gear["bonus"]
                    damage = rounded(damage * element_deal.get(side, 1) * element_suffer.get(target_side, 1))
                    damage = rounded(damage * (1 + amount(target_side, "bleeding") / 100)
                                     * max(0, 1 - amount(target_side, "damage_reduction") / 100))
                    if active(target_side, "guard"):
                        damage = rounded(damage * .5)
                    if active(target_side, "bunny_frenzy"):
                        damage = rounded(damage * 2)
                    if active(target_side, "frenzy"):
                        damage = rounded(damage * 1.2)
                    if active(target_side, "among_rocks"):
                        damage = (0 if statuses[target_side]["among_rocks"].get("duration") == 2
                                  else rounded(damage * max(0, 1 - amount(target_side, "among_rocks") / 100)))
                    if action.get("heal") and not active(target_side, "battle_internal_injury"):
                        update_hp(target_side, action["heal"], "heal", identifiers[side])
                    if damage:
                        update_hp(target_side, -damage, source=identifiers[side])
                        statuses[target_side].pop("sleep", None)
                        if not self_action and active(side, "blood_feed") and not active(side, "battle_internal_injury"):
                            update_hp(side, rounded(abs(damage) * amount(side, "blood_feed") / 100),
                                      "blood_feed", identifiers[side])
                        if not self_action and active(target_side, "reactive_force") and health[side] > 0:
                            rf = statuses[target_side]["reactive_force"]
                            if rng.random() <= rf.get("chance", 100) / 100:
                                update_hp(side, -rounded(damage * rf.get("amount", 30) / 100), "reactive_force", identifiers[target_side])
                    for effect in effects:
                        chance = effect.get("chance")
                        if chance is not None and rng.random() > chance / 100:
                            continue
                        kind = effect["type"]
                        effect_side = side if kind in BUFFS else target_side
                        if kind == "chakra_sucker":
                            if target_side == 0:
                                cp = max(0, cp - rounded(max_cp * effect.get("amount", 0) / 100))
                        elif kind == "heal":
                            pass
                        elif kind == "drain_chakra":
                            if effect_side == 0:
                                cp = max(0, cp - rounded(cp * effect.get("amount", 0) / 100))
                        elif kind == "burn_hp":
                            update_hp(target_side, -rounded(maxima[target_side] * effect.get("amount", 0) / 100), kind, identifiers[side])
                        elif kind == "drain_hp":
                            drained = rounded(health[target_side] * .15)
                            update_hp(target_side, -drained, kind, identifiers[side])
                            update_hp(side, drained, kind, identifiers[target_side])
                        elif kind == "clear_buff_no_random":
                            statuses[target_side] = {k: v for k, v in statuses[target_side].items() if k not in BUFFS}
                        elif kind == "add_cooldown":
                            if target_side == 0 and equipped:
                                chosen_cd = rng.choice(equipped)
                                cooldowns[0][chosen_cd] = cooldowns[0].get(chosen_cd, 0) + int(effect.get("amount", 0))
                        elif kind == "colliding_wave":
                            statuses[target_side][kind] = {**effect, "source": identifiers[side]}
                            statuses[target_side]["stun"] = {"type": "stun", "duration": effect.get("duration", 1), "source": identifiers[side]}
                        else:
                            statuses[effect_side][kind] = {**effect, "source": identifiers[side]}
                    battle["step"] = player_turns - 1
                finally:
                    for effect in turn_effects:
                        effect["duration"] -= 1
        hp = health[0]
        if hp <= 0:
            raise AMFError("Battle lokal kalah; kemenangan tidak dikirim ke server.")
        battles.append(battle)
    return {"battles": battles}, actions, {"hp": hp, "maxHP": max_hp, "cp": cp, "maxCP": max_cp}
