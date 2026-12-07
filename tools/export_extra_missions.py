"""Add reviewed Special/Daily battles and local puzzles from public SWF sources."""
import hashlib
import json
import sys
from pathlib import Path

from tools.export_battle_rules import extract

ROOT = Path(__file__).resolve().parent.parent
# These scripts use ordinary encounters/engages followed by EVT_FINISH.
BATTLES = {6, 52, 66, 84, 85, 86, 87, 88, 90, 91, 92, 93, 94, 95, 97, 98, 99, 108,
           105, 106, 119, 120, 122, 125, 126, 127, 128, 129, 130, 131,
           162, 163, 164, 165, 166, 167, 168, 239, 50}
# The client completes these minigames locally; no battle or answer RPC is sent.
PUZZLES = {170, 171, 172, 173, 174, 224, 225}


def build(rows, cache, models):
    cache = Path(cache)
    # These three legacy enemies only vary their attack animation.
    for number in (81, 86, 93):
        source = (cache / f"ene_{number}" / "scripts" / f"Ene_{number}.as").read_text(encoding="utf-8")
        model = extract('public const id:String = "fixture"; "enemies":[EnemyData.getInstance().getByClass("Ene_' + str(number) + '")]',
                        {f"Ene_{number}": source}, [])
        models[f"ene_{number}"] = {"type": model["encounters"][0][0]["type"]}
    for row in rows:
        number = int(row["id"][3:])
        if number not in BATTLES | PUZZLES:
            continue
        stem = f"mission_{number}"
        source = (cache / stem / "scripts" / f"Mission_{number}.as").read_text(encoding="utf-8")
        if "MissionData.EVT_FINISH" not in source:
            raise ValueError(f"Missing completion event: {stem}")
        if number in PUZZLES:
            if "EVT_BATTLE" in source or "EVT_ENGAGE" in source:
                raise ValueError(f"Unexpected battle in local puzzle: {stem}")
            row["battle"] = {"puzzle": True}
        else:
            row["battle"] = extract(source, {}, [], models)
        row["completionService"] = "CharacterService.updateCharacter"
        row["sourceSha256"] = hashlib.sha256((cache / (stem + ".swf")).read_bytes()).hexdigest()
    return rows


if __name__ == "__main__":
    room = ROOT / "mission_room.json"
    combat = ROOT / "combat_data.json"
    data = json.loads(combat.read_text(encoding="utf-8"))
    rows = build(json.loads(room.read_text(encoding="utf-8")), sys.argv[1], data["enemies"])
    room.write_text(json.dumps(rows, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    combat.write_text(json.dumps(data, ensure_ascii=False, separators=(",", ":")) + "\n", encoding="utf-8")
    print(f"Added {len(BATTLES)} battles and {len(PUZZLES)} local puzzles.")
