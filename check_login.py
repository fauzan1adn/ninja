"""Check direct Ninja Saga login without a browser or saving session secrets."""

import getpass
import io
import json
import sys
import urllib.error
import urllib.request
import uuid

API_URL = "https://api.ninjasaga.cc/login"


class LoginError(Exception):
    pass


def browser_opener(request, timeout):
    try:
        from curl_cffi import requests
    except ImportError as error:
        raise LoginError("Pasang dependensi: python -m pip install -r requirements.txt") from error
    try:
        with requests.Session(impersonate="chrome") as session:
            home = session.get("https://ninjasaga.cc/", timeout=timeout)
            if home.status_code != 200:
                raise LoginError(f"HTTP {home.status_code}: bootstrap halaman login gagal.")
            response = session.request(
                request.get_method(), request.full_url, data=request.data,
                headers=dict(request.header_items()), timeout=timeout,
            )
            body = io.BytesIO(response.content)
            body.status = response.status_code
            return body
    except requests.RequestsError as error:
        raise LoginError("Koneksi login gagal; tidak mengulang otomatis.") from error


def login(username, password, *, opener=browser_opener):
    if not username.strip() or not password:
        raise LoginError("Username dan password wajib diisi.")
    request = urllib.request.Request(
        API_URL,
        data=json.dumps({
            "username": username.strip(), "password": password,
            "minimal": 0, "air": 0, "uuid": str(uuid.uuid4()),
        }).encode("utf-8"),
        headers={
            "Content-Type": "application/json",
            "Accept": "application/json",
            "Origin": "https://ninjasaga.cc",
            "Referer": "https://ninjasaga.cc/",
        },
        method="POST",
    )
    try:
        response = opener(request, timeout=25)
    except urllib.error.HTTPError as error:
        response = error
    except (urllib.error.URLError, TimeoutError, OSError) as error:
        raise LoginError("Koneksi login gagal; tidak mengulang otomatis.") from error
    with response:
        status = response.status
        raw = response.read(1_048_577)
    if len(raw) > 1_048_576:
        raise LoginError("Respons login terlalu besar.")
    try:
        data = json.loads(raw)
    except (ValueError, UnicodeError) as error:
        raise LoginError(f"HTTP {status}: respons login bukan JSON yang valid.") from error
    if not isinstance(data, dict):
        raise LoginError(f"HTTP {status}: format respons login tidak dikenal.")
    if not 200 <= status < 300 or data.get("success") is not True:
        # Do not echo server responses: they can contain credentials or session data.
        if status == 401:
            raise LoginError("HTTP 401: login ditolak server (Invalid credentials); penyebab belum dipastikan.")
        if status == 429:
            raise LoginError("HTTP 429: rate limit; hentikan percobaan login sementara.")
        raise LoginError(f"HTTP {status}: login tidak dikonfirmasi server.")
    return data


def main():
    try:
        username = input("Username atau email: ").strip()
        password = getpass.getpass("Password (tidak ditampilkan/disimpan): ")
        login(username, password)
        print("Login API berhasil. Data sesi tidak ditampilkan atau disimpan.")
        print("Ini pemeriksaan login, bukan bot mission; tidak mengirim hasil battle.")
        return 0
    except LoginError as error:
        print(f"Login gagal: {error}", file=sys.stderr)
        return 1
    except (KeyboardInterrupt, EOFError):
        print("\nDihentikan.", file=sys.stderr)
        return 130


if __name__ == "__main__":
    sys.exit(main())
