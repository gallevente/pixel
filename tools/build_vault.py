"""Refreshes the Obsidian notes that come straight from the game, and checks every link in the vault.

    D:\\5.3\\python\\bin\\python.exe D:\\pixel\\tools\\build_vault.py            notes from data and code
    ... build_vault.py --facts    also runs the game once for horsepower, times and pictures
    ... build_vault.py --maps     also draws the canvas maps again (your own changes to them are lost)

Everything below "## My notes" in a note is kept. Notes this script doesn't make are never touched.
"""
import json
import os
import re
import shutil
import subprocess
import sys
import zlib

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DOCS, GAME, ART = (os.path.join(ROOT, d) for d in ("docs", "game", "art"))
DATA, PICTURES = os.path.join(GAME, "data"), os.path.join(DOCS, "images")
MINE = "## My notes"


def read(*path):
    with open(os.path.join(*path), encoding="utf-8") as f:
        return f.read()


if "--facts" in sys.argv:
    env = dict(os.environ, APPDATA=os.path.join(ROOT, "tools", "_empty"))  # never near the real save
    os.makedirs(env["APPDATA"], exist_ok=True)
    subprocess.run([os.path.join(ROOT, "tools", "godot", "Godot_v4.8-stable_win64_console.exe"), "--path", GAME, "--resolution", "1600x720", "--quit-after", "20000",
                    "--script", os.path.join(ROOT, "tools", "vault_facts.gd"), "--", PICTURES], env=env, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    shutil.rmtree(env["APPDATA"], ignore_errors=True)

garage, cars, tires, shop, engines = (json.loads(read(DATA, n + ".json")) for n in ("garage", "cars", "tires", "makobook", "engines"))
variants = json.loads(read(DATA, "variants.json"))
districts = [json.loads(read(DATA, n + ".json")) for n in ("blocks", "industrial", "harbour")]
cars = {c: i for c, i in cars.items() if not i.get("npc")}  # her truck is not for sale
facts = json.loads(read(PICTURES, "facts.json"))
climbs = [d["racers"] + [d["boss"]] for d in districts]
racers = sum(climbs, [])
home = {r["id"]: d["name"] for d, c in zip(districts, climbs) for r in c}
bosses = [d["boss"]["id"] for d in districts]
people = {k: v for d in districts for k, v in d["people"].items()}

# The real cars the shapes were measured from. Only for our own reference, these names never appear in the game.
MEASURED = {
    "corsetta": "Opel Corsa C, 3 doors, 3.82 m", "swallow": "Suzuki Swift, 3 doors, 3.75 m", "gulf": "VW Golf 4, 5 doors, 4.15 m",
    "civet": "Honda Civic sedan (1996), 4.45 m", "alba": "Alfa Romeo 147, 3 doors, 4.22 m", "bayern": "BMW E36 coupe, 4.43 m", "audax": "Audi A4 B6 sedan, 4.55 m", "loganov": "Dacia Logan sedan (2004), 4.25 m", "volta": "Volvo 940 estate, 4.81 m",
    "trabent": "Trabant 601, 3.56 m", "semyorka": "Lada 2107, 4.15 m", "klassik": "Mercedes-Benz W124 sedan, 4.74 m", "oktavia": "Skoda Octavia Mk1 (1U), 4.51 m", "passage": "VW Passat B5.5 sedan, 4.70 m",
    "fiver": "BMW E39 sedan, 4.78 m", "audax6": "Audi A6 C5 sedan, 4.80 m", "avantgard": "Mercedes-Benz W211 sedan, 4.82 m", "julietta": "Alfa Romeo Giulietta (940), 4.35 m", "imprezza": "Subaru Impreza WRX (GD, 2001), 4.41 m",
    "bokster": "Porsche Boxster (986), 4.32 m", "neo": "BMW E92 coupe, 4.58 m", "evo": "Mitsubishi Lancer Evolution VIII, 4.49 m",
    "karolla": "Toyota Corolla E110 Compact, 3 doors, 4.12 m", "hachi": "Toyota AE86 Sprinter Trueno, 4.21 m", "sylvie": "Nissan Silvia S14, 4.52 m", "gtzero": "Mitsubishi GTO first series, 4.60 m",
    "zett350": "Nissan 350Z, 4.31 m", "zett370": "Nissan 370Z, 4.25 m", "rz7": "Mazda RX-7 FD, 4.29 m", "skyliner": "Nissan Skyline R34 coupe, 4.58 m", "suprema": "Toyota Supra A80, 4.52 m",
    "junior": "Mercedes-Benz W201 sedan, 4.42 m", "civic89": "Honda Civic sedan, 4th generation (ED), 4.20 m, from the user's own photos of a champagne gold one"}


def after(c):
    """When a car turns up on makobook."""
    n = cars[c].get("from")
    return "after [[%s]]" % racers[n - 1]["name"] if n else "from the start"


NOTE = {c: {"audax6": "Audax 6A", "gtzero": "GT-Zero", "zett350": "350 Zett", "zett370": "370 Zett", "rz7": "RZ-7", "civic89": "Civet '89"}.get(c, c.capitalize()) for c in cars}             # id -> name of its note
NAME = {r["id"]: r["name"] for r in racers}
car_link = lambda r: "[[%s]]" % NOTE[r["model"]] if r["model"] in cars else "Brunhilde, a truck"
written = []


def note(path, tags, body, source, props=None):
    """Writes one note. Keeps what stands below My notes in the old version."""
    full = os.path.join(DOCS, *path.split("/")) + ".md"
    mine = "\n"
    if os.path.exists(full):
        old = read(full)
        if MINE in old:
            mine = old.split(MINE, 1)[1]
    head = ["---", "tags: [%s]" % ", ".join(tags)] + ["%s: %s" % (k, v) for k, v in (props or {}).items()] + ["---", ""]
    text = "\n".join(head) + body.strip() + "\n\n> [!info]- Made from %s\n> Refreshed by `tools/build_vault.py`. Write below **My notes**, that part is kept.\n\n%s" % (source, MINE) + mine
    os.makedirs(os.path.dirname(full), exist_ok=True)
    if not os.path.exists(full) or read(full) != text:
        with open(full, "w", encoding="utf-8", newline="\n") as f:
            f.write(text)
        written.append(path)


def table(head, rows):
    cell = lambda v: str(v).replace("|", "\\|") if "[[" in str(v) else str(v)
    return "\n".join(["| " + " | ".join(head) + " |", "|" + "---|" * len(head)] + ["| " + " | ".join(cell(v) for v in r) + " |" for r in rows])


def effects(e):
    """What a part does, in words."""
    names = {"mass": ("%+d kg", 1), "torque": ("%+d%% torque", 100), "top": ("%+d%% at high revs", 100), "drag": ("%+d%% drag", 100), "clutch": ("holds %+d Nm", 1), "transfer": ("%+d%% weight shift", 100), "boost": ("up to %.1f bar", 0), "hold": ("takes %+d%% torque", 100)}
    out = [names[k][0] % (v if k == "boost" else round((v - (k == "hold")) * names[k][1])) for k, v in e.items() if k in names and v]
    return out + (["tires with grip %.2f" % e["grip"]] if "grip" in e else [])


# What each type really was. Only for our own reference, these names never appear in the game.
REAL = {
    "corsetta": {"": "made up. Only in games started before you could pick a car", "opal10": "1.0 12V, Z10XE", "opal10d": "1.0 Twinport, Z10XEP", "opal12": "1.2 16V, Z12XE", "opal12d": "1.2 Twinport, Z12XEP", "opal14": "1.4 16V, Z14XE", "opal18": "1.8 GSi, Z18XE", "opal13cdt": "1.3 CDTI, Z13DT", "opal17di": "1.7 DI, Y17DTL", "opal17dt": "1.7 DTI, Y17DT", "opal17cdt": "1.7 CDTI, Z17DTH"},
    "swallow": {"": "1.3, 68 hp", "suzumi10": "1.0, G10A", "suzumi13v": "1.3 16V, G13BB", "4x4": "1.3 with four-wheel drive, 2000", "suzumi13": "GTi, G13B"},
    "alba": {"": "1.6 TS ECO", "alba16": "1.6 TS", "alba20": "2.0 TS", "alba32": "3.2 GTA V6 24V", "alba19a": "1.9 JTD 101", "alba19b": "1.9 JTD 110", "alba19c": "1.9 JTD 116", "alba19d": "1.9 JTD M-Jet 120", "alba19e": "1.9 JTD 16V 140", "alba19f": "1.9 JTD 16V 150", "alba19g": "1.9 JTD 16V 170"},
    "gulf": {"": "1.9 TDI 90", "volk14": "1.4 16V", "volk16": "1.6 8V", "volk16v": "1.6 16V", "volk16f": "1.6 FSI", "volk18": "1.8 20V", "volk20": "2.0", "volk18a": "1.8 T 150", "volk18t": "1.8 T 180", "volk23": "2.3 V5, 10 valves", "volk23v": "2.3 V5, 20 valves", "volk28": "2.8 V6 4Motion", "volk32": "R32", "volk19s": "1.9 SDI", "volk19a": "1.9 TDI 101", "volk19b": "1.9 TDI 110", "volk19c": "1.9 TDI 115", "volk19d": "1.9 TDI 131", "volk19": "1.9 TDI 150"},
    "civet": {"": "1.6i", "hondo14": "1.4i", "hondo14s": "1.4iS", "hondo15": "1.5i VTEC-E", "hondo16s": "1.6 VTEC, 125 hp", "hondo20d": "2.0 TDi 86, from Rover", "hondo20t": "2.0 TDi 105, from Rover", "hondo16": "1.6 VTi, B16A2", "hondo16j": "Civic Ferio Si, only sold in Japan"},
    "audax": {"": "1.9 TDI 130 quattro", "audax19a": "1.9 TDI 100", "audax19b": "1.9 TDI 115", "audax19c": "1.9 TDI 131", "audax16": "1.6", "audax20": "2.0", "audax20f": "2.0 FSI", "audax18a": "1.8 T 150", "audax18b": "1.8 T 163 quattro", "audax18c": "1.8 T 190 quattro", "audax24": "2.4 V6", "audax25a": "2.5 TDI 155", "audax25b": "2.5 TDI 163", "audax25c": "2.5 TDI 180 quattro", "audax30": "3.0 V6 quattro", "audax42": "S4 4.2 V8"},
    "bayern": {"": "320i", "bayern16": "316i", "bayern18": "318is", "bayern23": "323i", "bayern25": "325i", "bayern28": "328i", "bayernm30": "M3 3.0", "bayernm32": "M3 3.2", "bayernmgt": "M3 GT, 1995"},
    "loganov": {"": "1.4 MPI", "dacha12": "1.2 16V", "dacha16m": "1.6 MPI", "dacha15a": "1.5 dCi 68", "dacha15b": "1.5 dCi 75", "dacha15c": "1.5 dCi 86", "dacha16": "1.6 16V"},
    "volta": {"": "2.3, B230F", "volta20": "2.0, B200F", "volta20v": "2.0 16V, B204E", "volta20t": "2.0 Turbo, B200FT", "volta23": "2.3, B230FB", "volta23l": "2.3 light pressure turbo, B230FK", "volta23v": "2.3 16V, B234F", "volta23t": "2.3 Turbo, B230FT", "volta24d": "2.4 diesel, D24", "volta24t": "2.4 turbodiesel, D24T", "volta24i": "2.4 turbodiesel with intercooler, D24TIC"},
    "trabent": {"": "601, 26 hp", "trab23": "601 from before 1969, 23 hp", "volk11": "1.1 with the VW Polo engine, 1989"},
    "semyorka": {"": "2107, 1.5", "lado13": "21072, 1.3", "lado16": "21074, 1.6", "lado17": "21073, 1.7i", "lado13r": "21079, the rotary of the KGB"},
    "klassik": {"": "250 D", "merk20d": "200 D", "merk25dt": "250 D Turbo", "merk30d": "300 D", "merk30dt": "300 D Turbo", "merk20c": "200, with a carburettor", "merk20e": "200 E", "merk23e": "230 E", "merk22e": "E 220", "merk26e": "260 E", "merk30e": "300 E", "4wheels": "300 E 4Matic", "merk30e24": "300 E-24", "merk32e": "E 320", "merk42e": "400 E", "merk50e": "500 E"},
    "oktavia": {"": "1.9 TDI 90", "skado14": "1.4 8V", "volk14": "1.4 16V", "volk16": "1.6", "volk18": "1.8 20V", "volk20": "2.0", "volk18a": "1.8 T", "volk18t": "RS", "volk19s": "1.9 SDI", "volk19a": "1.9 TDI 100", "volk19b": "1.9 TDI 110", "volk19d": "1.9 TDI 130", "4x4d": "1.9 TDI 4x4", "4x4t": "1.8 T 4x4"},
    "passage": {"": "1.9 TDI 130", "volk16": "1.6", "volk18": "1.8 20V", "audax20": "2.0 20V", "volk18a": "1.8 T", "volk23": "2.3 V5, 10 valves", "volk23v": "2.3 V5, 20 valves", "audax28": "2.8 V6 4Motion", "volk40w8": "W8 4Motion", "volk19a": "1.9 TDI 100", "volk19b": "1.9 TDI 110", "volk19c": "1.9 TDI 115", "audax25a": "2.5 TDI 155", "audax25b": "2.5 TDI 163", "audax25c": "2.5 TDI 180 4Motion"},
    "fiver": {"": "520i, M52", "bayern22": "520i, M54", "bayern23": "523i", "bayern25": "525i", "bayern28": "528i", "bayern30e": "530i", "bayern35e": "535i", "bayern44": "540i", "bayernm50": "M5", "bayern20de": "520d", "bayern25tds": "525tds", "bayern25de": "525d", "bayern30de": "530d"},
    "audax6": {"": "2.5 TDI 150", "audax19b": "1.9 TDI 115", "audax19c": "1.9 TDI 130", "volk18": "1.8 20V", "audax20": "2.0 20V", "audax18a": "1.8 T 150", "volk18t": "1.8 T 180 quattro", "audax24": "2.4 V6", "audax28": "2.8 V6 quattro", "audax30": "3.0 V6 quattro", "audax27": "2.7 T quattro", "audax42a": "4.2 V8 quattro", "audax42s": "S6", "audax42r": "RS6", "audax25b": "2.5 TDI 163", "audax25c": "2.5 TDI 180 quattro"},
    "avantgard": {"": "E 220 CDI", "merk20cdt": "E 200 CDI", "merk27cdt": "E 270 CDI", "merk32cdt": "E 320 CDI, straight six", "merk30cdt": "E 320 CDI, V6", "merk40cdt": "E 400 CDI", "merk42cdt": "E 420 CDI", "merk18k": "E 200 Kompressor", "merk26v": "E 240", "merk30v": "E 280", "merk32v": "E 320", "4wheels": "E 320 4Matic", "merk35v": "E 350", "merk50v": "E 500", "merk55k": "E 55 AMG", "merk63v": "E 63 AMG"},
    "julietta": {"": "1.4 TB 120", "alba14a": "1.4 TB 105", "alba14m": "1.4 MultiAir 170", "alba17t": "1750 TBi Quadrifoglio Verde", "alba16d": "1.6 JTDm", "alba20d": "2.0 JTDm 140", "alba20e": "2.0 JTDm 170"},
    "imprezza": {"": "2.0", "subu15": "1.5", "subu16": "1.6 TS", "subu20r": "2.0 R", "subu20t": "WRX 2.0", "subu25t": "WRX 2.5", "subu20s": "WRX STI 2.0", "subu25s": "WRX STI 2.5"},
    "bokster": {"": "2.5", "porsha27": "2.7, 1999", "porsha27b": "2.7, 2002", "porsha32": "S 3.2, 1999", "porsha32b": "S 3.2, 2002"},
    "neo": {"": "320i", "bayern20n": "318i", "bayern25n": "325i", "bayern30n": "330i", "bayern35n": "335i", "xwheels": "335i xDrive", "bayernm40": "M3", "bayern20dn": "320d", "bayern25dn": "325d", "bayern30dn": "330d", "xwheelsd": "330d xDrive", "bayern35dn": "335d"},
    "evo": {"": "Evolution VII", "mitsu7a": "Evolution VII GT-A", "mitsu8": "Evolution VIII", "mitsu8m": "Evolution VIII MR", "mitsu9": "Evolution IX"},
    "karolla": {"": "1.3, 4E-FE", "toyama14v": "1.4 VVT-i, 4ZZ-FE", "toyama16": "1.6, 4A-FE", "toyama19d": "1.9 D, 1WZ, a Peugeot engine", "toyama20d": "2.0 D, 2C-E", "toyama20d4d": "2.0 D-4D, 1CD-FTV"},
    "hachi": {"": "Corolla GT, 4A-GE, Europe", "toyama16gk": "Corolla GT with catalyst, from 1985", "toyama15h": "AE85, 3A-U, Japan", "toyama16j": "Sprinter Trueno GT-APEX, 4A-GEU, Japan, gross figure", "toyama16c": "Corolla SR5, 4A-C, America"},
    "sylvie": {"": "Silvia / 200SX, SR20DE", "nizzan20t": "200SX Turbo, SR20DET", "nizzan20tk": "Silvia K's, SR20DET after 1996", "nizzan24": "240SX, KA24DE, America"},
    "gtzero": {"": "GTO SR / 3000 GT SL, 6G72 DOHC", "mitsu30s": "3000 GT, 6G72 SOHC, America", "mitsu30tt": "3000 GT VR-4, Europe", "mitsu30tj": "GTO Twin Turbo, Japan", "mitsu30tu": "3000 GT VR-4, America, from 1994"},
    "zett350": {"": "VQ35DE", "nizzan35r": "VQ35DE Rev Up", "nizzan35h": "VQ35HR"},
    "zett370": {"": "VQ37VHR", "nizzan37n": "Nismo"},
    "rz7": {"": "RX-7, Europe, 13B-REW", "mazdo13": "Type R, Japan", "mazdo13b": "Type RB, series 8", "mazdo13r": "Type RS, series 8"},
    "skyliner": {"": "GT, RB20DE", "nizzan25": "25GT, RB25DE", "nizzan25t": "25GT-T, RB25DET", "four": "25GT FOUR", "gtr": "GT-R, RB26DETT"},
    "suprema": {"": "Supra, 2JZ-GE", "toyama30tt": "Supra Turbo, 2JZ-GTE, Europe"},
    "junior": {"": "190 E", "merk20d": "190 D, OM601, from 1989", "merk25d": "190 D 2.5, OM602", "merk25dt": "190 D 2.5 Turbo", "merk20m": "190, carburettor, 1982", "merk18e": "190 E 1.8",
               "merk23e": "190 E 2.3 with catalyst", "merk26e": "190 E 2.6 with catalyst", "merk23e16": "190 E 2.3-16", "merk25e16": "190 E 2.5-16", "merk32amg": "190 E 3.2 AMG", "merk25evo": "190 E 2.5-16 Evolution II"},
    "civic89": {"": "1.4 GL, D14A1", "hondo13b": "1.3, D13B1", "hondo15b": "1.5 GL, D15B2, from 1989", "hondo16a": "1.6i, D16A6", "four": "1.6i 4WD, Japan, the Alps and Scandinavia", "brown": "Brown's, one of one: a D15 with a turbo, converted to four driven wheels"}}
rare = lambda id, t: "never for sale" if not variants[id]["types"][t]["weight"] else "%.1g in 100" % (100 * variants[id]["types"][t]["weight"] / sum(v["weight"] for v in variants[id]["types"].values())) if variants[id]["types"][t]["weight"] < 5 else "%d in 100" % round(100 * variants[id]["types"][t]["weight"] / sum(v["weight"] for v in variants[id]["types"].values()))


PIECES = {"fbumper": "Front bumper", "rbumper": "Rear bumper", "lip": "Front lip", "skirts": "Side skirts", "diffuser": "Diffuser", "wing": "Wing"}
KITS = {k: (float(cost), re.findall(r'"(\w+)"', pieces)) for k, cost, pieces in re.findall(r'^\t"(\w*)": \{cost = ([\d.]+), seen = \d+, pieces = \[(.*?)\]', read(GAME, "market.gd"), re.M)}
assert list(KITS) == ["", "sport", "street", "race"], "KITS in market.gd looks different now"


def kit_price(c, piece, kit):
    """As in market.gd."""
    k, (cost, pieces) = cars[c]["kit"], KITS[kit]
    p = {"fbumper": k["lip"] * 2, "rbumper": k["diffuser"] * 2}.get(piece, k.get(piece, 0)) * cost
    return "€%d" % (int(p / 5 + 0.5) * 5 if p >= 40 else round(p)) if piece in pieces else "-"


def trimmed(c):
    """The types that left the factory with a sport trim."""
    return [t["label"] for t in variants[c]["types"].values() if t.get("comes_with")]


def type_table(c):
    rows = sorted(facts["types"][c].items(), key=lambda t: t[1]["hp"])
    return table(["Type", "Really", "Power", "Torque", "Drive", "Good condition", "1/4 mile", "Of all these cars"], [["**%s**" % f["name"].replace(variants[c]["title"] + " ", "", 1), REAL[c][t], "%d hp" % f["hp"], "%d Nm" % f["torque"], f["drive"], "€%d" % f["price"], "%.1f s" % f["quarter"], rare(c, t)] for t, f in rows])


# --- Cars -------------------------------------------------------------------
by_price = sorted(cars, key=lambda c: cars[c]["price"])
for c in cars:
    i, f = cars[c], facts["cars"][c]
    drivers = [r for r in racers if r["model"] == c]
    note("cars/" + NOTE[c], ["car"], f"""
# {f['name']}

*{i['line']}*

![[car-{c}.png]]

{table(["", ""], [
    ["Price in good condition", "€%d" % i["price"]], ["Drive", f["drive"]], ["Engine", "two rotors, petrol" if f.get("rotary") else "%d cylinders, %s" % (f["cylinders"], "diesel" if f["diesel"] else "petrol")],
    ["Power", "%d hp" % f["hp"]], ["Torque", "%d Nm at %d rpm" % (f["torque"], f["torque_rpm"])], ["Rev limit", "%d rpm" % f["limiter"]], ["Weight, empty", "%d kg" % f["mass"]],
    ["Flawless 1/8 mile, stock", "%.2f s" % f["eighth"]], ["Flawless 1/4 mile, stock", "%.2f s" % f["quarter"]]])}

## Types

{"These come with the %s trim: %s. The rest look" % (i["kit"]["sport"], ", ".join(trimmed(c))) if trimmed(c) else "All of them look"} the same from the outside. See [[Factory types]] and [[Body kits]].

{type_table(c)}

## Other engines

{table(["Engine", "Power", "Rebuilt", "Fits"], [[engines[e]["name"], "%d hp" % facts["engines"][e]["hp"], "€%d" % facts["engines"][e]["price"], "Bolts in" if how == "bolt" else "Needs mounts"] for e, how in i["swaps"].items()])}

And every engine from the list above. More in [[Engine swaps]].

## Wheels and tires

Comes on **{i['tire']}**. These sizes fit: {", ".join(i['sizes'])}. See [[Tires]] and [[Wheels]].

## Body kits

{table(["Piece"] + [i["kit"][k or "name"] for k in KITS], [[p] + [kit_price(c, s, k) for k in KITS] for s, p in PIECES.items()])}

More in [[Body kits]].

## Who drives one

{chr(10).join("- [[%s]], number %d: %s" % (r["name"], facts["racers"][r["id"]]["rank"], r["car"]) for r in drivers) or "Nobody on [[The Board]] yet."}{chr(10) + "- **You**, if you pick it as your first car. See [[First five minutes]]" if c in [f["model"] for f in shop["first"]["ads"]] else ""}

## Behind the scenes

- Shape measured from: {MEASURED[c]}. See [[Car shapes]].
- Numbers: `game/data/{c}.tres`, prices and colours in `game/data/cars.json`.
- Model: `{c}()` in `art/build_cars.py`, kit in `art/build_kits.py`. See [[Build scripts]].
""", f"`cars.json` and `{c}.tres`", {"price": i["price"], "power_hp": f["hp"], "weight_kg": round(f["mass"]), "drive": f["drive"], "eighth_s": round(f["eighth"], 2), "quarter_s": round(f["quarter"], 2)})

note("cars/Cars", ["car"], f"""
# Cars

{sum(1 for c in cars.values() if not c.get('from'))} from the start and {sum(1 for c in cars.values() if c.get('from'))} that open up as you climb, styled after cars you see in any parking lot between Stuttgart and Vladivostok, with no badges and changed names. Side by side in [[Car line-up.canvas|Car line-up]], and why they look the way they do in [[Car shapes]].

{table(["Car", "On Makobook", "Price", "Drive", "Power", "Weight", "1/8 mile", "1/4 mile"], [["[[%s]]" % NOTE[c], after(c), "€%d" % cars[c]["price"], facts["cars"][c]["drive"], "%d hp" % facts["cars"][c]["hp"], "%d kg" % facts["cars"][c]["mass"], "%.2f s" % facts["cars"][c]["eighth"], "%.2f s" % facts["cars"][c]["quarter"]] for c in by_price])}

Prices are for a car in good condition. A used one on [[Makobook]] costs less and hides more. Times are flawless runs in a stock car on a dry road.

You need room to own more than one, see [[Places]].
""", "`cars.json` and the car files")

# --- People -----------------------------------------------------------------
def scene(lines):
    return "\n".join("> **%s:** %s" % (people[w]["name"], t.replace("{car}", "*[your car]*")) for w, t in lines)


WHEN = {"seats in": "with the back seats still in", "gravel tires": "on gravel tires", "nice paint": "with clean paint", "swapped": "after an engine swap", "more cars": "with more than one car", "quick": "in a car that is fast enough",
        "welshed": "after Dino drove off with his key", "junior back": "after Dominik got his father's car back", "junior kept": "after you kept Dominik's father's car", "junior home": "after you won the Junior from him"}
SOURCE = {"The Blocks": "`blocks.json`", "Industrial zone": "`industrial.json`", "Harbour": "`harbour.json`"}
RIMS = {"steel": "plain steel wheels", "replica": "Chinese replicas", "original": "original alloys", "mesh": "BBQ mesh wheels", "ten": "ten-spoke alloys", "holes": "flat disc wheels", "deep5": "deep dish fives with a polished lip"}
FOR_CARS = {"pays": "When you win the cars", "welsh": "When you win the cars", "takes": "When you lose the cars and pay", "cheated": "When you lose the cars and refuse"}


def special(r):
    """Lines that are only said when something is true about your car."""
    told = {"before": "Before the race", "beaten": "When you win", "wins": "When you lose"}
    case = lambda c: " or ".join(WHEN.get(x) or ("in the %s you started with" if x.startswith("bought") else "in a %s") % variants[x.split(" ")[1]]["short"] for x in c.split("|"))
    parts = ["**%s, %s**%s%s" % (told[w], case(c), chr(10) * 2, scene(lines)) for c, s in r.get("special", {}).items() for w, lines in s.items()]
    return "## If it fits your car" + chr(10) * 2 + (chr(10) * 2).join(parts) + chr(10) * 2 if parts else ""


def beaters(r):
    """Which cars can win against somebody who only races for cars."""
    if "beaten_by" not in r:
        return ""
    rows = [["[[%s]]" % NOTE[m], ", ".join(variants[m]["types"][t]["label"] for t in types)] for m, types in r["beaten_by"].items()]
    return chr(10) + "## What beats this car" + chr(10) * 2 + "Fully built, each of these was measured to win with room to spare. If you have none of them, [[Uncle Ferdi]] finds you one within a week, see [[Makobook]]." + chr(10) * 2 + table(["Car", "Types"], rows) + chr(10)


for n, r in enumerate(racers):
    f, boss, where = facts["racers"][r["id"]], r["id"] in bosses, home[r["id"]]
    changes = effects(r.get("effects", {})) + (["engine: " + engines[r["engine"]]["name"]] if "engine" in r else []) + (["turbo at %.1f bar" % r["boost"]] if "boost" in r else [])
    looks = ([RIMS[r["rims"]["style"]] + ", %d inch" % r["rims"]["inch"]] if "rims" in r else []) + (["lowered %d mm" % -r["low"]] if "low" in r else []) + (["nitrous, %d hp" % r["nitro"]] if "nitro" in r else []) + (["body kit: " + ", ".join(cars[r["model"]]["kit"][p.split("_")[0] if "_" in p else "name"] + " " + PIECES[p.split("_")[-1]].lower() for p in r["kit"])] if r.get("kit") else []) + (["sport exhaust"] if r.get("looks") else []) + (["purple underglow and a wall of bass"] if r.get("show") else []) + (["flames down both sides"] if r.get("flames") else [])
    note("people/" + r["name"], ["person", "boss" if boss else "racer"], f"""
# {r['name']}

{" ".join("![[face-%s.png]]" % w for w in dict.fromkeys([r['id']] + [w for w, _ in r['before'] if w != 'mia']))}

**Number {f['rank']}{" and boss of " + where if boss else ""}** on [[The Board]], {where}. {r['car']}.

{table(["", ""], [
    ["Car", car_link(r)], ["Race", "%s mile on %s" % (f["length"], f["road"].lower())], ["First win", "only for cars: the car itself" if r.get("only_cars") else "€%d%s" % (r["prize"], " and " + r["trophy"]["name"] if "trophy" in r else "")], ["Rematch", "none, only for cars" if r.get("only_cars") else "€%d" % (r["prize"] // 2)],
    ["Power and weight", "%d hp, %d kg" % (f["hp"], f["mass"])], ["Flawless in this car", "%.2f s" % f["time"]], ["Driving skill", "%d%%" % round(r["skill"] * 100)]])}

Changed on the car: {", ".join(changes) or "nothing, completely stock"}.{" Looks: " + ", ".join(looks) + "." if looks else ""}
{chr(10) + "![[%s-flames.png]]" % r["id"] + chr(10) if r.get("flames") else ""}{beaters(r)}
## Before the race

{scene(r['before'])}

## When you win

{scene(r['beaten'])}

## When you lose

{scene(r['wins'])}

{"".join("## %s%s%s%s" % (FOR_CARS[k], chr(10) * 2, scene(r[k]), chr(10) * 2) for k in FOR_CARS if k in r)}{special(r)}{"Before: [[%s]]." % racers[n - 1]["name"] if n else "The first one you meet."} {"Next: [[%s]]." % racers[n + 1]["name"] if n + 1 < len(racers) else ""}{" After this, %s is yours. See [[Story]]." % where if boss else ""}
""", SOURCE[where], {"rank": f["rank"], "prize": r["prize"], "race": '"%s"' % f["length"], "flawless_s": round(f["time"], 2)})

note("systems/The Board", ["system"], f"""
# The Board

Fifty names, sprayed on the wall under the ring road bridge. [[Mia]] keeps it. Beat the next one and you take their place. Drawn out as a climb in [[The Blocks.canvas|The Blocks]] and [[The Industrial zone.canvas|The Industrial zone]].

![[board.png]]
![[board-zone.png]]

{(chr(10) * 2).join("## %s%s%s" % (d["name"], chr(10) * 2, table(["Number", "Racer", "Car", "Race", "Road", "First win", "Flawless"], [[facts["racers"][r["id"]]["rank"], "[[%s]]%s" % (r["name"], " (boss)" if r["id"] in bosses else ""), car_link(r), facts["racers"][r["id"]]["length"], facts["racers"][r["id"]]["road"], "€%d" % r["prize"], "%.2f s" % facts["racers"][r["id"]]["time"]] for r in c])) for d, c in zip(districts, climbs))}

*Flawless* is what that car could do in perfect hands. The racers make mistakes, so you can win with a slightly slower car.

- You go **in order**. Nobody can be skipped.
- A **rematch** pays half, once a night, and costs nobody their place. After that it is for fun.
- **Losing** pays a little, also once a night.
- Losing never costs you yours.
- The page shows tonight's and tomorrow's road, see [[Weather]].
- The Industrial zone opens the morning after [[Kevin]], the Harbour the morning after [[Frau Diesel]]. Earlier districts stay open for rematches.
- In the Harbour every racer also races for cars, and [[Brown]] only for cars. See [[Races for cars]] and [[Street reputation]].

Design: [[GDD#The Blocks, racer by racer]], [[GDD#Chapter two the Industrial zone, racer by racer]] and [[GDD#Chapter three the Harbour, racer by racer]]
""", "`blocks.json`, `industrial.json` and `harbour.json`", {"gdd": '"11"'})

# --- Systems that are lists -------------------------------------------------
tool = lambda t: garage["tools"][t]["name"] if t else "-"
groups = {}
for j in garage["jobs"]:
    groups.setdefault(j["group"], []).append(j)


def job_row(j):
    products = " / ".join("%s €%d" % (p["name"], p["price"]) for p in j.get("products", [])) or ("see [[Engine swaps]]" if j["id"] == "swap" else "€%d" % j["price"] if "price" in j else "its own shop page" if "shop" in j else "see [[Body kits]]" if j.get("kit") else "free")
    what = effects(j.get("effects", {})) + [w for p in j.get("products", [])[-1:] for w in effects(p.get("effects", {}))]
    return ["**%s**<br>*%s*" % (j["name"], j["text"]), "%s %d" % (garage["skills"][j["skill"]], j["level"]), "%d h%s" % (j["hours"], " ⬆" if j.get("lift") else ""), tool(j.get("tool")), {"yes": "Yes", "partly": "Partly", "none": "No"}.get(j.get("video"), "-"), products, ", ".join(what) or "-"]


note("systems/Jobs", ["system", "garage"], f"""
# Jobs

{len(garage['jobs'])} things you can do to a car. Every job needs a skill level, hours of daylight and sometimes a tool. You do it yourself, or [[Uncle Ferdi]] does it for money.

![[jobs.png]]

- **Hours** are for a beginner. Every level makes you 6% faster, see [[Skills]].
- **⬆** means the car has to go up. The [[Two-post lift]] takes a third off these.
- **Video:** *Yes* lets you try two levels early, *Partly* one level, *No* not at all.
- **Every list keeps its place** when you go back. Tap the tab you are on to go to the top.
- A job at the back of the car (exhaust, rear bumper, diffuser, wing, boot lid) turns the car round for you. **TURN CAR** does it any time.

## Which part fits, and what is on its way

![[parts.png]]

The page starts with your parts: how many you can fit, and how many come tomorrow. A tap opens the list, sorted into what is on the way, what fits this car, what came off a car, and what doesn't fit. Each part says *Fits, 2 h of work*, or what is missing. In the list of jobs, **PART HERE** and **COMING TOMORROW** mark the ones you have something for.

{(chr(10) * 2).join("## %s%s%s%s" % (g, chr(10), chr(10), table(["Job", "Needs", "Time", "Tool", "Video", "Part or price", "Does"], [job_row(j) for j in js])) for g, js in groups.items())}

Design: [[GDD#7. Garage, skills and jobs]]
""", "`garage.json`", {"gdd": '"7"'})

jobs_with = lambda t: ", ".join(j["name"].lower() for j in garage["jobs"] if j.get("tool") == t)
note("systems/Tools", ["system", "garage"], f"""
# Tools

Bought once, kept forever. You buy them on the page of the job that needs them.

{table(["Tool", "Price", "For"], [[t["name"], "€%d" % t["price"] + (", or €%d a day" % t["rent"] if "rent" in t else ""), "a third off every job under the car, see [[Two-post lift]]" if k == "lift" else jobs_with(k)] for k, t in garage["tools"].items()])}

An engine hoist already stands in the [[Warehouse]], so there you need not buy or rent one. See [[Engine swaps]].
""", "`garage.json`", {"gdd": '"7"'})

need = {j["slot"]: j["name"] for j in garage["jobs"] if "slot" in j}
note("systems/Tuning", ["system", "garage"], f"""
# Tuning

Forza-style sliders on the TUNE page. The page always shows what a flawless 1/8 mile would be, so you can see what a change does. AUTO-TUNE finds a good setting for tonight's road.

![[tune.png]]

{table(["Slider", "Range", "Stock", "Unlocked by", "What it does"], [[s["name"], "%g to %g %s" % (s["min"], s["max"], s["unit"]), "%g" % s["stock"], need[s["needs"]] if "needs" in s else "Always there", s["text"]] for s in garage["sliders"]])}

Aggressive ignition wears out the engine and can break it, see [[Wear and risk]]. On a wet road softer tires help, see [[Weather]].

Design: [[GDD#9. Tuning]]
""", "`garage.json`", {"gdd": '"9"'})

types = {"season": "All-season", "sport": "Sport", "semi": "Semi-slick", "rain": "Rain", "loose": "Gravel"}
note("systems/Tires", ["system", "looks"], f"""
# Tires

The cheapest way to get faster. {len(tires['brands'])} brands, {len(tires['lines'])} tires, {len(tires['sizes'])} real sizes. Sold at [[Tunershop]].

{table(["Tire", "Type", "From", "Grip", "Soaked road", "Gravel", "Wears", "When it slides", "Rolls"], [["**%s** %s" % (t["brand"], t["name"]), types[t["type"]], "€%d" % t["price"], "%.2f" % t["grip"], "%.2f" % (t["grip"] * t.get("wet", 1) * garage["roads"]["asphalt"]["soaked"]), "%.2f" % (t["grip"] * t.get("loose", 1) * garage["roads"]["gravel"]["grip"]), "%d%%" % round(t["wear"] * 100), "nervous" if t["slide"] <= -0.03 else "forgiving" if t["slide"] >= 0.03 else "normal", "heavy" if t["rolling"] > 1.03 else "light" if t["rolling"] < 0.95 else "normal"] for t in tires["lines"]])}

Prices are for a 175 wide tire on a 14 inch rim. Wider and bigger costs more. Rain and gravel tires are sold once the Industrial zone is open, see [[Roads]].

## Brands

{chr(10).join("- **%s:** %s" % b for b in tires["brands"].items())}

Mochalen, Badyear, Toya and Pirello have their name on the side in white, on the car and in the shop. The others are plain black. `PREMIUM` in `build_wheels.py` says which.

## Reading the size

**195/55 R16:** 195 mm wide, the side is 55% of that, on a 16 inch rim.

- **Wider** gives more grip, more drag and heavier rolling.
- **A lower side** looks better, but lets go more suddenly.
- **Taller overall** makes the gearing longer, so it pulls less and runs out of revs later.
- **Bigger rims** are heavier to spin up.

Sizes: {", ".join(tires['sizes'])}.

Design: [[GDD#10. Customization]]
""", "`tires.json`", {"gdd": '"10"'})

note("systems/Making money", ["system"], f"""
# Making money

Skill comes from [[Uncle Ferdi]]. Money comes from racing and from regular jobs.

| | Costs | Brings in | Risk |
|---|---|---|---|
| **[[The Board]]** | A race each | The most, once per racer. One rematch a night pays half | None, losing still pays a little |
| **Races for money** | 20 minutes of the night each | About €90 to €425 a night in The Blocks, more later | All or nothing, and the car wears |
| **Regular jobs** | Hours of the day | About €60 a day | None |
| **[[Makobook]]** | Hours, and money first | Depends on your eye for a bargain | You can be wrong |
| **A lesson at Ferdi's** | 6 hours | Nothing, but 60 experience | None. See [[Skills]] |

## Races for money

![[money-races.png]]

Every night three strangers come to the parking lot. They are not on the Board and don't want to be.

- They are **about as quick as racers near your place on the Board**: one from three places back, one from just below, and one above your next rival. The page says who.
- They pay **25%, 40% and 60%** of what that racer is worth.
- They don't care what you drive, so a **better car really does make this easier**.
- **All or nothing.** Losing pays nothing, but you can try again until you win. Then they go home.
- In the Industrial zone they also race on other [[Roads]] and up to half a mile. The easy one never picks cobbles or gravel.
- Tomorrow three others come.

## Regular jobs

![[money-work.png]]

The app is called Helping Hands. Two jobs a day, each once, so there is nothing to spam.

{table(["Job", "Hours", "Pays", "What they say", "How it went"], [["**%s**" % w["name"], w["hours"], "€%d" % w["pay"], "*%s*" % w["text"], "*%s*" % w["done"]] for w in garage["work"]])}

## Who comes to race

{(chr(10) * 2).join("**%s:** %s" % (d["name"], ", ".join(n for n, _ in d["strangers"])) for d in districts)}
""", "`garage.json`, `blocks.json` and `industrial.json`", {"gdd": '"12"'})

fits = {e: [(c, cars[c]["swaps"][e]) for c in cars if e in cars[c]["swaps"]] for e in engines}
note("systems/Engine swaps", ["system", "garage"], f"""
# Engine swaps

Out with the old heart, in with a bigger one. From the Industrial zone on, bolt-on parts stop being enough.

![[swap.png]]

{table(["Engine", "Power", "Torque", "Holds", "Rebuilt", "Goes into"], [["**%s**<br>*%s*" % (e["name"], e["text"]), "%d hp%s" % (facts["engines"][k]["hp"], ", diesel" if e.get("diesel") else ""), "%d Nm" % facts["engines"][k]["torque"], "%d Nm" % facts["engines"][k]["holds"], "€%d" % facts["engines"][k]["price"], ", ".join("[[%s]]%s" % (NOTE[c], "" if how == "bolt" else " (mounts)") for c, how in fits[k])] for k, e in engines.items() if fits[k]])}

- **Every engine a car was ever sold with** bolts in as well: {len(engines)} engines in total. They are in [[Factory types]]. Ferdi only offers the ones stronger than what you have.
- **Only realistic swaps.** A car takes the engines people really fit in it, and no others. Where that comes from: [[GDD#17. Real-life examples behind the jobs]].
- **Mounts:** these don't bolt straight in. A kit costs €240, and the job takes half as long again.
- An engine comes with its **own gearbox**. The old engine is yours to sell or to put back.
- **Used** on [[Makobook]], with the usual [[Hidden faults]], or **rebuilt** at the full price.
- You need Engines 4 and a hoist, or [[Uncle Ferdi]]. See [[Jobs]] and [[Tools]].
- **Holds** is the torque the engine and gearbox can take. A turbo can push past it, see [[Turbos]].

Design: [[GDD#Engine swaps]]
""", "`engines.json` and `cars.json`", {"gdd": '"8"'})

note("systems/Factory types", ["system", "trading"], f"""
# Factory types

Every car was sold with several engines, and the ones on [[Makobook]] are no different. Most are ordinary. Some are not.

![[types-makobook.png]]

- The ad says which type it is, and the price follows. A strong type costs a lot more, but **sellers differ**: an old man with no idea, a student who needs the rent, or somebody who wants it gone. That is where the luck is.
- Cars that open up later turn up three times as often as the ones you know, so there is always something new to see.
- In 30 days of looking in The Blocks there is a **40% chance** of seeing a car with 200 hp or more, and **18%** that a healthy one can be had for under €2,500.
- A cheap fast car often has a reason to be cheap. See [[Hidden faults]].
- A swapped engine does not make it a rare type, and a rare type without its own engine is worth no more than an ordinary one.
- **Only the real sport models look different:** an M Coupe has the M bumper, a 316 does not. See [[Body kits]].

![[types-ad.png]]

{(chr(10) * 2).join("## [[%s]]%s*%s*%s%s" % (NOTE[c], chr(10) * 2, MEASURED[c], chr(10) * 2, type_table(c)) for c in by_price)}

The quarter mile is a flawless run on the worn tires it comes with. Where the figures come from: [[GDD#17. Real-life examples behind the jobs]].
""", "`variants.json` and `engines.json`", {"gdd": '"5"'})

note("systems/Wheels", ["system", "looks"], f"""
# Wheels

Original or Chinese? From ten metres nobody knows.

{table(["Wheels", "From", "Weight", "Style", "Biggest", ""], [[w["name"], "€%d" % w["price"], "%+d kg" % w["mass"], w["style"], "%d inch" % w["max"], "*%s*" % w["text"]] for w in tires["rims"].values()])}

- Prices are for 14 inch. Every inch more costs 18% extra.
- Fitting another size needs [[Tires]] in that size.
- On [[Makobook]], "original" alloys are sometimes replicas. See [[Hidden faults]].
- Rims count for [[Style and crowd]].
""", "`tires.json`", {"gdd": '"10"'})

note("systems/Body kits", ["system", "looks"], f"""
# Body kits

Every car has four kits, modelled on its own bodywork: its own, **the sport trim of the real fast version**, and two from the aftermarket. Nothing floats, and nothing touches a wheel, the exhaust or the road. That is tested at every ride height and with every tire size. Every piece fits with every other, so mix them.

![[kits.png]]

*From left to right: its own kit, the sport trim, street, race.*

{table(["Kit", "Pieces", "Price"], [[{"": "Its own", "sport": "Sport trim", "street": "Street", "race": "Race"}[k], ", ".join(PIECES[p].lower() for p in pieces), "%d%%" % round(cost * 100)] for k, (cost, pieces) in KITS.items()])}

{table(["Car", "Its own", "Sport trim", "Types that come with it", "Street", "Race"], [["[[%s]]" % NOTE[c], cars[c]["kit"]["name"], "**%s**" % cars[c]["kit"]["sport"], ", ".join(trimmed(c)) or "-", cars[c]["kit"]["street"], cars[c]["kit"]["race"]] for c in by_price])}

The prices are in the note of each car. A bumper costs twice what the lip or diffuser under it costs. What the real trims look like, and where that was found: [[GDD#10. Customization]] and [[GDD#17. Real-life examples behind the jobs]].

Bumpers, lip, skirts and diffuser save a little drag. The wing costs some and *does nothing at these speeds, except everything*. How straight a piece sits depends on your skill, see [[Skills]]. Each piece counts for [[Style and crowd]].
""", "`cars.json`, `variants.json` and `market.gd`", {"gdd": '"10"'})

words = {"grandpa": "Grandpa", "flipper": "Flipper", "student": "Student", "carguy": "Car guy", "mystery": "Mystery man"}
note("systems/Sellers", ["system", "trading"], f"""
# Sellers

Five kinds of people on [[Makobook]]. Learn to recognise them by how they write.

{table(["Kind", "Honest about faults", "Chance of a fault", "Asks", "Leaves you on seen", "How it sounds"], [["**%s**" % words[k], "Yes" if s["tells"] else "No", "%d%%" % round(s["fault"] * 100), "%d to %d%% of its value" % (s["ask"][0] * 100, s["ask"][1] * 100), "%d%%" % round(s["seen"] * 100), "*%s*" % s["ads"][0].replace("{part}", "Sport exhaust").replace("{PART}", "SPORT EXHAUST")] for k, s in shop["sellers"].items()])}

- **Flippers and mystery men** also make things sound better than they are.
- **Grandpa** gets insulted by low offers and stops talking to you.
- About one ad in thirty is a **bargain from somebody who has no idea** what they are selling.

## Names

{chr(10).join("- **%s:** %s" % (words[k], ", ".join(s["names"])) for k, s in shop["sellers"].items())}

Buyers, when you sell something yourself: {", ".join(shop["buyers"])}.
""", "`makobook.json`", {"gdd": '"6"'})

part = {j["id"]: j["name"] for j in garage["jobs"]} | {"fake": "Wheels", "engine": "Engine (whole cars)"}
note("systems/Hidden faults", ["system", "trading"], f"""
# Hidden faults

> [!tip] Every bad ad contains an honest clue
> The seller always gives it away somewhere in the text. This is the list. Reading it here is cheating.

{table(["Part", "What is wrong", "The clue in the ad", "Thread on [[ShitboxForum]]"], [[part.get(k, k), f["name"], "*%s*" % f["clue"], shop["threads"].get({"fake": "wheels", "skirts": "lip", "diffuser": "lip", "fbumper": "lip", "rbumper": "lip", "engine": "car", "belt": "car"}.get(k, k), "-")] for k, f in shop["faults"].items()])}

A part with a fault is worth 40% of its price, wears twice as fast and can fail during a race. Buying blind? The truth comes out on the road. See [[Wear and risk]].

Who hides them: [[Sellers]]. Design: [[GDD#How Makobook works]]
""", "`makobook.json`", {"gdd": '"6"'})

# --- Code -------------------------------------------------------------------
scripts = {}
for folder, _, files in os.walk(GAME):
    if ".godot" in folder:
        continue
    for f in files:
        if f.endswith(".gd"):
            scripts[f] = read(folder, f), os.path.relpath(os.path.join(folder, f), ROOT).replace("\\", "/")
symbol = {"Game": "game.gd"}
for f, (text, _) in scripts.items():
    m = re.search(r"^class_name (\w+)", text, re.M)
    if m:
        symbol[m.group(1)] = f
strip = lambda text: re.sub(r'"[^"\n]*"|#.*', "", text)
uses = {f: sorted({symbol[s] for s in symbol if symbol[s] != f and re.search(r"\b%s\b" % s, strip(text))}) for f, (text, _) in scripts.items()}
uses["market.gd"] = sorted({*uses["market.gd"], "game.gd"})  # it gets the game handed over, so its name is not in the code
reads = {f: sorted(set(re.findall(r"res://data/([\w%]+\.\w+)", text))) for f, (text, _) in scripts.items()}
link = lambda f: "[[Code - %s]]" % f


def about(text):
    out = []
    for l in text.splitlines()[:14]:
        if l.startswith("##"):
            out.append(l.lstrip("# ").strip())
        elif out:
            break
    return " ".join(out[:3])


def functions(text):
    rows, lines = [], text.splitlines()
    section = ""
    for i, l in enumerate(lines):
        s = re.match(r"# --- (.+?) -+$", l)
        if s:
            section = s.group(1)
        m = re.match(r"(?:static )?func (\w+)\(", l)
        if not m:
            continue
        doc, k = [], i - 1
        while k >= 0 and lines[k].startswith("##"):
            doc.insert(0, lines[k].lstrip("# ").strip())
            k -= 1
        if doc:
            rows.append((section, "`%s()`" % m.group(1), " ".join(doc)))
    return rows


for f, (text, path) in scripts.items():
    used_by = sorted(g for g in scripts if f in uses[g])
    listed = functions(text)
    note("code/Code - " + f, ["code"], f"""
# {f}

`{path}`, {len(text.splitlines())} lines

{about(text)}

{"**Uses:** " + " · ".join(map(link, uses[f])) if uses[f] else "Stands on its own."}

{"**Used by:** " + " · ".join(map(link, used_by)) if used_by else "Nothing else uses it."}

{"**Reads:** " + ", ".join("`data/%s`" % r.replace("%s", "<car>") for r in reads[f]) + ", see [[Data files]]" if reads[f] else ""}

{"## What is in it" + chr(10) + chr(10) + table(["Part", "Function", "What it does"], listed) if listed else ""}

Back to [[Architecture]] or [[Code files]].
""", "`%s`" % path, {"lines": len(text.splitlines())})

shaders = [(f, read(GAME, "race", f)) for f in sorted(os.listdir(os.path.join(GAME, "race"))) if f.endswith(".gdshader")]
note("code/Code files", ["code"], f"""
# Code files

{len(scripts)} scripts, {sum(len(t.splitlines()) for t, _ in scripts.values())} lines. How they fit together: [[Architecture]] and [[Code map.canvas|Code map]].

{table(["Script", "Lines", "What it is"], [[link(f), len(t.splitlines()), about(t).split(". ")[0].rstrip(".") + "."] for f, (t, _) in sorted(scripts.items(), key=lambda s: -len(s[1][0]))])}

## Shaders

{table(["Shader", "What it does"], [["`%s`" % f, re.search(r"^// (.+)", t, re.M).group(1)] for f, t in shaders])}

See [[Textures and light]].
""", "the scripts in `game`")

makes = {"build_industrial.py": "The Industrial zone, with its four roads", "build_harbour.py": "The Harbour: quay, ships, granary, road 6 and Buda", "harbour_cars.py": "The ten cars of the Harbour and Brown's Civet '89, used by build_cars.py", "build_truck.py": "Frau Diesel's truck", "build_cars.py": "All cars you can own", "more_cars.py": "The thirteen newer ones, used by build_cars.py", "build_kits.py": "Four body kits per car, with bumpers.py", "build_wheels.py": "Tires and rims", "build_parts.py": "Loose parts for shops and ads", "build_blocks.py": "The street of The Blocks", "build_home.py": "The driveway", "build_warehouse.py": "The warehouse and the lift", "build_people.py": "Portraits", "build_textures.py": "Surface textures", "build_sounds.py": "Short sounds and background noise", "build_font.py": "The pixel font"}
arts = {f: read(ART, f) for f in sorted(os.listdir(ART)) if f.endswith(".py")}
note("look/Build scripts", ["look", "code"], f"""
# Build scripts

Every model, texture, sound and letter is made by a script in `art`. Run it, and the game has the new version. Drawn in [[Build pipeline.canvas|Build pipeline]].

{table(["Script", "Makes", "About"], [["`%s`" % f, makes[f], t.splitlines()[0].strip('"')] for f, t in arts.items() if f in makes])}

Shared toolboxes: {", ".join("`%s`" % f for f in arts if f not in makes)}.

```powershell
& D:\\blender.exe --background --factory-startup --python D:\\pixel\\art\\build_cars.py
```

For one car only, add its name: `-- gulf`. Changed a car? Run `build_kits.py` as well, so its kit fits again.

> [!warning] Hand edits
> Running a script overwrites the `.blend` file of the same name. Save your own version under another name.

Related: [[Car shapes]], [[Textures and light]], [[Pixel font]], [[Sounds and music]].
""", "the scripts in `art`")

# --- Maps -------------------------------------------------------------------
RED, ORANGE, YELLOW, GREEN, BLUE, PURPLE = "123456"


class Map:
    def __init__(self, name):
        self.name, self.nodes, self.edges, self.ids = name, [], [], {}

    def _id(self, key):
        n = "%08x%08x" % (zlib.crc32((self.name + key).encode()), zlib.crc32((key + self.name).encode()))
        assert n not in self.ids.values(), "double id in %s: %s" % (self.name, key)
        self.ids[key] = n
        return n

    def text(self, key, text, x, y, w=300, h=120, color=None):
        self.nodes.append({"id": self._id(key), "type": "text", "text": text, "x": x, "y": y, "width": w, "height": h, **({"color": color} if color else {})})

    def picture(self, key, file, x, y, w, h):
        self.nodes.append({"id": self._id(key), "type": "file", "file": "docs/images/" + file, "x": x, "y": y, "width": w, "height": h})

    def group(self, label, x, y, w, h, color):
        self.nodes.insert(0, {"id": self._id("group " + label), "type": "group", "label": label, "x": x, "y": y, "width": w, "height": h, "color": color})

    def edge(self, a, b, label="", out="right", into="left", color=None, both=False):
        self.edges.append({"id": self._id("edge %s>%s%s" % (a, b, label)), "fromNode": self.ids[a], "fromSide": out, "toNode": self.ids[b], "toSide": into, **({"fromEnd": "arrow"} if both else {}), **({"label": label} if label else {}), **({"color": color} if color else {})})

    def save(self):
        boxes = [n for n in self.nodes if n["type"] != "group"]
        for i, a in enumerate(boxes):
            for b in boxes[i + 1:]:
                if a["x"] < b["x"] + b["width"] and b["x"] < a["x"] + a["width"] and a["y"] < b["y"] + b["height"] and b["y"] < a["y"] + a["height"]:
                    raise SystemExit("%s: two cards overlap: %s / %s" % (self.name, a.get("text", a.get("file"))[:40], b.get("text", b.get("file"))[:40]))
        path = os.path.join(DOCS, "maps", self.name + ".canvas")
        os.makedirs(os.path.dirname(path), exist_ok=True)
        if os.path.exists(path) and "--maps" not in sys.argv:
            return
        with open(path, "w", encoding="utf-8", newline="\n") as f:
            json.dump({"nodes": self.nodes, "edges": self.edges}, f, ensure_ascii=False, indent="\t")
        written.append("maps/" + self.name)


# One card is a linked note and one line about it
def cards(m, items, x, y, per_row=2, w=300, h=120, gap=40, color=None):
    for i, (name, line) in enumerate(items):
        m.text(name, "### [[%s]]\n%s" % (name, line), x + (i % per_row) * (w + gap), y + (i // per_row) * (h + gap), w, h, color)


m = Map("Game map")
m.text("title", "# Project Pixel\nRace, earn, buy, build, and race again. Click a name to open its note. Start: [[Home]]", -380, -1140, 760, 120, PURPLE)
m.group("RACE NIGHT", -380, -940, 760, 720, RED)
cards(m, [("The Board", "Who is next, and what it pays"), ("Weather", "Dry, cold or rain. Tonight and tomorrow"), ("Drag race", "Launch, shift, 1/8 or 1/4 mile"), ("Controls", "Two thumbs, or W, S and Space"),
          ("Driving physics", "The same for you and your rival"), ("Time slip", "Where you lost time, and how to fix it"), ("Pause menu", "Restart for free"), ("Story", "Short scenes between the wins")], -340, -880)
m.group("YOUR GARAGE", 620, -940, 1100, 720, BLUE)
cards(m, [("Jobs", "%d things to do to a car" % len(garage["jobs"])), ("Skills", "Learn by doing, from horrible to perfect"), ("Tools", "Some jobs need one"), ("Tuning", "Sliders, or AUTO-TUNE"), ("Wear and risk", "Everything you race with wears out"), ("Places", "Driveway first"),
          ("Warehouse", "Dry, four cars, skylights"), ("Two-post lift", "A third off jobs under the car"), ("Uncle Ferdi", "Does any job, for money"), ("Cars", "Seven, from 59 to 150 hp"), ("Tires", "The cheapest way to get faster"), ("Wheels", "Original or Chinese?")], 660, -880, 3)
m.group("YOUR PHONE", 620, 60, 1100, 400, GREEN)
cards(m, [("Makobook", "Used parts and cars. Haggle"), ("Sellers", "Five kinds of people"), ("Hidden faults", "Every bad ad has a clue"), ("Tunershop", "New, here tomorrow"), ("ShitboxForum", "Learn what to look for")], 660, 120, 3)
m.group("LOOKS", 1960, -780, 760, 400, YELLOW)
cards(m, [("Paint jobs", "Spray cans and confidence"), ("Body kits", "Four per car, always fit"), ("Style and crowd", "The crowd tips up to 30% extra"), ("Car shapes", "Measured, not guessed")], 2000, -720)
m.group("GETTING AHEAD", -380, 60, 760, 560, ORANGE)
cards(m, [("Core loop", "Earn, find, fit, tune, race"), ("Economy", "Where money comes from and goes"), ("Hints", "One line that takes you there"), ("First five minutes", "Coached until it clicks"), ("Mia", "Keeps the Board"), ("Kevin", "Boss of The Blocks")], -340, 120)
m.edge("group YOUR GARAGE", "group RACE NIGHT", "a faster car", "left", "right", BLUE)  # a circle: race, earn, buy, build
m.edge("group RACE NIGHT", "group GETTING AHEAD", "a place on the Board and prize money", "bottom", "top", RED)
m.edge("group GETTING AHEAD", "group YOUR PHONE", "money to spend", "right", "left", ORANGE)
m.edge("group YOUR PHONE", "group YOUR GARAGE", "parts and cars", "top", "bottom", GREEN)
m.edge("group YOUR GARAGE", "group LOOKS", "your own work", "right", "left", BLUE)
m.edge("group YOUR PHONE", "group LOOKS", "rims and kits", "right", "bottom", GREEN)
m.save()

m = Map("Player loop")
m.text("title", "# One day\nTwelve hours of daylight, then race night. See [[Core loop]]", -220, -760, 440, 120, PURPLE)
m.text("You", "## You\n**Money**, see [[Economy]]\n**Skill**, see [[Skills]]\n**A place on** [[The Board]]\n**A car that wears out**, see [[Wear and risk]]", -190, -130, 380, 260, PURPLE)
ring = [("Morning", "## 08:00 Morning\nDeliveries from [[Tunershop]]. Answers on [[Makobook]]. [[Uncle Ferdi]] is done. New [[Weather]].", -190, -560), ("Phone", "## Hunt for parts\nRead ads, ask, haggle, go and look: 1 h a visit. Know what to look for: [[ShitboxForum]].", 420, -400),
        ("Work", "## Work on the car\n[[Jobs]] cost hours. Do it yourself and learn, or pay [[Uncle Ferdi]]. Rain slows you down outside.", 560, -60), ("Tune", "## Set it up\n[[Tuning]] for tonight's road. Check the risk meter in [[Wear and risk]].", 420, 280),
        ("Race", "## 20:00 Race night\n[[Drag race]] against the next name on [[The Board]]. Again and again, while the car lasts.", -190, 440), ("Slip", "## The slip\n[[Time slip]] says where you lost time. Win: their place and the prize. Lose: a little money and a lesson.", -800, 280),
        ("Hint", "## What now?\n[[Hints]] name the cheapest thing that helps, and take you there.", -940, -60), ("Sleep", "## Sleep\nThe clock jumps to the next morning. Ads come and go.", -800, -400)]
for k, t, x, y in ring:
    m.text(k, t, x, y, 380, 180, {"Race": RED, "Slip": RED, "Phone": GREEN, "Work": BLUE, "Tune": BLUE}.get(k, ORANGE))
sides = [("right", "top"), ("bottom", "top"), ("bottom", "top"), ("bottom", "right"), ("left", "bottom"), ("top", "bottom"), ("top", "bottom"), ("top", "left")]
for (a, *_), (b, *_), (o, i) in zip(ring, ring[1:] + ring[:1], sides):
    m.edge(a, b, "", o, i)
m.edge("Race", "You", "prize, wear", "top", "bottom", RED)
m.edge("Work", "You", "experience", "left", "right", BLUE)
m.save()

def climb(m, racers, scenes, before, trophy, columns=4):
    """The racers of one district, left to right, then right to left, and so on."""
    for n, r in enumerate(racers):
        row, step = divmod(n, columns)
        back, last = row % 2 == 1, step == columns - 1
        x, y = (columns - 1 - step if back else step) * 660, row * 500
        f, boss = facts["racers"][r["id"]], r is racers[-1]
        m.picture("face " + r["id"], "face-%s.png" % r["id"], x, y, 200, 150)
        m.text(r["id"], "## %d  [[%s]]%s\n%s, %d hp\n%s mile, %s, %.2f s\n**€%d**%s" % (f["rank"], r["name"], "  BOSS" if boss else "", car_link(r), f["hp"], f["length"], f["road"].lower(), f["time"], r["prize"], trophy if boss else ""), x + 210, y, 300, 190, RED if boss else {"1/4": ORANGE, "1/2": YELLOW}.get(f["length"]))
        if n in scenes:  # below the racer, or beside the last one of a row
            key, t = scenes[n]
            m.text(key, t, x + 570 if last else x + 180, y + 25 if last else y + 250, 360, 140, PURPLE)
            m.edge(r["id"], key, "", *(("right", "left") if last else ("bottom", "top")), PURPLE)
        if n and step == 0:
            m.edge(before, r["id"], "", "bottom", "top")
        elif back:
            m.edge("face " + before, r["id"], "", "left", "right")
        else:
            m.edge(before, "face " + r["id"])
        before = r["id"]


m = Map("The Industrial zone")
m.text("title", "# The Industrial zone\nFrom number 39 to number 30. Rules: [[The Board]]. Scenes: [[Story]]", 0, -420, 620, 120, PURPLE)
m.text("start", "## Arrival\n[[Mia]] shows you round and leaves quickly. Your name goes on the wall in chalk.\n*\"Paint is for people who stay.\"*", -560, 0, 400, 190, GREEN)
climb(m, climbs[1], {1: ("after 2", "**After 2**\nGO HOME, in the dust on your car. [[Uncle Ferdi]] explains [[Engine swaps]]."), 3: ("after 4", "**After 4**\n[[Viktor]] looked under your hood and went white."), 6: ("after 7", "**After 7**\nA photo in the canteen: Ferdi, a trophy, and somebody cut out with scissors."),
                    8: ("after 9", "**After 9**\nThe airfield? Ferdi hears a kettle. He has no kettle."), 9: ("after boss", "**After Frau Diesel**\nYour name, in truck paint. And one sentence from Ferdi.")}, "start", " and her air horn")
m.text("legend", "Orange: quarter mile\nYellow: half mile\nRed: boss\nPurple: a story scene", 700, -420, 280, 140)
m.save()

m = Map("The Blocks")
m.text("title", "# The Blocks\nFrom nobody to number 40. Rules: [[The Board]]. Scenes: [[Story]]", 0, -420, 620, 120, PURPLE)
m.text("start", "## You\n€1,000, an empty driveway and [[Uncle Ferdi]]. Pick a [[Corsetta]], a [[Swallow]] or a [[Loganov]].\n*\"I've seen better ones in the river.\"*", -560, 0, 400, 190, GREEN)
scenes = {0: ("after 1", "**After 1 win**\nYour name is on the wall. [[Mia]] may have misspelled it."), 3: ("after 4", "**After 4**\n[[Uncle Ferdi]]: a [[Corsetta]] won't be enough any more. Start looking."), 6: ("after 7", "**After 7**\nPeople ask about you. [[Dominik]] is *in the area. A lot.*"),
          9: ("after 10", "**After 10**\nFerdi was on that Board once. *Check your timing belt before you race the kid.*"), 10: ("after boss", "**After Kevin**\nSilence. The industrial zone has heard of you.")}
climb(m, climbs[0], scenes, "start", " and a subwoofer")
m.text("legend", "Orange: quarter mile\nRed: boss\nPurple: a story scene", 700, -420, 280, 120)
m.save()

m = Map("Car line-up")
m.text("title", "# Car line-up\nCheapest first. Side, front and back. More: [[Cars]] and [[Car shapes]]", 0, -220, 780, 120, PURPLE)
for n, c in enumerate(by_price):
    f, y = facts["cars"][c], n * 220
    m.picture("picture " + c, "car-%s.png" % c, 0, y, 780, 150)
    m.text(c, "## [[%s]]\n**€%d**, %s-wheel drive, %d hp, %d kg\n1/8 mile %.2f s, 1/4 mile %.2f s\n*%s*" % (NOTE[c], cars[c]["price"], f["drive"].lower(), f["hp"], f["mass"], f["eighth"], f["quarter"], cars[c]["line"]), 820, y, 460, 160, {"Front": BLUE, "Rear": RED, "All": GREEN}[f["drive"]])
    who = [r for r in racers if r["model"] == c]
    m.text("drivers " + c, "Driven by " + ", ".join("[[%s]]" % r["name"] for r in who) if who else "Nobody on the Board drives one", 1320, y, 300, 110)
    if n:
        m.edge(by_price[n - 1], c, "+€%d" % (cars[c]["price"] - cars[by_price[n - 1]]["price"]), "bottom", "top")
m.text("colours", "Blue: front-wheel drive\nRed: rear-wheel drive\nGreen: all-wheel drive", 820, -200, 300, 110)
m.save()

m = Map("Code map")
m.text("title", "# Code map\nArrows mean *uses*. Drawn from the code itself. Explained in [[Architecture]]", 0, -320, 760, 110, PURPLE)
blocks_ = [("SCREENS: what you see and press", BLUE, 540, 0, ["phone.gd", "garage.gd", "menu.gd", "talk.gd", "race.gd", "hud.gd"]), ("RULES AND PHYSICS: work without a window", GREEN, 0, 480, ["market.gd", "game.gd", "car_spec.gd", "car_sim.gd", "ai_driver.gd"]),
           ("DRAWING: the pixel world", YELLOW, 1880, 480, ["car_view.gd", "pixel_view.gd", "photo_booth.gd", "sounds.gd"])]
place = {}
for label, color, x, y, files_ in blocks_:
    m.group(label, x - 40, y - 60, len(files_) * 360 + 40, 260, color)
    for k, f in enumerate(files_):
        place[f] = y
        m.text(f, "### %s\n%s" % (link(f), about(scripts[f][0]).split(". ")[0].rstrip(".") + "."), x + k * 360, y, 320, 160, color)
m.group("DATA: all content, see Data files", -40, 900, 6 * 360 + 40, 190, ORANGE)
for k, (f, t) in enumerate([("makobook.json", "Sellers and faults"), ("blocks.json", "Racers, story, weather"), ("cars.json", "Prices, colours, kits"), ("car files", "Engine, gears, weight"), ("tires.json", "Tires and rims"), ("garage.json", "Jobs, tools, sliders")]):
    m.text(f, "**%s**\n%s" % (f, t), k * 360, 950, 320, 90, ORANGE)
for f in place:  # from the screens down. Everything uses game.gd, so only the two main screens show that
    for g in uses[f]:
        if place[f] == 0 and place.get(g) == 480 and (g != "game.gd" or f in ("garage.gd", "race.gd")):
            m.edge(f, g, "", "bottom", "top")
for a, b, out, into in (("market.gd", "game.gd", "right", "left"), ("car_sim.gd", "car_spec.gd", "left", "right"), ("ai_driver.gd", "car_sim.gd", "left", "right"), ("car_view.gd", "car_sim.gd", "bottom", "bottom"), ("car_view.gd", "sounds.gd", "bottom", "bottom")):
    assert b in uses[a], "%s does not use %s any more" % (a, b)
    m.edge(a, b, "", out, into)
for f in ("blocks.json", "cars.json", "car files", "tires.json", "garage.json"):
    m.edge(f, "game.gd", "", "top", "bottom", ORANGE)
m.edge("makobook.json", "market.gd", "", "top", "bottom", ORANGE)
m.save()

m = Map("Build pipeline")
m.text("title", "# Build pipeline\nScript in, game out. How to run one: [[Build scripts]]", 0, -260, 620, 110, PURPLE)
m.group("YOUR INPUT", -40, -60, 400, 900, GREEN)
for k, (f, t) in enumerate([("Photos and dimensions", "What a car really looks like. See [[Car shapes]]"), ("cars.json ", "Which sizes fit which car"), ("tires.json ", "Every size and rim"), ("people in blocks.json", "Skin, hair, clothes"), ("Letters drawn as text", "See [[Pixel font]]")]):
    m.text(f, "### %s\n%s" % (f, t), 0, k * 165, 320, 125, GREEN)
m.group("SCRIPTS IN art, RUN BY BLENDER", 480, -60, 400, 1520, YELLOW)
steps = [("build_cars.py", "7 cars and their undersides", "7 cars, like gulf.glb"), ("build_kits.py", "Measured on the car itself, then tested", "7 kits, like gulf_kit.glb"), ("build_wheels.py", "Tires and rims at true size", "wheels.glb"), ("build_people.py", "Portraits", "people.glb"), ("build_parts.py", "Parts for shops and ads", "parts.glb"), ("build_font.py", "Writes a real font file", "pixel.ttf"),
         ("build_blocks.py", "The street", "blocks.glb"), ("build_home.py", "The driveway", "driveway.glb"), ("build_warehouse.py", "The warehouse and the lift", "warehouse.glb"), ("build_textures.py", "Asphalt, brick, grass", "textures/*.png"), ("build_sounds.py", "Short sounds and loops", "sounds/*.wav")]
where = {"7 cars, like gulf.glb": "car_view.gd", "7 kits, like gulf_kit.glb": "car_view.gd", "wheels.glb": "car_view.gd", "people.glb": "photo_booth.gd", "pixel.ttf": "every text", "blocks.glb": "race.gd", "driveway.glb": "garage.gd", "warehouse.glb": "garage.gd", "parts.glb": "photo_booth.gd", "textures/*.png": "pixel_view.gd", "sounds/*.wav": "game.gd"}
m.group("FILES THE GAME LOADS", 1000, -60, 400, 1520, ORANGE)
m.group("WHERE THEY END UP", 1520, -60, 400, 1520, BLUE)
for k, (s, t, o) in enumerate(steps):
    m.text(s, "**%s**\n%s" % (s, t), 520, k * 135, 320, 95, YELLOW)
    m.text(o, "**%s**" % o, 1040, k * 135, 320, 95, ORANGE)
    m.edge(s, o)
for k, (w, t) in enumerate([("car_view.gd", "Every car, everywhere"), ("photo_booth.gd", "Photos and portraits"), ("every text", "Menus, dials, signs. See [[Pixel font]]"), ("race.gd", "The race"), ("garage.gd", "Driveway and warehouse"), ("pixel_view.gd", "Surfaces, sky, rain"), ("game.gd", "Plays every short sound")]):
    m.text(w, "### %s\n%s" % (link(w) if w in scripts else "Every text", t), 1560, k * 205, 320, 125, BLUE)
for o, w in where.items():
    m.edge(o, w)
for a, b in (("Photos and dimensions", "build_cars.py"), ("tires.json ", "build_wheels.py"), ("cars.json ", "build_kits.py"), ("people in blocks.json", "build_people.py"), ("Letters drawn as text", "build_font.py")):
    m.edge(a, b)
m.edge("build_cars.py", "build_kits.py", "the kit follows the car", "bottom", "top")
m.save()

# --- Is everything connected? -----------------------------------------------
notes, linked, problems = {}, {}, []
files = {f: os.path.join(d, f) for d, _, fs in os.walk(DOCS) for f in fs} | {"GDD.md": os.path.join(ROOT, "GDD.md")}
low = {f.lower() for f in files}
headings = {f: {re.sub(r"[#|^:%\[\]\\]", "", h).strip().lower() for h in re.findall(r"^#+ (.+)$", read(p), re.M)} for f, p in files.items() if f.endswith(".md")}
for f, p in files.items():
    if not f.endswith((".md", ".canvas")) or f == "GDD.md":
        continue
    text = read(p)
    if f.endswith(".canvas"):
        board = json.loads(text)
        ids = {n["id"] for n in board["nodes"]}
        problems += ["%s: an arrow leads nowhere" % f for e in board["edges"] if e["fromNode"] not in ids or e["toNode"] not in ids]
        problems += ["%s: no file %s" % (f, n["file"]) for n in board["nodes"] if n["type"] == "file" and not os.path.exists(os.path.join(ROOT, n["file"]))]
    for target in re.findall(r"\[\[([^\]]+?)\]\]", re.sub(r"```.*?```", "", text, flags=re.S)):
        goal, _, head = re.split(r"\\*\|", target)[0].partition("#")
        name = goal if "." in goal and goal.lower() in low else goal + ".md"
        if name.lower() not in low:
            problems.append("%s: no note called %s" % (f, goal))
        elif head and head.lower() not in headings[name]:
            problems.append("%s: %s has no part called %s" % (f, goal, head))
        linked.setdefault(name.lower(), set()).add(f)
lonely = [f for f in files if f.endswith(".md") and f not in ("Home.md",) and f.lower() not in linked]
pictures = [f for f in files if f.endswith(".png") and f.lower() not in linked and not any(f in read(p) for g, p in files.items() if g.endswith(".canvas"))]
print("%d notes, %d maps, %d pictures, %d links" % (sum(f.endswith(".md") for f in files) - 1, sum(f.endswith(".canvas") for f in files), sum(f.endswith(".png") for f in files), sum(map(len, linked.values()))))
print("rewritten: %s" % (", ".join(written) if 0 < len(written) < 12 else len(written)))
for p in problems + ["nothing links to %s" % f for f in lonely] + ["unused picture %s" % f for f in pictures]:
    print("  PROBLEM", p)
print("ALL LINKS WORK" if not problems and not lonely else "CHECK THE LIST ABOVE")
