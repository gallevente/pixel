"""The rented warehouse, closed on all sides, and the two-post lift you can buy for it.
Run: blender --background --factory-startup --python art/build_warehouse.py

The camera looks towards +Y and stays inside: it needs about 10 m round the car, which stands in the middle.
The sun shines through real holes in the roof, so the skylights have to stay where the light hits the car."""
import math
import os
import random
import sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit
from kit import Batch, mat
from scenery import blob, ground, lettering, tree

kit.reset()
random.seed(9)
concrete = mat("concrete", (150, 146, 140), 0.7)
concrete2 = mat("concrete_dark", (126, 122, 118), 0.7)
joint = mat("joint", (84, 82, 82), 1.0)
brick = mat("brick", (170, 112, 88), 0.95)
brick2 = mat("brick_white", (196, 190, 180), 0.9)
sheet = mat("gdoor_sheet", (126, 140, 148), 0.7)
roofing = mat("gdoor_roof", (104, 110, 118), 0.8)
door_red = mat("gdoor_rust", (150, 70, 52), 0.8)
beam = mat("beam", (70, 92, 104), 0.6, 0.2)
steel = mat("steel", (112, 116, 122), 0.5, 0.3)
pipe = mat("duct", (170, 176, 182), 0.35, 0.5)
frame = mat("frame_dark", (48, 54, 60), 0.7)
wood = mat("wood", (158, 114, 74), 0.95)
wood2 = mat("wood_dark", (110, 80, 56), 0.95)
red = mat("red", (200, 56, 46), 0.6)
blue = mat("blue", (66, 98, 148), 0.7)
container = mat("gdoor_container", (52, 92, 132), 0.8)
yellow = mat("yellow", (228, 184, 60), 0.7)
orange = mat("orange", (226, 112, 44), 0.5)
green = mat("green", (78, 122, 90), 0.9)
rubber = mat("rubber", (36, 36, 40), 1.0)
paper = mat("paper", (228, 222, 206), 0.9)
black = mat("black", (34, 34, 40), 0.9)
white = mat("white", (220, 220, 214), 0.6)
oil = mat("oil", (58, 56, 58), 0.3)
card = mat("cardboard", (180, 142, 96), 1.0)
bottle_green = mat("glass_bottle", (92, 140, 92), 0.2)
couch = mat("couch", (128, 76, 60), 1.0)
rug = mat("rug", (132, 62, 66), 1.0)
tube = mat("tube", (255, 240, 206), 0.5, glow=3.0)
neon = mat("neon", (255, 92, 110), 0.5, glow=2.6)
exit_ = mat("sign_exit", (80, 220, 130), 0.5, glow=1.2)
screen = mat("screen", (120, 170, 220), 0.4, glow=0.9)
shaft = mat("light_shaft", (255, 236, 200), 1.0)
lit = mat("window_lit", (255, 204, 120), 0.5, glow=0.9)
window = mat("window", (50, 62, 82), 0.2)

X0, X1, Y0, Y1 = -14.0, 14.0, -12.5, 9.0        # inside of the walls
EAVE, RIDGE, MID = 6.2, 8.0, -1.75
SKY_X, SKY_Y = (-11.6, -4.6, 2.4, 9.4), (-5.1, 1.9)  # skylights: the light of each lands 5.2 m further back, 2.4 m to the left
SKY_W, SKY_D = 2.6, 1.7
SUN = (-0.260, 0.558, -0.788)                    # the same direction as the sun in garage.gd


def roof_z(y):
    return RIDGE - (RIDGE - EAVE) * (MID - y) / (MID - Y0) if y < MID else RIDGE - (RIDGE - EAVE) * (y - MID) / (Y1 - MID)


# --- Shell ------------------------------------------------------------------
b = Batch()
ground(b, X0, X1, Y0, Y1, 0.0, concrete2)
for i in range(8):
    for k in range(6):
        x, y = X0 + i * 3.5, Y0 + k * 3.6
        ground(b, x + 0.02, x + 3.48, y + 0.02, min(y + 3.58, Y1), 0.004, concrete if (i * 3 + k) % 4 else concrete2)
for x, y, r in ((-0.6, 0.2, 0.46), (0.7, -0.5, 0.22), (2.2, 1.2, 0.18), (-5.4, 3.0, 0.34), (-8.8, 2.6, 0.26), (5.0, -3.2, 0.5), (-3.0, -4.6, 0.3)):
    b.quad([(x + math.cos(math.tau * k / 12) * r * random.uniform(0.8, 1.1), y + math.sin(math.tau * k / 12) * r * 0.75, 0.009) for k in range(12)], oil)
for k in range(19):  # the bay where the lift goes
    for y in (-2.25, 2.25):
        ground(b, -2.85 + k * 0.3, -2.55 + k * 0.3, y - 0.07, y + 0.07, 0.008, black if k % 2 else yellow)
for k in range(15):
    for x in (-2.85, 2.85):
        ground(b, x - 0.07, x + 0.07, -2.25 + k * 0.3, -1.95 + k * 0.3, 0.008, yellow if k % 2 else black)
