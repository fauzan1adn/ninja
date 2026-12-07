"""Export inspected mission stages from the public decompiled mission SWFs."""
import hashlib
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def balanced(source, start):
    opening = source[start]
    closing = {"[": "]", "{": "}"}[opening]
    depth, quoted, escaped = 0, False, False
    for index in range(start, len(source)):
        char = source[index]
        if quoted:
            if escaped:
                escaped = False
            elif char == "\\":
                escaped = True
            elif char == '"':
                quoted = False
            continue
        if char == '"':
            quoted = True
        elif char == opening:
            depth += 1
        elif char == closing:
            depth -= 1
            if depth == 0:
                return source[start:index + 1]
    raise ValueError("Unclosed public source data")


def function_body(source, signature):
    match = re.search(signature, source)
    return balanced(source, source.index("{", match.end())) if match else ""


def extract(source, enemy_sources, enemy_order, models=None):
    mission_match = re.search(r'public const id:String\s*=\s*"(msn\d+)"', source)
    mission_id = mission_match[1] if mission_match else "fixture"

    def names(block):
        pattern = r'getByClass\("(Ene_\d+)"\)|"clsName":"(Ene_\d+)"|getByPos\((\d+)\)|find\("enemy(\d+)"\)'
        return [m[1] or m[2] or (enemy_order[int(m[3])] if m[3] else "Ene_" + m[4])
                for m in re.finditer(pattern, block)]

    def enemy(name):
        identifier = name.lower()
        if models is not None:
            model = models[identifier]
            result = {"id": identifier, "type": model["type"]}
            if model.get("hp"):
                result["hp"] = model["hp"]
            if identifier == "ene_39":
                result["type"] = 5 if mission_id == "msn63" else 1
            if identifier == "ene_64":
                result.update(hp=1720, speed=34)
            if identifier == "ene_77" and mission_id == "msn82":
                result["hp"] = 1200
            return result
        raw = enemy_sources[name]
        enemy_type = int(re.search(r'this\._enemyType\s*=\s*(\d+);', raw)[1])
        action = raw.split('public function getBattleAction()', 1)[1].split('internal function', 1)[0]
        if enemy_type not in range(1, 7) or '"effect"' in action or set(re.findall(r'"action":"([^"]+)"', action)) != {"attack"}:
            raise ValueError("Unsupported enemy action: " + name)
        result = {"id": identifier, "type": enemy_type}
        hp = re.search(r'this\.dbChar\.character_max_hp\s*=\s*(\d+);', raw)
        if hp:
            result["hp"] = int(hp[1])
        return result

    def group(block):
        found = names(block)
        if not found:
            raise ValueError("Unsupported enemy group in " + mission_id)
        return [enemy(name) for name in found]

    def groups(block):
        result = []
        for match in re.finditer(r'"enemies"\s*:\s*', block):
            literal = balanced(block, block.index("[", match.end()))
            if '"enemies"' not in literal and literal != "[]":
                result.append(group(literal))
        return result

    def random_stage(pool, count, size, unique=False):
        return {"encounters": [[enemy(name) for name in pool]],
                "engage": {"min": count[0], "max": count[1], "size": size, "unique": unique}}

    if mission_id == "msn274":
        return random_stage([f"Ene_{n}" for n in range(440, 445)], [1, 1], [3, 3], True)
    if mission_id == "msn275":
        return {"stages": [random_stage(["Ene_445", "Ene_446"], [2, 2], [3, 3]),
                           {"encounters": [[enemy(n) for n in ("Ene_447", "Ene_445", "Ene_446")]]}]}
    if mission_id == "msn276":
        return random_stage([f"Ene_{n}" for n in range(448, 451)], [3, 5], [2, 3])
    if mission_id == "msn277":
        # The real boss may occupy map 5, 6 or 8; choose the corresponding valid path.
        return {"routes": [{"stages": [random_stage(["Ene_451", "Ene_452", "Ene_453"], [count, count], [3, 3]),
                                         {"encounters": [[enemy("Ene_454")]]}]}
                           for count in (3, 2, 4)]}
    if mission_id == "msn278":
        return {"stages": [random_stage(["Ene_456", "Ene_457", "Ene_458"], [3, 3], [3, 3]),
                           {"encounters": [[enemy(n) for n in ("Ene_459", "Ene_458", "Ene_456")]]}]}

    constructor = function_body(source, r'public function Mission_\d+\(\)')
    initial = function_body(source, r'override protected function initData\(\)')
    map_groups = groups(constructor) + groups(initial) if initial else groups(source)
    if mission_id == "msn62":
        return {"encounters": [map_groups[0]], "collect": {"target": 5, "chance": .9}}
    engage = "MissionData.EVT_ENGAGE" in initial or '"engage"' in source
    if not engage:
        if not map_groups:
            raise ValueError("No encounters in " + mission_id)
        return {"encounters": map_groups}
    getter = function_body(source, r'public function get enemies\(\)(?:\s*:\s*Array)?')
    pool = names(getter) or names(constructor)
    if not pool:
        raise ValueError("Missing engage pool in " + mission_id)
    def number(field, default):
        match = re.search(r'this\.' + field + r'\s*=\s*(\d+);', source)
        return int(match[1]) if match else default
    stage = {"encounters": [[enemy(n) for n in pool]],
             "engage": {"min": number("minEngageNum", 3), "max": number("maxEngageNum", 5)}}
    fixed_loop = re.search(r'while\([^)]*<\s*(\d+)\)', getter)
    if "randomNumber" in getter:
        size = int(fixed_loop[1]) if fixed_loop else None
        stage["engage"]["size"] = [size, size] if size else [1, 2] if "while" in getter else [1, 1]
    else:
        indices = re.findall(r'this\.eneArr\[(\d+)\]', getter)
        if indices:
            stage["encounters"][0] = [enemy(pool[int(index)]) for index in indices]
        elif fixed_loop:
            stage["encounters"][0] = stage["encounters"][0][:int(fixed_loop[1])]
    if mission_id == "msn82":
        for final_group in map_groups:
            for final_enemy in final_group:
                final_enemy.pop("hp", None)
    return {"stages": [stage, {"encounters": map_groups}]} if map_groups else stage


if __name__ == "__main__":
    cache = Path(sys.argv[1])
    data_source = Path(sys.argv[2]).read_text(encoding="utf-8")
    enemy_order = re.findall(r'"clsName":"([^"]+)"', data_source)
    models = json.loads((ROOT / "combat_data.json").read_text(encoding="utf-8"))["enemies"]
    rows = json.loads((ROOT / "missions.json").read_text(encoding="utf-8"))
    for row in rows:
        source_path = cache / ("mission_" + row["id"][3:]) / "scripts" / ("Mission_" + row["id"][3:] + ".as")
        row["battle"] = extract(source_path.read_text(encoding="utf-8"), {}, enemy_order, models)
        row["completionService"] = "SLevelMission.finishMission" if row["grade"] == "S" else "CharacterService.updateCharacter"
        row["sourceSha256"] = hashlib.sha256(source_path.parents[1].with_suffix(".swf").read_bytes()).hexdigest()
    (ROOT / "missions.json").write_text(json.dumps(rows, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"Exported {len(rows)} complete mission configurations.")
