"""Draws the stickers for liveries: game/textures/stickers.png. Run it with any Python.

Every sticker is 16 dots wide and high, the dark edge is added here. Upper row: what takes the colour of the sticker.
Lower row: what keeps its own. Keep them compact, harmless and without a direction: no crosses, stars, bolts, runes, arrows, skulls or
birds of prey. No suns or spoked wheels either, no moons, frogs, apes, pigs or ghosts: too many of them mean something by now. Long thin ones would be building blocks for banned symbols, see game/livery.gd.
"""
import os
import struct
import zlib

INK, WHITE = (20, 20, 28, 255), (232, 226, 208, 255)
# o = colour of the sticker, # = ink, w = white
ART = {
    "gnome": "......oo......|.....oooo.....|.....oooo.....|....oooooo....|...oooooooo...|...wwwwwwww...|...w#wwww#w...|...wwwwwwww...|...wwwwwwww...|....wwwwww....|...oowwwwoo...|..oooowwoooo..|..oooooooooo..|...##....##...",
    "dog": "..............|.oo........oo.|ooo........ooo|ooowwwwwwwwooo|ooowwwwwwwwooo|ooww#wwww#wwoo|.owwwwwwwwwwo.|..wwww##wwww..|..wwww##wwww..|..www#ww#www..|...wwwoowww...|....wwoowww...|.....wwww.....|..............",
    "cat": ".oo........oo.|.ooo......ooo.|.oooooooooooo.|.oooooooooooo.|ooo#oooooo#ooo|ooo#oooooo#ooo|oooooooooooooo|o##ooo##ooo##o|oooooo##oooooo|o##oo#oo#oo##o|.oooooooooooo.|..oooooooooo..|...oooooooo...|..............",
    "duck": "....oooo......|...oooooo.....|..oooo#oo.....|..ooooooo.....|wwwooooo......|.wwoooo.....o.|...oooooo..ooo|..oooooooooooo|.ooooo####oooo|.oooooo##oooo.|.oooooooooooo.|..oooooooooo..|...oooooooo...|..............",
    "cherries": ".........##...|.......##ww#..|......#.#ww#..|.....#..###...|....#....#....|...#.....#....|..ooo....#....|.ooooo..ooo...|owoooo.ooooo..|oooooo.owoooo.|oooooo.oooooo.|.oooo..oooooo.|........oooo..|..............",
    "tree": "......##......|......##......|......oo......|.....oooo.....|....oooooo....|...oooooooo...|.....oooo.....|....oooooo....|..oooooooooo..|....oooooo....|...oooooooo...|.oooooooooooo.|.....wwww.....|.....wwww.....",
    "dice": ".oooooooooooo.|oooooooooooooo|oowwoooooowwoo|oowwoooooowwoo|oooooooooooooo|oooooooooooooo|ooooooowwooooo|ooooooowwooooo|oooooooooooooo|oooooooooooooo|oowwoooooowwoo|oowwoooooowwoo|oooooooooooooo|.oooooooooooo.",
    "turbo": "....oooooooooo|..oooooooooooo|.ooooooooooooo|.oooo####oooo.|ooo##wwww##oo.|ooo#wwwwww#ooo|oo#www##www#oo|oo#ww####ww#oo|oo#www##www#oo|ooo#wwwwww#ooo|ooo##wwww##ooo|.oooo####oooo.|..oooooooooo..|....oooooo....",
    "flame": "......o.......|......oo......|.....ooo......|..o..oooo.....|..oo.ooooo..o.|..oooooooo.oo.|.ooooowooooooo|.oooowwwoooooo|ooooowwwwooooo|oooowwwwwwoooo|oooowwwwwwwooo|.ooowwwwwwwoo.|..ooowwwwwoo..|....oooooo....",
    "paw": "....oo..oo....|...oooooooo...|...oooooooo...|oo.ooo..ooo.oo|ooo........ooo|ooo..oooo..ooo|.o..oooooo..o.|...oooooooo...|..oooooooooo..|..oooooooooo..|..oooooooooo..|..ooooooooo...|...ooo..ooo...|..............",
    "heart": "..ooo....ooo..|.ooooo..ooooo.|oowwoooooooooo|owwooooooooooo|owoooooooooooo|oooooooooooooo|oooooooooooooo|.oooooooooooo.|..oooooooooo..|...oooooooo...|....oooooo....|.....oooo.....|......oo......|..............",
    "crown": "..............|o.....oo.....o|oo....oo....oo|oo...oooo...oo|ooo..oooo..ooo|ooo.oooooo.ooo|oooooooooooooo|oooooooooooooo|oooooooooooooo|oo##oo##oo##oo|oo##oo##oo##oo|oooooooooooooo|oooooooooooooo|..............",
    "donut": "....oooooo....|..oooowoooooo.|.oowooooowooo.|.ooooooooooooo|oooow....ooowo|owooo....ooooo|oooo......oooo|ooow......oooo|ooooo....owooo|owoooo..oooooo|.ooooowooooow.|.oooooooowoooo|..woooowooooo.|....oooooo....",
    "drop": "......oo......|......oo......|.....oooo.....|.....oooo.....|....oooooo....|...oooooooo...|..oooooooooo..|..owoooooooo..|.owwooooooooo.|.owwooooooooo.|.owwwoooooooo.|..owwwoooooo..|...oooooooo...|.....oooo.....",
    "snail": "..............|....oooooo....|...oowwwwoo...|..oowoooowoo..|.#.owowwowoo..|w#wowowowwoo..|www.owooowoo..|www.oowwwwoo..|www..oooooo...|wwwwwwwwwwwww.|.wwwwwwwwwwwww|..wwwwwwwwwww.|..............|..............",
    "lemon": "..............|.......#ww....|....oooo#www..|..ooooooooo...|.ooowwooooooo.|ooowwooooooooo|ooowoooooooooo|oooooooooooooo|.oooooooooooo.|..oooooooooo..|....oooooo....|......oo......|..............|..............",
    "pizza": "..............|wwwwwwwwwwwwww|wwwwwwwwwwwwww|.oooooooooooo.|.oo##ooooo##o.|..o##ooooo##..|..oooooooooo..|...ooo##ooo...|...ooo##ooo...|....oooooo....|....oooooo....|.....oooo.....|......oo......|..............",
    "egg": "..............|....wwwww.....|..wwwwwwwww...|.wwwwwwwwwwww.|.wwwwoooowwww.|wwwwoowooowwww|wwwwowoooowwww|wwwwoooooowwww|.wwwoooooowww.|.wwwwoooowwww.|..wwwwwwwwww..|...wwwwwwww...|.....wwww.....|..............",
    "bee": "..............|...www..www...|..wwwwwwwwww..|..wwwwwwwwww..|...wwwwwwww...|..oo##oo##oo..|.ooo##oo##ooo.|.o#o##oo##ooo.|.ooo##oo##ooo.|.ooo##oo##ooo.|..oo##oo##oo..|....#oo##.....|..............|..............",
    "fox": "o............o|oo..........oo|ooo........ooo|oooo......oooo|oooooooooooooo|oooooooooooooo|ooo##oooo##ooo|ooo##oooo##ooo|wwooooooooooww|wwwwoooooowwww|.wwwww##wwwww.|..wwww##wwww..|...wwwwwwww...|.....wwww.....",
    "cup": "...www.www....|..wwwwwwwww...|.wwwwwwwww....|wwwwwwwwww....|oooooooooo....|oooooooooooo..|oowwoooooo.oo.|oowooooooo..o.|oowooooooo..o.|oooooooooo.oo.|oooooooooooo..|.oooooooo.....|..oooooo......|..............",
    "mushroom": "..............|....oooooo....|..oowwoooooo..|.ooowwooowwoo.|.ooooooooowwoo|oowwoooooooooo|oowwooowwooooo|oooooooowwoooo|...wwwwwwww...|...w#wwww#w...|...wwwwwwww...|...wwwwwwww...|....wwwwww....|..............",
    "cone": ".....oooo.....|...oooooooo...|..oowwoooooo..|..oowooooooo..|..oooooooooo..|..oooooooooo..|.wwwwwwwwwwww.|..w#ww##ww#w..|...ww#ww#ww...|...w#wwww#w...|....ww##ww....|....w#ww#w....|.....wwww.....|......ww......",
    "fish": "..............|..............|....ooooo....o|..ooooooooo.oo|.oooowoooooooo|oo#ooowoooooo.|ooooooowooooo.|ooooooowooooo.|wwooooowooooo.|.wwwowooooooo.|..wwwwwwooo.oo|....wwwww....o|..............|..............",
}


def png(path, w, h, dots):
    rows = b"".join(b"\0" + b"".join(bytes(dots.get((x, y), (0, 0, 0, 0))) for x in range(w)) for y in range(h))
    chunk = lambda kind, data: struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data))
    with open(path, "wb") as f:
        f.write(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0)) + chunk(b"IDAT", zlib.compress(rows, 9)) + chunk(b"IEND", b""))


dots = {}
for i, (name, art) in enumerate(ART.items()):
    rows = art.split("|")
    assert len(rows) == 14 and all(len(r) == 14 for r in rows), (name, len(rows), [len(r) for r in rows])
    inside = {(x + 1, y + 1): c for y, r in enumerate(rows) for x, c in enumerate(r) if c != "."}
    for (x, y), c in inside.items():
        if c == "o":
            dots[i * 16 + x, y] = (255, 255, 255, 255)
        else:
            dots[i * 16 + x, 16 + y] = INK if c == "#" else WHITE
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            if (x + dx, y + dy) not in inside:
                dots[i * 16 + x + dx, 16 + y + dy] = INK
png(os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "game", "textures", "stickers.png"), 16 * len(ART), 32, dots)
print("%d stickers:" % len(ART), ", ".join(ART))