for x in (-13.2, -10.1, -7.1, -4.1):  # parking bays along the back
    ground(b, x - 0.05, x + 0.05, 1.2, 5.8, 0.008, white)
b.build("ground_floor")

b = Batch()


def wall(axis, at, u0, u1, holes, low=brick, face=1):
    """A wall along x or y with window holes (u, width, bottom, top). face: which side the inside is on."""
    def box(ua, ub, za, zb, m, deep=0.3, out=0.0):
        u, w, z, h = (ua + ub) / 2, ub - ua, (za + zb) / 2, zb - za
        pos = at - face * (deep / 2 - out)
        b.box((u, pos, z) if axis == "x" else (pos, u, z), (w, deep, h) if axis == "x" else (deep, w, h), m)
    spots = sorted(holes)
    bottom, top = min([h[2] for h in holes] or [3.0]), max([h[3] for h in holes] or [3.0])
    box(u0, u1, 0, 2.5, low)
    box(u0, u1, 2.5, bottom, low)
    box(u0, u1, 0.0, 0.30, concrete2, 0.34, 0.04)
    box(u0, u1, top, EAVE + (2.0 if axis == "y" else 0.0), sheet)
    edge = u0
    for u, w, z0, z1 in spots:
        box(edge, u - w / 2, bottom, top, low)
        edge = u + w / 2
        box(u - w / 2 - 0.06, u + w / 2 + 0.06, z0 - 0.08, z0, concrete2, 0.42, 0.06)
        for i in range(5):
            x = u - w / 2 + w * i / 4
            box(x - 0.03, x + 0.03, z0, z1, frame, 0.07, -0.10)
        for i in range(4):
            z = z0 + (z1 - z0) * i / 3
            box(u - w / 2, u + w / 2, z - 0.03, z + 0.03, frame, 0.07, -0.10)
        for i in range(4):  # panes that were repaired with whatever was there
            for k in range(3):
                if random.random() < 0.13:
                    a, c = u - w / 2 + w * i / 4, z0 + (z1 - z0) * k / 3
                    box(a, a + w / 4, c, c + (z1 - z0) / 3, random.choice([card, wood, sheet]), 0.03, -0.12)
    box(edge, u1, bottom, top, low)


wall("x", Y1, X0, X1, [(-11.9, 2.6, 2.9, 5.0), (-8.6, 2.6, 2.9, 5.0), (4.6, 2.6, 2.9, 5.0), (7.9, 2.6, 2.9, 5.0), (11.6, 2.6, 2.9, 5.0)], face=-1)
wall("x", Y0, X0, X1, [(-10.0, 2.6, 2.9, 5.0), (-3.0, 2.6, 2.9, 5.0), (4.0, 2.6, 2.9, 5.0), (10.0, 2.6, 2.9, 5.0)])
wall("y", X0, Y0, Y1, [(4.2, 2.6, 2.9, 5.0), (7.2, 2.2, 2.9, 5.0), (-9.0, 2.6, 2.9, 5.0)])
wall("y", X1, Y0, Y1, [(5.0, 2.6, 2.9, 5.0), (0.0, 2.6, 2.9, 5.0), (-7.0, 2.6, 2.9, 5.0)], face=-1)


def slab(x0, x1, y0, y1, m, deep=0.16):
    """A piece of roof that follows the slope."""
    o, s = len(b.v), b._slot(m)
    for x in (x0, x1):
        for y in (y0, y1):
            for d in (0.0, deep):
                b.v.append((x, y, roof_z(y) + d))
    b.f += [(tuple(o + i for i in q), s) for q in kit.BOX]


for edge0, edge1, sky in ((Y0 - 0.4, MID, SKY_Y[0]), (MID, Y1 + 0.4, SKY_Y[1])):
    slab(X0 - 0.3, X1 + 0.3, edge0, sky - SKY_D / 2, roofing)
    slab(X0 - 0.3, X1 + 0.3, sky + SKY_D / 2, edge1, roofing)
    left = X0 - 0.3
    for x in SKY_X:
        slab(left, x - SKY_W / 2, sky - SKY_D / 2, sky + SKY_D / 2, roofing)
        left = x + SKY_W / 2
        for i in range(5):
            slab(x - SKY_W / 2 + SKY_W * i / 4 - 0.025, x - SKY_W / 2 + SKY_W * i / 4 + 0.025, sky - SKY_D / 2, sky + SKY_D / 2, frame, 0.08)
        for y in (sky - SKY_D / 2, sky, sky + SKY_D / 2):
            slab(x - SKY_W / 2, x + SKY_W / 2, y - 0.025, y + 0.025, frame, 0.08)
    slab(left, X1 + 0.3, sky - SKY_D / 2, sky + SKY_D / 2, roofing)

