"""The Blocks: street, apartment buildings and props for district 1.
Run: blender --background --factory-startup --python art/build_blocks.py
The road runs along X, the camera looks towards +Y, so fronts face -Y."""
import math
import os
import random
import sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit
from kit import Batch, mat
from scenery import blob, bush, ground, lettering, pane, person, tall_grass, tree

kit.reset()
random.seed(7)
asphalt = mat("asphalt", (66, 68, 78), 0.95)
patch = mat("asphalt_patch", (48, 50, 58), 0.95)
lot = mat("asphalt_lot", (84, 84, 90), 0.95)
skid = mat("skid", (40, 41, 48), 0.9)
paint = mat("road_paint", (196, 194, 184), 0.9)
curb = mat("curb", (138, 136, 134), 0.95)
walk = mat("sidewalk", (112, 110, 112), 0.95)
joint = mat("joint", (78, 76, 80), 1.0)
grass = mat("grass", (70, 88, 60), 1.0)
grass2 = mat("grass_light", (88, 102, 66), 1.0)
weed = mat("weed", (104, 120, 70), 1.0)
wall = [mat("wall_grey", (146, 144, 142), 0.95), mat("wall_beige", (168, 152, 128), 0.95), mat("wall_green", (122, 138, 128), 0.95)]
accent = [mat("accent_orange", (176, 104, 66), 0.9), mat("accent_blue", (84, 108, 140), 0.9), mat("accent_yellow", (184, 154, 84), 0.9)]
seam = mat("seam", (98, 96, 98), 1.0)
window = mat("window", (40, 50, 68), 0.12)
lit = mat("window_lit", (255, 204, 120), 0.5, glow=1.1)
lit2 = mat("window_tv", (140, 176, 230), 0.5, glow=0.8)
lit3 = mat("window_dim", (206, 140, 84), 0.6, glow=0.55)
warm = mat("curtain_lit", (232, 160, 92), 0.9, glow=0.55)
cold = mat("curtain", (120, 118, 122), 1.0)
blind = mat("blind", (150, 146, 136), 0.9)
frame = mat("frame", (190, 188, 182), 0.8)
metal = mat("metal", (88, 94, 100), 0.6, 0.2)
lamp = mat("lamp_glow", (255, 176, 80), 0.5, glow=4.0)
rust = mat("rust", (126, 72, 44), 1.0)
doors = [mat("gdoor_brown", (118, 78, 58), 0.9), mat("gdoor_green", (70, 100, 80), 0.9), mat("gdoor_blue", (78, 98, 126), 0.9), mat("gdoor_rust", (126, 74, 48), 1.0)]
bark = mat("bark", (78, 64, 56), 1.0)
leaf, leaf_l = mat("leaf", (74, 92, 52), 1.0), mat("leaf_light", (106, 120, 64), 1.0)
fall, fall_l = mat("leaf_autumn", (146, 96, 46), 1.0), mat("leaf_autumn_light", (190, 134, 58), 1.0)
red = mat("red", (196, 52, 48), 0.8)
white = mat("white", (220, 218, 210), 0.8)
black = mat("black", (28, 28, 34), 0.9)
yellow = mat("yellow", (224, 184, 60), 0.8)
wood = mat("wood_bench", (134, 98, 66), 0.95)
tag_blue = mat("tag_blue", (74, 120, 190), 0.9)
tag_pink = mat("tag_pink", (206, 84, 140), 0.9)
glow_white = mat("sign_white", (250, 246, 232), 0.5, glow=1.5)
glow_red = mat("sign_red", (240, 70, 60), 0.5, glow=1.6)
glow_teal = mat("sign_teal", (60, 190, 178), 0.5, glow=1.0)
glow_yellow = mat("sign_yellow", (244, 200, 60), 0.5, glow=1.0)
sign_ink = mat("sign_ink", (30, 32, 42), 0.9)
phone = mat("phone_screen", (170, 206, 250), 0.5, glow=2.2)
clothes = [red, white, mat("cloth_blue", (70, 100, 160), 1.0), yellow, mat("cloth_green", (84, 130, 96), 1.0)]
bulb_off = {n: mat("bulb_" + n, c, 0.6) for n, c in {"amber": (90, 66, 30), "green": (28, 74, 40), "red": (84, 28, 28)}.items()}

# --- 40 m of street, repeated along the track -------------------------------
SEG = 40.0
b = Batch()
ground(b, 0, SEG, -4.2, 4.2, 0, asphalt)
for x in range(0, 40, 8):
    ground(b, x + 1, x + 4.5, -0.09, 0.09, 0.012, paint)
for s in (-1, 1):
    ground(b, 0, SEG, s * 4.0 - 0.06, s * 4.0 + 0.06, 0.012, paint)
