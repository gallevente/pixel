"""Where you start: your parents' driveway.
Run: blender --background --factory-startup --python art/build_home.py
Same axes as build_blocks.py: the camera looks towards +Y, fronts face -Y."""
import math
import os
import random
import sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit
from kit import Batch, mat
from scenery import blob, ground, lettering, pane, tall_grass, tree, tufts

# --- Driveway ---------------------------------------------------------------
kit.reset()
random.seed(11)
grass = mat("grass", (82, 104, 64), 1.0)
grass2 = mat("grass_light", (104, 124, 74), 1.0)
weed = mat("weed", (120, 142, 80), 1.0)
slab = mat("slab", (146, 142, 136), 0.95)
slab2 = mat("slab_dark", (124, 120, 116), 0.95)
oil = mat("oil", (58, 56, 58), 0.35)
plaster = mat("plaster", (206, 190, 158), 0.95)
plinth = mat("plinth", (124, 116, 110), 0.95)
roof = mat("roof", (158, 84, 62), 0.9)
roof2 = mat("roof_dark", (116, 64, 52), 0.9)
window = mat("window", (52, 70, 92), 0.12)
lit = mat("window_lit", (255, 206, 130), 0.5, glow=0.9)
warm = mat("curtain_lit", (232, 160, 92), 0.9, glow=0.4)
cold = mat("curtain", (204, 198, 190), 1.0)
frame = mat("frame", (226, 222, 212), 0.8)
shutter = mat("shutter", (86, 116, 104), 0.9)
wood = mat("wood", (138, 100, 68), 0.95)
wood2 = mat("wood_dark", (104, 76, 54), 0.95)
hedge, hedge2 = mat("hedge", (62, 94, 54), 1.0), mat("hedge_light", (84, 118, 64), 1.0)
bark = mat("bark", (88, 72, 60), 1.0)
metal = mat("metal", (108, 112, 118), 0.5, 0.3)
red = mat("red", (196, 54, 46), 0.7)
blue = mat("blue", (66, 98, 148), 0.8)
yellow = mat("yellow", (232, 190, 62), 0.8)
pink = mat("pink", (222, 116, 150), 0.9)
black = mat("black", (32, 32, 38), 0.9)
white = mat("white", (228, 224, 214), 0.8)
skin = mat("skin", (214, 168, 134), 0.9)
soil = mat("soil", (84, 64, 50), 1.0)
porch = mat("lamp_glow", (255, 190, 100), 0.5, glow=2.5)


def stain(b, x, y, r, z, m):
    b.quad([(x + math.cos(math.tau * k / 12) * r * random.uniform(0.8, 1.1), y + math.sin(math.tau * k / 12) * r * 0.7, z) for k in range(12)], m)


b = Batch()
ground(b, -70, 70, -30, 70, 0, grass)
for i in range(70):
    x, y = random.uniform(-20, 20), random.choice([random.uniform(2.9, 4.6), random.uniform(-14, -3)])
    blob(b, (x, y, -0.005), random.uniform(0.3, 0.9), grass2, 0.25, 0.05)
for i in range(10):
    for k in range(3):
        x, y = -10.4 + i * 1.6, -2.4 + k * 1.6
        b.box((x + 0.8, y + 0.8, 0.02 - 0.006 * ((i * 7 + k * 3) % 3)), (1.55, 1.55, 0.08), slab2 if (i * 2 + k) % 5 == 0 else slab)
        for _ in range(2):  # weeds in the joints
            if random.random() < 0.6:
                tall_grass(b, x + random.uniform(0, 1.6), y, weed, 4, 0.10)
for i in range(44):  # edging
    b.box((-10.4 + i * 0.37, 2.52, 0.05), (0.33, 0.14, 0.16), plinth)
for x, y, r in ((-0.9, 0.2, 0.42), (-0.3, -0.5, 0.2), (1.8, 0.6, 0.26), (3.0, -1.2, 0.16)):
    stain(b, x, y, r, 0.064, oil)
for k in range(5):  # stepping stones to the door
    b.cyl((0.5 + 0.1 * (k % 2), 2.85 + k * 0.42, 0), (0.5 + 0.1 * (k % 2), 2.85 + k * 0.42, 0.04), 0.24, 0.22, slab2, 8)