for x in (-13.7, -7.0, 0.0, 7.0, 13.7):  # columns and trusses
    for y in (Y0 + 0.28, Y1 - 0.28):
        for dx in (-0.12, 0.12):
            b.box((x + dx, y, EAVE / 2), (0.03, 0.26, EAVE), beam)
        b.box((x, y, EAVE / 2), (0.24, 0.03, EAVE), beam)
        b.box((x, y, 0.04), (0.44, 0.44, 0.08), steel)
        b.box((x, y + (0.14 if y < 0 else -0.14), 1.0), (0.26, 0.02, 0.5), yellow)
    chord = EAVE - 0.18
    b.box((x, (Y0 + Y1) / 2, chord), (0.14, Y1 - Y0, 0.14), beam)
    for y0, y1 in ((Y0, MID), (MID, Y1)):
        b.cyl((x, y0, roof_z(y0) - 0.10), (x, y1, roof_z(y1) - 0.10), 0.08, 0.08, beam, 4)
    steps = 12
    for i in range(steps):
        ya, yb = Y0 + (Y1 - Y0) * i / steps, Y0 + (Y1 - Y0) * (i + 1) / steps
        b.cyl((x, ya, chord if i % 2 else roof_z(ya) - 0.1), (x, yb, roof_z(yb) - 0.1 if i % 2 else chord), 0.035, 0.035, beam, 4)
for y in (-10.5, -8.2, -3.4, 0.0, 4.6, 7.0):  # purlins
    b.box((0, y, roof_z(y) - 0.07), (X1 - X0, 0.08, 0.12), beam)
for x in (X0 + 1.0, ):  # heating that stopped in 1998
    b.cyl((X0, 7.6, 5.5), (X1, 7.6, 5.5), 0.26, 0.26, pipe, 12)
for i in range(13):
    b.cyl((X0 + 1 + i * 2.1, 7.6, 5.5), (X0 + 1.06 + i * 2.1, 7.6, 5.5), 0.285, 0.285, steel, 12)
for x in (-10.0, -2.0, 6.0):
    b.box((x, 7.45, 5.22), (0.5, 0.3, 0.10), steel)
b.cyl((X0 + 0.1, Y1 - 0.10, 2.72), (X1 - 0.1, Y1 - 0.10, 2.72), 0.03, 0.03, steel, 6)
# roller door in the left wall
b.box((X0 + 0.06, -0.9, 2.1), (0.10, 4.6, 4.2), door_red)
for k in range(14):
    b.box((X0 + 0.12, -0.9, 0.15 + k * 0.30), (0.04, 4.6, 0.04), frame)
for y in (-3.3, 1.5):
    b.box((X0 + 0.10, y, 2.2), (0.22, 0.16, 4.4), yellow)
b.cyl((X0 + 0.25, -3.3, 4.45), (X0 + 0.25, 1.5, 4.45), 0.24, 0.24, frame, 10)
# the small door, for people
b.box((-6.0, Y1 - 0.03, 1.08), (1.16, 0.10, 2.16), frame)
b.box((-6.0, Y1 - 0.09, 1.05), (0.98, 0.08, 2.08), green)
b.box((-6.0, Y1 - 0.14, 1.60), (0.40, 0.02, 0.50), window)
b.box((-5.62, Y1 - 0.17, 1.02), (0.12, 0.05, 0.05), steel)
b.box((-6.0, Y1 - 0.10, 2.42), (0.74, 0.12, 0.28), exit_)
lettering(b, "EXIT", -6.0, Y1 - 0.18, 2.33, 0.028, black)
b.build("room")