for x, y, w, d in ((6, -2.6, 3.2, 1.1), (17, 1.9, 1.6, 1.6), (25, -1.2, 5.0, 0.7), (34, 2.7, 2.2, 1.2)):
    ground(b, x, x + w, y - d / 2, y + d / 2, 0.006, patch)
    for e in (-1, 1):  # sealed edges
        ground(b, x - 0.04, x + w + 0.04, y + e * d / 2 - 0.03, y + e * d / 2 + 0.03, 0.008, skid)
for x, y in ((11.5, 1.1), (30.5, -1.6)):  # manhole covers
    for r, z, m in ((0.40, 0.009, joint), (0.34, 0.012, metal), (0.22, 0.014, joint), (0.16, 0.016, metal)):
        b.quad([(x + math.cos(math.tau * k / 14) * r, y + math.sin(math.tau * k / 14) * r, z) for k in range(14)], m)
for x, y, n in ((2.0, 3.0, 7), (21.0, -3.2, 9)):  # old tire marks
    for e in (0, 1.4):
        ground(b, x, x + n, y - 0.09 - e, y + 0.09 - e, 0.007, skid)
for s in (-1, 1):
    b.box((SEG / 2, s * 4.32, 0.06), (SEG, 0.24, 0.14), curb)
    for x in range(0, 40):
        b.box((x, s * 4.32, 0.062), (0.03, 0.25, 0.142), joint)
    b.box((SEG / 2, s * 5.52, 0.05), (SEG, 2.16, 0.12), walk)
    for x in range(0, 40, 1):
        ground(b, x - 0.012, x + 0.012, s * 5.52 - 1.08, s * 5.52 + 1.08, 0.113, joint)
    for y in (4.98, 6.06):
        ground(b, 0, SEG, s * y - 0.012, s * y + 0.012, 0.113, joint)
    b.box((SEG / 2, s * 6.66, 0.06), (SEG, 0.12, 0.14), curb)
    for x in (9.0, 29.0):  # drains
        b.box((x, s * 4.05, 0.004), (0.6, 0.30, 0.02), joint)
        for i in range(6):
            b.box((x - 0.25 + i * 0.1, s * 4.05, 0.012), (0.04, 0.26, 0.02), metal)
    for _ in range(26):
        tall_grass(b, random.uniform(0, 40), s * random.choice([6.74, 4.46]), weed, 4, 0.12)
    for _ in range(34):  # leaves in the gutter
        x, y, t, r = random.uniform(0, 40), s * random.uniform(3.7, 6.5), random.uniform(0, 3), random.uniform(0.035, 0.07)
        z = 0.02 if abs(y) < 4.2 else 0.135 if abs(y) < 4.44 else 0.118
        b.quad([(x + math.cos(t + k * math.pi / 2) * r * (1 if k % 2 else 1.6), y + math.sin(t + k * math.pi / 2) * r, z) for k in range(4)], random.choice([fall, fall_l, leaf_l]))
# behind the sidewalk: a strip of parking bays, a path and the lawn
ground(b, 0, SEG, 6.72, 7.25, 0.05, grass)
ground(b, 0, SEG, 7.25, 10.0, 0.05, lot)
b.box((SEG / 2, 10.06, 0.08), (SEG, 0.14, 0.12), curb)
for x in range(0, 40, 5):
    ground(b, x - 0.05, x + 0.05, 7.4, 9.9, 0.056, paint)
ground(b, 0, SEG, 7.36, 7.44, 0.056, paint)
ground(b, 0, SEG, 10.12, 60, 0.05, grass)
ground(b, 0, SEG, 11.6, 12.8, 0.056, walk)
ground(b, 0, SEG, -24, -6.72, 0.05, grass)
for i in range(26):
    x, y = random.uniform(0, 38), random.choice([random.uniform(10.3, 11.4), random.uniform(13, 15), random.uniform(-12, -7)])
    blob(b, (x, y, 0.02), random.uniform(0.35, 0.8), grass2, 0.2, 0.06)
for _ in range(60):
    tall_grass(b, random.uniform(0, 40), random.choice([random.uniform(10.3, 11.5), random.uniform(12.9, 14.5), random.uniform(6.8, 7.2), random.uniform(-9, -6.9)]), random.choice([weed, grass2]), 5, 0.26)
for _ in range(10):
    x, y = random.uniform(0, 40), random.uniform(10.4, 11.5)
    for k in range(4):
        b.box((x + random.uniform(-0.14, 0.14), y + random.uniform(-0.1, 0.1), 0.12), (0.04, 0.04, 0.02), random.choice([yellow, white]))
b.build("street")


