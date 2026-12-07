"""Run the Ubuntu browser headless; --desktop enables the SSH-only viewer."""

import argparse
import os
from pathlib import Path
import shutil
import signal
import socket
import subprocess
import time

from playwright.sync_api import sync_playwright

ROOT = Path(__file__).resolve().parent
DISCORD_URL = "https://discord.com/channels/1400623256909905931/1400874428652589187"
running = True


def stop(_signum, _frame):
    global running
    running = False


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--desktop", action="store_true",
                        default=os.environ.get("NS_BROWSER_DESKTOP") == "1")
    args = parser.parse_args()
    os.umask(0o077)
    if args.desktop:
        for program in ("Xvfb", "x11vnc", "websockify"):
            if not shutil.which(program):
                raise RuntimeError(f"Missing system dependency: {program}")
        if Path("/tmp/.X11-unix/X95").exists():
            raise RuntimeError("Display :95 already exists; refusing to take it over.")
    for port in ((5905, 6085, 9225) if args.desktop else (9225,)):
        with socket.socket() as probe:
            probe.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
            probe.bind(("127.0.0.1", port))
    signal.signal(signal.SIGTERM, stop)
    signal.signal(signal.SIGINT, stop)
    processes = []
    try:
        if args.desktop:
            processes.append(subprocess.Popen([
                "Xvfb", ":95", "-screen", "0", "1280x900x24", "-nolisten", "tcp",
            ]))
            deadline = time.monotonic() + 15
            while not Path("/tmp/.X11-unix/X95").exists():
                if processes[0].poll() is not None or time.monotonic() > deadline:
                    raise RuntimeError("Virtual display failed to start.")
                time.sleep(0.1)
            os.environ["DISPLAY"] = ":95"
            # Viewer ports stay on loopback; the SSH tunnel authenticates access.
            processes.append(subprocess.Popen([
                "x11vnc", "-display", ":95", "-localhost", "-rfbport", "5905",
                "-nopw", "-forever", "-shared", "-quiet",
            ]))
            processes.append(subprocess.Popen([
                "websockify", "--web=/usr/share/novnc/", "127.0.0.1:6085", "127.0.0.1:5905",
            ]))
        with sync_playwright() as playwright:
            context = playwright.chromium.launch_persistent_context(
                str(ROOT / "browser-profile"), headless=not args.desktop,
                channel="chromium", viewport={"width": 1280, "height": 900},
                env={**os.environ, "DBUS_SESSION_BUS_ADDRESS": "unix:path=/nonexistent-ns-redeem-bus"},
                ignore_default_args=["--disable-background-timer-throttling",
                                     "--disable-renderer-backgrounding",
                                     "--disable-backgrounding-occluded-windows"],
                args=["--remote-debugging-address=127.0.0.1", "--remote-debugging-port=9225",
                      "--window-size=1280,900", "--window-position=0,0"],
            )
            try:
                discord = next((page for page in context.pages if page.url.startswith("https://discord.com/")), None)
                discord = discord if discord is not None else context.new_page()
                for page in list(context.pages):
                    if page != discord:
                        page.close()
                discord.goto(DISCORD_URL, wait_until="domcontentloaded")
                mode = "desktop (SSH viewer port 6085)" if args.desktop else "headless (viewer off)"
                print(f"Browser ready: {mode}.", flush=True)
                while running:
                    if any(process.poll() is not None for process in processes):
                        raise RuntimeError("A browser desktop process exited.")
                    discord.wait_for_timeout(1000)
            finally:
                context.close()
    finally:
        for process in reversed(processes):
            if process.poll() is None:
                process.terminate()
                try:
                    process.wait(timeout=5)
                except subprocess.TimeoutExpired:
                    process.kill()
                    process.wait()


if __name__ == "__main__":
    main()
