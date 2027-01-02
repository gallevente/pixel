"""Collects every text of the game and keeps game/text/de.po up to date.

    D:\\5.3\\python\\bin\\python.exe tools\\texts.py

Texts come from tr("...") in the code, from the constants named below and from game/data. What de.po knows already stays.
New texts are added without a translation, and texts that are gone are thrown out. Poedit opens the file too.
"""
import glob
import json
import os
import re
import sys

GAME = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "game")
PO = os.path.join(GAME, "text", "de.po")
CODE = ["game.gd", "market.gd", "talk.gd", "garage/garage.gd", "garage/menu.gd", "garage/phone.gd", "garage/vinyl.gd", "photo.gd", "race/race.gd", "race/hud.gd", "race/board.gd"]
CONSTANTS = {"market.gd": ["KIT_NAMES", "KITS", "ASKS"], "garage/garage.gd": ["TABS"], "garage/phone.gd": ["SHELVES"], "garage/vinyl.gd": ["TABS"], "garage/menu.gd": ["CREDITS", "PRIVACY"], "photo.gd": ["LIGHTS"]}
WORDS = {"game.gd": ["Safe", "Spicy", "Stupid", "Horrible", "Decent", "Clean", "Perfect"], "garage/garage.gd": ["Done", "hp", "rpm"],
         "garage/vinyl.gd": ["Race day", "Rally", "Summer of 2003", "Flames", "Taxi, retired", "Ferdi's van", "Race truck", "Petting zoo", "Mountain pass", "Wet paint", "Low resolution", "Honest lemon", "Ice cream van", "Slow but steady", "Nothing at all"]}  # keys that are shown too
HEADER = '# German. Written by tools/texts.py, which keeps the translations and only adds or removes lines.\nmsgid ""\nmsgstr ""\n"Language: de\\n"\n"Content-Type: text/plain; charset=UTF-8\\n"\n"Content-Transfer-Encoding: 8bit\\n"\n'
TEXT = r'"((?:[^"\\]|\\.)*)"'


def plain(s):
    return re.sub(r"\\(.)", lambda m: {"n": "\n", "t": "\t"}.get(m[1], m[1]), s)


def quoted(s):
    return '"%s"' % s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n")


def is_text(s):
    """The same rule as in Game._in_our_language(): ids are single words in small letters."""
    return " " in s or s != s.lower()


def in_data(value, key=""):
    if isinstance(value, dict):
        for k, v in value.items():
            yield from in_data(v, k)
    elif isinstance(value, list):
        for v in value:
            yield from in_data(v)
    elif isinstance(value, str) and key != "country":
        yield value


def texts():
    """{text: the file it is in}, in the order of the game."""
    out = {}
    for name in CODE:
        source = open(os.path.join(GAME, name), encoding="utf-8").read()
        found = re.findall(r"\b(?:tr|translate)\(" + TEXT + r"\)", source, re.S)
        for constant in CONSTANTS.get(name, []):
            block = re.search(r"^const %s := (\{.*?^\}|[\[{\"].*?[\]}\"])(?: ##.*)?$" % constant, source, re.S | re.M)[1]
            found += [t for t in re.findall(TEXT, block, re.S) if is_text(t)]
        for t in found + WORDS.get(name, []):
            out.setdefault(plain(t), name)
    for path in sorted(glob.glob(os.path.join(GAME, "data", "*.json"))):
        data = json.load(open(path, encoding="utf-8"))
        name = "data/" + os.path.basename(path)
        keys = list(data.get("paints", {})) + list(data.get("containers", {}).get("ports", {}))
        for t in list(in_data(data)) + keys:
            if is_text(t):
                out.setdefault(t, name)
    return out


def read_po():
    out, entry, field = {}, {}, ""
    if os.path.exists(PO):
        for line in open(PO, encoding="utf-8").read().split("\n") + ["msgid"]:
            start = re.match(r"(msgid|msgstr)\b", line)
            if start:
                field = start[1]
                if field == "msgid":
                    out[entry.get("msgid", "")] = entry.get("msgstr", "")
                    entry = {}
            for part in re.findall(r"^(?:msgid |msgstr )?" + TEXT + "$", line):
                entry[field] = entry.get(field, "") + plain(part)
    out.pop("", None)
    return out


def write_po(all_texts, german):
    os.makedirs(os.path.dirname(PO), exist_ok=True)
    with open(PO, "w", encoding="utf-8", newline="\n") as f:
        f.write(HEADER)
        for text, where in all_texts.items():
            mark = "#, c-format\n" if re.search(r"%[-+.\d]*[dsf]", text) else ""
            f.write("\n#: %s\n%smsgid %s\nmsgstr %s\n" % (where, mark, quoted(text), quoted(german.get(text, ""))))


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    now, before = texts(), read_po()
    write_po(now, before)
    missing = [t for t in now if not before.get(t)]
    print("%d texts, %d without German, %d thrown out" % (len(now), len(missing), len(set(before) - set(now))))
    for t in missing[:20]:
        print("  new:", now[t], t[:90])