# --- Buildings --------------------------------------------------------------
def balcony(b, x, z, panel):
    """Slab, railing and what people keep out there."""
    b.box((x, -0.62, z - 1.30), (2.8, 1.24, 0.14), seam)
    b.box((x, -1.20, z - 0.80), (2.7, 0.05, 0.72), panel)
    b.box((x, -1.22, z - 0.40), (2.8, 0.08, 0.06), metal)
    for i in range(8):
        b.box((x - 1.22 + i * 0.35, -1.235, z - 0.80), (0.025, 0.02, 0.74), seam)
    for s in (-1, 1):
        b.box((x + s * 1.36, -0.62, z - 0.80), (0.05, 1.2, 0.72), panel)
    kind = random.randrange(6)
    if kind == 0:  # washing day
        for k in range(5):
            cx = x - 1.0 + k * 0.5
            b.box((cx, -1.0, z - 0.14), (0.34, 0.02, random.uniform(0.35, 0.6)), random.choice(clothes))
        b.box((x, -1.0, z + 0.16), (2.5, 0.02, 0.02), metal)
    elif kind == 1:
        b.cyl((x + 0.9, -1.28, z - 0.18), (x + 0.86, -1.36, z - 0.15), 0.06, 0.30, frame, 10)
    elif kind == 2:
        for k in range(3):
            blob(b, (x - 0.8 + k * 0.8, -1.14, z - 0.26), 0.22, random.choice([leaf, leaf_l, red]), 0.25)
    elif kind == 3:  # parasol
        b.cyl((x - 0.5, -0.7, z - 1.2), (x - 0.5, -0.7, z + 0.62), 0.025, 0.025, metal, 4)
        b.cyl((x - 0.5, -0.7, z + 0.50), (x - 0.5, -0.7, z + 0.80), 0.85, 0.04, random.choice([red, yellow]), 8)


def apartment(name, floors, bays, colour, depth=10.0, tag="BASS", number="14"):
    """Prefab concrete block: 3 m bays, 2.8 m floors. Only the lower floors are ever seen up close."""
    b = Batch()
    w, h, base = bays * 3.0, floors * 2.8, 0.9
    b.box((0, depth / 2, (h + base) / 2), (w, depth, h + base), wall[colour])
    b.box((0, depth / 2, base / 2 - 0.02), (w + 0.12, depth + 0.12, base), seam)
    b.box((0, depth / 2, h + base + 0.2), (w + 0.3, depth + 0.3, 0.5), seam)
    for f in range(1, floors + 1):
        b.box((0, -0.02, base + f * 2.8), (w, 0.06, 0.07), seam)
    for i in range(bays + 1):
        b.box((-w / 2 + i * 3, -0.015, base + h / 2), (0.05, 0.05, h), seam)
    for s in (-1, 1):  # rain pipes
        b.cyl((s * (w / 2 - 0.25), -0.10, 0.1), (s * (w / 2 - 0.25), -0.10, h + base), 0.06, 0.06, metal, 6)
        for f in range(floors):
            b.box((s * (w / 2 - 0.25), -0.08, base + f * 2.8 + 0.4), (0.20, 0.10, 0.05), metal)
    for i in range(bays * 2):  # cellar windows
        if i % 2 and i // 2 != bays // 2:
            b.box((-w / 2 + 0.75 + i * 1.5, -0.08, 0.52), (0.62, 0.04, 0.26), window)
            b.box((-w / 2 + 0.75 + i * 1.5, -0.10, 0.52), (0.03, 0.04, 0.28), metal)
    stairs = bays // 2
    for f in range(floors):
        for i in range(bays):
            x, z = -w / 2 + 1.5 + i * 3, base + f * 2.8 + 1.5
            if i == stairs:
                if f:
                    pane(b, x, z - 0.25, 1.0, 1.3, lit if f % 2 else window, frame, seam, split=1)
                continue
            glass = random.choices([window, lit, lit2, lit3], [5, 3, 1, 2])[0]
            outside = i % 3 == 0 and f < 5
            curtain = (warm if glass in (lit, lit3) else cold) if random.random() < 0.75 else None
            down = random.choice([0, 0, 0, 0.25, 0.5, 1.0]) if glass is window else random.choice([0, 0, 0.3])
            pane(b, x - (0.55 if outside else 0), z, 1.35 if outside else 1.85, 1.35, glass, frame, seam, curtain=curtain, blind=blind, down=down)
            if outside:
                pane(b, x + 0.80, z - 0.32, 0.80, 2.0, glass, frame, seam, split=1)
                balcony(b, x, z, accent[(colour + f) % 3] if f % 2 else accent[colour])
            elif f < 3 and random.random() < 0.18:  # flower box
                for k in range(4):
                    blob(b, (x - 0.6 + k * 0.4, -0.22, z - 0.66), 0.13, random.choice([leaf_l, red, yellow, leaf]), 0.3)
            elif f < 3 and random.random() < 0.10:  # air conditioner
                b.box((x + 1.15, -0.22, z - 0.95), (0.72, 0.36, 0.52), white)
                b.cyl((x + 1.05, -0.41, z - 0.95), (x + 1.05, -0.43, z - 0.95), 0.19, 0.19, metal, 10)
    # entrance
    x = -w / 2 + 1.5 + stairs * 3
    for k in range(3):
        b.box((x, -1.0 - k * 0.28, 0.30 - k * 0.10), (2.4, 1.6, 0.10), walk)
    b.box((x, -0.85, 2.62), (2.7, 1.7, 0.14), seam)
    b.box((x, -1.70, 2.62), (2.7, 0.05, 0.24), accent[colour])
    for s in (-1, 1):
        b.box((x + s * 1.12, -0.5, 1.45), (0.16, 1.0, 2.3), wall[colour])
    b.quad([(x - 1.0, -0.06, 0.35), (x + 1.0, -0.06, 0.35), (x + 1.0, -0.06, 2.5), (x - 1.0, -0.06, 2.5)], lit)
    for dx in (-1.0, -0.02, 0.98):
        b.box((x + dx, -0.10, 1.42), (0.07, 0.07, 2.2), frame)
    for dz in (0.40, 1.30, 2.45):
        b.box((x, -0.10, dz), (2.0, 0.07, 0.07), frame)
    b.box((x + 0.12, -0.16, 1.25), (0.04, 0.05, 0.34), metal)
    b.box((x + 1.12, -1.02, 1.45), (0.14, 0.04, 0.34), metal)          # bells
    b.box((x - 1.7, -0.10, 1.35), (0.66, 0.16, 0.62), metal)            # letter boxes
    for i in range(3):
        for k in range(3):
            b.box((x - 1.91 + i * 0.21, -0.19, 1.16 + k * 0.19), (0.18, 0.02, 0.16), frame)
    b.cyl((x, -0.9, 2.50), (x, -0.9, 2.55), 0.14, 0.14, lamp, 8)
    b.box((x - 1.75, -0.10, 2.25), (0.80, 0.08, 0.50), white)
    lettering(b, number, x - 1.75, -0.15, 2.08, 0.048, tag_blue)
    lettering(b, tag, -w / 2 + 5.8, -0.095, 0.12, 0.10, tag_pink if colour else tag_blue, False, 0.25)
    lettering(b, tag, -w / 2 + 5.84, -0.090, 0.09, 0.10, sign_ink, False, 0.25)
    # green along the wall
    for i in range(bays):
        px = -w / 2 + 1.5 + i * 3
        if i != stairs and random.random() < 0.7:
            bush(b, px, -1.05 - (0.7 if i % 3 == 0 else 0), random.uniform(1.2, 2.4), random.uniform(0.6, 0.95), leaf, leaf_l)
    b.build(name)


