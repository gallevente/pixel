"""The Harbour, district 3, modelled on the Szabadkikoto in Csepel, Budapest: quay, cranes, barges, the mole with the
granary of 1928, and far away on the other side of the Danube road 6, the railway and the hills of Buda.
Run: blender --background --factory-startup --python art/build_harbour.py
The road runs along X, the camera looks towards +Y, so fronts face -Y. Roads, lamps and pallets come from build_industrial.py.

Looked at: photos of the granary (industrialheritagehungary.com, 95.8 x 36.3 x 43.6 m, tower 52.5 m) and of the whole harbour
by night from its roof (welovebudapest.com, "gigaepitmenyek titkai"). Things far away are smaller than life, so they fit
under the top of the screen: the mole about half, the granary 0.30, Buda half."""
import math
import os
import random
import sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit
from kit import Batch, mat
from scenery import blob, ground, lettering, tall_grass

kit.reset()
random.seed(6)
slab = [mat("slab_a", (134, 132, 126), 0.95), mat("slab_b", (122, 120, 116), 0.95), mat("slab_c", (144, 140, 132), 0.95)]
lot, patch = mat("asphalt_lot", (76, 76, 82), 0.95), mat("asphalt_patch", (44, 46, 54), 0.95)
cobble = mat("cobble", (112, 106, 102), 0.9)
curb, tar = mat("curb", (126, 124, 122), 0.95), mat("tar", (52, 52, 56), 0.9)
weed, grass2 = mat("weed", (116, 120, 70), 1.0), mat("grass_light", (100, 104, 66), 1.0)
wall, seam = mat("wall_grey", (138, 136, 134), 0.95), mat("seam", (86, 84, 88), 1.0)
metal, dark = mat("metal", (88, 94, 100), 0.6, 0.2), mat("black", (28, 28, 34), 0.9)
rail, rust, rust2 = mat("rail", (150, 138, 128), 0.4, 0.5), mat("rust", (126, 72, 44), 1.0), mat("rust_dark", (88, 54, 40), 1.0)
wood = mat("wood_pallet", (148, 112, 76), 0.95)
white, red = mat("white", (220, 218, 210), 0.8), mat("red", (186, 50, 46), 0.8)
yellow, orange = mat("yellow", (226, 164, 34), 0.8), mat("crane_red", (206, 66, 36), 0.8)
pale = mat("crane_pale", (150, 190, 200), 0.8)                       # the legs of the yellow cranes
deep = mat("crane_blue", (46, 82, 158), 0.8)
boxes = [mat("gdoor_c_grey", (168, 170, 168), 0.8), mat("gdoor_c_red", (150, 44, 46), 0.8), mat("gdoor_c_blue", (44, 84, 146), 0.8), mat("gdoor_c_sand", (196, 156, 84), 0.85),
         mat("gdoor_c_teal", (74, 122, 130), 0.8), mat("gdoor_c_green", (48, 112, 82), 0.8), mat("gdoor_c_rust", (142, 74, 50), 0.85)]
hull, deck = mat("gdoor_hull", (112, 40, 44), 0.85), mat("deck", (138, 62, 62), 0.9)
moss, stone = mat("gravel_moss", (84, 98, 58), 1.0), mat("cobble_wall", (116, 112, 102), 1.0)
lit, cold = mat("window_lit", (255, 204, 120), 0.5, glow=1.1), mat("window_tube", (196, 226, 214), 0.5, glow=0.95)
window = mat("window", (40, 50, 68), 0.12)
lamp, flood = mat("lamp_glow", (255, 176, 80), 0.5, glow=4.0), mat("flood_glow", (206, 232, 255), 0.5, glow=6.0)
beacon, strip = mat("beacon", (255, 46, 36), 0.5, glow=4.0), mat("strip_blue", (40, 70, 255), 0.5, glow=3.0)
green_light = mat("light_green", (60, 255, 120), 0.5, glow=3.0)
ink, paper = mat("sign_ink", (30, 32, 42), 0.9), mat("sign_white", (250, 246, 232), 0.5, glow=1.0)
glow_yellow = mat("sign_yellow", (244, 200, 60), 0.5, glow=1.0)
scrap = [rust, rust2, metal, boxes[0], boxes[1], boxes[4], dark, mat("scrap_light", (168, 164, 158), 0.8), mat("scrap_brown", (104, 74, 54), 1.0)]
WATER = -1.5


def rect(b, x0, x1, z0, z1, y, m):
    b.quad([(x0, y, z0), (x1, y, z0), (x1, y, z1), (x0, y, z1)], m)


def magyar(b, text, x, y, z, dot, m, centre=True):
    """The game's font has no accents, so the ones Hungarian needs are put on top by hand."""
    plain = {"Ö": "O", "Ő": "O", "Á": "A", "É": "E", "Ú": "U"}
    flat = "".join(plain.get(c, c) for c in text)
    from scenery import LETTERS
    if centre:
        x -= (sum(len(LETTERS[c][0]) + 1 for c in flat) - 1) * dot / 2
    lettering(b, flat, x, y, z, dot, m, False)
    for c, f in zip(text, flat):
        marks = {"Ö": ((1, 0), (3, 0)), "Ő": ((1, 0), (1.6, 1), (3, 0), (3.6, 1)), "Á": ((2, 0), (2.7, 1)), "É": ((2, 0), (2.7, 1)), "Ú": ((2, 0), (2.7, 1))}
        for mx, mz in marks.get(c, ()):
            rect(b, x + mx * dot, x + (mx + 1) * dot, z + (8 + mz) * dot, z + (9 + mz) * dot, y, m)
        x += (len(LETTERS[f][0]) + 1) * dot


