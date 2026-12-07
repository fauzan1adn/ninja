"""Leiko (snake_1) rules from the public Snake_1/PetBase client classes."""
from amf_client import AMFError
from combat_rules import rounded


SNAKE_SKILLS = {0: (0, 0), 1: (.1, 6), 2: (.2, 10)}


def pet_level(xp):
    total, level = 0, 0
    while total <= xp:
        level += 1
        total += rounded(level * 130 * 50 ** (level / 50) * .2)
    return level


def equipped_pet(character, extra):
    pets = [pet for pet in extra.get('player_pet') or [] if pet.get('equipped')]
    if not pets:
        return None
    if len(pets) != 1:
        raise AMFError('Data pet aktif tidak valid: harus satu pet.')
    pet = pets[0]
    skills = pet.get('skills') if pet.get('skills') is not None else [0]
    # ponytail: support snake attack/poison skills; add other pets from their public SWFs when needed.
    if (pet.get('swfName') != 'snake_1' or pet.get('clsName') != 'Snake_1'
            or not isinstance(skills, list) or 0 not in skills
            or any(type(skill) is not int or skill not in SNAKE_SKILLS for skill in skills)):
        raise AMFError(f"Pet {pet.get('name', '')} atau skill pet ini belum didukung; Leiko/snake_1 skill 0–2 didukung.")
    if (type(pet.get('id')) is not int or pet['id'] <= 0
            or type(pet.get('xp')) is not int or pet['xp'] < 0):
        raise AMFError('ID/XP pet tidak valid.')
    level = pet_level(pet['xp'])
    if not 1 <= level <= int(character['character_level']):
        raise AMFError('Level pet di luar rentang karakter.')
    return {**pet, 'skills': skills, 'level': level}


def rewarded_pet(character, extra, xp):
    pet = equipped_pet(character, extra)
    if pet and pet['level'] < int(character['character_level']):
        pet['xp'] += rounded(xp * .2)
        pet['level'] = pet_level(pet['xp'])
    return pet


def pet_action(pet, cooldowns, rng):
    for skill in cooldowns:
        cooldowns[skill] = max(0, cooldowns[skill] - 1)
    ready = [skill for skill in pet['skills'] if cooldowns.get(skill, 0) == 0]
    skill = rng.choice(ready)
    bonus, cooldowns[skill] = SNAKE_SKILLS[skill]
    damage = max(1, rounded(pet['level'] * .6))
    damage += rounded(damage * bonus)
    return {'damage': damage, 'effect': ([{'type': 'poison', 'duration': 3, 'amount': 3}]
                                        if skill == 2 else [])}
