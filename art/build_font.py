"""Draws the game's own pixel font and writes game/font/pixel.ttf.

    D:\\blender.exe --background --factory-startup --python D:\\pixel\\art\\build_font.py

Every letter is drawn below, row by row from the top. Rows 1-7 stand on the line, 8 and 9 hang below it.
Ä, Ö and Ü have 8 rows and begin one higher, in the space between two lines of text.
Crisp at sizes 10, 20, 30, 40 and 60: one drawn dot becomes 1, 2, 3, 4 or 6 pixels.
"""
import os
import struct

DOT = 100        # font units per dot
EM = 10 * DOT    # 10 dots high, so size 20 = 2 pixels per dot
UP, DOWN = 8 * DOT, 2 * DOT

ART = """
A .###. #...# #...# ##### #...# #...# #...#
B ####. #...# #...# ####. #...# #...# ####.
C .###. #...# #.... #.... #.... #...# .###.
D ####. #...# #...# #...# #...# #...# ####.
E ##### #.... #.... ####. #.... #.... #####
F ##### #.... #.... ####. #.... #.... #....
G .###. #...# #.... #.### #...# #...# .####
H #...# #...# #...# ##### #...# #...# #...#
I ### .#. .#. .#. .#. .#. ###
J ..### ...#. ...#. ...#. ...#. #..#. .##..
K #...# #..#. #.#.. ##... #.#.. #..#. #...#
L #.... #.... #.... #.... #.... #.... #####
M #...# ##.## #.#.# #.#.# #...# #...# #...#
N #...# ##..# #.#.# #.#.# #..## #...# #...#
O .###. #...# #...# #...# #...# #...# .###.
P ####. #...# #...# ####. #.... #.... #....
Q .###. #...# #...# #...# #.#.# #..#. .##.#
R ####. #...# #...# ####. #.#.. #..#. #...#
S .#### #.... #.... .###. ....# ....# ####.
T ##### ..#.. ..#.. ..#.. ..#.. ..#.. ..#..
U #...# #...# #...# #...# #...# #...# .###.
V #...# #...# #...# #...# #...# .#.#. ..#..
W #...# #...# #...# #.#.# #.#.# #.#.# .#.#.
X #...# #...# .#.#. ..#.. .#.#. #...# #...#
Y #...# #...# .#.#. ..#.. ..#.. ..#.. ..#..
Z ##### ....# ...#. ..#.. .#... #.... #####
a ..... ..... .###. ....# .#### #...# .####
b #.... #.... ####. #...# #...# #...# ####.
c .... .... .### #... #... #... .###
d ....# ....# .#### #...# #...# #...# .####
e ..... ..... .###. #...# ##### #.... .###.
f .## #.. ### #.. #.. #.. #..
g ..... ..... .#### #...# #...# #...# .#### ....# .###.
h #.... #.... ####. #...# #...# #...# #...#
i # . # # # # #
j ..# ... ..# ..# ..# ..# ..# ..# ##.
k #... #... #..# #.#. ##.. #.#. #..#
l #. #. #. #. #. #. .#
m ..... ..... ##.#. #.#.# #.#.# #.#.# #.#.#
n ..... ..... ####. #...# #...# #...# #...#
o ..... ..... .###. #...# #...# #...# .###.
p ..... ..... ####. #...# #...# #...# ####. #.... #....
q ..... ..... .#### #...# #...# #...# .#### ....# ....#
r .... .... #.## ##.. #... #... #...
s .... .... .### #... .##. ...# ###.
t #.. #.. ### #.. #.. #.. .##
u ..... ..... #...# #...# #...# #...# .####
v ..... ..... #...# #...# #...# .#.#. ..#..
w ..... ..... #...# #.#.# #.#.# #.#.# .#.#.
x ..... ..... #...# .#.#. ..#.. .#.#. #...#
y ..... ..... #...# #...# #...# #...# .#### ....# .###.
z .... .... #### ...# .##. #... ####
0 .###. #...# #...# #...# #...# #...# .###.
1 ..#.. .##.. #.#.. ..#.. ..#.. ..#.. #####
2 .###. #...# ....# ...#. ..#.. .#... #####
3 ##### ...#. ..#.. ...#. ....# #...# .###.
4 ...#. ..##. .#.#. #..#. ##### ...#. ...#.
5 ##### #.... ####. ....# ....# #...# .###.
6 ..##. .#... #.... ####. #...# #...# .###.
7 ##### ....# ...#. ..#.. .#... .#... .#...
8 .###. #...# #...# .###. #...# #...# .###.
9 .###. #...# #...# .#### ....# ...#. .##..
! # # # # # . #
" #.# #.# ... ... ... ... ...
# .#.#. .#.#. ##### .#.#. ##### .#.#. .#.#.
$ ..#.. .#### #.#.. .###. ..#.# ####. ..#..
% ##..# ##..# ...#. ..#.. .#... #..## #..##
& .##.. #..#. #.#.. .#... #.#.# #..#. .##.#
' # # . . . . .
( .# #. #. #. #. #. .#
) #. .# .# .# .# .# #.
* ..... #.#.# .###. ##### .###. #.#.# .....
+ ..... ..#.. ..#.. ##### ..#.. ..#.. .....
, .. .. .. .. .. .# .# #.
- ... ... ... ### ... ... ...
. . . . . . . #
/ ...# ...# ..#. ..#. .#.. .#.. #...
: . . # . . # .
; .. .. .# .. .. .# .# #.
< ...# ..#. .#.. #... .#.. ..#. ...#
= .... .... #### .... #### .... ....
> #... .#.. ..#. ...# ..#. .#.. #...
? .###. #...# ....# ...#. ..#.. ..... ..#..
@ .###. #...# #.### #.#.# #.### #.... .###.
[ ## #. #. #. #. #. ##
\\ #... #... .#.. .#.. ..#. ..#. ...#
] ## .# .# .# .# .# ##
^ ..#.. .#.#. #...# ..... ..... ..... .....
_ ..... ..... ..... ..... ..... ..... #####
` #. .# .. .. .. .. ..
{ .## .#. .#. #.. .#. .#. .##
| # # # # # # #
} ##. .#. .#. ..# .#. .#. ##.
~ ..... ..... .#..# #.#.# #..#. ..... .....
€ ..### .#... ####. .#... ####. .#... ..###
° .#. #.# .#. ... ... ... ...
• ... ... ### ### ### ... ...
● ..... .###. ##### ##### ##### .###. .....
★ ..#.. ..#.. ##### .###. .###. ##.## #...#
✓ ....... ......# .....## #...##. ##.##.. .###... ..#....
◀ ...# ..## .### #### .### ..## ...#
▶ #... ##.. ###. #### ###. ##.. #...
▲ ....... ...#... ..###.. .#####. ####### ....... .......
▼ ....... ####### .#####. ..###.. ...#... ....... .......
… ..... ..... ..... ..... ..... ..... #.#.#
é ...#. ..#.. .###. #...# ##### #.... .###.
á ...#. ..#.. .###. ....# .#### #...# .####
ä .#.#. ..... .###. ....# .#### #...# .####
ö .#.#. ..... .###. #...# #...# #...# .###.
ü .#.#. ..... #...# #...# #...# #...# .####
Ä #...# ..... .###. #...# ##### #...# #...# #...#
Ö #...# ..... .###. #...# #...# #...# #...# .###.
Ü #...# ..... #...# #...# #...# #...# #...# .###.
ß .##.. #..#. #..#. #.#.. #..#. #..#. #.##.
„ ... ... ... ... ... ... #.# #.# #.#
“ #.# #.# #.# ... ... ... ...
"""


