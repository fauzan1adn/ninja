import io
import json
import unittest
import urllib.error
import uuid
from unittest.mock import MagicMock, patch

from check_login import LoginError, login


class Response(io.BytesIO):
    def __init__(self, body, status=200):
        super().__init__(body)
        self.status = status


class LoginTests(unittest.TestCase):
    def test_request_preserves_password_case_and_does_not_save_session(self):
        def opener(request, timeout):
            self.assertEqual(request.full_url, "https://api.ninjasaga.cc/login")
            self.assertEqual(request.get_method(), "POST")
            payload = json.loads(request.data)
            self.assertEqual(uuid.UUID(payload.pop("uuid")).version, 4)
            self.assertEqual(payload, {
                "username": "example", "password": "CaseSensitiveExample",
                "minimal": 0, "air": 0,
            })
            self.assertGreater(timeout, 0)
            return Response(b'{"success":true,"token":"fixture-session"}')
        self.assertTrue(login(" example ", "CaseSensitiveExample", opener=opener)["success"])

    def test_default_transport_bootstraps_and_uses_chrome(self):
        session = MagicMock()
        session.get.return_value.status_code = 200
        session.request.return_value.status_code = 200
        session.request.return_value.content = b'{"success":true}'
        with patch("curl_cffi.requests.Session") as factory:
            factory.return_value.__enter__.return_value = session
            self.assertTrue(login("example", "fixture")["success"])
        factory.assert_called_once_with(impersonate="chrome")
        session.get.assert_called_once_with("https://ninjasaga.cc/", timeout=25)
        args, kwargs = session.request.call_args
        self.assertEqual(args, ("POST", "https://api.ninjasaga.cc/login"))
        self.assertEqual(json.loads(kwargs["data"])["password"], "fixture")
        self.assertNotIn("User-agent", kwargs["headers"])
        factory.return_value.__exit__.assert_called_once()

    def test_bootstrap_failure_does_not_submit_credentials(self):
        session = MagicMock()
        session.get.return_value.status_code = 403
        with patch("curl_cffi.requests.Session") as factory:
            factory.return_value.__enter__.return_value = session
            with self.assertRaisesRegex(LoginError, "bootstrap"):
                login("example", "fixture")
        session.request.assert_not_called()

    def test_401_http_error_is_rejection_and_not_retried(self):
        calls = []
        def opener(request, timeout):
            calls.append(request)
            raise urllib.error.HTTPError(request.full_url, 401, "Unauthorized", {},
                                         io.BytesIO(b'{"success":false,"message":"secret-fixture"}'))
        with self.assertRaisesRegex(LoginError, "HTTP 401") as caught:
            login("example", "fixture", opener=opener)
        self.assertNotIn("secret-fixture", str(caught.exception))
        self.assertEqual(len(calls), 1)

    def test_http_200_alone_is_not_login_success(self):
        for body in (b'{}', b'{"success":false}', b'{"success":"true"}', b'[]', b'html'):
            with self.subTest(body=body), self.assertRaises(LoginError):
                login("example", "fixture", opener=lambda *a, **k: Response(body))

    def test_missing_credentials_do_not_send_requests(self):
        def opener(*args, **kwargs):
            self.fail("Must not send empty credentials")
        for username, password in (("", "fixture"), ("example", "")):
            with self.assertRaises(LoginError):
                login(username, password, opener=opener)


if __name__ == "__main__":
    unittest.main()