for _ in range(240):
    x, y = random.uniform(-16, 16), random.choice([random.uniform(2.8, 5.0), random.uniform(2.8, 5.0), random.uniform(-12, -2.6)])
    tall_grass(b, x, y, random.choice([weed, grass2]), 4, 0.16)
for _ in range(34):  # daisies and dandelions
    x, y = random.uniform(-14, 14), random.choice([random.uniform(2.9, 4.6), random.uniform(-9, -3)])
    tall_grass(b, x, y, weed, 3, 0.10)
    for k in range(4):
        b.box((x + random.uniform(-0.12, 0.12), y + random.uniform(-0.1, 0.1), 0.06), (0.035, 0.035, 0.018), random.choice([white, white, yellow]))
b.build("ground")


def house(b, cx, y, w, d, wall, tiles, eave=3.4, ridge=6.2):
    """Walls, plinth and a roof with thickness."""
    b.box((cx, y + d / 2, eave / 2), (w, d, eave), wall)
    b.box((cx, y + d / 2, 0.25), (w + 0.12, d + 0.12, 0.5), plinth)
    x0, x1, mid = cx - w / 2 - 0.45, cx + w / 2 + 0.45, y + d / 2
    low = eave - 0.10
    for edge, out in ((y - 0.6, -1), (y + d + 0.6, 1)):
        b.box((cx, edge, low + 0.07), (w + 0.9, 0.04, 0.16), frame)
        b.cyl((x0, edge + out * 0.07, low + 0.03), (x1, edge + out * 0.07, low + 0.03), 0.07, 0.07, metal, 6)
    # the roof is one solid piece, so its tiles always face outwards
    o, s = len(b.v), b._slot(tiles)
    for x in (x0, x1):
        b.v += [(x, y - 0.6, low), (x, mid, ridge), (x, y + d + 0.6, low), (x, y + d + 0.6, low + 0.16), (x, mid, ridge + 0.16), (x, y - 0.6, low + 0.16)]
    b.f += [(tuple(o + i for i in q), s) for q in ((0, 6, 11, 5), (5, 11, 10, 4), (4, 10, 9, 3), (3, 9, 8, 2), (2, 8, 7, 1), (1, 7, 6, 0), (0, 5, 4, 1), (1, 4, 3, 2), (6, 7, 10, 11), (7, 8, 9, 10))]
    for x in (cx - w / 2, cx + w / 2):
        b.quad([(x, y, eave - 0.05), (x, y + d, eave - 0.05), (x, mid, ridge - 0.1)], wall)
    b.box((cx, mid, ridge + 0.16), (w + 0.94, 0.26, 0.14), roof2)


b = Batch()
W, D, Y = 11.0, 7.0, 5.4
house(b, -1.0, Y, W, D, plaster, roof)
for k, (x, glass) in enumerate(((-4.8, window), (-2.2, lit), (3.0, window))):
    pane(b, x, 1.95, 1.5, 1.2, glass, frame, plinth, y=Y, curtain=warm if glass is lit else cold, depth=0.09)
    for s in (-1, 1):  # shutters
        b.box((x + s * 1.08, Y - 0.04, 1.95), (0.46, 0.06, 1.34), shutter)
        for i in range(7):
            b.box((x + s * 1.08, Y - 0.08, 1.48 + i * 0.155), (0.36, 0.03, 0.05), shutter)
    b.box((x, Y - 0.26, 1.16), (1.5, 0.26, 0.20), wood2)
    for i in range(7):
        blob(b, (x - 0.62 + i * 0.21, Y - 0.27, 1.32), 0.12, (red, hedge2, pink, hedge, yellow)[(i + k) % 5], 0.3)
b.cyl((3.35, Y - 0.05, 1.42), (3.35, Y - 0.05, 1.62), 0.10, 0.07, black, 7)        # the cat, judging you
b.cyl((3.35, Y - 0.05, 1.62), (3.35, Y - 0.05, 1.76), 0.065, 0.055, black, 7)
for s in (-1, 1):
    b.cyl((3.35 + s * 0.035, Y - 0.05, 1.74), (3.35 + s * 0.045, Y - 0.05, 1.82), 0.022, 0.002, black, 3)
