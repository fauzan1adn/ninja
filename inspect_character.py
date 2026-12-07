"""Read the requested character through JSON login and AMF; never send battle results."""

import getpass
import sys

from amf_client import AMFError, call, login_arguments
from check_login import LoginError, login


def inspect_character(username, password, character_name="SaSule"):
    web = login(username, password)
    account = call("SystemService.snsLogin", login_arguments(web))
    if str(account.get("status")) != "1":
        raise AMFError("Gameplay login was rejected.")
    values = account.get("result")
    if not isinstance(values, list) or len(values) != 4 or not values[3]:
        raise AMFError("Unexpected gameplay account data.")
    session = values[3]
    listing = call("CharacterDAO.getCharactersList", [session])
    if str(listing.get("status")) != "1" or not isinstance(listing.get("result"), list):
        raise AMFError("Character list was not confirmed.")
    matches = [row for row in listing["result"]
               if isinstance(row, list) and len(row) >= 3
               and str(row[1]).casefold() == character_name.casefold()]
    if len(matches) != 1:
        raise AMFError("Requested character was not uniquely identified.")
    row = matches[0]
    profile = call("CharacterDAO.getCharacterById", [session, row[0]])
    if str(profile.get("status")) != "1" or not isinstance(profile.get("result"), dict):
        raise AMFError("Character selection was not confirmed.")
    character = profile["result"]
    if str(character.get("character_id")) != str(row[0]):
        raise AMFError("Selected character ID does not match the requested character.")
    return {"id": row[0], "name": row[1], "level": row[2], "profile": character}


def main():
    try:
        result = inspect_character(input("Username: "), getpass.getpass("Password: "))
        print(f"API character confirmed: {result['name']}, level {result['level']}, ID {result['id']}")
        print("No battle results submitted.")
        return 0
    except (LoginError, AMFError) as error:
        print(str(error), file=sys.stderr)
        return 1
    except (KeyboardInterrupt, EOFError):
        return 130


if __name__ == "__main__":
    sys.exit(main())
