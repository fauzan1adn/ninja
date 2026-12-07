"""Create a distributable ZIP using an explicit source allowlist; exclude account logs/runtime."""
from pathlib import Path
from shutil import copyfile
from zipfile import ZIP_DEFLATED, ZipFile


FILES = ["01-Install.bat", "02-Start.bat", "setup.ps1", "mission_app.py", "desktop_runner.py",
         "mission_catalog.py", "missions.json", "mission_room.json", "mission28.py", "amf_client.py", "check_login.py",
         "battle_engine.py", "combat_rules.py", "combat_data.json", "pet_rules.py",
         "requirements.txt", "PANDUAN-APLIKASI.md"]


if __name__ == "__main__":
    root = Path(__file__).resolve().parent.parent
    output = root / "release" / "NinjaSagaMissionRunner.zip"
    output.parent.mkdir(exist_ok=True)
    with ZipFile(output, "w", compression=ZIP_DEFLATED) as archive:
        for name in FILES:
            archive.write(root / name, "NinjaSagaMissionRunner/" + name)
    for name in ("NinjaSagaMissionRunner-v2.zip", "NinjaSagaMissionRunner-v3.zip"):
        copyfile(output, output.with_name(name))
    print(f"Created {output} ({output.stat().st_size:,} bytes, {len(FILES)} files; aliases v2/v3 updated)")