b.box((0.5, Y - 0.05, 1.45), (1.24, 0.14, 2.42), frame)                              # front door
b.box((0.5, Y - 0.11, 1.40), (0.98, 0.10, 2.24), wood2)
for z in (0.78, 1.28):
    b.box((0.5, Y - 0.17, z), (0.66, 0.03, 0.36), wood)
b.quad([(0.22, Y - 0.17, 1.66), (0.78, Y - 0.17, 1.66), (0.78, Y - 0.17, 2.26), (0.22, Y - 0.17, 2.26)], lit)
b.box((0.5, Y - 0.18, 1.96), (0.04, 0.03, 0.6), wood2)
b.box((0.88, Y - 0.20, 1.30), (0.05, 0.08, 0.16), metal)
for k in range(2):
    b.box((0.5, Y - 0.5 - k * 0.30, 0.22 - k * 0.12), (2.0 + k * 0.1, 1.0, 0.14), slab)
b.box((0.5, Y - 0.62, 0.305), (0.9, 0.45, 0.02), red)                                 # doormat
b.box((0.5, Y - 0.55, 2.98), (2.2, 1.2, 0.08), roof)                                  # little roof over it
b.box((0.5, Y - 1.15, 2.92), (2.24, 0.06, 0.14), frame)
for s in (-1, 1):
    b.cyl((0.5 + s * 1.0, Y, 2.35), (0.5 + s * 1.0, Y - 1.0, 2.90), 0.035, 0.035, wood2, 4)
b.cyl((1.35, Y - 0.14, 2.05), (1.35, Y - 0.14, 2.28), 0.07, 0.09, porch, 6)            # porch lamp
b.cyl((1.35, Y - 0.14, 2.28), (1.35, Y - 0.14, 2.36), 0.11, 0.03, black, 6)
b.box((-0.35, Y - 0.10, 1.55), (0.36, 0.16, 0.30), red)                               # letter box and number
b.box((-0.35, Y - 0.19, 1.62), (0.24, 0.02, 0.03), black)
b.box((-0.35, Y - 0.04, 2.0), (0.30, 0.04, 0.34), blue)
lettering(b, "7", -0.35, Y - 0.07, 1.90, 0.028, white)
for x in (-6.35, 4.35):                                                               # rain pipes
    b.cyl((x, Y - 0.08, 0.1), (x, Y - 0.08, 3.3), 0.05, 0.05, metal, 6)
b.box((2.2, Y + 2.6, 5.9), (0.75, 0.75, 1.5), roof2)                                  # chimney
b.box((2.2, Y + 2.6, 6.68), (0.9, 0.9, 0.10), plinth)
for s in (-1, 1):
    b.cyl((2.2 + s * 0.16, Y + 2.6, 6.7), (2.2 + s * 0.16, Y + 2.6, 6.95), 0.09, 0.08, roof, 6)
b.cyl((-4.5, Y + 0.6, 4.25), (-4.5, Y + 0.45, 4.95), 0.025, 0.025, metal, 4)           # satellite dish
b.cyl((-4.5, Y + 0.42, 4.98), (-4.5, Y + 0.30, 5.02), 0.10, 0.42, frame, 12)
for i in range(20):                                                                   # flower bed along the wall
    x = -6.2 + i * 0.28 if i < 12 else 1.9 + (i - 12) * 0.32
    b.box((x, Y - 0.34, 0.05), (0.32, 0.5, 0.10), soil)
    if random.random() < 0.8:
        blob(b, (x, Y - 0.34, 0.20), random.uniform(0.13, 0.22), random.choice([hedge, hedge2]), 0.25)
        b.box((x + 0.03, Y - 0.40, 0.42), (0.08, 0.08, 0.08), random.choice([red, yellow, pink, white]))
for i in range(12):                                                                   # something green has started climbing
    blob(b, (-6.0 + random.uniform(0, 0.9) + i * 0.02, Y - 0.04, 0.3 + i * 0.22), random.uniform(0.14, 0.26), hedge if i % 2 else hedge2, 0.3)