def truss(b, a, c, size, m, step=2.0, r=0.05):
    """A lattice beam between two points: four rails and zigzags on the sides you can see."""
    from mathutils import Vector
    a, c = Vector(a), Vector(c)
    along = (c - a).normalized()
    side = Vector((0, 1, 0)) if abs(along.y) < 0.9 else Vector((1, 0, 0))
    up = along.cross(side).normalized()
    side = up.cross(along).normalized()
    corners = [side * sx * size / 2 + up * sz * size / 2 for sx, sz in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    for o in corners:
        b.cyl(tuple(a + o), tuple(c + o), r, r, m, 4, False)
    n = max(int((c - a).length / step), 2)
    for i in range(n):
        p, q = a + (c - a) * (i / n), a + (c - a) * ((i + 1) / n)
        for k in range(4):
            o, o2 = corners[k], corners[(k + 1) % 4]
            b.cyl(tuple(p + (o if i % 2 else o2)), tuple(q + (o2 if i % 2 else o)), r * 0.7, r * 0.7, m, 3, False)


def heap(b, x, y, z, w, d, h, count, top=None):
    """Scrap: a lumpy hill with a lot of things sticking out."""
    rings, n = 5, 14
    o = len(b.v)
    for i in range(rings + 1):
        t = i / rings
        for k in range(n):
            a, r = math.tau * k / n, (1 - t ** 1.5) * random.uniform(0.88, 1.1)
            b.v.append((x + math.cos(a) * w / 2 * r, y + math.sin(a) * d / 2 * r, z + h * t * random.uniform(0.9, 1.05)))
    s = b._slot(rust2)
    for i in range(rings):
        for k in range(n):
            j = (k + 1) % n
            b.f.append(((o + i * n + k, o + i * n + j, o + (i + 1) * n + j, o + (i + 1) * n + k), s))
    for _ in range(count):
        t, a = random.random() ** 1.3, random.uniform(math.pi, math.tau)   # on the side that faces the road
        r = 1 - t ** 1.5
        p = (x + math.cos(a) * w / 2 * r, y + math.sin(a) * d / 2 * r, z + h * t)
        m = random.choice(scrap)
        if random.random() < 0.45:
            q = [p[i] + random.uniform(-0.8, 0.8) * (1, 0.5, 0.7)[i] for i in range(3)]
            b.cyl(p, tuple(q), 0.05, 0.05, m, 4)
        else:
            b.box(p, (random.uniform(0.3, 1.0), random.uniform(0.2, 0.6), random.uniform(0.12, 0.5)), m, random.uniform(0.6, 1.0))


def container(b, x, y, z, m, name=None, ink_=white, long=6.06, s=1.0):
    b.box((x, y + 1.22 * s, z + 1.3 * s), (long * s, 2.44 * s, 2.58 * s), m)
    for e in (-1, 1):
        b.box((x + e * (long / 2 - 0.05) * s, y - 0.01, z + 1.3 * s), (0.14 * s, 0.06, 2.58 * s), seam)
    for zz in (0.07, 2.51):
        b.box((x, y - 0.01, z + zz * s), (long * s, 0.06, 0.14 * s), seam)
    if name:
        lettering(b, name, x, y - 0.05, z + 0.95 * s, min((long - 1) * s / (len(name) * 5.6), 0.15 * s), ink_)


# --- The quay, 40 m at a time ----------------------------------------------------
SEG, EDGE = 40.0, 14.0
b = Batch()
for s in (-1, 1):
    for i in range(20):
        b.box((i * 2 + 1, s * 4.34, 0.07), (1.96, 0.26, 0.16), curb)
    for i in range(16):
        x = i * 2.5
        ground(b, x, x + 2.5, *sorted((s * 4.47, s * 6.70)), 0.10, random.choice(slab))
        ground(b, x - 0.015, x + 0.015, *sorted((s * 4.47, s * 6.70)), 0.104, tar)
    b.box((SEG / 2, s * 6.74, 0.05), (SEG, 0.10, 0.12), curb)
    for _ in range(26):
        tall_grass(b, random.uniform(0, 40), s * random.choice([6.84, 4.52]), weed, 5, 0.15)
ground(b, 0, SEG, 6.8, EDGE - 0.6, 0.04, cobble)                      # old setts between the rails of the cranes
for y in (7.7, 12.9):
    b.box((SEG / 2, y, 0.06), (SEG, 0.09, 0.08), rail)
    for e in (-0.16, 0.16):
        b.box((SEG / 2, y + e, 0.045), (SEG, 0.06, 0.03), dark)
for x, w in ((4, 5.0), (17, 3.2), (29, 6.4)):                         # repaired a few times, never finished
    ground(b, x, x + w, 8.7, 11.2, 0.046, lot)
    ground(b, x + 0.5, x + w - 0.6, 9.2, 10.1, 0.050, patch)
for _ in range(70):
    tall_grass(b, random.uniform(0, 40), random.choice([random.uniform(6.9, 8.4), random.uniform(12.2, 13.3)]), random.choice([weed, grass2]), 4, 0.17)
for i in range(20):                                                   # granite along the water, yellow so nobody drives in
    b.box((i * 2 + 1, EDGE - 0.3, 0.06), (1.96, 0.62, 0.26), yellow if i % 5 in (0, 1) else curb)
for i in range(5):
    x = 4 + i * 8
    b.cyl((x, EDGE - 0.35, 0.18), (x, EDGE - 0.35, 0.52), 0.15, 0.13, dark, 8)
    b.cyl((x, EDGE - 0.35, 0.52), (x, EDGE - 0.35, 0.64), 0.23, 0.20, dark, 8)
b.quad([(0, EDGE, 0), (SEG, EDGE, 0), (SEG, EDGE, -3), (0, EDGE, -3)], stone)
for i in range(16):                                                   # near side
    for k in range(6):
        ground(b, i * 2.5, i * 2.5 + 2.5, -9.3 - k * 2.5, -6.8 - k * 2.5, 0.04, random.choice(slab))
for _ in range(60):
    tall_grass(b, random.uniform(0, 40), -6.8 - random.choice([0.05, 2.5, 5.0]), weed, 5, 0.2)
b.build("quay")

# --- What stands on the quay -------------------------------------------------------
b = Batch()  # the Ganz crane: yellow, on pale blue legs, with an orange jib
for sx in (-1, 1):
    for y in (7.7, 12.9):
        b.box((sx * 3.9, y, 0.42), (1.9, 0.46, 0.5), yellow, 0.9)
        for e in (-0.55, 0.55):
            b.cyl((sx * 3.9 + e, y - 0.16, 0.26), (sx * 3.9 + e, y + 0.16, 0.26), 0.24, 0.24, dark, 10)
        b.box((sx * 3.9, y, 0.95), (0.5, 0.5, 0.7), yellow)
        b.cyl((sx * 3.8, y, 1.2), (sx * 1.5, 10.3 + (y - 10.3) * 0.45, 5.6), 0.20, 0.20, pale, 6)
    b.cyl((sx * 3.5, 7.7, 1.9), (sx * 3.5, 12.9, 1.9), 0.13, 0.13, pale, 6)
    b.cyl((sx * 3.4, 7.8, 2.1), (sx * 2.0, 11.6, 5.0), 0.08, 0.08, pale, 5)
for y in (7.75, 12.85):
    b.cyl((-3.4, y, 2.05), (3.4, y, 2.05), 0.13, 0.13, pale, 6)
    b.cyl((-3.4, y, 2.05), (1.4, 10.3 + (y - 10.3) * 0.5, 5.3), 0.07, 0.07, pale, 5)
    b.cyl((3.4, y, 2.05), (-1.4, 10.3 + (y - 10.3) * 0.5, 5.3), 0.07, 0.07, pale, 5)
b.cyl((0, 10.3, 5.5), (0, 10.3, 5.8), 2.3, 2.3, pale, 16)
b.cyl((0, 10.3, 3.0), (0, 10.3, 6.3), 0.75, 1.1, yellow, 12)            # the king pin hangs down between the legs
b.cyl((0.9, 9.3, 2.9), (0.9, 9.3, 3.5), 0.55, 0.55, dark, 12)           # cable drum
for k in range(12):
    b.box((-3.95, 7.40, 1.0 + k * 0.36), (0.40, 0.04, 0.04), white)
b.box((0, 10.3, 7.4), (4.2, 3.4, 2.4), yellow)
b.box((-1.2, 8.3, 7.3), (1.5, 1.0, 1.7), orange)
rect(b, -1.85, -0.55, 6.8, 7.9, 7.78, cold)
truss(b, (1.2, 10.3, 8.6), (9.5, 12.5, 24.0), 1.1, orange)
for x in (6.0, 6.25):
    b.cyl((x, 12.2, 18.0), (x, 12.2, 2.9), 0.025, 0.025, dark, 3, False)
for a in range(6):                                                    # the claw
    t = math.tau * a / 6
    b.cyl((6.12 + math.cos(t) * 0.25, 12.2 + math.sin(t) * 0.25, 2.8), (6.12 + math.cos(t) * 0.75, 12.2 + math.sin(t) * 0.75, 2.0), 0.10, 0.14, rust2, 5)
    b.cyl((6.12 + math.cos(t) * 0.75, 12.2 + math.sin(t) * 0.75, 2.0), (6.12 + math.cos(t) * 0.15, 12.2 + math.sin(t) * 0.15, 1.35), 0.14, 0.03, rust, 5)
b.box((0, 8.2, 5.62), (0.9, 0.2, 0.2), dark)
b.box((0, 8.1, 5.50), (0.8, 0.12, 0.12), flood)
b.build("portal_crane")

names = [["MAERSKY", "COZCO"], ["CMA OMG", "SEA LATER"], ["P AND NO", "TOYAMA"], ["HANJOY", "HAMBURGER SUD"], ["NOT EMPTY", "EMPTY"]]
for n, plan in enumerate((((-6.5, 2, 0), (0.0, 1, 3), (6.5, 3, 2)), ((-6.5, 1, 4), (0.0, 3, 1), (6.5, 2, 0)), ((-3.2, 2, 5), (3.4, 1, 3)))):
    b = Batch()
    for i, (x, high, c) in enumerate(plan):
        for k in range(high):
            label = names[(n * 2 + i) % 5][k % 2] if k < 2 and (i + k + n) % 3 != 1 else None
            m = boxes[(c + k * 3) % 7]
            container(b, x + random.uniform(-0.1, 0.1), 8.4 + random.uniform(-0.08, 0.08), 0.04 + k * 2.62, m, label, white if m not in (boxes[0], boxes[3]) else ink)
        container(b, x, 10.95, 0.04, boxes[(c + 2) % 7])
    b.build("stack_%d" % n)

for n, (w, h) in enumerate(((15.0, 3.6), (10.0, 2.6))):
    b = Batch()
    heap(b, 0, 10.4, 0, w, 4.6, h, int(w * 16))
    heap(b, w * 0.42, 10.0, 0, w * 0.5, 4.0, h * 0.6, int(w * 7))
    b.build("scrap_%d" % n)

b = Batch()  # the warehouse in the basin: brick, with canopies and a roof full of skylights
brick, brick2 = mat("brick_harbour", (150, 100, 70), 0.95), mat("brick_dark", (104, 66, 58), 0.95)
roof = mat("roof_sheet", (92, 96, 104), 0.9)
W = 26.0
b.box((0, 10.8, 1.9), (W, 4.8, 3.8), brick)
b.box((0, 10.8, 0.35), (W + 0.1, 4.9, 0.7), brick2)
b.box((0, 10.8, 3.88), (W + 0.5, 5.3, 0.18), seam)
for i in range(4):
    x = -W / 2 + (i + 0.5) * W / 4
    b.quad([(x - 3.1, 8.15, 3.97), (x + 3.1, 8.15, 3.97), (x + 3.1, 10.8, 5.6), (x - 3.1, 10.8, 5.6)], roof)
    rect(b, x - 2.6, x + 2.6, 4.45, 5.15, 8.85, cold if i % 2 else window)
    for e in (-1.95, 0.0, 1.95):
        m = random.choice([lit, window, window, lit])
        rect(b, x + e - 0.62, x + e + 0.62, 2.35, 3.25, 8.36, m)
        b.box((x + e, 8.33, 2.28), (1.45, 0.12, 0.08), seam)
        b.box((x + e, 8.34, 2.8), (0.05, 0.05, 0.9), seam)
    b.box((x, 7.95, 2.02), (3.0, 0.95, 0.10), rust)
    rect(b, x - 1.2, x + 1.2, 0.06, 1.9, 8.34, boxes[4])
    b.cyl((x + 1.7, 8.1, 2.15), (x + 1.7, 8.0, 2.10), 0.10, 0.14, lamp, 6)
b.build("shed")

b = Batch()  # red reach stacker, the biggest toy on the quay
b.box((0, 10.0, 1.0), (4.6, 1.9, 0.9), red, 0.94)
b.box((1.7, 10.0, 1.55), (1.5, 1.8, 0.7), red, 0.9)
b.box((0.1, 10.0, 2.05), (1.2, 1.3, 1.3), dark)
rect(b, -0.45, 0.65, 1.7, 2.6, 9.33, cold)
for x, r in ((-1.6, 0.72), (1.6, 0.62)):
    for y in (9.0, 11.0):
        b.cyl((x, y - 0.28, r), (x, y + 0.28, r), r, r, dark, 14)
        b.cyl((x, y - 0.30, r), (x, y - 0.27, r), r * 0.5, r * 0.5, white, 10)
b.cyl((1.8, 10.0, 2.2), (-3.6, 10.0, 4.6), 0.30, 0.24, dark, 8)
b.cyl((-0.3, 10.0, 1.6), (-1.2, 10.0, 3.3), 0.12, 0.12, metal, 6)
b.box((-3.7, 10.0, 4.2), (0.5, 4.2, 0.3), red)
b.box((1.75, 9.05, 1.62), (0.9, 0.02, 0.5), white)
lettering(b, "3", 1.75, 9.02, 1.45, 0.05, ink)
b.build("stacker")

b = Batch()  # a trailer stand at the start: fried dough, and the best light on the quay
b.box((0, 9.2, 1.55), (4.6, 2.1, 2.1), white)
b.box((0, 9.2, 0.45), (4.4, 2.0, 0.14), dark)
for x in (-0.5, 0.5):
    b.cyl((x, 8.12, 0.34), (x, 8.3, 0.34), 0.32, 0.32, dark, 12)
for k in range(9):
    b.box((-2.04 + k * 0.51, 7.75, 2.62), (0.51, 0.95, 0.06), red if k % 2 else white)
rect(b, -1.9, 1.1, 1.35, 2.35, 8.13, lit)
b.box((-0.4, 7.95, 1.30), (3.2, 0.42, 0.07), wood)
for k, m in enumerate((red, white, white, yellow)):
    b.cyl((-1.7 + k * 0.34, 7.9, 1.34), (-1.7 + k * 0.34, 7.9, 1.52), 0.05, 0.05, m, 6)
rect(b, 1.25, 2.2, 1.0, 2.4, 8.13, ink)
for k, line in enumerate(("SOUP 3", "FISH 4", "WHY 9")):
    lettering(b, line, 1.31, 8.11, 2.1 - k * 0.36, 0.025, white, False)
b.box((0, 8.2, 3.05), (3.6, 0.12, 0.74), ink)
magyar(b, "LÁNGOS", 0, 8.12, 2.75, 0.068, glow_yellow)
for k in range(10):
    b.cyl((-2.3 + k * 0.51, 7.30, 2.52), (-2.3 + k * 0.51, 7.30, 2.60), 0.045, 0.03, lamp, 6)
b.build("langos")

b = Batch()  # the old name over the gate
for x in (-3.8, 3.8):
    b.box((x, 7.2, 1.9), (0.34, 0.34, 3.8), wall)
    b.box((x, 7.2, 0.25), (0.7, 0.7, 0.5), wall)
b.box((0, 7.2, 3.35), (7.8, 0.16, 1.15), white)
b.box((0, 7.2, 2.74), (8.0, 0.22, 0.10), rust)
magyar(b, "SZABADKIKÖTŐ", 0, 7.10, 2.98, 0.092, mat("sign_blue", (34, 62, 120), 0.8))
for x in (-2.6, 0, 2.6):
    b.box((x, 6.85, 4.05), (0.10, 0.6, 0.05), metal)
    b.box((x, 6.60, 4.00), (0.40, 0.14, 0.07), lamp)
b.build("gate_sign")

b = Batch()  # two keys on a crate
b.box((0, 0, 0.36), (0.95, 0.62, 0.72), wood)
for s in (-1, 1):
    b.box((s * 0.40, -0.32, 0.36), (0.09, 0.03, 0.72), seam)
b.box((0, -0.32, 0.64), (0.95, 0.03, 0.08), seam)
b.box((0, -0.32, 0.08), (0.95, 0.03, 0.08), seam)
for s, m in ((-1, yellow), (1, red)):
    b.box((s * 0.20, -0.10, 0.735), (0.11, 0.16, 0.03), dark)
    b.box((s * 0.20 + 0.10, -0.08, 0.735), (0.13, 0.03, 0.02), metal)
    b.cyl((s * 0.20 - 0.10, -0.14, 0.735), (s * 0.20 - 0.10, -0.14, 0.76), 0.05, 0.05, m, 8)
b.cyl((0.0, 0.16, 0.72), (0.0, 0.16, 0.98), 0.07, 0.05, metal, 8)
b.cyl((0.0, 0.16, 0.80), (0.0, 0.16, 0.92), 0.085, 0.085, lamp, 8)
lettering(b, "KEYS", 0, -0.345, 0.28, 0.026, ink)
b.build("key_crate")

for name, back, lines in (("billboard_papers", paper, (("PAPERS", 0.082, 1.52), ("FOR ANYTHING.", 0.046, 1.00), ("ASK NOBODY.", 0.046, 0.58))),
                          ("billboard_ferry", glow_yellow, (("THE FERRY", 0.066, 1.58), ("IS LATE.", 0.066, 1.02), ("SO ARE YOU.", 0.044, 0.56)))):
    b = Batch()
    for x in (-1.9, 1.9):
        b.box((x, 0.15, 1.1), (0.14, 0.14, 2.2), rust)
    b.box((0, 0.05, 1.9), (4.9, 0.14, 2.5), ink)
    rect(b, -2.35, 2.35, 0.75, 3.05, -0.03, back)
    for text, dot, z in lines:
        lettering(b, text, 0, -0.04, z + 0.65, dot, ink)
    for x in (-1.5, 1.5):
        b.box((x, -0.45, 3.30), (0.10, 0.9, 0.05), metal)
        b.box((x, -0.85, 3.26), (0.34, 0.12, 0.06), lamp)
    b.build(name)


# --- Ships ---------------------------------------------------------------------------
def boat(b, long, wide, top, m, rim):
    """A river barge: flat, square at the back, blunt at the front. Centre of the deck is x 0, y 0, waterline z 0."""
    ring = lambda z, k, bow: [(-long / 2, -wide / 2 * k, z), (long / 2 - 4.5, -wide / 2 * k, z), (long / 2 - 1.0 + bow, -wide * 0.22 * k, z), (long / 2 - 1.0 + bow, wide * 0.22 * k, z), (long / 2 - 4.5, wide / 2 * k, z), (-long / 2, wide / 2 * k, z)]
    o, s = len(b.v), b._slot(m)
    for z, k, bow in ((-0.5, 0.92, 0.0), (top, 1.0, 1.0)):
        b.v += ring(z, k, bow)
    for k in range(6):
        j = (k + 1) % 6
        b.f.append(((o + k, o + j, o + 6 + j, o + 6 + k), s))
    b.f.append((tuple(range(o + 6, o + 12)), b._slot(rim)))
    for x in (-long / 2 + 1.5, long / 2 - 5.5):
        for y in (-wide * 0.36, wide * 0.36):
            b.cyl((x, y, top), (x, y, top + 0.35), 0.13, 0.15, dark, 6)


b = Batch()  # full of scrap, on its way to become something else
boat(b, 36, 7.0, 1.25, hull, deck)
b.box((-1.5, 0, 1.45), (28, 5.8, 0.5), hull)
for k in range(4):
    heap(b, -11 + k * 6.4, 0, 1.5, 8.6, 5.2, random.uniform(1.4, 2.4), 90)
lettering(b, "CSEPEL 1104", -12.5, -3.56, 0.45, 0.07, white)
b.build("barge_scrap")

b = Batch()  # grain, under white covers, with blue light along the side because the skipper likes it
boat(b, 40, 6.6, 1.1, deep, deck)
for i in range(13):
    x = -15.5 + i * 2.2
    pts = [(math.cos(math.pi * k / 6) * 2.7, 1.1 + math.sin(math.pi * k / 6) * 1.25) for k in range(7)]
    for (y0, z0), (y1, z1) in zip(pts, pts[1:]):
        b.quad([(x, y0, z0), (x + 2.1, y0, z0), (x + 2.1, y1, z1), (x, y1, z1)], boxes[0])
    b.box((x + 2.15, 0, 1.6), (0.10, 5.5, 1.1), seam)
rect(b, -19.5, 15.0, 0.92, 1.02, -3.36, strip)
b.box((-18.4, 0, 2.0), (2.6, 4.6, 1.9), white)
rect(b, -19.4, -17.4, 2.2, 2.75, -2.33, lit)
b.build("barge_grain")

b = Batch()  # a pusher on the move, with its lights on
boat(b, 24, 6.0, 1.3, dark, deck)
b.box((-5.0, 0, 2.3), (9.0, 4.4, 2.0), white)
b.box((-3.2, 0, 4.2), (4.0, 3.6, 1.9), white)
b.box((-3.2, 0, 5.2), (4.6, 4.2, 0.16), red)
rect(b, -5.0, -1.4, 4.0, 4.85, -1.83, lit)
for k in range(5):
    rect(b, -8.9 + k * 1.6, -8.1 + k * 1.6, 2.2, 2.8, -2.23, lit if k % 2 else window)
b.cyl((-8.4, 0, 3.3), (-8.4, 0, 5.0), 0.45, 0.40, red, 10)
b.cyl((-2.6, 0, 5.2), (-2.6, 0, 8.0), 0.06, 0.04, white, 5)
b.box((-2.6, 0, 7.9), (0.35, 0.35, 0.35), paper)
b.box((10.8, -1.8, 1.8), (0.4, 0.4, 0.4), beacon)
b.box((3.5, 0, 1.6), (8.0, 4.6, 0.5), rust)
b.build("pusher")


# --- The mole: what lies on the other side of the basin, about half as big as life -----
def bank(b, long, deep_, top):
    """Land with a stone slope down to the water, green at the bottom. Its edge is at y 0."""
    run = top - WATER
    ends = long / 2 + run
    for z0, z1, m in ((WATER - 0.6, WATER + 0.45, moss), (WATER + 0.45, WATER + 1.1, moss), (WATER + 1.1, top, stone)):
        y0, y1 = (z0 - top) * 1.1, (z1 - top) * 1.1
        e0, e1 = long / 2 + (top - z0), long / 2 + (top - z1)
        b.quad([(-e0, y0, z0), (e0, y0, z0), (e1, y1, z1), (-e1, y1, z1)], m)
        for s in (-1, 1):
            b.quad([(s * e0, y0, z0), (s * e0, deep_, z0), (s * e1, deep_, z1), (s * e1, y1, z1)], m)
    ground(b, -long / 2, long / 2, 0, deep_, top, lot)
    b.box((0, 0.2, top + 0.06), (long, 0.4, 0.14), curb)
    for _ in range(int(long * 1.2)):                                  # rubble at the foot
        x, r = random.uniform(-ends, ends), random.uniform(0.15, 0.4)
        b.box((x, (WATER - top) * 1.1 - 0.1, WATER + 0.05), (r * 2, r, r), random.choice([wall, stone]), 0.7)
    for k in range(int(long / 11)):                                   # steps down to the boats
        x = -long / 2 + 6 + k * 11
        for i in range(7):
            b.box((x, -0.3 - i * 0.36, top - 0.2 - i * 0.33), (0.9, 0.36, 0.14), wall)


def far_crane(b, x, y, z, legs, house, jib, s=0.55, turn=1, reach=13.0):
    P = lambda px, py, pz: (x + px * s * turn, y + py * s, z + pz * s)
    for sx in (-1, 1):
        for sy in (-1, 1):
            b.cyl(P(sx * 4.2, sy * 3.5, 0), P(sx * 1.6, sy * 1.6, 8), 0.20 * s * 1.4, 0.16 * s * 1.4, legs, 5)
        b.cyl(P(sx * 3.6, -3.1, 2.0), P(-sx * 1.9, -1.8, 7.0), 0.09, 0.09, legs, 4)
    b.cyl(P(-3.7, -3.1, 1.8), P(3.7, -3.1, 1.8), 0.10, 0.10, legs, 4)
    b.box(P(0, 0, 8.2), (4.4 * s, 4.4 * s, 0.5 * s), legs)
    b.cyl(P(0, 0, 3.5), P(0, 0, 8.4), 0.9 * s, 1.2 * s, house, 8)
    b.box(P(-0.6, 0, 10.2), (5.4 * s, 3.6 * s, 3.2 * s), house)
    b.box(P(1.4, -2.2, 10.0), (1.8 * s, 1.2 * s, 2.0 * s), jib)
    a, c = P(0.8, -2.85, 9.4), P(2.0, -2.85, 10.8)
    rect(b, min(a[0], c[0]), max(a[0], c[0]), a[2], c[2], a[1], cold)
    truss(b, P(1.0, 0, 11.8), P(reach, 0, 30.0), 1.3 * s, jib, 1.4, 0.07)
    b.cyl(P(-2.5, 0, 11.5), P(0.5, 0, 17.5), 0.12, 0.10, jib, 5)
    b.cyl(P(0.5, 0, 17.5), P(reach * 0.75, 0, 25.0), 0.04, 0.04, dark, 3, False)


def mast(b, x, y, z, h):
    truss(b, (x, y, z), (x, y, z + h), 0.5, metal, 0.9, 0.04)
    b.box((x, y - 0.1, z + h + 0.15), (1.5, 0.25, 0.45), flood)


b = Batch()  # mole 1: scrap, and the cranes that eat it
bank(b, 62, 16, 1.0)
for x, w, h in ((-22, 11, 3.4), (-7, 15, 4.6), (13, 10, 3.0), (25, 8, 2.4)):
    heap(b, x, 6.5, 1.0, w, 6, h, int(w * 14))
far_crane(b, -14, 2.6, 1.0, pale, yellow, orange)
far_crane(b, 5, 2.6, 1.0, deep, deep, red, turn=-1)
far_crane(b, 20, 2.6, 1.0, pale, yellow, orange, reach=9.0)
mast(b, -27, 10, 1.0, 9.5)
mast(b, 12, 12, 1.0, 9.5)
for x, m in ((-29, boxes[4]), (-25.6, boxes[6])):
    container(b, x, 1.4, 1.0, m, None, s=0.55)
b.build("mole_scrap")

b = Batch()  # mole 2: containers under a yellow gantry
bank(b, 66, 16, 1.0)
for x in range(9):
    for k in range(random.choice([2, 3, 4, 4])):
        container(b, -24 + x * 3.5, 4.0 + random.uniform(-0.05, 0.05), 1.0 + k * 1.44, random.choice(boxes), None, s=0.55)
for x in range(5):
    for k in range(random.choice([1, 2, 3])):
        container(b, 12 + x * 3.6, 7.5, 1.0 + k * 1.44, random.choice(boxes), None, s=0.55)
for gx in (-13, 8):
    for sx in (-1, 1):
        b.cyl((gx + sx * 1.9, 2.0, 1.0), (gx + sx * 0.5, 2.0, 8.2), 0.20, 0.16, yellow, 5)
        b.cyl((gx + sx * 1.9, 11.0, 1.0), (gx + sx * 0.5, 11.0, 8.2), 0.20, 0.16, yellow, 5)
    b.cyl((gx - 1.9, 2.0, 1.2), (gx + 1.9, 2.0, 1.2), 0.14, 0.14, yellow, 5)
for y in (2.0, 11.0):
    truss(b, (-22, y, 9.0), (17, y, 9.0), 1.5, yellow, 1.6, 0.08)
b.box((-2, 2.0, 7.7), (1.6, 1.4, 1.3), white)
rect(b, -2.7, -1.3, 7.4, 8.1, 1.28, lit)
mast(b, 30, 11, 1.0, 9.5)
mast(b, -30, 11, 1.0, 9.5)
b.box((24, 9, 2.6), (9, 5, 3.2), deep)                                # the blue hall
b.quad([(19.2, 6.2, 4.2), (28.8, 6.2, 4.2), (28.8, 9, 5.6), (19.2, 9, 5.6)], deep)
b.build("mole_boxes")

S = 0.30  # the granary is a monster: 0.30 of its real size still fills the picture
b = Batch()
bank(b, 44, 20, 1.2)
conc, conc2 = mat("wall_granary", (150, 142, 122), 0.95), mat("wall_granary_dark", (122, 116, 100), 0.95)
grey_roof = mat("roof_granary", (116, 118, 120), 0.9)
L, D, Z0 = 95.8 * S, 36.3 * S, 1.2
X0, X1, Y0 = -L / 2, L / 2, 4.0
EAVE = 27.0 * S
b.box((0, Y0 + D / 2, Z0 + EAVE / 2), (L, D, EAVE), conc)
b.box((0, Y0 + D / 2, Z0 + 1.0), (L + 0.12, D + 0.12, 2.0), conc2)
b.box((0, Y0 + D / 2, Z0 + EAVE), (L + 0.5, D + 0.5, 0.22), conc2)
silo = X0 + L * 0.31                                                  # silos left of the tower, 11 floors of windows right of it
for i in range(9):
    x = X0 + 0.5 + i * (silo - X0 - 0.7) / 8
    b.box((x, Y0 - 0.06, Z0 + EAVE / 2), (0.16, 0.12, EAVE), conc2)
columns = 23
for i in range(columns):
    x = silo + 1.0 + i * (X1 - silo - 1.6) / (columns - 1)
    for k in range(9):
        m = lit if random.random() < 0.07 else window
        rect(b, x - 0.16, x + 0.16, Z0 + 1.0 + k * 0.77, Z0 + 1.32 + k * 0.77, Y0 - 0.03, m)
    if i % 3 == 0:
        b.box((x + 0.42, Y0 - 0.05, Z0 + EAVE / 2), (0.12, 0.10, EAVE), conc2)
for step, (z0, z1, back) in enumerate(((27.0, 31.0, 2.4), (31.0, 34.6, 5.0))):  # two steps with a strip of small windows each
    za, zb, off = Z0 + z0 * S, Z0 + z1 * S, back * S
    b.box((0, Y0 + D / 2, (za + zb) / 2), (L - off * 2, D - off * 2, zb - za), conc)
    b.quad([(X0 + off - 0.2, Y0 + off - 0.9, za + 0.15), (X1 - off + 0.2, Y0 + off - 0.9, za + 0.15), (X1 - off, Y0 + off, za + 0.62), (X0 + off, Y0 + off, za + 0.62)], grey_roof)
    b.box((0, Y0 + D / 2, zb), (L - off * 2 + 0.4, D - off * 2 + 0.4, 0.14), conc2)
    for i in range(34):
        x = X0 + off + 0.6 + i * (L - off * 2 - 1.2) / 33
        rect(b, x - 0.14, x + 0.14, zb - 0.42, zb - 0.16, Y0 + off - 0.03, lit if random.random() < 0.1 else window)
za, zb = Z0 + 34.6 * S, Z0 + 43.6 * S                                 # the sheet roof with its little triangular dormers
ya, yr = Y0 + 1.5, Y0 + D / 2
b.quad([(X0 + 1.4, ya, za), (X1 - 1.4, ya, za), (X1 - 3.0, yr, zb), (X0 + 3.0, yr, zb)], grey_roof)
for s, x0, x1 in ((-1, X0 + 1.4, X0 + 3.0), (1, X1 - 1.4, X1 - 3.0)):
    b.quad([(x0, ya, za), (x1, yr, zb), (x1, yr + 0.01, zb), (x0, Y0 + D - 1.5, za)], grey_roof)
for i in range(11):
    x = X0 + 3.6 + i * (L - 7.2) / 10
    if abs(x - silo) > 2.0:
        b.quad([(x - 0.42, ya + 1.2, za + 0.85), (x + 0.42, ya + 1.2, za + 0.85), (x, ya + 1.2, za + 1.18)], conc)
faded = mat("roof_letters", (148, 92, 96), 0.95)
slope = (zb - za) / (yr - ya)
for k, c in enumerate("MAHORT"):                                      # huge, red and nearly gone
    x, dot = silo + 4.0 + k * 2.9, 0.20
    from scenery import LETTERS
    for r, row in enumerate(LETTERS[c]):
        for j, on in enumerate(row):
            if on == "#":
                d0, d1 = 0.7 + (6 - r) * dot * 1.5, 0.7 + (7 - r) * dot * 1.5
                b.quad([(x + j * dot * 1.4, ya + d0 - 0.05, za + d0 * slope + 0.03), (x + (j + 1) * dot * 1.4, ya + d0 - 0.05, za + d0 * slope + 0.03),
                        (x + (j + 1) * dot * 1.4, ya + d1 - 0.05, za + d1 * slope + 0.03), (x + j * dot * 1.4, ya + d1 - 0.05, za + d1 * slope + 0.03)], faded)
TW = 9.5 * S                                                          # the tower between silos and warehouse
b.box((silo, Y0 + 2.2, Z0 + 50.5 * S / 2), (TW, TW * 1.2, 50.5 * S), conc)
b.box((silo, Y0 + 0.35, Z0 + 36.0 * S / 2), (TW * 1.35, 0.9, 36.0 * S), conc)
b.quad([(silo - TW * 0.78, Y0 - 0.16, Z0 + 36.0 * S), (silo + TW * 0.78, Y0 - 0.16, Z0 + 36.0 * S), (silo, Y0 - 0.16, Z0 + 40.0 * S)], conc2)
b.quad([(silo - TW * 0.6, Y0 - 0.19, Z0 + 36.4 * S), (silo + TW * 0.6, Y0 - 0.19, Z0 + 36.4 * S), (silo, Y0 - 0.19, Z0 + 39.3 * S)], conc)
b.box((silo, Y0 + 2.2, Z0 + 50.6 * S), (TW + 0.5, TW * 1.2 + 0.5, 0.26), conc2)
b.box((silo, Y0 + 2.2, Z0 + 51.8 * S), (TW + 0.3, TW * 1.2 + 0.3, 0.30), conc)
front = Y0 + 2.2 - TW * 0.6
for e in (-0.75, 0.0, 0.75):
    for z in (41.5, 45.0, 47.8):
        rect(b, silo + e - 0.16, silo + e + 0.16, Z0 + z * S, Z0 + z * S + 0.42, front - 0.03, lit if (e, z) == (0.0, 45.0) else window)
    for k in range(8):
        rect(b, silo + e - 0.14, silo + e + 0.14, Z0 + 1.2 + k * 1.1, Z0 + 1.55 + k * 1.1, Y0 - 0.13, window)
for k in range(7):                                                    # aerials on top, as on every tall thing
    x = silo - 1.2 + k * 0.4
    b.cyl((x, Y0 + 2.2, Z0 + 52.0 * S), (x, Y0 + 2.2, Z0 + 52.0 * S + random.uniform(0.5, 1.5)), 0.04, 0.03, white, 4)
b.box((silo, Y0 + 2.2, Z0 + 52.0 * S + 1.7), (0.3, 0.3, 0.3), beacon)
mast(b, 19.5, 2.0, 1.2, 8.0)
for k in range(4):
    container(b, 17.0 + k * 1.6, 1.0, 1.2, boxes[(k * 2) % 7], None, s=0.28)
heap(b, -18.5, 2.6, 1.2, 5.5, 2.6, 1.5, 60)
b.build("granary")

b = Batch()  # Balti's hall at the end of the basin, open and bright inside
bank(b, 40, 14, 1.0)
b.box((0, 8, 4.2), (30, 9, 1.4), white)
b.box((0, 8, 5.0), (31, 9.6, 0.3), boxes[4])
b.box((0, 12, 2.4), (30, 0.6, 2.9), cold)
for k in range(9):
    b.box((-14.6 + k * 3.65, 3.7, 2.3), (0.22, 0.22, 2.7), seam)
for k in range(12):
    b.cyl((-12 + (k % 6) * 4.4, 6.5, 1.4 + (k // 6) * 0.75), (-9.4 + (k % 6) * 4.4, 6.5, 1.4 + (k // 6) * 0.75), 0.40, 0.40, random.choice([metal, rust, rust2]), 8)
lettering(b, "FERRO-WHO", 4.0, 3.46, 3.78, 0.115, deep)
b.build("mole_hall")


# --- Buda: road 6 along the river, the railway behind it, blocks of flats and hills full of lights, half as big as life -----
LONG = 260.0
far = [mat("buda_wall_a", (92, 96, 118), 1.0), mat("buda_wall_b", (78, 82, 106), 1.0), mat("buda_wall_c", (106, 104, 120), 1.0), mat("buda_wall_d", (116, 106, 108), 1.0)]
hill = [mat("buda_hill_a", (44, 54, 66), 1.0), mat("buda_hill_b", (36, 45, 60), 1.0), mat("buda_hill_c", (30, 38, 55), 1.0)]
green = [mat("buda_tree_a", (46, 60, 50), 1.0), mat("buda_tree_b", (58, 68, 52), 1.0)]
road6, line6 = mat("buda_road", (70, 72, 84), 1.0), mat("buda_line", (170, 168, 160), 1.0)
pool = mat("buda_pool", (196, 112, 48), 0.9, glow=0.9)
far_lit, far_lit2 = mat("buda_window", (255, 200, 118), 0.5, glow=1.5), mat("buda_window_cold", (200, 224, 255), 0.5, glow=1.1)
sodium = mat("buda_sodium", (255, 118, 20), 0.5, glow=4.5)
dots = [mat("buda_dot_a", (255, 172, 84), 0.5, glow=2.4), mat("buda_dot_b", (255, 214, 150), 0.5, glow=2.0), mat("buda_dot_c", (214, 230, 255), 0.5, glow=1.6)]


def ridge(x, layer, seed):
    """Height of the hills. Both ends of a tile meet the next one, whichever that is."""
    t = math.tau * x / LONG
    edge = min(1.0, min(x, LONG - x) / 50.0)
    shape = 0.5 + 0.28 * math.sin(t * 1 + seed) + 0.16 * math.sin(t * 3 + seed * 2.1) + 0.08 * math.sin(t * 7 + seed * 0.7)
    return (5.5, 9.0, 11.0)[layer] + (4.0, 6.5, 8.5)[layer] * (shape * edge + 0.45 * (1 - edge))


def block_of_flats(b, x, y, w, h, m):
    b.box((x + w / 2, y + 2, 1.6 + h / 2), (w, 4, h), m)
    b.box((x + w * 0.3, y + 2, 1.6 + h + 0.4), (1.4, 1.4, 0.9), m)
    floors, columns_ = int(h / 1.35), int(w / 1.35)
    for i in range(columns_):
        for k in range(floors):
            if random.random() < 0.36:
                px, pz = x + 0.7 + i * (w - 1.0) / columns_, 2.2 + k * 1.35
                rect(b, px, px + 0.62, pz, pz + 0.62, y - 0.04, far_lit if random.random() < 0.82 else far_lit2)


def budapest(name, seed):
    random.seed(seed)
    b = Batch()
    # the bank, with steps of stone and a row of poplars
    for y0, z0, y1, z1, m in ((-3.4, WATER - 0.8, -2.2, WATER + 0.9, stone), (-2.2, WATER + 0.9, 0.0, 1.2, green[1])):
        b.quad([(0, y0, z0), (LONG, y0, z0), (LONG, y1, z1), (0, y1, z1)], m)
    # road 6: four lanes, a rail in the middle, lamps
    ground(b, 0, LONG, 0.0, 7.0, 1.2, road6)
    b.box((LONG / 2, 0.1, 1.55), (LONG, 0.10, 0.25), line6)
    b.box((LONG / 2, 3.5, 1.45), (LONG, 0.16, 0.30), line6)
    for i in range(int(LONG / 13)):
        x = 6 + i * 13
        b.cyl((x, 3.5, 1.2), (x, 3.5, 6.0), 0.11, 0.08, far[1], 4, False)
        for s in (-1, 1):
            b.box((x + s * 1.1, 3.4, 6.05), (2.2, 0.12, 0.12), far[1])
            b.box((x + s * 2.0, 3.3, 5.75), (1.10, 0.40, 0.55), sodium)
            b.quad([(x + s * 2.0 - 3.6, 0.3, 1.24), (x + s * 2.0 + 3.6, 0.3, 1.24), (x + s * 2.0 + 2.2, 6.6, 1.24), (x + s * 2.0 - 2.2, 6.6, 1.24)], pool)  # light on the road
    # the railway to Murakeresztur right behind it
    ground(b, 0, LONG, 7.0, 13.0, 1.4, hill[1])
    for i in range(int(LONG / 26)):
        x = 13 + i * 26
        b.cyl((x, 9.0, 1.4), (x, 9.0, 5.2), 0.09, 0.09, far[0], 4, False)
        b.box((x, 8.6, 5.1), (0.10, 1.6, 0.10), far[0])
    b.box((LONG / 2, 8.4, 4.9), (LONG, 0.05, 0.05), far[1])
    # three rows of hills, each with its own lights
    for layer, y in ((2, 70.0), (1, 48.0), (0, 30.0)):
        step = 4.0
        for i in range(int(LONG / step)):
            x0, x1 = i * step, (i + 1) * step
            h0, h1 = ridge(x0, layer, seed), ridge(x1, layer, seed)
            b.quad([(x0, y, 1.0), (x1, y, 1.0), (x1, y + h1 * 0.9, h1), (x0, y + h0 * 0.9, h0)], hill[layer])
            for _ in range((7, 6, 4)[layer]):
                x, t = random.uniform(x0, x1), random.uniform(0.12, 0.94) ** (1.0 if layer else 1.3)
                h = h0 + (h1 - h0) * (x - x0) / step
                z, r = 1.0 + (h - 1.0) * t, random.choice([0.20, 0.24, 0.30])
                rect(b, x - r, x + r, z - r, z + r, y + h * 0.9 * t - 0.5, random.choices(dots, (6, 4, 1))[0])
            if layer < 2 and random.random() < 0.8:
                blob(b, (random.uniform(x0, x1), y + h0 * 0.85, h0 - 0.2), random.uniform(0.8, 1.7), hill[layer], 0.2, 0.7)
    # between railway and hills: houses, then flats
    x = 3.0
    while x < LONG - 8:
        w, kind = random.uniform(7, 12), random.random()
        if kind < 0.45:
            h = random.uniform(2.4, 4.0)
            m = random.choice(far)
            b.box((x + w / 2, 18, 1.4 + h / 2), (w, 4, h), m)
            b.quad([(x - 0.3, 15.9, 1.4 + h), (x + w + 0.3, 15.9, 1.4 + h), (x + w - 0.8, 18, 3.0 + h), (x + 0.8, 18, 3.0 + h)], far[1])
            for i in range(int(w / 1.5)):
                if random.random() < 0.5:
                    rect(b, x + 0.6 + i * 1.5, x + 1.2 + i * 1.5, 2.3, 3.0, 15.94, far_lit)
        elif kind < 0.8:
            blob(b, (x + w / 2, 17, 3.2), random.uniform(1.8, 2.6), random.choice(green), 0.2, 0.9)
            blob(b, (x + w / 2 + 2.4, 17.4, 2.8), random.uniform(1.4, 2.2), random.choice(green), 0.2, 0.9)
        x += w + random.uniform(0.5, 3.5)
    for i in range(34):                                               # trees on the bank
        x = random.uniform(2, LONG - 2)
        if random.random() < 0.5:
            b.cyl((x, -0.9, 0.4), (x, -0.9, 4.6), 0.9, 0.15, random.choice(green), 6)
        else:
            blob(b, (x, -1.0, 1.4), random.uniform(0.9, 1.5), random.choice(green), 0.2, 0.9)
    return b


b = budapest("buda_a", 2)  # Budafok: the flats of the Leanyka estate, the church, a water tower, and where you buy a sofa
for i in range(5):
    block_of_flats(b, 18 + i * 15.5, 23 + (i % 2) * 2, 12.5, 13.5, far[(i + 2) % 4])
b.box((118, 21, 4.0), (5, 4, 5.2), far[3])                            # church
b.box((115.5, 19.6, 6.0), (2.2, 2.2, 9.2), far[3])
b.cyl((115.5, 19.6, 10.6), (115.5, 19.6, 14.6), 1.3, 0.05, far[1], 4)
rect(b, 115.1, 115.9, 8.6, 9.8, 18.46, far_lit)
b.box((166, 20, 3.4), (34, 6, 4.0), far[2])                           # the shopping centre on road 6
rect(b, 150, 182, 1.8, 2.7, 16.96, far_lit2)
b.box((166, 16.8, 5.3), (21, 0.2, 2.7), hill[2])
magyar(b, "SAVANYÚ PARK", 166, 16.66, 4.35, 0.23, mat("buda_sign", (255, 210, 60), 0.5, glow=3.0))
b.box((191, -0.2, 3.4), (0.35, 0.3, 5.0), far[1])                     # the sign that says which road this is
b.box((191, -0.4, 6.6), (4.4, 0.2, 4.2), mat("buda_shield", (16, 132, 78), 0.5, glow=1.6))
lettering(b, "6", 191, -0.56, 5.10, 0.42, mat("buda_shield_six", (250, 250, 250), 0.5, glow=1.6))
for px in (232.0, 238.0):                                             # chimneys of a brewery
    b.cyl((px, 25, 1), (px, 25, 15.0), 0.7, 0.5, far[0], 8)
    b.box((px, 24.4, 14.8), (0.5, 0.5, 0.5), beacon)
b.build("buda_a")

b = budapest("buda_b", 5)  # Albertfalva and Kelenfold: the power station, more flats, and the television tower on its hill
for px, h in ((30, 17.0), (37, 17.0), (46, 13.0)):
    b.cyl((px, 27, 1), (px, 27, h), 1.0, 0.65, far[2], 8)
    for z in (h - 1.2, h - 4.2):
        b.cyl((px, 27, z), (px, 27, z + 0.7), 0.82, 0.80, beacon if z > h - 2 else far[1], 8)
b.box((39, 24, 4.5), (24, 6, 6.2), far[1])
for k in range(8):
    rect(b, 28.6 + k * 2.8, 30.6 + k * 2.8, 3.4, 5.8, 20.96, far_lit if k % 3 else far_lit2)
for i in range(6):
    block_of_flats(b, 84 + i * 14.5, 24 + (i % 2) * 2, 10.5, (12.2, 14.8, 12.2, 10.0, 14.8, 12.2)[i], far[(i * 3) % 4])
b.cyl((205, 78, 8), (205, 78, 19.0), 0.5, 0.18, far[0], 6)
for z in (13.0, 16.0, 19.0):
    b.box((205, 77.4, z), (0.55, 0.55, 0.55), beacon)
b.box((222, 20, 3.0), (18, 5, 3.0), far[3])                           # petrol station
b.box((222, 15.5, 4.6), (14, 5, 0.5), mat("buda_petrol", (255, 246, 224), 0.5, glow=2.2))
b.build("buda_b")

for name, body, front_, back_ in (("car6_white", far[2], paper, None), ("car6_dark", far[1], paper, None)):
    b = Batch()  # a car on road 6, with one end for each way it can go
    b.box((0, 0, 0.42), (2.2, 0.9, 0.42), body)
    b.box((-0.1, 0, 0.78), (1.2, 0.8, 0.36), far[1])
    b.box((1.15, -0.1, 0.50), (0.50, 0.9, 0.46), mat("buda_head", (255, 244, 214), 0.5, glow=10.0))
    b.box((-1.15, -0.1, 0.52), (0.42, 0.9, 0.42), mat("buda_tail", (255, 36, 26), 0.5, glow=8.0))
    b.quad([(1.3, -0.5, 0.06), (6.0, -0.9, 0.06), (6.0, 0.9, 0.06), (1.3, 0.5, 0.06)], mat("buda_beam", (150, 140, 112), 0.9, glow=0.5))
    b.build(name)

b = Batch()  # the evening train to Pecs, or so it says
for k in range(5):
    x = -k * 13.0
    b.box((x, 0, 1.5), (12.4, 1.5, 1.9), mat("buda_train", (52, 84, 148), 0.9) if k else red)
    b.box((x, 0, 2.5), (12.0, 1.4, 0.2), far[0])
    for i in range(8 if k else 2):
        rect(b, x - 5.4 + i * 1.4, x - 4.5 + i * 1.4, 1.5, 2.2, -0.79, far_lit)
b.box((6.4, -0.2, 1.3), (0.3, 1.0, 0.35), mat("buda_head", (255, 244, 214), 0.5, glow=5.0))
b.build("train")
kit.save("harbour")
