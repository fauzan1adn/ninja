"""Watch Discord's visible code messages and redeem each new gift code once.

Uses the dedicated server browser. It never exports Discord or game tokens.
Any failed/uncertain claim or CAPTCHA challenge pauses further submissions.
"""

import json
import logging
import os
from pathlib import Path
import re
import sqlite3
import time

from dotenv import load_dotenv
from playwright.sync_api import TimeoutError as BrowserTimeoutError, sync_playwright

from health_check import heartbeat, read_json

ROOT = Path(__file__).resolve().parent
CHANNEL = "https://discord.com/channels/1400623256909905931/1400874428652589187"
CODE_PATTERN = re.compile(r"(?<![A-Z0-9-])[A-Z0-9]{4}(?:-[A-Z0-9]{4}){3}(?![A-Z0-9-])", re.I)


def extract_codes(text):
    return list(dict.fromkeys(match.group().upper() for match in CODE_PATTERN.finditer(text)))


def open_ledger(path):
    database = sqlite3.connect(path)
    database.execute("CREATE TABLE IF NOT EXISTS codes (account TEXT, code TEXT, state TEXT, PRIMARY KEY(account, code))")
    database.execute("CREATE TABLE IF NOT EXISTS control (account TEXT PRIMARY KEY, reason TEXT)")
    database.execute("CREATE TABLE IF NOT EXISTS monitor (account TEXT PRIMARY KEY)")
    database.commit()
    return database


def remember(database, account, code, state):
    with database:
        cursor = database.execute("INSERT OR IGNORE INTO codes VALUES (?, ?, ?)", (account, code, state))
    return cursor.rowcount == 1


def needs_baseline(database, account):
    if database.execute("SELECT 1 FROM monitor WHERE account=?", (account,)).fetchone():
        return False
    if database.execute("SELECT 1 FROM codes WHERE account=? AND state='existing_at_start'", (account,)).fetchone():
        mark_baseline(database, account)
        return False
    return True


def mark_baseline(database, account):
    with database:
        database.execute("INSERT OR IGNORE INTO monitor VALUES (?)", (account,))


class GameLoginError(RuntimeError):
    pass


def confirm_game_account(game, account):
    try:
        game.locator("#giftcards-btn").wait_for(state="visible", timeout=30000)
    except BrowserTimeoutError:
        raise GameLoginError("Login Ninja Saga belum terkonfirmasi; periksa sesi/jaringan.") from None
    actual = game.evaluate("typeof player_username === 'string' ? player_username : null")
    if actual != account:
        raise GameLoginError("Game account does not match the configured username.")


def verify_game_login(game, account):
    game.route("**/api/giftcards/redeem", lambda route: route.abort())
    try:
        game.goto("https://ninjasaga.cc/redeem", wait_until="domcontentloaded", timeout=45000)
        confirm_game_account(game, account)
    finally:
        game.unroute("**/api/giftcards/redeem")
        if not game.is_closed():
            game.goto("about:blank", wait_until="commit")


def pause(database, account, reason):
    with database:
        database.execute("INSERT OR REPLACE INTO control VALUES (?, ?)", (account, reason))
    logging.error("PAUSED: %s", reason)


def submit_once(game, code, account):
    game.goto("https://ninjasaga.cc/redeem", wait_until="domcontentloaded", timeout=45000)
    game.locator("#gc-redeem-form").wait_for(state="visible", timeout=30000)
    confirm_game_account(game, account)
    parts = game.locator("#gc-redeem-code input")
    if parts.count() != 4:
        raise RuntimeError("Official redeem form changed; no submission.")
    for index, value in enumerate(code.split("-")):
        parts.nth(index).fill(value)
    captcha = game.locator("#gc-redeem-form").frame_locator('iframe[title="reCAPTCHA"]').get_by_role("checkbox", name="I'm not a robot")
    captcha.wait_for(state="visible", timeout=10000)
    if captcha.get_attribute("aria-checked") != "true":
        captcha.click(timeout=10000)
    try:
        deadline = time.monotonic() + 15
        while captcha.get_attribute("aria-checked") != "true":
            if time.monotonic() >= deadline:
                raise RuntimeError("CAPTCHA needs human help; no redeem submitted.")
            game.wait_for_timeout(500)
    except Exception as error:
        raise RuntimeError("CAPTCHA not confirmed; no redeem submitted.") from error
    # One click, one observed response. Never replay a timeout or server rejection.
    with game.expect_response(lambda response: (
        response.url.split("?", 1)[0].endswith("/api/giftcards/redeem")
        and response.request.method == "POST"
    ), timeout=30000) as pending:
        game.locator("#gc-redeem-btn").click(timeout=10000)
    response = pending.value
    data = response.json()
    if not isinstance(data, dict):
        raise RuntimeError("Unknown redeem response; outcome uncertain.")
    safe = {key: data.get(key) for key in ("success", "fails_left", "locked")}
    logging.info("Claim %s HTTP %s: %s", code, response.status, json.dumps(safe))
    return 200 <= response.status < 300 and data.get("success") is True


