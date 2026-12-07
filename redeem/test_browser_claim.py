"""Browser checks with all external traffic intercepted; never contacts the game."""

import json
import unittest
from unittest.mock import MagicMock

from playwright.sync_api import TimeoutError as BrowserTimeoutError, sync_playwright

from watch_codes import GameLoginError, confirm_game_account, submit_once, verify_game_login

PAGE = """<script>var player_username='test-account';</script>
<form id="gc-redeem-form"><div id="gc-redeem-code">
<input><input><input><input></div>
<iframe title="reCAPTCHA" srcdoc="<span role='checkbox' aria-label=&quot;I'm not a robot&quot; aria-checked='true'>Verified</span>"></iframe>
<button id="gc-redeem-btn" type="button">Redeem</button></form>
<script>document.querySelector('button').onclick=()=>fetch('/api/giftcards/redeem',{
method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({code:[...document.querySelectorAll('input')].map(n=>n.value).join('-')})
});</script><button id="giftcards-btn">Gift Cards</button>"""


class ClaimBrowserChecks(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.playwright = sync_playwright().start()
        cls.browser = cls.playwright.chromium.launch()

    @classmethod
    def tearDownClass(cls):
        cls.browser.close()
        cls.playwright.stop()

    def run_claim(self, success, account="test-account"):
        calls = []
        context = self.browser.new_context()

        def handle(route):
            if route.request.url.endswith("/api/giftcards/redeem"):
                calls.append(route.request.post_data_json)
                route.fulfill(status=200 if success else 400, content_type="application/json", body=json.dumps({"success": success, "fails_left": 2, "locked": False}))
            elif route.request.url == "https://ninjasaga.cc/redeem":
                route.fulfill(content_type="text/html", body=PAGE)
            else:
                route.abort()

        context.route("**/*", handle)
        try:
            if account != "test-account":
                with self.assertRaisesRegex(RuntimeError, "account"):
                    submit_once(context.new_page(), "AAAA-BBBB-CCCC-DDDD", account)
                self.assertEqual(calls, [])
            else:
                self.assertIs(submit_once(context.new_page(), "AAAA-BBBB-CCCC-DDDD", account), success)
                self.assertEqual(calls, [{"code": "AAAA-BBBB-CCCC-DDDD"}])
        finally:
            context.close()

    def test_login_health_probe_never_redeems_and_closes_the_game_page(self):
        for html, valid in ((PAGE, True), (PAGE.replace("test-account", "other-account"), False)):
            with self.subTest(valid=valid):
                context = self.browser.new_context()
                posts = []

                def handle(route):
                    if route.request.method == "POST":
                        posts.append(route.request.url)
                    route.fulfill(content_type="text/html", body=html)

                context.route("**/*", handle)
                page = context.new_page()
                try:
                    if valid:
                        verify_game_login(page, "test-account")
                    else:
                        with self.assertRaises(GameLoginError):
                            verify_game_login(page, "test-account")
                    self.assertEqual(posts, [])
                    self.assertEqual(page.url, "about:blank")
                finally:
                    context.close()

    def test_login_probe_waits_for_auto_login_instead_of_initial_login_form(self):
        html = PAGE.replace("var player_username='test-account';", "var player_username=''; setTimeout(()=>{player_username='test-account'; document.querySelector('#giftcards-btn').style.display='block';},500);")
        html = html.replace('<button id="giftcards-btn">', '<form id="login-form"><input></form><button id="giftcards-btn" style="display:none">')
        context = self.browser.new_context()
        context.route("**/*", lambda route: route.fulfill(content_type="text/html", body=html))
        try:
            verify_game_login(context.new_page(), "test-account")
        finally:
            context.close()

    def test_login_timeout_requires_help(self):
        game = MagicMock()
        game.locator.return_value.wait_for.side_effect = BrowserTimeoutError("timeout")
        with self.assertRaises(GameLoginError):
            confirm_game_account(game, "test-account")

    def test_rejection_sends_exactly_one_request(self):
        self.run_claim(False)

    def test_success_sends_exactly_one_request(self):
        self.run_claim(True)

    def test_wrong_account_sends_no_request(self):
        self.run_claim(False, account="wrong-account")


if __name__ == "__main__":
    unittest.main()