apartment("block_a", 5, 11, 0, tag="BASS 40", number="14")
apartment("block_b", 5, 9, 1, tag="GOAT", number="22")
apartment("block_c", 10, 6, 2, 12, tag="LOW", number="7")

b = Batch()
for i in range(6):
    x = (i - 2.5) * 3.0
    b.box((x, 2.5, 1.25), (3.0, 5.0, 2.5), wall[0])
    b.box((x, -0.02, 1.05), (2.4, 0.08, 2.0), doors[(i * 3 + 1) % 4])
    for k in range(1, 4):
        b.box((x, -0.07, 0.10 + k * 0.5), (2.4, 0.03, 0.03), seam)
    b.box((x, -0.06, 2.10), (2.56, 0.10, 0.12), seam)
    b.box((x + 0.15, -0.10, 1.0), (0.20, 0.05, 0.05), metal)
    b.box((x, -0.05, 2.32), (0.34, 0.03, 0.20), white)
    lettering(b, str(9 + i), x, -0.07, 2.25, 0.02, sign_ink)
    ground(b, x - 1.3, x + 1.3, -2.6, 0, 0.065, lot)
lettering(b, "NO PARKING", -6.0, -0.08, 0.75, 0.034, white)
lettering(b, "EVER", -6.0, -0.08, 0.45, 0.034, white)
lettering(b, "DOMI", 2.2, -0.075, 0.55, 0.085, tag_blue, False, 0.3)
b.box((0, 2.4, 2.56), (18.4, 5.6, 0.16), seam)
b.box((0, -0.42, 2.50), (18.5, 0.06, 0.16), metal)
for i in range(9):
    tall_grass(b, random.uniform(-9, 9), 0.2 - 0.02, weed, 1, 0.1)
for x, n in ((-7.4, 4), (4.2, 3)):  # old tires on the roof hold the roofing felt down
    for k in range(n):
        b.cyl((x + k * 0.9, 0.5, 2.64), (x + k * 0.9, 0.5, 2.82), 0.30, 0.30, black, 10)
b.build("garages")

