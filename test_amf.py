import hashlib
import unittest
from unittest.mock import Mock, patch

from pyamf import remoting

from amf_client import AMFError, call, encode_request, login_arguments


class AMFTests(unittest.TestCase):
    def test_request_round_trip_preserves_method_and_arguments(self):
        args = ["fixture-session", 104, ["skill1", 0, True], {"count": 3}]
        envelope = remoting.decode(encode_request("CharacterDAO.getCharacterById", args))
        self.assertEqual(envelope["/1"].target, "CharacterDAO.getCharacterById")
        self.assertEqual(envelope["/1"].body, args)

    def test_login_arguments_match_empty_client_challenge(self):
        args = login_arguments({"player_id": 123, "signature": "fixture-sig", "token": "fixture-token"})
        expected = hashlib.sha1(b"123facebooklatest85224034668Vmn34aAciYK00Hen26nT01").hexdigest()
        self.assertEqual(args, ["123", "facebook", "latest", "", expected,
                                "fixture-sig", "fixture-token", "en"])

    def test_response_is_decoded_and_request_uses_amf(self):
        envelope = remoting.Envelope(amfVersion=3)
        envelope["/1"] = remoting.Response({"status": 1, "result": []})
        response = Mock(status_code=200, content=remoting.encode(envelope).getvalue())
        with patch("amf_client.requests.post", return_value=response) as post:
            self.assertEqual(call("CharacterDAO.getCharactersList", ["fixture"]),
                             {"status": 1, "result": []})
        self.assertEqual(post.call_args.kwargs["headers"]["Content-Type"], "application/x-amf")
        self.assertEqual(post.call_args.kwargs["impersonate"], "chrome")

    def test_failed_responses_are_not_retried_or_echoed(self):
        for response in (Mock(status_code=429, content=b"secret"),
                         Mock(status_code=200, content=b"secret")):
            with self.subTest(status=response.status_code):
                with patch("amf_client.requests.post", return_value=response) as post:
                    with self.assertRaises(AMFError) as caught:
                        call("CharacterDAO.getCharactersList", ["fixture"])
                self.assertNotIn("secret", str(caught.exception))
                post.assert_called_once()


if __name__ == "__main__":
    unittest.main()
