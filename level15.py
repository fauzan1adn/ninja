"""Continue Escort the Merchant to level 15 and append a credential-free CSV log."""

import csv
import getpass
import json
import sys
from pathlib import Path

from amf_client import AMFError
from check_login import LoginError
from mission28 import run_to_level


COLUMNS = ["finishedAt", "mission", "missionWinTotal", "levelBefore", "level", "clearSeconds",
           "xpGained", "goldGained", "xp", "gold", "xpRemaining", "estimatedMissionsRemaining"]


def run_logged(username, password, log_path="mission-log.csv"):
    path = Path(log_path)
    needs_header = not path.exists() or path.stat().st_size == 0
    with path.open("a", newline="", encoding="utf-8") as stream:
        writer = csv.DictWriter(stream, fieldnames=COLUMNS, extrasaction="ignore")
        if needs_header:
            writer.writeheader()
            stream.flush()

        def progress(value):
            writer.writerow(value)
            stream.flush()
            print(json.dumps({"event": "progress", **value}), flush=True)

        result = run_to_level(username, password, target_level=15, progress=progress)
    return {**result, "logPath": str(path.resolve())}


def main():
    try:
        result = run_logged(input("Username: "), getpass.getpass("Password: "))
        print(json.dumps({"event": "complete", **result}), flush=True)
        return 0
    except (AMFError, LoginError) as error:
        print(f"Stopped: {error}. Review mission-log.csv before restarting.", file=sys.stderr)
        return 1
    except (KeyboardInterrupt, EOFError):
        return 130


if __name__ == "__main__":
    sys.exit(main())