b.box((4.2, Y - 0.10, 0.95), (0.5, 0.2, 0.66), metal)                                 # meter cupboard
b.cyl((-3.5, Y - 0.10, 0.85), (-3.5, Y - 0.24, 0.85), 0.22, 0.22, hedge2, 12)           # garden hose
b.cyl((-3.5, Y - 0.22, 0.85), (-3.5, Y - 0.26, 0.85), 0.10, 0.10, black, 8)
b.build("house")

b = Batch()
for i in range(24):  # fence on the neighbours' side
    x = 5.4 + i * 0.40
    top = 1.42 - 0.07 * (i % 3 == 0)
    b.box((x, 6.5, top / 2 + 0.04), (0.32, 0.045, top), wood if i % 4 else wood2)
    b.quad([(x - 0.16, 6.478, top + 0.04), (x + 0.16, 6.478, top + 0.04), (x, 6.478, top + 0.18)], wood)
    if i % 6 == 0:
        b.box((x + 0.2, 6.56, 0.82), (0.12, 0.12, 1.66), wood2)
for z in (0.4, 1.15):
    b.box((10.0, 6.56, z), (9.8, 0.06, 0.10), wood2)
for i in range(24):  # hedge, trimmed by somebody in a hurry
    x = -7.4 - i * 0.5
    h = 1.15 + 0.10 * math.sin(i * 1.3)
    b.box((x, 6.0, h / 2), (0.52, 0.8, h), hedge)
    blob(b, (x, 5.85, h - 0.10), 0.46, hedge2 if i % 3 == 0 else hedge, 0.25, 0.7)
    blob(b, (x + 0.2, 5.62, h * 0.45), 0.42, hedge if i % 2 else hedge2, 0.25)
    tufts(b, (x, 5.9, h - 0.05), 0.50, hedge2, 9, 0.09, 0.6)
tree(b, bark, hedge, hedge2, 5.4, -9.6, 8.6)
tree(b, bark, hedge, hedge2, 4.6, 8.2, 8.4)
tree(b, bark, hedge2, hedge, 5.0, 13.0, 9.6)
# bits of family life
b.cyl((-7.4, 4.0, 0.62), (-7.4, 4.0, 0.86), 0.14, 0.34, black, 10)                      # barbecue
b.cyl((-7.4, 4.0, 0.86), (-7.4, 4.0, 1.04), 0.34, 0.16, red, 10)
for k in range(3):
    t = math.tau * k / 3
    b.cyl((-7.4 + math.cos(t) * 0.12, 4.0 + math.sin(t) * 0.12, 0.64), (-7.4 + math.cos(t) * 0.32, 4.0 + math.sin(t) * 0.32, 0.0), 0.02, 0.02, metal, 4)
b.cyl((7.6, 4.6, 0), (7.6, 4.6, 0.70), 0.03, 0.03, metal, 5)                           # table, chairs, parasol
b.cyl((7.6, 4.6, 0.70), (7.6, 4.6, 0.75), 0.60, 0.60, white, 14)
b.cyl((7.6, 4.6, 0.75), (7.6, 4.6, 2.2), 0.025, 0.025, wood2, 5)
for k in range(8):
    t0, t1 = math.tau * k / 8, math.tau * (k + 1) / 8
    b.quad([(7.6, 4.6, 2.45), (7.6 + math.cos(t0) * 1.3, 4.6 + math.sin(t0) * 1.3, 2.05), (7.6 + math.cos(t1) * 1.3, 4.6 + math.sin(t1) * 1.3, 2.05)], yellow if k % 2 else white)
for x, y in ((6.7, 4.3), (8.4, 5.0)):
    b.box((x, y, 0.42), (0.46, 0.46, 0.05), white)
    b.box((x + (0.2 if x > 7.6 else -0.2), y, 0.70), (0.05, 0.46, 0.52), white)
    for s in (-1, 1):
        for q in (-1, 1):
            b.cyl((x + s * 0.2, y + q * 0.2, 0), (x + s * 0.2, y + q * 0.2, 0.42), 0.02, 0.02, white, 4)
