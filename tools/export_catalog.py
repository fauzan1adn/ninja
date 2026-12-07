"""Export the public decompiled MissionDetail and Data grade lists as portable JSON."""
import json
import re
import sys
from pathlib import Path


def extract(detail_path, data_path, include_room=False):
    detail = Path(detail_path).read_text(encoding="utf-8")
    # ActionScript permits escaped apostrophes and other non-JSON string escapes.
    detail = re.sub(r'\\(?!["\\/bfnrtu])', '', detail)
    data = Path(data_path).read_text(encoding="utf-8")
    grades = {}
    for grade in ("C", "B", "A"):
        match = re.search(r'GRADE_' + grade + r'_MISSION_ARR:Array\s*=\s*(\[[^;]+\]);', data)
        if not match:
            raise ValueError("Missing grade " + grade)
        grades.update({identifier: grade for identifier in json.loads(match.group(1))})
    missions = []
    for match in re.finditer(r'MISSION_DATA\["(msn\d+)"\]\s*=\s*', detail):
        row, _ = json.JSONDecoder().raw_decode(detail[match.end():])
        grade = grades.get(row["id"], row.get("grade"))
        if include_room:
            category = ("Senjutsu" if row.get("sp", 0) else "TP" if row.get("tp", 0) else
                        "Event" if row.get("event") else "Daily" if row.get("daily") else
                        "Special" if row.get("special") else grade if grade in ("C", "B", "A", "S") else "Lainnya")
            missions.append({**row, "grade": grade, "category": category})
            continue
        if grade not in ("C", "B", "A", "S"):
            continue
        missions.append({key: row.get(key) for key in
                         ("id", "name", "level", "xp", "gold", "premium", "requirements")}
                        | {"grade": grade})
    if not missions or len({row["id"] for row in missions}) != len(missions):
        raise ValueError("Invalid mission catalog")
    return sorted(missions, key=lambda row: (row["category"], row["level"], row["id"])) if include_room else sorted(missions, key=lambda row: ("CBAS".index(row["grade"]), row["level"], row["id"]))


if __name__ == "__main__":
    rows = extract(sys.argv[1], sys.argv[2])
    Path(sys.argv[3]).write_text(json.dumps(rows, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"Exported {len(rows)} public missions.")