b = Batch()  # dusty light below every skylight
for x in SKY_X:
    for y in SKY_Y:
        top = [(x + sx * SKY_W / 2, y + sy * SKY_D / 2, roof_z(y + sy * SKY_D / 2)) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
        low = [(p[0] + SUN[0] * p[2] / -SUN[2], p[1] + SUN[1] * p[2] / -SUN[2], 0.03) for p in top]
        if low[2][1] > Y1:  # this one hits the wall first
            continue
        for i in range(4):
            j = (i + 1) % 4
            b.quad([low[i], low[j], top[j], top[i]], shaft)
b.build("shafts")


# --- Furniture --------------------------------------------------------------
def bottle(b, x, y, z, h, r, m, cap=None):
    b.cyl((x, y, z), (x, y, z + h * 0.72), r, r, m, 7)
    b.cyl((x, y, z + h * 0.72), (x, y, z + h), r, r * 0.4, cap or m, 7)


def tires(b, x, y, n, z=0.0):
    for i in range(n):
        r = 0.31 - 0.012 * (i % 2)
        dx, dy = random.uniform(-0.03, 0.03), random.uniform(-0.03, 0.03)
        b.cyl((x + dx, y + dy, z + 0.01 + i * 0.2), (x + dx, y + dy, z + 0.19 + i * 0.2), r, r, rubber, 16)
        b.cyl((x + dx, y + dy, z + 0.07 + i * 0.2), (x + dx, y + dy, z + 0.12 + i * 0.2), r + 0.01, r + 0.01, black, 16)
    b.cyl((x, y, z + n * 0.2), (x, y, z + n * 0.2 + 0.01), 0.18, 0.18, steel, 12)


def shelf(b, x, y, width=1.9):
    for z in (0.25, 0.85, 1.45, 2.05):
        b.box((x, y, z), (width, 0.5, 0.05), orange)
        at = x - width / 2 + 0.08
        while at < x + width / 2 - 0.34:
            kind = random.randrange(5)
            if kind == 0:
                w, h = random.uniform(0.26, 0.40), random.uniform(0.20, 0.40)
                b.box((at + w / 2, y, z + 0.03 + h / 2), (w, 0.36, h), card)
                b.box((at + w / 2, y - 0.185, z + 0.03 + h * 0.55), (w * 0.5, 0.01, h * 0.3), paper)
            elif kind == 1:
                w = 0.26
                b.box((at + w / 2, y, z + 0.19), (w * 0.9, 0.18, 0.32), random.choice([red, yellow, green]))
                b.cyl((at + w * 0.3, y, z + 0.35), (at + w * 0.3, y, z + 0.40), 0.025, 0.025, black, 6)
            elif kind == 2:
                w = 0.34
                for i in range(3):
                    bottle(b, at + 0.06 + i * 0.11, y - 0.05, z + 0.03, random.uniform(0.20, 0.28), 0.045, random.choice([red, blue, white, yellow, black]), steel)
            elif kind == 3:
                w = 0.28
                b.cyl((at + w / 2, y, z + 0.03), (at + w / 2, y, z + 0.25), 0.12, 0.12, steel, 10)
                b.cyl((at + w / 2, y, z + 0.09), (at + w / 2, y, z + 0.19), 0.123, 0.123, random.choice([blue, red, paper]), 10)
            else:
                w = 0.36
                b.box((at + w / 2, y, z + 0.11), (w * 0.92, 0.38, 0.17), random.choice([blue, red, yellow]))
                for i in range(4):
                    b.box((at + 0.07 + i * 0.07, y - 0.04, z + 0.21), (0.045, 0.16, 0.05), steel)
            at += w + 0.04
    for sx in (-1, 1):
        for sy in (-1, 1):
            b.box((x + sx * width / 2, y + sy * 0.22, 1.2), (0.06, 0.06, 2.4), blue)


b = Batch()
# shipping container, used as a storage room
b.box((-10.6, 7.45, 1.36), (6.0, 2.4, 2.56), container)
for x in (-13.6, -7.6):
    for y in (6.25, 8.65):
        b.box((x, y, 1.36), (0.16, 0.16, 2.72), blue)
for z in (0.10, 2.64):
    b.box((-10.6, 6.25, z), (6.1, 0.14, 0.16), blue)
    b.box((-7.6, 7.45, z), (0.14, 2.4, 0.16), blue)
lettering(b, "LANG LANG", -10.6, 6.23, 1.30, 0.088, white)
lettering(b, "TIRES  *  STILL ROUND", -10.6, 6.23, 0.86, 0.036, white)
for y in (6.95, 7.95):  # doors at the end
    b.box((-7.50, y, 1.36), (0.05, 0.94, 2.3), blue)
    b.cyl((-7.45, y + 0.2, 0.3), (-7.45, y + 0.2, 2.5), 0.02, 0.02, steel, 5)
tires(b, -12.6, 7.2, 4, 2.72)
tires(b, -11.8, 7.5, 3, 2.72)
b.box((-9.4, 7.3, 2.95), (1.2, 0.9, 0.45), card)
b.box((-8.5, 7.5, 2.88), (0.6, 0.6, 0.32), wood)
# workbench with everything in its place
BX, BY = -2.45, 8.50
b.box((BX, BY, 0.88), (4.2, 0.80, 0.09), wood)
b.box((BX, BY - 0.38, 0.78), (4.2, 0.03, 0.14), wood2)
for x in (-2.0, 0.0, 2.0):
    for y in (-0.3, 0.3):
        b.box((BX + x, BY + y, 0.43), (0.11, 0.11, 0.84), wood2)
b.box((BX, BY, 0.22), (4.0, 0.7, 0.05), wood2)
for i in range(4):
    b.box((BX + 1.45, BY - 0.34, 0.69 - i * 0.15), (0.90, 0.10, 0.13), red)
    b.box((BX + 1.45, BY - 0.40, 0.71 - i * 0.15), (0.36, 0.02, 0.02), steel)
for i, (w, h, m) in enumerate(((0.36, 0.28, card), (0.28, 0.22, blue), (0.34, 0.34, card), (0.40, 0.24, wood))):
    b.box((BX - 1.6 + i * 0.5, BY, 0.25 + h / 2), (w, 0.4, h), m)
b.box((BX - 1.7, BY - 0.26, 1.01), (0.22, 0.18, 0.18), blue)                            # vice
b.box((BX - 1.7, BY - 0.38, 1.06), (0.26, 0.05, 0.10), steel)
b.box((BX - 0.9, BY, 1.03), (0.46, 0.26, 0.22), red)                                    # small toolbox
b.cyl((BX - 1.05, BY, 1.18), (BX - 0.75, BY, 1.18), 0.014, 0.014, steel, 4)
b.box((BX + 1.5, BY + 0.08, 1.06), (0.52, 0.18, 0.28), black)                           # radio
for s in (-1, 1):
    b.cyl((BX + 1.5 + s * 0.15, BY - 0.02, 1.06), (BX + 1.5 + s * 0.15, BY - 0.03, 1.06), 0.085, 0.085, steel, 9)
b.cyl((BX + 1.7, BY + 0.08, 1.20), (BX + 1.95, BY + 0.08, 1.62), 0.006, 0.006, steel, 3)
b.cyl((BX + 0.3, BY - 0.2, 0.93), (BX + 0.3, BY - 0.2, 1.04), 0.045, 0.045, yellow, 8)     # coffee
for i, m in enumerate((bottle_green, red, blue, yellow, white)):
    bottle(b, BX + 0.55 + i * 0.12, BY + 0.2, 0.93, 0.24 + 0.03 * (i % 2), 0.04, m, white)
b.cyl((BX - 0.2, BY + 0.1, 0.93), (BX - 0.2, BY + 0.0, 1.35), 0.015, 0.015, steel, 4)       # lamp
b.cyl((BX - 0.2, BY - 0.02, 1.36), (BX - 0.2, BY - 0.16, 1.28), 0.04, 0.10, red, 8)
WY = Y1 - 0.05
b.box((BX, WY, 1.80), (3.9, 0.05, 1.10), wood)                                          # tool board
for i in range(8):
    h = 0.20 + i * 0.045
    x = BX - 1.75 + i * 0.14
    b.box((x, WY - 0.04, 2.02 - h * 0.2), (0.034, 0.02, h), steel)
    for s in (-1, 1):
        b.cyl((x, WY - 0.03, 2.02 - h * 0.2 + s * h / 2), (x, WY - 0.05, 2.02 - h * 0.2 + s * h / 2), 0.036, 0.036, steel, 7)
for i in range(7):
    x = BX - 0.50 + i * 0.10
    b.cyl((x, WY - 0.05, 2.12), (x, WY - 0.05, 2.00), 0.020, 0.024, (red, yellow)[i % 2], 6)
    b.cyl((x, WY - 0.05, 2.00), (x, WY - 0.05, 1.82), 0.008, 0.008, steel, 4)
for x, h in ((0.42, 0.42), (0.66, 0.34)):                                               # hammers
    b.box((BX + x, WY - 0.05, 1.94), (0.04, 0.03, h), wood2)
    b.box((BX + x, WY - 0.06, 1.94 + h / 2), (0.20, 0.06, 0.07), steel)
b.quad([(BX + 1.0, WY - 0.05, 2.10), (BX + 1.5, WY - 0.05, 2.02), (BX + 1.5, WY - 0.05, 1.95), (BX + 1.0, WY - 0.05, 1.90)], steel)
b.box((BX + 0.96, WY - 0.06, 2.0), (0.13, 0.04, 0.22), wood2)
for x, r, m in ((1.72, 0.13, black), (-1.5, 0.12, yellow), (-1.1, 0.12, black)):          # cables and belts on hooks
    b.cyl((BX + x, WY - 0.04, 1.52), (BX + x, WY - 0.07, 1.52), r, r, m, 12)
    b.cyl((BX + x, WY - 0.07, 1.52), (BX + x, WY - 0.08, 1.52), r * 0.6, r * 0.6, wood, 12)
for i in range(5):                                                                     # grips
    b.box((BX - 0.5 + i * 0.22, WY - 0.05, 1.52), (0.05, 0.03, 0.24), (red, blue, steel)[i % 3])
lettering(b, "FAST", BX, WY - 0.10, 3.60, 0.092, neon)                                   # neon above it
lettering(b, "ENOUGH", BX, WY - 0.10, 2.78, 0.092, neon)
b.box((BX, WY, 3.62), (4.0, 0.04, 1.9), frame)
# along the back wall to the right
b.box((1.35, 8.55, 0.95), (0.72, 0.70, 1.8), white)                                     # the fridge, the most important tool
b.box((1.35, 8.19, 1.30), (0.70, 0.02, 0.02), steel)
for z in (0.95, 1.52):
    b.box((1.10, 8.17, z), (0.03, 0.04, 0.28), steel)
for x, z, m in ((1.45, 1.60, red), (1.56, 1.44, yellow), (1.36, 1.05, blue), (1.55, 0.80, green)):
    b.box((x, 8.19, z), (0.12, 0.01, 0.09), m)
b.box((1.35, 8.55, 1.97), (0.46, 0.36, 0.24), yellow)
for i in range(6):
    bottle(b, 1.22 + (i % 3) * 0.12, 8.47 + (i // 3) * 0.14, 1.98, 0.24, 0.035, bottle_green)
shelf(b, 3.2, 8.6)
shelf(b, 5.3, 8.6)
# corner to sit down in
ground(b, 7.4, 11.4, 4.6, 7.6, 0.012, rug)
ground(b, 7.6, 11.2, 4.8, 7.4, 0.014, paper)
ground(b, 7.8, 11.0, 5.0, 7.2, 0.016, rug)
b.box((9.4, 8.0, 0.32), (2.3, 0.95, 0.34), couch)
b.box((9.4, 8.42, 0.68), (2.3, 0.24, 0.66), couch)
for s in (-1, 1):
    b.box((9.4 + s * 1.15, 8.0, 0.50), (0.24, 0.95, 0.62), couch)
    b.box((9.4 + s * 0.52, 7.92, 0.54), (1.0, 0.72, 0.15), couch)
b.box((8.8, 8.18, 0.78), (0.42, 0.16, 0.40), yellow)
b.box((9.4, 6.1, 0.16), (1.2, 0.8, 0.14), wood)                                         # table made of pallets
b.box((9.4, 6.1, 0.34), (1.2, 0.8, 0.14), wood)
b.box((9.2, 6.0, 0.43), (0.36, 0.36, 0.03), card)                                       # cold pizza
b.box((11.6, 5.2, 0.35), (0.6, 1.0, 0.70), wood2)
b.box((11.7, 5.2, 1.02), (0.12, 1.1, 0.66), black)
b.quad([(11.63, 4.70, 0.74), (11.63, 5.70, 0.74), (11.63, 5.70, 1.30), (11.63, 4.70, 1.30)], screen)
# left wall and between the cars
tires(b, -13.3, 5.0, 5)
tires(b, -13.2, 4.2, 3)
for x, y in ((-6.95, 8.45), (6.3, 8.45)):
    b.cyl((x, y, 0.0), (x, y, 0.88), 0.29, 0.29, (blue if x < -5 else red), 14)            # oil drums
    for z in (0.28, 0.58):
        b.cyl((x, y, z - 0.02), (x, y, z + 0.02), 0.305, 0.305, steel, 14)
    b.cyl((x, y, 0.88), (x, y, 0.89), 0.25, 0.25, black, 14)
b.cyl((-4.85, WY - 0.10, 0.45), (-4.85, WY - 0.10, 0.92), 0.09, 0.09, red, 9)               # fire extinguisher
b.cyl((-4.85, WY - 0.10, 0.92), (-4.85, WY - 0.10, 1.02), 0.05, 0.02, black, 7)
# on the floor round the car
b.box((3.6, 3.4, 0.48), (0.62, 0.46, 0.86), red)                                        # tool cart
for i in range(5):
    b.box((3.6, 3.16, 0.20 + i * 0.15), (0.56, 0.02, 0.12), red)
    b.box((3.6, 3.14, 0.22 + i * 0.15), (0.40, 0.02, 0.02), steel)
for i in range(6):
    b.box((3.40 + i * 0.08, 3.40, 0.93), (0.03, 0.22, 0.03), (steel, yellow)[i % 2])
for dx in (-0.25, 0.25):
    b.cyl((3.6 + dx, 3.22, 0.05), (3.6 + dx, 3.28, 0.05), 0.05, 0.05, black, 8)
b.cyl((-3.9, 6.2, 0.36), (-3.1, 6.2, 0.36), 0.20, 0.20, orange, 12)                        # compressor
for x in (-3.9, -3.1):
    b.cyl((x - 0.02, 6.2, 0.36), (x + 0.02, 6.2, 0.36), 0.206, 0.206, black, 12)
    b.cyl((x, 6.03, 0.10), (x, 6.09, 0.10), 0.10, 0.10, rubber, 10)
b.box((-3.5, 6.2, 0.66), (0.38, 0.24, 0.22), black)
HX, HY = 10.6, 2.6                                                                     # engine hoist, waiting for its first engine
for x in (-0.5, 0.5):
    b.box((HX + x, HY - 0.75, 0.10), (0.08, 1.6, 0.08), orange)
b.box((HX, HY, 0.10), (1.1, 0.10, 0.10), orange)
b.box((HX, HY, 0.95), (0.10, 0.12, 1.7), orange)
b.cyl((HX, HY, 1.78), (HX, HY - 1.40, 2.15), 0.05, 0.045, orange, 5)
b.cyl((HX, HY - 0.10, 0.8), (HX, HY - 0.65, 1.90), 0.045, 0.03, steel, 6)
b.cyl((HX, HY - 1.37, 2.10), (HX, HY - 1.37, 1.55), 0.012, 0.012, steel, 4)
b.box((HX, HY - 1.37, 1.50), (0.06, 0.05, 0.12), steel)
b.box((2.4, -2.75, 0.11), (0.78, 0.24, 0.10), red)                                      # trolley jack
b.cyl((2.00, -2.75, 0.15), (2.00, -2.75, 0.25), 0.08, 0.08, steel, 8)
b.cyl((2.78, -2.75, 0.13), (3.42, -2.62, 0.62), 0.02, 0.02, steel, 5)
for k, (x, y, w, h) in enumerate(((6.6, 3.4, 0.56, 0.44), (6.64, 3.38, 0.44, 0.34), (7.2, 3.1, 0.50, 0.38))):
    z = 0.44 if k == 1 else 0.0
    b.box((x, y, z + h / 2), (w, w * 0.9, h), card)
    b.box((x, y, z + h + 0.001), (w * 0.2, w * 0.9, 0.004), paper)
for k in range(5):                                                                     # pallets
    b.box((11.8, 0.6, 0.07 + k * 0.15), (1.2, 0.9, 0.03), wood)
    for dx in (-0.5, 0.0, 0.5):
        b.box((11.8 + dx, 0.6, 0.02 + k * 0.15), (0.10, 0.9, 0.08), wood2)
for x, y in ((-3.6, -2.4), (3.3, 2.2)):                                                  # cones
    b.box((x, y, 0.02), (0.30, 0.30, 0.03), black)
    b.cyl((x, y, 0.03), (x, y, 0.50), 0.11, 0.025, orange, 9)
    b.cyl((x, y, 0.24), (x, y, 0.34), 0.072, 0.052, white, 9)
pts = [(-2.2, 8.0), (-2.6, 6.9), (-1.9, 5.6), (-1.2, 4.4), (-1.5, 3.1), (-0.8, 2.2)]         # extension lead
for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
    b.cyl((x0, y0, 0.018), (x1, y1, 0.018), 0.016, 0.016, yellow, 4)
b.build("furniture")

b = Batch()  # lamps that hang over the work
for x, y in ((-7.0, 3.2), (0.0, 1.4), (7.0, 3.2), (-7.0, -5.0), (3.5, -6.5)):
    b.cyl((x, y, 4.35), (x, y, 6.4), 0.014, 0.014, black, 4)
    b.cyl((x, y, 4.22), (x, y, 4.40), 0.10, 0.07, black, 8)
    b.cyl((x, y, 4.22), (x, y, 3.98), 0.10, 0.38, green, 12, False)
    b.cyl((x, y, 4.00), (x, y, 3.97), 0.13, 0.13, tube, 8)
b.build("lamps")

b = Batch()  # what you see through the windows
leaf, leaf_l, bark = mat("leaf", (74, 96, 56), 1.0), mat("leaf_light", (102, 122, 68), 1.0), mat("bark", (82, 66, 56), 1.0)
grey = mat("wall_grey", (140, 140, 142), 0.95)
ground(b, -70, 70, 9.4, 70, -0.1, mat("asphalt", (92, 92, 98), 0.95))
ground(b, -70, -14.4, -30, 9.4, -0.1, mat("asphalt", (92, 92, 98), 0.95))
for x in (-13.0, -6.0, 6.0, 12.0):
    tree(b, bark, leaf, leaf_l, 7.5, x, 14.0)
for cx, cy, w, h in ((-24.0, 34.0, 20.0, 16.0), (0.0, 40.0, 22.0, 20.0), (24.0, 34.0, 20.0, 16.0)):
    b.box((cx, cy, h / 2), (w, 8.0, h), grey)
    for i in range(int(w / 3)):
        for k in range(int(h / 2.9)):
            px, pz = cx - w / 2 + 1.6 + i * 3, 1.9 + k * 2.9
            b.box((px, cy - 4.0, pz), (1.6, 0.06, 1.2), lit if random.random() < 0.25 else window)
for k, cy in enumerate((-14.0, 8.0)):
    b.box((-36.0, cy, 7.0), (8.0, 18.0, 14.0), grey)
    for i in range(5):
        for f in range(4):
            b.box((-31.97, cy - 7.0 + i * 3.4, 2.0 + f * 3.0), (0.06, 1.6, 1.2), lit if (i + f + k) % 4 == 0 else window)
b.build("outside")

# --- Butterfly two-post lift ------------------------------------------------
# Black posts, orange arms. The game slides "lift_arms" up and down, see _process() in garage.gd.
# In the model the pads are at z = 0, so the arms can be put exactly under any car.
satin = mat("lift_black", (38, 38, 44), 0.35)
arm = mat("lift_orange", (238, 112, 34), 0.45)
POST = 1.62
b = Batch()
b.box((0, 0, 0.025), (0.46, 2 * POST, 0.05), satin)                                      # floor channel with the cables
for s in (-1, 1):
    b.box((0, s * POST, 0.02), (0.62, 0.60, 0.04), satin)
    for x in (-0.25, 0.25):
        for y in (-0.22, 0.22):
            b.cyl((x, s * POST + y, 0.04), (x, s * POST + y, 0.075), 0.03, 0.03, steel, 6)  # anchor bolts
        # gussets from the plate to the post
        k = 1 if x > 0 else -1
        b.quad([(k * 0.17, s * (POST + 0.14), 0.04), (k * 0.30, s * (POST + 0.14), 0.04), (k * 0.17, s * (POST + 0.14), 0.36)], satin)
    # the post is a channel, open towards the car
    b.box((0, s * (POST + 0.13), 1.48), (0.36, 0.05, 2.90), satin)
    for x in (-0.165, 0.165):
        b.box((x, s * (POST + 0.01), 1.48), (0.035, 0.28, 2.90), satin)
        b.box((x * 0.72, s * (POST - 0.12), 1.48), (0.09, 0.02, 2.90), satin)
    b.box((0, s * (POST + 0.02), 2.95), (0.42, 0.36, 0.06), satin)
    b.box((0, s * (POST + 0.06), 1.48), (0.10, 0.04, 2.80), steel)                        # cylinder inside
    for x in (-0.07, 0.07):                                                              # cups for the spare adapters
        b.cyl((x + 0.06, s * (POST - 0.26), 0.05), (x + 0.06, s * (POST - 0.26), 0.17), 0.045, 0.045, steel, 9)
y = -(POST + 0.165)
for i, c in enumerate("BUTTERFLY"):                                                      # written down the post
    lettering(b, c, 0, y, 2.42 - i * 0.19, 0.021, white)
lettering(b, "4.2T", 0, y, 0.60, 0.012, arm)
b.box((0.30, -(POST + 0.02), 1.38), (0.22, 0.22, 0.34), steel)                           # motor and oil tank
b.cyl((0.30, -(POST + 0.02), 1.55), (0.30, -(POST + 0.02), 1.82), 0.09, 0.09, satin, 10)
b.box((0.30, -(POST + 0.02), 1.02), (0.26, 0.24, 0.36), satin)
b.cyl((0.42, -(POST + 0.06), 1.50), (0.60, -(POST + 0.06), 1.60), 0.014, 0.014, steel, 5)
b.cyl((0.60, -(POST + 0.06), 1.60), (0.63, -(POST + 0.06), 1.62), 0.03, 0.03, red, 6)
b.cyl((0.36, -(POST + 0.14), 1.40), (0.36, -(POST + 0.16), 1.40), 0.03, 0.03, exit_, 8)
for (x0, z0), (x1, z1) in (((0.30, 0.84), (0.34, 0.50)), ((0.34, 0.50), (0.26, 0.20)), ((0.26, 0.20), (0.18, 0.05))):
    b.cyl((x0, -(POST - 0.02), z0), (x1, -(POST - 0.02), z1), 0.018, 0.018, black, 5)
b.build("lift_base")

b = Batch()
PAD = ((0.74, 0.60), (-0.66, 0.60))                                                     # where the sills of a car are strongest
for s in (-1, 1):
    hub = (0.0, s * (POST - 0.20))
    b.box((0, s * (POST - 0.04), 0.16), (0.21, 0.16, 0.78), arm)                         # carriage in the post
    b.box((0, s * (POST - 0.17), -0.10), (0.30, 0.16, 0.04), arm)
    b.box((0, s * (POST - 0.17), -0.22), (0.30, 0.16, 0.04), arm)
    for x, y in PAD:
        start = (math.copysign(0.10, x), hub[1])
        end = (x, s * y)
        dx, dy = end[0] - start[0], end[1] - start[1]
        n = math.hypot(dx, dy)
        ux, uy = dx / n, dy / n
        px, py = -uy, ux
        b.cyl((start[0], start[1], -0.25), (start[0], start[1], -0.06), 0.035, 0.035, steel, 8)

        def bar(f0, f1, wide, z0, z1, m):
            """A stretch of arm between two fractions of its length."""
            o, slot = len(b.v), b._slot(m)
            for f in (f0, f1):
                for w in (-wide, wide):
                    for z in (z0, z1):
                        b.v.append((start[0] + dx * f + px * w, start[1] + dy * f + py * w, z))
            b.f += [(tuple(o + i for i in q), slot) for q in kit.BOX]

        bar(-0.04, 0.62, 0.060, -0.21, -0.11, arm)                                       # outer tube
        bar(0.50, 1.04, 0.042, -0.195, -0.125, arm)                                      # inner tube slides in it
        bar(0.40, 0.54, 0.045, -0.11, -0.098, black)
        b.cyl((end[0], end[1], -0.20), (end[0], end[1], -0.04), 0.030, 0.030, steel, 8)
        b.cyl((end[0], end[1], -0.12), (end[0], end[1], -0.10), 0.062, 0.062, arm, 10)
        b.cyl((end[0], end[1], -0.045), (end[0], end[1], 0.0), 0.075, 0.075, rubber, 12)    # rubber pad
        mid = (start[0] + dx * 0.30, start[1] + dy * 0.30)
        for a, c in (((-0.06, 0.060), (-0.03, 0.115)), ((-0.03, 0.115), (0.05, 0.115)), ((0.05, 0.115), (0.08, 0.060))):  # wire handle
            b.cyl((mid[0] + ux * a[0] + px * a[1], mid[1] + uy * a[0] + py * a[1], -0.13), (mid[0] + ux * c[0] + px * c[1], mid[1] + uy * c[0] + py * c[1], -0.13), 0.009, 0.009, arm, 4)
b.build("lift_arms")
kit.save("warehouse")