blob(b, (-5.0, 3.5, 0.13), 0.14, red, 0.0)                                            # a football
for x in (4.9, 5.75):                                                                 # bicycle against the house
    for k in range(12):
        t0, t1 = math.tau * k / 12, math.tau * (k + 1) / 12
        b.cyl((x + math.cos(t0) * 0.30, 5.18, 0.32 + math.sin(t0) * 0.30), (x + math.cos(t1) * 0.30, 5.18, 0.32 + math.sin(t1) * 0.30), 0.022, 0.022, black, 4, False)
for p, q in (((4.9, 0.32), (5.15, 0.78)), ((5.15, 0.78), (5.62, 0.80)), ((5.15, 0.36), (5.62, 0.80)), ((5.62, 0.95), (5.75, 0.32)), ((4.9, 0.32), (5.15, 0.36)), ((5.15, 0.36), (5.08, 0.88))):
    b.cyl((p[0], 5.18, p[1]), (q[0], 5.18, q[1]), 0.022, 0.022, blue, 5)
b.box((5.06, 5.18, 0.92), (0.24, 0.10, 0.05), black)
b.cyl((5.62, 4.98, 0.98), (5.62, 5.38, 0.98), 0.015, 0.015, metal, 4)
# the rest of the street
for cx, y, w, wall, tiles in ((-17.0, 14.0, 10.0, mat("plaster_grey", (178, 178, 170), 0.95), roof2),
                              (13.5, 15.0, 9.0, mat("plaster_rose", (204, 168, 148), 0.95), roof),
                              (-2.0, 24.0, 12.0, mat("plaster_green", (166, 180, 158), 0.95), roof),
                              (27.0, 16.0, 10.0, plaster, roof2),
                              (-31.0, 17.0, 11.0, mat("plaster_yellow", (212, 192, 140), 0.95), roof)):
    house(b, cx, y, w, 7.0, wall, tiles, 3.6, 6.8)
    for i in range(4):
        pane(b, cx - w * 0.36 + i * w * 0.24, 2.0, 1.1, 1.2, lit if (i + int(w)) % 3 == 0 else window, frame, plinth, y=y, curtain=cold)
    b.box((cx + 2.0, y + 2.4, 6.6), (0.7, 0.7, 1.4), roof2)
for i in range(15):
    x = -38 + i * 5.4 + random.uniform(-1, 1)
    y = 20 + random.uniform(-3, 8)
    if abs(x + 1) > 6:
        blob(b, (x, y, 3.6), random.uniform(1.8, 2.8), hedge if i % 2 else hedge2, 0.2)
        b.cyl((x, y, 0), (x, y, 3.0), 0.2, 0.15, bark, 5)
for x in (-24.0, 4.0, 32.0):                                                          # power poles
    b.cyl((x, 31, 0), (x, 31, 9.0), 0.14, 0.09, wood2, 6)
    b.box((x, 31, 8.5), (2.2, 0.12, 0.12), wood2)
sag = lambda f: 8.6 - 1.4 * (1 - (2 * f - 1) ** 2)
for s in (-0.9, 0.9):
    for x in (-24.0, 4.0):
        for k in range(8):
            b.cyl((x + s + 28 * k / 8, 31, sag(k / 8)), (x + s + 28 * (k + 1) / 8, 31, sag((k + 1) / 8)), 0.02, 0.02, black, 3, False)
far = mat("far_trees", (104, 128, 116), 1.0)
for i in range(34):
    blob(b, (-66 + i * 4.0, 52 + random.uniform(-2, 2), 0.5), random.uniform(3.0, 5.5), far, 0.2)
b.build("fence")

b = Batch()
for x, m in ((0.0, blue), (0.85, black)):
    b.box((x, 0, 0.55), (0.56, 0.56, 0.92), m, 1.12)
    b.box((x, 0, 1.06), (0.68, 0.70, 0.08), black)
    b.box((x, 0.04, 1.12), (0.60, 0.56, 0.06), m, 0.9)
    b.cyl((x - 0.26, 0.32, 1.02), (x + 0.26, 0.32, 1.02), 0.025, 0.025, black, 5)
    for s in (-1, 1):
        b.cyl((x + s * 0.24, 0.26, 0.10), (x + s * 0.30, 0.26, 0.10), 0.10, 0.10, black, 8)
