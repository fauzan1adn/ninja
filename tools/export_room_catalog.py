"""Export every public Mission Room ID, retaining inactive and unimplemented entries."""
import hashlib
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT))
from tools.export_catalog import extract
from tools.export_battle_rules import extract as battle_rules

# These additional Special scripts were inspected: ordinary encounters then EVT_FINISH.
REVIEWED = {"msn5", "msn11", "msn36", "msn37", "msn38", "msn54"}


def build(detail, data, cache, enemy_data):
    rows = extract(detail, data, include_room=True)
    base = {row["id"]: row for row in json.loads((ROOT / "missions.json").read_text(encoding="utf-8"))}
    models = json.loads((ROOT / "combat_data.json").read_text(encoding="utf-8"))["enemies"]
    order = re.findall(r'"clsName":"([^"]+)"', Path(enemy_data).read_text(encoding="utf-8"))
    for row in rows:
        row["sourceGrade"], row["grade"] = row["grade"], row["category"]
        if row["id"] in base:
            row.update({key: base[row["id"]][key] for key in ("battle", "sourceSha256", "completionService")})
        elif row["id"] in REVIEWED:
            stem = "mission_" + row["id"][3:]
            source = Path(cache) / stem / "scripts" / ("Mission_" + row["id"][3:] + ".as")
            row["battle"] = battle_rules(source.read_text(encoding="utf-8"), {}, order, models)
            row["sourceSha256"] = hashlib.sha256((Path(cache) / (stem + ".swf")).read_bytes()).hexdigest()
            row["completionService"] = "CharacterService.updateCharacter"
    return rows


if __name__ == "__main__":
    rows = build(*sys.argv[1:5])
    (ROOT / "mission_room.json").write_text(json.dumps(rows, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"Exported {len(rows)} Mission Room IDs; {sum(bool(row.get('battle')) for row in rows)} inspected battle configurations.")