def glyphs():
    out = {" ": ["..."] * 7}
    for line in ART.strip().splitlines():
        line = line.replace("\\\\", "\\")
        out[line[0]] = line[2:].split(" ")
    return out


def outline(rows, top=7):
    """One box per run of dots, clockwise, as TrueType wants it."""
    boxes = []
    for y, row in enumerate(rows):
        x = 0
        while x < len(row):
            if row[x] != "#":
                x += 1
                continue
            start = x
            while x < len(row) and row[x] == "#":
                x += 1
            boxes.append((start * DOT, (top - 1 - y) * DOT, x * DOT, (top - y) * DOT))
    if not boxes:
        return b""
    points = [p for a, b, c, d in boxes for p in ((a, b), (a, d), (c, d), (c, b))]
    xs, ys = [p[0] for p in points], [p[1] for p in points]
    data = struct.pack(">hhhhh", len(boxes), min(xs), min(ys), max(xs), max(ys))
    data += b"".join(struct.pack(">H", i * 4 + 3) for i in range(len(boxes)))
    data += struct.pack(">H", 0) + b"\x01" * len(points)  # no hints, all points on the line
    for axis in (xs, ys):
        before = 0
        for v in axis:
            data += struct.pack(">h", v - before)
            before = v
    return data + b"\0" * (-len(data) % 4)