b = Batch()  # the kiosk that never closes
b.box((0, 2.0, 1.6), (7.0, 4.0, 3.2), wall[1])
b.box((0, 2.0, 3.3), (7.4, 4.4, 0.24), seam)
b.box((0, -0.18, 3.02), (7.0, 0.30, 0.72), sign_ink)
lettering(b, "KIOSK 24h", 0, -0.35, 2.76, 0.072, glow_yellow)
b.quad([(-3.2, -0.03, 0.7), (0.9, -0.03, 0.7), (0.9, -0.03, 2.4), (-3.2, -0.03, 2.4)], lit)
for r in range(4):  # shelves full of things you don't need
    z = 0.80 + r * 0.40
    b.box((-1.15, -0.06, z), (4.0, 0.05, 0.03), metal)
    x = -3.05
    while x < 0.75:
        s = random.uniform(0.10, 0.22)
        b.box((x + s / 2, -0.06, z + 0.02 + s * 0.7), (s * 0.86, 0.04, s * 1.3), random.choice(clothes + [glow_teal, accent[0], accent[1]]))
        x += s + 0.02
for x in (-3.2, -1.15, 0.9):
    b.box((x, -0.10, 1.55), (0.07, 0.10, 1.80), frame)
b.quad([(1.4, -0.03, 0.1), (2.5, -0.03, 0.1), (2.5, -0.03, 2.3), (1.4, -0.03, 2.3)], lit)
for x in (1.4, 2.5):
    b.box((x, -0.08, 1.2), (0.08, 0.12, 2.3), frame)
b.box((1.95, -0.08, 2.32), (1.18, 0.12, 0.08), frame)
b.box((2.35, -0.12, 1.15), (0.04, 0.06, 0.4), metal)
for i in range(14):  # awning
    x = -3.3 + i * 0.31
    b.quad([(x, -0.2, 2.62), (x + 0.31, -0.2, 2.62), (x + 0.31, -1.35, 2.22), (x, -1.35, 2.22)], red if i % 2 else white)
    b.quad([(x, -1.35, 2.22), (x + 0.31, -1.35, 2.22), (x + 0.31, -1.36, 2.04), (x, -1.36, 2.04)], red if i % 2 else white)
