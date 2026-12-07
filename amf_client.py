"""AMF transport for the public Ninja Saga client's observed RPC methods."""

import hashlib

import pyamf
from curl_cffi import requests
from pyamf import remoting


class AMFError(Exception):
    pass


def login_arguments(web_login):
    uid = str(web_login["player_id"])
    # shortcut: current public client constants, refresh when the login protocol changes.
    application, build, codec = "facebook", "latest", "85224034668"
    value = uid + application + build + codec + "Vmn34aAciYK00Hen26nT01"
    signature = hashlib.sha1(value.encode("utf-8")).hexdigest()
    return [uid, application, build, "", signature,
            web_login["signature"], web_login["token"], "en"]


def encode_request(method, arguments):
    envelope = remoting.Envelope(amfVersion=pyamf.AMF3)
    envelope["/1"] = remoting.Request(method, body=arguments)
    return remoting.encode(envelope).getvalue()


def call(method, arguments):
    try:
        response = requests.post(
            "https://amf.ninjasaga.cc/", data=encode_request(method, arguments),
            headers={"Content-Type": "application/x-amf",
                     "Origin": "https://ninjasaga.cc", "Referer": "https://ninjasaga.cc/"},
            impersonate="chrome", timeout=30,
        )
    except requests.RequestsError as error:
        raise AMFError("AMF connection failed; outcome unknown, not retried.") from error
    if response.status_code != 200:
        raise AMFError(f"AMF HTTP {response.status_code}; not retried.")
    if len(response.content) > 8_388_608:
        raise AMFError("AMF response too large.")
    try:
        envelope = remoting.decode(response.content)
        message = envelope["/1"]
    except Exception as error:
        raise AMFError("Invalid AMF response; not retried.") from error
    if message.status != remoting.STATUS_OK:
        raise AMFError("AMF fault response; not retried.")
    if not isinstance(message.body, dict):
        raise AMFError("Unexpected AMF response body.")
    return message.body
