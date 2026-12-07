"""Check mode selection and helper startup without network or a real desktop."""

import unittest
from unittest.mock import MagicMock, patch

import server_browser


class BrowserModeChecks(unittest.TestCase):
    def run_mode(self, desktop):
        page = MagicMock()
        page.url = server_browser.DISCORD_URL
        page.wait_for_timeout.side_effect = lambda _ms: setattr(server_browser, "running", False)
        context = MagicMock()
        context.pages = [page]
        playwright = MagicMock()
        playwright.chromium.launch_persistent_context.return_value = context
        manager = MagicMock()
        manager.__enter__.return_value = playwright
        process = MagicMock()
        process.poll.return_value = None
        server_browser.running = True
        with (
            patch("sys.argv", ["server_browser.py"] + (["--desktop"] if desktop else [])),
            patch.dict("os.environ", {"NS_BROWSER_DESKTOP": "0"}),
            patch.object(server_browser, "sync_playwright", return_value=manager),
            patch.object(server_browser.signal, "signal"),
            patch.object(server_browser.socket, "socket"),
            patch.object(server_browser.shutil, "which", return_value="/usr/bin/tool") as which,
            patch.object(server_browser.Path, "exists", side_effect=[False, True]),
            patch.object(server_browser.subprocess, "Popen", return_value=process) as popen,
        ):
            server_browser.main()
            options = playwright.chromium.launch_persistent_context.call_args.kwargs
            self.assertIs(options["headless"], not desktop)
            self.assertEqual(options["channel"], "chromium")
            if desktop:
                self.assertEqual([call.args[0][0] for call in popen.call_args_list], ["Xvfb", "x11vnc", "websockify"])
                self.assertEqual(which.call_count, 3)
            else:
                popen.assert_not_called()
                which.assert_not_called()
            context.close.assert_called_once()
        server_browser.running = True

    def test_headless_needs_no_desktop_helpers(self):
        self.run_mode(False)

    def test_desktop_restores_viewer_helpers(self):
        self.run_mode(True)


if __name__ == "__main__":
    unittest.main()
