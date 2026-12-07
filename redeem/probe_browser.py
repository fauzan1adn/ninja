"""Read the official redeem page from an isolated Ubuntu Chromium profile.

This probe never submits a redeem code. Run again with --login only after
inspecting the initial page; login itself is submitted at most once per run.
"""

import argparse
import json
import os
from pathlib import Path

from dotenv import load_dotenv
from playwright.sync_api import sync_playwright

ROOT = Path(__file__).resolve().parent


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--login", action="store_true")
    args = parser.parse_args()
    load_dotenv(ROOT / ".env")
    os.umask(0o077)
    with sync_playwright() as playwright:
        context = playwright.chromium.launch_persistent_context(
            str(ROOT / "browser-profile"), headless=True,
            viewport={"width": 1280, "height": 900},
        )
        try:
            context.route("**/api/giftcards/redeem", lambda route: route.abort())
            page = context.pages[0] if context.pages else context.new_page()
            page.goto("https://ninjasaga.cc/redeem", wait_until="networkidle", timeout=60000)
            print(json.dumps({"url": page.url, "title": page.title()}))
            print(page.locator("body").inner_text()[:14000])
            print("INPUTS", json.dumps(page.locator("input").evaluate_all(
                "nodes => nodes.map(n => ({id:n.id,type:n.type,placeholder:n.placeholder,name:n.name}))"
            )))
            if args.login:
                username, password = os.getenv("NS_USERNAME"), os.getenv("NS_PASSWORD")
                if not username or not password:
                    raise RuntimeError("NS_USERNAME dan NS_PASSWORD wajib diisi di .env.")
                form = page.locator("#login-form")
                form.wait_for(state="visible", timeout=15000)
                form.locator('[name="username"]').fill(username)
                form.locator('[name="password"]').fill(password)
                # No retries: an uncertain login result must be inspected first.
                form.locator('button[type="submit"]').click()
                try:
                    page.locator("#giftcards-btn").wait_for(state="visible", timeout=30000)
                    print("LOGIN_UI: store gift-card control visible")
                except Exception:
                    print("LOGIN_UI: login not confirmed; no retry")
                    raise
                finally:
                    if not page.is_closed():
                        password_input = form.locator('[name="password"]')
                        if password_input.count():
                            password_input.evaluate("n => { n.value = ''; }")
                print(page.locator("body").inner_text()[:10000])
            page.screenshot(path=str(ROOT / "probe-page.png"), full_page=True)
        finally:
            context.close()


if __name__ == "__main__":
    main()
