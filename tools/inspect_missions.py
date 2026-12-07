"""Inspect public mission SWFs; no account or gameplay requests are involved."""
import concurrent.futures
import hashlib
import json
import subprocess
import tempfile
from pathlib import Path

from curl_cffi import requests


ROOT = Path(__file__).resolve().parent.parent
CACHE = Path(tempfile.gettempdir()) / "ns-missions"
JAR = Path(tempfile.gettempdir()) / "ns-ffdec" / "ffdec.jar"


def inspect(row):
    number = int(row["id"].removeprefix("msn"))
    CACHE.mkdir(exist_ok=True)
    swf = CACHE / f"mission_{number}.swf"
    url = f"https://cdn.ninjasaga.cc/cdn/swf/latest/swf/mission/mission_{number}.swf"
    if not swf.exists():
        response = requests.get(url, impersonate="chrome", timeout=30)
        response.raise_for_status()
        if response.content[:3] not in (b"FWS", b"CWS", b"ZWS"):
            raise ValueError("Not a SWF: " + row["id"])
        swf.write_bytes(response.content)
    output = CACHE / f"mission_{number}"
    result = subprocess.run(["java", "-Xmx256m", "-jar", str(JAR),
                             "-selectclass", f"Mission_{number},Mission_{number:02d}",
                             "-export", "script", str(output), str(swf)],
                            capture_output=True, text=True, errors="replace", timeout=45)
    if result.returncode:
        raise ValueError("Decompile failed: " + row["id"])
    sources = list(output.rglob("Mission_*.as"))
    return {"id": row["id"], "source": [str(p) for p in sources], "url": url,
            "sha256": hashlib.sha256(swf.read_bytes()).hexdigest()}


if __name__ == "__main__":
    rows = json.loads((ROOT / "missions.json").read_text(encoding="utf-8"))
    with concurrent.futures.ThreadPoolExecutor(max_workers=3) as pool:
        results = list(pool.map(inspect, rows))
    (CACHE / "sources.json").write_text(json.dumps(results, indent=2), encoding="utf-8")
    for row in results:
        print(row["id"], row["source"])