for k in range(3):  # crates
    b.box((-2.8 + k * 0.85, -0.55, 0.28), (0.74, 0.5, 0.36), wood)
    for i in range(8):
        b.box((-3.05 + k * 0.85 + (i % 4) * 0.17, -0.66 + (i // 4) * 0.2, 0.50), (0.14, 0.14, 0.12), (accent[0], red, leaf_l)[k], 0.7)
b.box((3.05, -0.30, 0.95), (0.62, 0.5, 1.7), glow_red)                   # drinks machine
b.quad([(2.82, -0.56, 0.9), (3.2, -0.56, 0.9), (3.2, -0.56, 1.65), (2.82, -0.56, 1.65)], glow_white)
b.cyl((-4.2, -1.2, 0), (-4.2, -1.2, 1.02), 0.03, 0.03, metal, 5)
b.cyl((-4.2, -1.2, 1.02), (-4.2, -1.2, 1.06), 0.36, 0.36, white, 10)
b.cyl((-4.2, -1.2, 1.06), (-4.2, -1.2, 1.20), 0.035, 0.03, accent[2], 6)
b.build("kiosk")

b = Batch()  # bus stop
ground(b, -2.4, 2.4, -0.3, 1.7, 0.07, walk)
for x in (-1.9, 1.9):
    for y in (0.2, 1.5):
        b.box((x, y, 1.25), (0.07, 0.07, 2.4), metal)
b.box((0, 0.8, 2.46), (4.2, 1.7, 0.10), metal)
b.box((0, 1.5, 0.35), (3.8, 0.03, 0.06), metal)
b.box((0, 1.45, 0.52), (2.2, 0.4, 0.06), wood)
for x in (-0.9, 0.9):
    b.box((x, 1.45, 0.28), (0.06, 0.34, 0.44), metal)
b.box((1.9, 0.82, 1.35), (0.16, 1.2, 1.9), metal)
b.box((-2.75, 0.1, 1.5), (1.3, 0.16, 2.1), sign_ink)
b.quad([(-3.33, 0.01, 0.55), (-2.17, 0.01, 0.55), (-2.17, 0.01, 2.45), (-3.33, 0.01, 2.45)], glow_teal)
lettering(b, "mako", -2.75, 0.0, 1.95, 0.042, sign_ink)
lettering(b, "book", -2.75, 0.0, 1.55, 0.042, sign_ink)
lettering(b, "Regret", -2.75, 0.0, 1.05, 0.026, sign_ink)
lettering(b, "local.", -2.75, 0.0, 0.80, 0.026, sign_ink)
b.cyl((2.7, 0.0, 0), (2.7, 0.0, 2.6), 0.035, 0.035, metal, 5)
b.box((2.7, -0.03, 2.5), (0.5, 0.05, 0.5), yellow)
lettering(b, "H", 2.7, -0.06, 2.33, 0.045, leaf)
b.build("bus_stop")

for name, back, lines in (("billboard_tuner", glow_yellow, (("TUNERSHOP", 0.072, 1.60), ("IF IT FITS, IT SHIPS.", 0.034, 1.12), ("IF NOT, IT ALSO SHIPS.", 0.034, 0.74))),
                          ("billboard_tires", glow_white, (("LANG LANG", 0.074, 1.55), ("TIRES", 0.074, 0.82), ("STILL ROUND!", 0.036, 0.36)))):
    b = Batch()
    for x in (-1.9, 1.9):
        b.box((x, 0.15, 1.6), (0.12, 0.12, 3.2), metal)
    b.box((0, 0.05, 2.4), (4.9, 0.14, 2.5), sign_ink)
    b.quad([(-2.35, -0.03, 1.25), (2.35, -0.03, 1.25), (2.35, -0.03, 3.55), (-2.35, -0.03, 3.55)], back)
    for text, dot, z in lines:
        lettering(b, text, 0, -0.04, z + 1.15, dot, sign_ink)
    if "tires" in name:
        for r, m in ((0.50, black), (0.30, frame), (0.10, black)):
            b.quad([(1.75 + math.cos(math.tau * k / 18) * r, -0.045 - (0.5 - r) * 0.01, 1.85 + math.sin(math.tau * k / 18) * r) for k in range(18)], m)
    for x in (-1.5, 1.5):
        b.box((x, -0.45, 3.80), (0.10, 0.9, 0.05), metal)
        b.box((x, -0.85, 3.76), (0.34, 0.12, 0.06), lamp)
    b.build(name)

# --- Props ------------------------------------------------------------------
b = Batch()
b.cyl((0, 0, 0), (0, 0, 0.9), 0.13, 0.11, metal, 8)
b.cyl((0, 0, 0.9), (0, 0, 6.6), 0.09, 0.06, metal, 8)
b.box((0, -0.12, 0.55), (0.10, 0.03, 0.40), seam)
b.cyl((0, 0, 6.5), (0, -2.0, 7.0), 0.05, 0.04, metal, 5)
b.box((0, -2.2, 7.0), (0.30, 0.7, 0.14), metal)
b.box((0, -2.2, 6.91), (0.24, 0.6, 0.06), lamp)
b.quad([(-0.12, -0.10, 1.5), (0.12, -0.10, 1.5), (0.12, -0.10, 1.85), (-0.12, -0.10, 1.85)], white)  # lost cat
b.box((0, -0.105, 1.70), (0.14, 0.01, 0.12), accent[0])
b.build("lamp")

for name, m, light in (("tree", leaf, leaf_l), ("tree_autumn", fall, fall_l)):
    b = Batch()
    tree(b, bark, m, light)
    b.cyl((0, 0, 0.0), (0, 0, 0.06), 0.55, 0.50, bark, 9)
    b.build(name)

b = Batch()
bush(b, 0, 0, 3.4, 0.9, leaf, leaf_l)
b.build("bush")

b = Batch()
for i, m in enumerate((doors[1], yellow, doors[2])):
    b.box((i * 1.5, 0, 0.72), (1.18, 1.05, 1.10), m, 1.06)
    b.box((i * 1.5, 0, 1.33), (1.32, 1.18, 0.10), black)
    b.box((i * 1.5, 0.05, 1.42), (1.24, 1.02, 0.10), m, 0.85)
    b.box((i * 1.5, -0.58, 0.95), (0.34, 0.02, 0.30), white)
    for s in (-1, 1):
        b.cyl((i * 1.5 + s * 0.45, -0.42, 0.09), (i * 1.5 + s * 0.50, -0.42, 0.09), 0.09, 0.09, black, 8)
for x, y, r in ((-1.0, -0.3, 0.26), (-1.35, 0.1, 0.22), (4.05, -0.2, 0.27)):
    blob(b, (x, y, r * 0.8), r, black, 0.15)
b.box((4.6, 0.1, 0.22), (0.7, 0.5, 0.42), wood)
b.build("bins")

b = Batch()  # bench, bin and somebody's old couch
b.box((0, 0, 0.46), (1.8, 0.42, 0.06), wood)
b.box((0, 0.22, 0.78), (1.8, 0.05, 0.30), wood)
for x in (-0.7, 0.7):
    b.box((x, 0.02, 0.25), (0.07, 0.44, 0.46), metal)
    b.box((x, 0.24, 0.65), (0.07, 0.05, 0.50), metal)
b.cyl((1.5, 0, 0.1), (1.5, 0, 0.85), 0.20, 0.23, doors[1], 8)
b.cyl((1.5, 0, 0.85), (1.5, 0, 0.90), 0.25, 0.25, black, 8)
b.build("bench")

b = Batch()
c = mat("couch", (126, 70, 84), 1.0)
b.box((0, 0, 0.30), (1.9, 0.85, 0.34), c)
b.box((0, 0.36, 0.62), (1.9, 0.22, 0.60), c)
for s in (-1, 1):
    b.box((s * 0.95, 0, 0.46), (0.22, 0.85, 0.56), c)
    b.box((s * 0.42, -0.06, 0.50), (0.78, 0.62, 0.14), clothes[4] if s > 0 else c)
b.quad([(-0.35, -0.45, 0.32), (0.35, -0.45, 0.32), (0.35, -0.45, 0.62), (-0.35, -0.45, 0.62)], white)
lettering(b, "FREE", 0, -0.46, 0.40, 0.024, red)
b.build("couch")

b = Batch()  # grey box with stickers, there is one in every street
b.box((0, 0, 0.62), (1.1, 0.42, 1.2), mat("cabinet", (136, 140, 138), 0.8))
b.box((0, 0, 1.25), (1.18, 0.50, 0.07), seam)
b.box((0, -0.215, 0.62), (0.02, 0.01, 1.1), seam)
for x, z, m in ((-0.3, 0.9, red), (-0.22, 0.62, yellow), (0.28, 0.8, tag_blue), (0.36, 0.5, white), (-0.36, 0.42, tag_pink)):
    b.box((x, -0.22, z), (0.16, 0.01, 0.12), m)
lettering(b, "SLAM", 0.02, -0.225, 0.2, 0.034, sign_ink, True, 0.2)
b.build("cabinet")

b = Batch()  # moped
for x in (-0.55, 0.55):
    b.cyl((x, -0.05, 0.24), (x, 0.05, 0.24), 0.24, 0.24, black, 12)
    b.cyl((x, -0.056, 0.24), (x, 0.056, 0.24), 0.12, 0.12, metal, 8)
b.box((0.0, 0, 0.36), (0.8, 0.26, 0.16), red)
b.box((-0.42, 0, 0.58), (0.56, 0.28, 0.32), red, 0.85)
b.box((-0.40, 0, 0.78), (0.58, 0.24, 0.09), black)
b.box((0.42, 0, 0.66), (0.10, 0.34, 0.66), red)
b.cyl((0.42, -0.28, 1.02), (0.42, 0.28, 1.02), 0.02, 0.02, black, 4)
b.cyl((0.50, 0, 0.88), (0.54, 0, 0.88), 0.08, 0.07, white, 8)
b.build("moped")

b = Batch()  # no parking here either
b.cyl((0, 0, 0), (0, 0, 2.5), 0.03, 0.03, metal, 5)
for r, m, y in ((0.30, red, -0.04), (0.24, tag_blue, -0.045)):
    b.quad([(math.cos(math.tau * k / 16) * r, y, 2.35 + math.sin(math.tau * k / 16) * r) for k in range(16)], m)
b.quad([(-0.20, -0.05, 2.50), (-0.14, -0.05, 2.55), (0.20, -0.05, 2.20), (0.14, -0.05, 2.15)], red)
b.build("road_sign")

b = Batch()  # rows of buildings far away
far = [mat("far_wall_a", (70, 78, 102), 1.0), mat("far_wall_b", (62, 68, 92), 1.0), mat("far_wall_c", (78, 82, 104), 1.0)]
far_lit = mat("far_window", (255, 206, 130), 0.5, glow=0.8)
x = -60.0
while x < 60.0:
    w, h, y = random.uniform(9, 20), random.uniform(10, 26), random.uniform(0, 10)
    b.box((x + w / 2, y + 4, h / 2), (w, 8, h), random.choice(far))
    for i in range(int(w / 1.6)):
        for k in range(int(h / 2.6)):
            if random.random() < 0.22:
                px, pz = x + 0.8 + i * 1.6, 1.8 + k * 2.6
                b.quad([(px - 0.42, y - 0.03, pz - 0.5), (px + 0.42, y - 0.03, pz - 0.5), (px + 0.42, y - 0.03, pz + 0.5), (px - 0.42, y - 0.03, pz + 0.5)], far_lit)
    x += w + random.uniform(-2, 3)
hill = mat("far_trees", (48, 60, 62), 1.0)
for i in range(40):
    blob(b, (-60 + i * 3.1, -9 + random.uniform(-1, 1), 0.6), random.uniform(1.8, 3.0), hill, 0.2)
b.build("skyline")

# --- Race things ------------------------------------------------------------
# Start light on a rusty pole. The game swaps the bulbs for glowing ones.
b = Batch()
b.box((0, 0, 0.05), (0.7, 0.7, 0.1), black)
b.cyl((0, 0, 0), (0, 0, 1.6), 0.05, 0.05, rust, 6)
b.box((0, 0, 2.15), (0.44, 0.24, 1.6), black)
for i in range(5):
    b.box((0, -0.20, 2.15 + (2 - i) * 0.29 + 0.13), (0.28, 0.18, 0.02), black)  # hoods over the bulbs
for i in range(4):
    b.box((0, -0.125, 1.40 + i * 0.05), (0.44, 0.01, 0.025), yellow if i % 2 else black)
b.cyl((0.1, 0.1, 0.04), (1.1, 0.5, 0.03), 0.015, 0.015, black, 4)             # cable to the car battery
b.box((1.2, 0.5, 0.14), (0.34, 0.20, 0.24), tag_blue)
start = b.build("start_light")
for i, n in enumerate(("red", "amber", "amber", "amber", "green")):
    z = 2.15 + (2 - i) * 0.29
    Batch().cyl((0, -0.11, z), (0, -0.16, z), 0.115, 0.095, bulb_off[n], 10).build(f"bulb_{i}", start)

b = Batch()
b.cyl((0, 0, 0), (0, 0, 0.9), 0.30, 0.30, red, 12)
for z in (0.12, 0.45, 0.78):
    b.cyl((0, 0, z - 0.03), (0, 0, z + 0.03), 0.32, 0.32, rust, 12)
b.cyl((0, 0, 0.52), (0, 0, 0.72), 0.31, 0.31, white, 12)
b.cyl((0, 0, 0.9), (0, 0, 2.6), 0.03, 0.03, metal, 5)
for i in range(6):
    for k in range(4):
        x, z = i * 0.17, 2.55 - k * 0.17
        sag = 0.02 * i * i / 6
        b.quad([(x, 0.02 * (i % 2), z - 0.17 - sag), (x + 0.17, 0.02 * ((i + 1) % 2), z - 0.17 - sag), (x + 0.17, 0.02 * ((i + 1) % 2), z - sag), (x, 0.02 * (i % 2), z - sag)], black if (i + k) % 2 else white)
b.build("finish_flag")

b = Batch()
for i in range(14):
    for k in range(2):
        b.quad([(k * 0.5, -4.2 + i * 0.6, 0.02), (k * 0.5 + 0.5, -4.2 + i * 0.6, 0.02), (k * 0.5 + 0.5, -3.6 + i * 0.6, 0.02), (k * 0.5, -3.6 + i * 0.6, 0.02)], black if (i + k) % 2 else white)
b.build("finish_line")
b = Batch()
b.quad([(-0.15, -4.0, 0.02), (0.15, -4.0, 0.02), (0.15, 4.0, 0.02), (-0.15, 4.0, 0.02)], white)
for y in (-2.0, 2.0):  # years of wheelspin
    for e in (-0.72, 0.72):
        for k in range(5):
            ground(b, -4.6 + k * 0.5 + random.uniform(-0.3, 0.3), 6.0 + random.uniform(-1, 5), y + e - 0.11 + k * 0.02, y + e + 0.06 + k * 0.02, 0.0145 + k * 0.0004, skid)
b.build("start_line")

# --- Spectators -------------------------------------------------------------
skins = [mat("skin", (206, 158, 126), 0.9), mat("skin_dark", (128, 86, 62), 0.9), mat("skin_tan", (178, 128, 94), 0.9)]
hairs = [mat("hair_black", (34, 30, 34), 1.0), mat("hair_brown", (86, 58, 40), 1.0), mat("hair_blond", (200, 166, 100), 1.0), mat("hair_pink", (196, 90, 136), 1.0)]
jeans = mat("jeans", (58, 74, 110), 0.95)
track = mat("trackpants", (36, 38, 48), 0.95)
khaki = mat("khaki", (134, 120, 92), 0.95)
tops = [red, mat("top_green", (66, 104, 82), 0.95), mat("top_yellow", (214, 172, 60), 0.95), mat("top_black", (40, 42, 52), 0.95), mat("top_blue", (66, 96, 150), 0.95), mat("top_grey", (136, 138, 144), 0.95), mat("top_purple", (110, 72, 150), 0.95)]
person("fan_0", skins[0], hairs[1], tops[0], jeans, white, "cheer", hood=True)
person("fan_1", skins[0], hairs[2], tops[1], track, white, "film", phone, height=0.97, long_hair=True)
person("fan_2", skins[1], hairs[0], tops[2], jeans, white, "cheer", cap=tops[3])
person("fan_3", skins[2], hairs[0], tops[3], track, red, "pockets", hood=True, height=1.04)
person("fan_4", skins[0], hairs[3], tops[6], jeans, black, "film", phone, height=0.94, long_hair=True)
person("fan_5", skins[2], hairs[1], tops[4], khaki, black, "crossed", height=1.02)
person("fan_6", skins[1], hairs[0], tops[5], track, white, "film", phone, hood=True)
person("fan_7", skins[0], hairs[1], tops[0], khaki, white, "stand", cap=white, height=0.98)
person("fan_8", skins[0], hairs[2], tops[5], jeans, red, "cheer", height=0.93, long_hair=True)
person("fan_9", skins[2], hairs[0], tops[1], jeans, black, "pockets", cap=red, height=1.03)
kit.save("blocks")