def build(path):
    art = glyphs()
    chars = sorted(art)
    shapes = [outline(["#####", "#...#", "#...#", "#...#", "#...#", "#...#", "#####"])] + [outline(art[c], 8 if c in "ÄÖÜ" else 7) for c in chars]
    widths = [6 * DOT] + [(max(len(r) for r in art[c]) + 1) * DOT for c in chars]
    count = len(shapes)
    offsets = [0]
    for s in shapes:
        offsets.append(offsets[-1] + len(s))

    # one segment per character keeps the table simple
    codes = [ord(c) for c in chars] + [0xFFFF]
    deltas = [(i + 1 - ord(c)) & 0xFFFF for i, c in enumerate(chars)] + [1]
    n = len(codes)
    power = 1
    while power * 2 <= n:
        power *= 2
    shorts = lambda values: struct.pack(">%dH" % len(values), *values)
    segments = shorts([n * 2, power * 2, power.bit_length() - 1, (n - power) * 2]) + shorts(codes) + shorts([0]) + shorts(codes) + shorts(deltas) + shorts([0] * n)
    cmap = struct.pack(">HHHHI", 0, 1, 3, 1, 12) + struct.pack(">HHH", 4, len(segments) + 6, 0) + segments

    name = "Project Pixel".encode("utf-16-be")
    style = "Regular".encode("utf-16-be")
    names = struct.pack(">HHH", 0, 2, 6 + 24)
    names += struct.pack(">HHHHHH", 3, 1, 0x409, 1, len(name), 0) + struct.pack(">HHHHHH", 3, 1, 0x409, 2, len(style), len(name)) + name + style

    tables = {
        "OS/2": struct.pack(">HhHHHhhhhhhhhhhh10sIIII4sHHHhhhHHII", 3, 6 * DOT, 400, 5, 0, 500, 500, 0, 0, 500, 500, 0, 300, DOT, 3 * DOT, 0,
            b"\0" * 10, 0, 0, 0, 0, b"PIXL", 0x40, min(codes), 0xFFFF, UP, -DOWN, 0, UP, DOWN, 1, 0) + struct.pack(">hhHHH", 5 * DOT, 7 * DOT, 0, 32, 0),
        "cmap": cmap,
        "glyf": b"".join(shapes),
        "head": struct.pack(">IIIIHHQQhhhhHHhhh", 0x10000, 0x10000, 0, 0x5F0F3CF5, 0, EM, 0, 0, 0, -DOWN, 7 * DOT, 8 * DOT, 0, 10, 2, 1, 0),
        "hhea": struct.pack(">IhhhHhhhhhhhhhhhH", 0x10000, UP, -DOWN, 0, max(widths), 0, 0, 7 * DOT, 1, 0, 0, 0, 0, 0, 0, 0, count),
        "hmtx": b"".join(struct.pack(">Hh", w, 0) for w in widths),
        "loca": struct.pack(">%dI" % len(offsets), *offsets),
        "maxp": struct.pack(">IHHHHHHHHHHHHHH", 0x10000, count, 4 * 30, 30, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0),
        "name": names,
        "post": struct.pack(">IIhhIIIII", 0x30000, 0, -DOT, DOT, 0, 0, 0, 0, 0),
    }
    power = 8
    head = struct.pack(">IHHHH", 0x10000, len(tables), power * 16, 3, (len(tables) - power) * 16)
    at = 12 + 16 * len(tables)
    body = b""
    for tag, data in sorted(tables.items()):
        padded = data + b"\0" * (-len(data) % 4)
        check = sum(struct.unpack(">%dI" % (len(padded) // 4), padded)) & 0xFFFFFFFF
        head += tag.encode() + struct.pack(">III", check, at + len(body), len(data))
        body += padded
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "wb") as f:
        f.write(head + body)
    print("font: %d characters, %d bytes" % (len(chars), len(head + body)))


for char, rows in glyphs().items():
    assert 7 <= len(rows) <= 9 and len({len(r) for r in rows}) == 1, "check the drawing of %r: %s" % (char, rows)
if __name__ == "__main__":  # other scripts borrow the letters for signs
    build(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "game", "font", "pixel.ttf"))
