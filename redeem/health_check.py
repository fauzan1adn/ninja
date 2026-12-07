"""Independent health check and optional Discord webhook alerts; never redeems."""

import argparse
from datetime import datetime
import json
import logging
import os
from pathlib import Path
import subprocess
import time
import urllib.error
import urllib.parse
import urllib.request
from zoneinfo import ZoneInfo

from dotenv import load_dotenv

ROOT = Path(__file__).resolve().parent


def write_json(path, data):
    temporary = path.with_suffix(path.suffix + ".tmp")
    temporary.write_text(json.dumps(data), encoding="utf-8")
    temporary.replace(path)


def heartbeat(status, reason=""):
    write_json(ROOT / "health.json", {"updated_at": time.time(), "status": status, "reason": reason})


def find_issues(states, health, now):
    issues = [name + " tidak aktif" for name, state in states.items() if state != "active"]
    if not isinstance(health, dict):
        issues.append("heartbeat pemantau belum tersedia")
    else:
        status = health.get("status")
        if status in ("paused", "stopped"):
            issues.append("pemantau berhenti: " + str(health.get("reason", status)))
        elif status not in ("watching", "starting", "checking_login", "claiming"):
            issues.append("status heartbeat tidak dikenal")
        updated = health.get("updated_at")
        grace = 120 if status == "watching" else 180
        if not isinstance(updated, (int, float)) or not 0 <= now - updated <= grace:
            issues.append("heartbeat pemantau macet")
    return sorted(issues)


def send_notification(url, message):
    parsed = urllib.parse.urlsplit(url)
    if (parsed.scheme != "https" or parsed.hostname not in ("discord.com", "discordapp.com")
            or not parsed.path.startswith("/api/webhooks/") or parsed.username or parsed.password
            or parsed.fragment or parsed.port not in (None, 443)):
        raise ValueError("DISCORD_WEBHOOK_URL harus URL webhook HTTPS Discord resmi.")
    request = urllib.request.Request(url, data=json.dumps({
        "content": message, "allowed_mentions": {"parse": []},
    }).encode(), headers={"Content-Type": "application/json", "User-Agent": "NSRedeemHealth/1.0"}, method="POST")
    with urllib.request.urlopen(request, timeout=10) as response:
        if response.status not in (200, 204):
            raise RuntimeError("Webhook tidak mengonfirmasi pengiriman.")


def report(issues, state, webhook, sender=send_notification):
    """Deduplicate delivered alerts; retain failed deliveries for the next check."""
    last = state.get("notified", [])
    state["observed"] = issues
    state["checked_at"] = time.time()
    if not webhook:
        state["delivery"] = "unconfigured"
        if issues:
            logging.warning("Alert belum terkirim: DISCORD_WEBHOOK_URL belum diisi.")
        return state
    if issues == last:
        if not issues:
            state["delivery"] = "ready"
        return state
    message = ("⚠️ Ninja Saga redeem perlu bantuan:\n" + "\n".join("• " + item for item in issues)
               if issues else "✅ Pemantau Ninja Saga redeem kembali sehat. Klaim sebelumnya tidak diulang.")
    try:
        sender(webhook, message)
    except Exception as error:
        state["delivery"] = "failed"
        # Never log the webhook URL or exception text: both can contain its secret.
        logging.error("Pengiriman alert gagal (%s).", type(error).__name__)
    else:
        state["notified"] = issues
        state["delivery"] = "sent"
    return state


def daily_message(issues):
    timestamp = datetime.now(ZoneInfo("Asia/Jakarta")).strftime("%d-%m-%Y %H:%M WIB")
    status = ("⚠️ Perlu bantuan:\n" + "\n".join("• " + item for item in issues)
              if issues else "✅ Browser dan pemantau aktif; heartbeat normal.")
    return "Laporan harian Ninja Saga redeem — " + timestamp + "\n" + status + "\nLaporan ini memeriksa layanan/heartbeat; login game diverifikasi sebelum klaim."


def read_json(path):
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except (OSError, ValueError):
        return None


def main():
    os.umask(0o077)
    load_dotenv(ROOT / ".env")
    logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--test", action="store_true", help="Send one test alert to the configured webhook.")
    parser.add_argument("--daily", action="store_true", help="Send a daily status report even when healthy.")
    args = parser.parse_args()
    webhook = os.environ.get("DISCORD_WEBHOOK_URL", "").strip()
    if args.test:
        if not webhook:
            raise RuntimeError("Isi DISCORD_WEBHOOK_URL di .env sebelum test.")
        try:
            send_notification(webhook, "✅ Tes notifikasi Ninja Saga redeem dari Ubuntu. Tidak mengirim klaim.")
        except Exception as error:
            raise RuntimeError("Tes notifikasi gagal (" + type(error).__name__ + "); URL dirahasiakan.") from None
        print("Test alert sent.")
        return
    states = {}
    for name in ("ns-redeem-browser", "ns-redeem-watcher"):
        try:
            result = subprocess.run(["systemctl", "--user", "is-active", name], capture_output=True, text=True, timeout=10)
            states[name] = result.stdout.strip()
        except (OSError, subprocess.TimeoutExpired):
            states[name] = "unknown"
    issues = find_issues(states, read_json(ROOT / "health.json"), time.time())
    if args.daily:
        if not webhook:
            raise RuntimeError("DISCORD_WEBHOOK_URL belum diisi untuk laporan harian.")
        try:
            send_notification(webhook, daily_message(issues))
        except Exception as error:
            raise RuntimeError("Laporan harian gagal (" + type(error).__name__ + "); URL dirahasiakan.") from None
        print("Daily report sent.")
        return
    state = read_json(ROOT / "alert-state.json")
    state = state if isinstance(state, dict) else {}
    state = report(issues, state, webhook)
    write_json(ROOT / "alert-state.json", state)
    logging.info("Health check: %s", "; ".join(issues) if issues else "sehat")


if __name__ == "__main__":
    main()