def run():
    os.umask(0o077)
    load_dotenv(ROOT / ".env")
    logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")
    heartbeat("starting")
    account = os.environ.get("NS_USERNAME", "").strip()
    if not account:
        raise RuntimeError("NS_USERNAME is required in .env.")
    database = open_ledger(ROOT / "redeem.sqlite3")
    # This code was already rejected in the authorized one-attempt live test.
    remember(database, account, "GCDV-2CJM-GR3Y-X8M5", "previously_rejected")
    try:
        if database.execute("SELECT 1 FROM control WHERE account=?", (account,)).fetchone():
            raise RuntimeError("Claims are paused. Inspect the previous outcome before clearing the control row.")
        if database.execute("SELECT 1 FROM codes WHERE account=? AND state='attempting'", (account,)).fetchone():
            raise RuntimeError("A previous claim has an uncertain outcome; inspect it before restarting.")
        with sync_playwright() as playwright:
            browser = playwright.chromium.connect_over_cdp("http://127.0.0.1:9225")
            context = browser.contexts[0]
            discord = next((page for page in context.pages if page.url.startswith(CHANNEL)), None)
            if discord is None:
                raise RuntimeError("Open the configured Discord channel and sign in using the server desktop.")
            discord.locator('[id^="message-content-"]').first.wait_for(state="attached", timeout=30000)
            game = context.new_page()
            try:
                first_scan = needs_baseline(database, account)
                last_heartbeat = 0
                logging.info("Watching Discord; baseline required: %s. Known codes are never retried.", first_scan)
                while True:
                    now = time.monotonic()
                    if now - last_heartbeat >= 15 or not last_heartbeat:
                        heartbeat("watching")
                        last_heartbeat = time.monotonic()
                    if not discord.url.startswith(CHANNEL):
                        raise RuntimeError("Discord left the configured channel; stopped.")
                    messages = discord.locator('[id^="message-content-"]').all_text_contents()
                    if not messages:
                        raise RuntimeError("Discord messages unavailable; check login/channel access.")
                    for text in messages:
                        for code in extract_codes(text):
                            if first_scan:
                                remember(database, account, code, "existing_at_start")
                                continue
                            if not remember(database, account, code, "attempting"):
                                continue
                            try:
                                heartbeat("claiming")
                                success = submit_once(game, code, account)
                            except Exception as error:
                                pause(database, account, "Claim stopped or outcome uncertain (" + type(error).__name__ + "); inspect browser and ledger.")
                                heartbeat("paused", "Klaim perlu bantuan CAPTCHA/login atau hasil belum pasti; jangan ulang kode.")
                                raise
                            with database:
                                database.execute("UPDATE codes SET state=? WHERE account=? AND code=?", (
                                    "success" if success else "rejected", account, code,
                                ))
                            if not success:
                                pause(database, account, "Server rejected one claim; no further submissions.")
                                heartbeat("paused", "Satu klaim ditolak server; klaim berikutnya dihentikan.")
                                return
                            game.goto("about:blank", wait_until="commit")
                            heartbeat("watching")
                    if first_scan:
                        mark_baseline(database, account)
                    first_scan = False
                    discord.wait_for_timeout(2000)
            finally:
                logging.info("Watcher stopped; browser tab retained for inspection.")
    finally:
        database.close()


def main():
    try:
        run()
    except GameLoginError:
        heartbeat("stopped", "Login Ninja Saga tidak terkonfirmasi/akun tidak cocok; periksa sesi dan jaringan.")
        raise
    except Exception as error:
        health = read_json(ROOT / "health.json")
        if not isinstance(health, dict) or health.get("status") != "paused":
            heartbeat("stopped", "Gangguan browser/Discord/pemantau (" + type(error).__name__ + "); perlu diperiksa.")
        raise


if __name__ == "__main__":
    main()