b.box((0.0, -0.335, 0.72), (0.24, 0.01, 0.20), white)
b.build("bins")

b = Batch()  # garden gnome, quality control
for s in (-1, 1):
    b.box((s * 0.06, -0.04, 0.03), (0.09, 0.16, 0.06), black, 0.8)
b.cyl((0, 0, 0.04), (0, 0, 0.16), 0.12, 0.14, blue, 9)
b.cyl((0, 0, 0.15), (0, 0, 0.18), 0.145, 0.145, black, 9)
b.box((0, -0.14, 0.165), (0.05, 0.02, 0.04), yellow)
b.cyl((0, 0, 0.18), (0, 0, 0.30), 0.135, 0.10, red, 9)
b.cyl((0, 0, 0.28), (0, 0, 0.44), 0.09, 0.085, skin, 9)
b.cyl((0, -0.05, 0.20), (0, -0.06, 0.36), 0.02, 0.085, white, 7)
b.box((0, -0.10, 0.385), (0.035, 0.04, 0.035), skin)
for s in (-1, 1):
    b.box((s * 0.035, -0.082, 0.405), (0.016, 0.01, 0.02), black)
    b.cyl((s * 0.12, 0, 0.28), (s * 0.15, -0.10, 0.19), 0.035, 0.03, red, 5)
b.cyl((0, 0, 0.42), (0.01, 0.02, 0.58), 0.105, 0.06, red, 9)
b.cyl((0.01, 0.02, 0.58), (0.05, 0.04, 0.72), 0.06, 0.008, red, 7)
b.cyl((0.16, -0.12, 0.0), (0.16, -0.10, 0.36), 0.012, 0.012, wood, 4)
b.box((0.16, -0.10, 0.36), (0.11, 0.03, 0.05), metal)
b.build("gnome")

b = Batch()
b.box((0, 0, 0.15), (0.60, 0.28, 0.26), red)
b.box((0, 0, 0.295), (0.64, 0.32, 0.03), black)
for s in (-1, 1):  # opened trays full of spanners
    b.box((0, s * 0.22, 0.37), (0.58, 0.16, 0.06), red)
    b.box((0, s * 0.22, 0.405), (0.52, 0.11, 0.01), black)
    for i in range(6):
        b.box((-0.2 + i * 0.08, s * 0.22, 0.42), (0.03, 0.10, 0.03), (metal, yellow, metal, blue)[i % 4])
b.cyl((-0.18, 0, 0.46), (0.18, 0, 0.46), 0.018, 0.018, metal, 5)
for s in (-1, 1):
    b.cyl((s * 0.18, 0, 0.31), (s * 0.18, 0, 0.46), 0.015, 0.015, metal, 4)
for (x0, y0), (x1, y1), r in (((0.50, -0.16), (0.82, 0.02), 0.016), ((0.46, 0.10), (0.72, 0.18), 0.014), ((0.40, -0.34), (0.62, -0.30), 0.012)):
    b.cyl((x0, y0, 0.02), (x1, y1, 0.02), r, r, metal, 5)
    b.box((x1, y1, 0.02), (0.07, 0.06, 0.03), metal)
b.cyl((-0.55, 0.10, 0.0), (-0.55, 0.10, 0.11), 0.045, 0.045, white, 8)                 # mug
b.cyl((-0.50, -0.20, 0.0), (-0.50, -0.20, 0.24), 0.04, 0.04, blue, 8)                  # spray oil
b.cyl((-0.50, -0.20, 0.24), (-0.50, -0.20, 0.28), 0.015, 0.015, red, 5)
b.build("toolbox")

b = Batch()
for s in (-1, 1):
    for t in (-1, 1):
        b.cyl((s * 0.14, t * 0.14, 0), (s * 0.03, t * 0.03, 0.30), 0.018, 0.018, red, 4)
b.cyl((0, 0, 0.22), (0, 0, 0.40), 0.03, 0.03, metal, 5)
b.box((0, 0, 0.41), (0.14, 0.07, 0.04), metal)
b.build("stand")
kit.save("driveway")
