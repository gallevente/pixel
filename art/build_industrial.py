"""The Industrial zone: four kinds of road, a railway track, factories and props for district 2.
Run: blender --background --factory-startup --python art/build_industrial.py
The road runs along X, the camera looks towards +Y, so fronts face -Y.
The start light, flags, lines and the crowd come from build_blocks.py."""
import math
import os
import random
import sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit
from kit import Batch, mat
from scenery import blob, bush, ground, lettering, pane, tall_grass

kit.reset()
random.seed(11)
asphalt, patch = mat("asphalt_yard", (60, 62, 70), 0.95), mat("asphalt_patch", (44, 46, 54), 0.95)
lot = mat("asphalt_lot", (76, 76, 82), 0.95)
slab = [mat("slab_a", (134, 132, 126), 0.95), mat("slab_b", (122, 120, 116), 0.95), mat("slab_c", (144, 140, 132), 0.95)]
tar = mat("tar", (52, 52, 56), 0.9)
cobble, cobble_edge = mat("cobble", (120, 112, 106), 0.9), mat("cobble_edge", (138, 130, 122), 0.9)
gravel, rut = mat("gravel", (142, 130, 112), 1.0), mat("gravel_rut", (112, 101, 86), 1.0)
ballast = mat("gravel_ballast", (96, 90, 86), 1.0)
pebble = mat("pebble", (164, 154, 138), 1.0)
skid = mat("skid", (38, 39, 46), 0.9)
paint, yellow = mat("road_paint", (190, 186, 172), 0.9), mat("yellow", (214, 168, 44), 0.8)
curb, joint = mat("curb", (126, 124, 122), 0.95), mat("joint", (74, 72, 74), 1.0)
grass, grass2, weed = mat("grass", (76, 84, 58), 1.0), mat("grass_light", (100, 104, 66), 1.0), mat("weed", (116, 120, 70), 1.0)
brick = [mat("brick_red", (138, 78, 62), 0.95), mat("brick_dark", (104, 66, 58), 0.95)]
sheet = [mat("gdoor_grey", (132, 140, 146), 0.8), mat("gdoor_teal", (70, 104, 108), 0.8), mat("gdoor_sand", (168, 152, 120), 0.85)]
wall, seam = mat("wall_grey", (138, 136, 134), 0.95), mat("seam", (86, 84, 88), 1.0)
roof = mat("roof_sheet", (74, 78, 86), 0.9)
metal, dark = mat("metal", (88, 94, 100), 0.6, 0.2), mat("black", (28, 28, 34), 0.9)
rust, rust2 = mat("rust", (126, 72, 44), 1.0), mat("rust_dark", (88, 54, 40), 1.0)
rail = mat("rail", (150, 138, 128), 0.4, 0.5)
wood = mat("wood_pallet", (148, 112, 76), 0.95)
white, red = mat("white", (220, 218, 210), 0.8), mat("red", (186, 50, 46), 0.8)
orange, blue, green = mat("orange", (206, 108, 40), 0.8), mat("blue", (54, 88, 142), 0.8), mat("green", (64, 112, 84), 0.8)
boxes = [mat("gdoor_c_blue", (52, 88, 136), 0.8), mat("gdoor_c_rust", (150, 78, 46), 0.85), mat("gdoor_c_green", (66, 106, 86), 0.8), mat("gdoor_c_grey", (150, 152, 152), 0.8), mat("gdoor_c_red", (148, 48, 46), 0.8), mat("gdoor_c_sand", (186, 160, 104), 0.85)]
window = mat("window", (40, 50, 68), 0.12)
lit, lit2 = mat("window_lit", (255, 204, 120), 0.5, glow=1.1), mat("window_tube", (196, 226, 214), 0.5, glow=0.95)
broken = mat("window_board", (92, 80, 70), 1.0)
frame = mat("frame", (70, 78, 84), 0.8)
lamp, tube = mat("lamp_glow", (255, 176, 80), 0.5, glow=4.0), mat("tube_glow", (206, 244, 226), 0.5, glow=3.0)
beacon = mat("beacon", (255, 46, 36), 0.5, glow=4.0)
ink = mat("sign_ink", (30, 32, 42), 0.9)
glow_yellow, glow_white = mat("sign_yellow", (244, 200, 60), 0.5, glow=1.0), mat("sign_white", (250, 246, 232), 0.5, glow=1.2)
tag = mat("tag_pink", (206, 84, 140), 0.9)

# --- 40 m of road, in four kinds ---------------------------------------------
SEG = 40.0


def stripes(b, every=8, dash=3.5, material=paint):
    for x in range(0, 40, every):
        ground(b, x + 1, x + 1 + dash, -0.09, 0.09, 0.013, material)


b = Batch()  # asphalt that ninety trucks a night drive over
ground(b, 0, SEG, -4.2, 4.2, 0, asphalt)
stripes(b)
for s in (-1, 1):
    ground(b, 0, SEG, s * 4.0 - 0.06, s * 4.0 + 0.06, 0.012, paint)
    for lane in (1.35, 2.65):  # two ruts per lane
        ground(b, 0, SEG, s * lane - 0.24, s * lane + 0.24, 0.004, patch)
for x, y, w, d in ((3, -2.2, 6.5, 1.5), (14, 2.4, 3.0, 2.2), (22, -0.8, 7.0, 0.9), (33, 1.8, 4.2, 1.4)):
    ground(b, x, x + w, y - d / 2, y + d / 2, 0.007, patch)
    for e in (-1, 1):
        ground(b, x - 0.04, x + w + 0.04, y + e * d / 2 - 0.03, y + e * d / 2 + 0.03, 0.009, skid)
for x, y, n in ((9.0, 3.1, 8), (26.0, -3.1, 10)):
    for e in (0, 0.34, 1.7, 2.04):  # double tires leave double marks
        ground(b, x, x + n, y - 0.09 - e, y + 0.09 - e, 0.011, skid)
b.build("road_asphalt")

b = Batch()  # concrete slabs with tar in the joints
for i in range(8):
    for k in range(2):
        x, y = i * 5.0, -4.2 + k * 4.2
        ground(b, x, x + 5, y, y + 4.2, 0, random.choice(slab))
for i in range(8):
    ground(b, i * 5 - 0.05, i * 5 + 0.05, -4.2, 4.2, 0.006, tar)
ground(b, 0, SEG, -0.05, 0.05, 0.006, tar)
for _ in range(9):  # cracks, filled
    x, y, a = random.uniform(1, 38), random.uniform(-3.8, 3.8), random.uniform(0, math.tau)
    for _ in range(6):
        x1, y1 = x + math.cos(a) * 0.55, y + math.sin(a) * 0.42
        if abs(y1) > 4.1 or not 0 < x1 < 40:
            break
        nx, ny = -math.sin(a) * 0.028, math.cos(a) * 0.028
        b.quad([(x - nx, y - ny, 0.007), (x1 - nx, y1 - ny, 0.007), (x1 + nx, y1 + ny, 0.007), (x + nx, y + ny, 0.007)], tar)
        x, y, a = x1, y1, a + random.uniform(-0.7, 0.7)
for x, y, w, d in ((8, -2.0, 2.4, 1.3), (28, 2.2, 3.2, 1.6)):  # oil
    b.quad([(x + math.cos(math.tau * k / 12) * w / 2 * random.uniform(0.8, 1.1), y + math.sin(math.tau * k / 12) * d / 2 * random.uniform(0.8, 1.1), 0.005) for k in range(12)], mat("oil_stain", (84, 82, 82), 0.6))
for s in (-1, 1):
    ground(b, 0, SEG, s * 4.0 - 0.06, s * 4.0 + 0.06, 0.012, yellow)
b.build("road_concrete")

b = Batch()  # cobbles, older than everybody here
ground(b, 0, SEG, -4.2, 4.2, 0, cobble)
for s in (-1, 1):
    ground(b, 0, SEG, s * 3.95 - 0.22, s * 3.95 + 0.22, 0.006, cobble_edge)
for y in (-0.72, 0.72):  # rails of a works railway that stopped running in 1987
    b.box((SEG / 2, y, 0.004), (SEG, 0.07, 0.02), rail)
    b.box((SEG / 2, y + (0.07 if y < 0 else -0.07), 0.002), (SEG, 0.05, 0.016), dark)
for x, y, w, d in ((12, 2.4, 3.4, 1.8), (31, -2.6, 2.6, 1.5)):  # holes, filled with asphalt
    ground(b, x, x + w, y - d / 2, y + d / 2, 0.008, patch)
for _ in range(40):
    tall_grass(b, random.uniform(0, 40), random.choice([random.uniform(3.6, 4.15), random.uniform(-4.15, -3.6), random.uniform(-0.1, 0.1)]), weed, 2, 0.07)
b.build("road_cobbles")

b = Batch()  # gravel, with two ruts per lane
ground(b, 0, SEG, -4.2, 4.2, 0, gravel)
for s in (-1, 1):
    for lane in (1.3, 2.7):
        ground(b, 0, SEG, s * lane - 0.26, s * lane + 0.26, 0.005, rut)
for _ in range(150):
    x, y, r = random.uniform(0, 40), random.uniform(-4.1, 4.1), random.uniform(0.025, 0.07)
    b.box((x, y, r * 0.4), (r * 2, r * 1.6, r), random.choice([pebble, ballast, pebble]), 0.7)
for _ in range(70):
    tall_grass(b, random.uniform(0, 40), random.choice([random.uniform(-0.35, 0.35), random.uniform(3.6, 4.2), random.uniform(-4.2, -3.6)]), random.choice([weed, grass2]), 4, 0.15)
b.build("road_gravel")

# --- What lies beside the road, the same everywhere ----------------------------
b = Batch()
for s in (-1, 1):
    for i in range(20):  # curb of painted concrete blocks
        b.box((i * 2 + 1, s * 4.34, 0.07), (1.96, 0.26, 0.16), yellow if i % 2 and s > 0 else curb)
    for i in range(16):
        x = i * 2.5
        ground(b, x, x + 2.5, *sorted((s * 4.47, s * 6.70)), 0.10, random.choice(slab))
        ground(b, x - 0.015, x + 0.015, *sorted((s * 4.47, s * 6.70)), 0.104, tar)
    b.box((SEG / 2, s * 6.74, 0.05), (SEG, 0.10, 0.12), curb)
    for _ in range(30):
        tall_grass(b, random.uniform(0, 40), s * random.choice([6.84, 4.52]), weed, 5, 0.16)
# railway track behind the crowd
ground(b, 0, SEG, 6.80, 10.2, 0.04, ballast)
for i in range(58):
    b.box((i * 0.69 + 0.3, 8.5, 0.09), (0.24, 2.5, 0.12), rust2 if i % 5 else wood)
for y in (7.78, 9.22):
    b.box((SEG / 2, y, 0.21), (SEG, 0.07, 0.14), rail)
    b.box((SEG / 2, y, 0.15), (SEG, 0.15, 0.03), rust)
for _ in range(60):
    tall_grass(b, random.uniform(0, 40), random.uniform(6.9, 10.1), random.choice([weed, grass2]), 4, 0.24)
ground(b, 0, SEG, 10.2, 60, 0.04, lot)
for x in range(0, 40, 10):  # tracks of forklifts and trucks in the yard
    ground(b, x, x + 10, 11.2, 11.5, 0.045, patch)
    ground(b, x, x + 10, 12.6, 12.9, 0.045, patch)
# near side: rough ground
ground(b, 0, SEG, -24, -6.8, 0.04, grass)
for _ in range(16):
    x, y, r = random.uniform(0, 40), random.uniform(-11, -7.2), random.uniform(0.5, 1.4)
    b.quad([(x + math.cos(math.tau * k / 9) * r * random.uniform(0.7, 1.2), y + math.sin(math.tau * k / 9) * r * 0.5 * random.uniform(0.7, 1.2), 0.045) for k in range(9)], random.choice([gravel, rut, grass2]))
for _ in range(90):
    tall_grass(b, random.uniform(0, 40), random.uniform(-9.5, -6.9), random.choice([weed, grass2]), 6, 0.32)
b.build("yard")


# --- Buildings -----------------------------------------------------------------
def rect(b, x0, x1, z0, z1, y, m):
    b.quad([(x0, y, z0), (x1, y, z0), (x1, y, z1), (x0, y, z1)], m)


def factory_window(b, x, z, w, h, columns, rows, y=0.0):
    """Many small panes. Some are lit, some are gone."""
    mood = random.choice([lit, lit2, window, window])
    for i in range(columns):
        for k in range(rows):
            m = mood if random.random() < 0.82 else random.choice([window, broken, lit])
            px, pz = x - w / 2 + (i + 0.5) * w / columns, z - h / 2 + (k + 0.5) * h / rows
            rect(b, px - w / columns / 2 + 0.03, px + w / columns / 2 - 0.03, pz - h / rows / 2 + 0.03, pz + h / rows / 2 - 0.03, y - 0.035, m)
    rect(b, x - w / 2 - 0.06, x + w / 2 + 0.06, z - h / 2 - 0.06, z + h / 2 + 0.06, y - 0.02, frame)
    b.box((x, y - 0.08, z - h / 2 - 0.12), (w + 0.3, 0.20, 0.10), seam)


def wall_lamp(b, x, z, y=0.0, m=lamp):
    b.cyl((x, y, z), (x, y - 0.45, z + 0.12), 0.025, 0.025, metal, 5)
    b.cyl((x, y - 0.45, z + 0.16), (x, y - 0.45, z - 0.02), 0.06, 0.24, metal, 10)
    b.cyl((x, y - 0.45, z - 0.02), (x, y - 0.45, z - 0.05), 0.15, 0.10, m, 8)


def roller_door(b, x, w, h, number, half_open=0.0):
    rect(b, x - w / 2 - 0.12, x + w / 2 + 0.12, 0, h + 0.15, -0.02, yellow)
    rect(b, x - w / 2, x + w / 2, 0, h, -0.03, lit2 if half_open else dark)
    z0 = h * half_open
    rect(b, x - w / 2, x + w / 2, z0, h, -0.06, sheet[0])
    for k in range(int((h - z0) / 0.35)):
        b.box((x, -0.08, z0 + 0.2 + k * 0.35), (w, 0.03, 0.03), seam)
    if number:
        lettering(b, number, x, -0.11, h - 0.75, 0.065, ink)


b = Batch()  # foundry with a sawtooth roof
W, H = 36.0, 6.2
b.box((0, 9, H / 2), (W, 18, H), brick[0])
b.box((0, 9, 0.45), (W + 0.16, 18.1, 0.9), brick[1])
for i in range(7):
    b.box((-W / 2 + i * W / 6, -0.10, H / 2), (0.55, 0.30, H), brick[1])
b.box((0, -0.06, H - 0.12), (W + 0.2, 0.30, 0.24), seam)
for i in range(6):  # teeth: glass towards the left, roof falling to the right
    x0, x1 = -W / 2 + i * W / 6, -W / 2 + (i + 1) * W / 6
    for y in (0.0, 18.0):
        b.quad([(x0, y, H), (x1, y, H), (x0 + 0.5, y, H + 2.5)], brick[0])
    b.quad([(x0 + 0.5, 0, H + 2.5), (x1, 0, H), (x1, 18, H), (x0 + 0.5, 18, H + 2.5)], roof)
    b.quad([(x0, 0, H), (x0 + 0.5, 0, H + 2.5), (x0 + 0.5, 18, H + 2.5), (x0, 18, H)], lit if i % 2 else lit2)
    b.box((x0 + 0.5, -0.05, H + 2.52), (0.20, 0.30, 0.14), seam)
    if i not in (2, 5):
        factory_window(b, (x0 + x1) / 2, 3.3, 3.9, 2.7, 6, 4)
x = -W / 2 + 2.5 * W / 6
roller_door(b, x, 4.2, 4.4, "", 0.45)
x = -W / 2 + 5.5 * W / 6
b.box((x - 1.0, -0.07, 1.2), (1.2, 0.08, 2.3), green)
b.box((x + 1.1, -0.06, 2.2), (1.6, 0.05, 1.1), glow_white)
lettering(b, "0 DAYS", x + 1.1, -0.10, 2.36, 0.032, red)
lettering(b, "SINCE ACCIDENT", x + 1.1, -0.10, 1.92, 0.0145, ink)
wall_lamp(b, x - 1.0, 2.9)
wall_lamp(b, -W / 2 + 2.5 * W / 6, 5.0)
lettering(b, "GRAUSTAHL", -7.0, -0.24, 5.10, 0.115, white)
for z, r in ((4.9, 0.16), (5.25, 0.10)):  # pipes along the wall
    b.cyl((4, -0.45, z), (W / 2, -0.45, z), r, r, metal if r > 0.12 else rust, 8)
    for k in range(5):
        b.box((5 + k * 3, -0.25, z), (0.08, 0.5, 0.08), seam)
b.cyl((4, -0.45, 4.9), (4, -0.45, 0), 0.16, 0.16, metal, 8)
for px, n in ((-12, 3), (9, 2)):
    for k in range(n):
        b.cyl((px + k * 0.75, -0.9, 0.04), (px + k * 0.75, -0.9, 0.94), 0.30, 0.30, (blue, rust, orange)[k], 10)
b.build("foundry")

b = Batch()  # depot with loading docks
W, H = 31.0, 7.0
b.box((0, 9, H / 2), (W, 18, H), sheet[1])
b.box((0, 9, 0.55), (W + 0.1, 18.1, 1.1), wall)
b.box((0, 9, H + 0.1), (W + 0.5, 18.4, 0.5), seam)
rect(b, -W / 2, W / 2, 5.0, 5.5, -0.02, glow_yellow)
lettering(b, "NIGHT SHIFT LOGISTICS", 0, -0.04, 5.75, 0.105, white)
for i in range(5):
    x = -12 + i * 6.0
    b.box((x, -0.6, 4.35), (3.9, 1.3, 0.12), metal)
    if i != 3:
        rect(b, x - 1.45, x + 1.45, 1.1, 3.9, -0.03, lit if i == 1 else dark)
        if i != 1:
            rect(b, x - 1.4, x + 1.4, 1.1, 3.85, -0.06, sheet[0])
            for k in range(7):
                b.box((x, -0.08, 1.4 + k * 0.36), (2.8, 0.03, 0.03), seam)
        else:  # somebody is still working
            for k in range(3):
                b.box((x - 0.8 + k * 0.75, -0.06, 1.45 + 0.2 * (k % 2)), (0.6, 0.06, 0.7 + 0.4 * (k % 2)), wood)
    for s in (-1, 1):
        b.box((x + s * 1.62, -0.15, 2.5), (0.28, 0.34, 2.9), dark)
        b.box((x + s * 1.0, -0.20, 0.85), (0.30, 0.34, 0.42), dark)
        b.box((x + s * 1.9, -1.0, 0.45), (0.10, 2.0, 0.10), yellow)
    lettering(b, str(i + 1), x + 2.35, -0.05, 3.2, 0.11, white)
    b.box((x, -0.75, 4.24), (1.6, 0.12, 0.06), tube)
# a trailer at dock 4
x = 6.0
b.box((x, -4.2, 2.55), (2.5, 8.4, 2.6), white)
b.box((x, -4.2, 1.18), (2.4, 8.2, 0.14), dark)
for y in (-2.2, -3.4):
    for s in (-1, 1):
        b.cyl((x + s * 0.85, y, 0.5), (x + s * 1.22, y, 0.5), 0.5, 0.5, dark, 14)
        b.cyl((x + s * 1.22, y, 0.5), (x + s * 1.24, y, 0.5), 0.28, 0.28, metal, 10)
for s in (-1, 1):
    b.box((x + s * 0.8, -7.0, 0.6), (0.12, 0.12, 1.1), metal)
b.box((x, -8.42, 2.55), (2.3, 0.02, 2.4), sheet[2])
lettering(b, "MORE OF IT", x, -8.45, 2.7, 0.036, ink)
lettering(b, "FASTER", x, -8.45, 2.2, 0.050, red)
b.build("depot")


def container(b, x, y, z, m, name=None, ink_=white, open_=False):
    b.box((x, y + 1.22, z + 1.3), (6.06, 2.44, 2.6), m)
    for s in (-1, 1):
        b.box((x + s * 2.98, y - 0.01, z + 1.3), (0.14, 0.06, 2.6), seam)
    for zz in (0.07, 2.53):
        b.box((x, y - 0.01, z + zz), (6.06, 0.06, 0.14), seam)
    if name:
        lettering(b, name, x, y - 0.05, z + 1.02, min(5.0 / (len(name) * 5.6), 0.13), ink_)


b = Batch()  # container yard
names = iter(["LANG LANG", None, "SEA LATER", "TOYAMA", None, "AHOI", "PARTS?", None, "HEAVY", "VOLKSWERK", None, "BANANAS"])
for col, high in ((-9.4, 3), (-3.2, 2), (3.0, 4), (9.2, 1)):
    for k in range(high):
        container(b, col + random.uniform(-0.12, 0.12), random.uniform(-0.1, 0.15), k * 2.62, random.choice(boxes), next(names, None))
    container(b, col, 3.0, 0, random.choice(boxes))
    if high < 4:
        container(b, col + 0.4, 3.0, 2.62, random.choice(boxes))
for k in range(2):
    container(b, 9.2, 3.0, k * 2.62, boxes[k + 1])
wall_lamp(b, 9.2, 2.9, -0.0, tube)
b.build("containers")

b = Batch()  # silos with a walkway on top
for i, (x, r, h) in enumerate(((-5.4, 2.5, 12.5), (0.2, 2.5, 12.5), (5.4, 2.0, 9.5))):
    b.cyl((x, 3, 1.6), (x, 3, h), r, r, (wall, wall, rust)[i], 18)
    b.cyl((x, 3, h), (x, 3, h + 1.1), r, 0.5, seam, 18)
    b.cyl((x, 3, 1.6), (x, 3, 0.5), r, 0.5, seam, 18)
    for k in range(5):
        z = 2.2 + k * (h - 2.4) / 4
        b.cyl((x, 3, z - 0.05), (x, 3, z + 0.05), r + 0.05, r + 0.05, seam, 18)
    for a in range(6):
        t = math.tau * a / 6
        b.box((x + math.cos(t) * (r - 0.2), 3 + math.sin(t) * (r - 0.2), 0.9), (0.20, 0.20, 1.8), metal)
    b.cyl((x, 3, h + 1.1), (x, 3, h + 1.7), 0.05, 0.05, metal, 5)
    b.cyl((x, 3, h + 1.7), (x, 3, h + 1.9), 0.12, 0.12, beacon, 8)
    for k in range(int(h / 0.4)):  # ladder
        b.box((x + 0.6, 3 - r - 0.10, 0.4 + k * 0.4), (0.42, 0.04, 0.04), yellow)
    for s in (-1, 1):
        b.box((x + 0.6 + s * 0.22, 3 - r - 0.10, h / 2), (0.04, 0.05, h), yellow)
b.box((-2.6, 3, 12.9), (6.0, 1.0, 0.10), metal)
for z in (13.3, 13.7):
    b.box((-2.6, 2.5, z), (6.0, 0.05, 0.05), yellow)
for x0, x1, z in ((-9, 9, 4.4), (-9, 9, 4.9)):  # pipe bridge in front
    b.cyl((x0, -0.2, z), (x1, -0.2, z), 0.15, 0.15, metal if z > 4.5 else rust, 8)
for x in (-8.4, -2.6, 2.9, 8.4):
    b.box((x, -0.2, 2.5), (0.18, 0.18, 5.0), green)
    b.box((x, -0.2, 4.2), (0.18, 0.9, 0.12), green)
lettering(b, "CEMENT", -5.4, 0.44, 8.0, 0.085, ink)
lettering(b, "ALSO", 0.2, 0.44, 8.6, 0.085, ink)
lettering(b, "CEMENT", 0.2, 0.44, 7.6, 0.085, ink)
b.build("silos")

b = Batch()  # boiler house with a chimney
b.box((0, 5, 4.0), (13, 10, 8), brick[1])
b.box((0, 5, 8.15), (13.4, 10.4, 0.3), seam)
for i in range(4):
    x = -4.8 + i * 3.2
    factory_window(b, x, 3.6, 1.7, 3.8, 3, 6)
    b.cyl((x, 0.04, 5.5), (x, -0.06, 5.5), 0.95, 0.95, brick[0], 14)
    b.cyl((x, -0.06, 5.5), (x, -0.08, 5.5), 0.80, 0.80, lit if i % 2 else window, 14)
b.cyl((2.5, 6, 8), (2.5, 6, 27), 1.5, 1.0, brick[0], 14)
for z, m in ((22.0, white), (23.6, red), (25.2, white)):
    b.cyl((2.5, 6, z), (2.5, 6, z + 1.6), 1.155 - (z - 22) * 0.028, 1.11 - (z - 22) * 0.028, m, 14)
b.cyl((2.5, 6, 27), (2.5, 6, 27.4), 1.15, 1.15, seam, 14)
for s in (-1, 1):
    b.cyl((2.5 + s * 1.15, 5.2, 26.4), (2.5 + s * 1.15, 5.2, 26.8), 0.16, 0.16, beacon, 8)
b.cyl((-3.5, 4, 8.3), (-3.5, 4, 10.6), 0.45, 0.45, metal, 10)
wall_lamp(b, -6.0, 3.2)
b.build("boilers")

b = Batch()  # Jana's crane, with somebody's container on the hook
for x in (-10, 10):
    for y in (0.5, 7.5):
        b.box((x, y, 5.6), (0.55, 0.55, 11.2), yellow, 0.8)
        b.cyl((x, y - 0.35, 0.35), (x, y + 0.35, 0.35), 0.35, 0.35, dark, 10)
    b.box((x, 4, 0.75), (0.7, 8.4, 0.5), yellow)
    b.cyl((x, 0.5, 1.2), (x, 7.5, 9.5), 0.10, 0.10, yellow, 5)
for y in (0.5, 7.5):
    b.box((0, y, 11.5), (27, 0.6, 1.1), yellow)
    for i in range(13):
        b.box((-12 + i * 2, y - 0.32, 11.5), (0.10, 0.04, 1.0), seam)
b.box((3.4, 4, 12.4), (2.4, 7.2, 0.8), metal)
b.box((-7.6, -0.2, 10.2), (1.7, 1.6, 1.7), white)                     # her cabin
rect(b, -8.35, -6.85, 9.7, 10.85, -1.02, lit)
for x in (1.4, 5.4):
    b.cyl((x, 1.6, 11.9), (x, 1.6, 7.3), 0.03, 0.03, dark, 4)
container(b, 3.4, 0.4, 4.6, boxes[1], "NOT YOURS")
lettering(b, "MAX 32 T", 0, 0.18, 11.28, 0.072, ink)
for x in (-12.6, 12.6):
    b.cyl((x, 0.5, 12.1), (x, 0.5, 12.4), 0.14, 0.14, beacon, 8)
for x, m in ((-5.6, boxes[2]), (6.3, boxes[5])):
    container(b, x, 1.0, 0, m, "FRAGILE" if x > 0 else None)
b.build("crane")

b = Batch()  # Miro's scrapyard
for i in range(13):
    b.box((-9 + i * 1.5, 0, 1.25), (1.46, 0.08, 2.5 + random.uniform(-0.15, 0.2)), random.choice([sheet[0], sheet[2], boxes[1], boxes[2], rust]))
for _ in range(26):
    x, y = random.uniform(-8, 8), random.uniform(2.0, 5.0)
    z = max(4.4 - abs(x) * 0.38 - abs(y - 3.5) * 0.5, 0.6) * random.uniform(0.75, 1.0)
    m = random.choice([rust, rust2, boxes[0], boxes[4], boxes[3], metal])
    b.box((x, y, z), (random.uniform(1.2, 2.2), random.uniform(0.8, 1.4), random.uniform(0.5, 0.9)), m, random.uniform(0.8, 1.0))
blob(b, (0, 4.4, 1.0), 3.4, rust2, 0.2, 0.8)
blob(b, (-4.6, 4.0, 0.6), 2.4, rust, 0.25, 0.8)
blob(b, (4.8, 4.0, 0.6), 2.5, rust2, 0.25, 0.8)
for k in range(5):
    b.cyl((6.6, 1.3, 0.25 * k), (6.6, 1.3, 0.25 * k + 0.23), 0.34, 0.34, dark, 12)
b.box((0, -0.10, 3.2), (6.4, 0.12, 1.5), ink)
lettering(b, "WE BUY ANYTHING", 0, -0.18, 3.32, 0.066, glow_yellow)
lettering(b, "NO QUESTIONS. NO REFUNDS.", 0, -0.18, 2.78, 0.036, white)
for x in (-2.9, 2.9):
    b.box((x, 0.05, 1.8), (0.12, 0.12, 3.6), metal)
lettering(b, "HONK", -6.4, -0.10, 0.8, 0.10, tag, False, 0.25)
b.build("scrapyard")

b = Batch()  # the canteen: two containers and the best light in the zone
b.box((0, 1.5, 1.6), (9.0, 3.0, 2.8), boxes[2])
b.box((0, 1.4, 3.1), (9.4, 3.5, 0.16), seam)
b.box((0, -0.10, 3.45), (5.2, 0.14, 0.70), ink)
lettering(b, "CANTEEN", -0.2, -0.19, 3.22, 0.072, glow_yellow)
rect(b, -3.6, 1.2, 1.1, 2.5, -0.02, lit)
for x in (-3.6, -1.2, 1.2):
    b.box((x, -0.05, 1.8), (0.08, 0.08, 1.5), white)
b.box((-1.2, -0.28, 1.05), (5.0, 0.55, 0.08), wood)
for k in range(5):
    b.cyl((-3.2 + k * 0.9, -0.36, 1.09), (-3.2 + k * 0.9, -0.36, 1.21), 0.05, 0.055, (white, red, white, blue, white)[k], 7)
rect(b, 2.2, 3.4, 0.25, 2.5, -0.02, lit)
b.box((2.8, -0.45, 0.12), (1.5, 0.9, 0.24), metal)
rect(b, -0.9, 0.9, 1.75, 2.35, -0.06, ink)
for k, line in enumerate(("SAUSAGE 2.50", "COFFEE 0.80", "TEA: NO")):
    lettering(b, line, -0.8, -0.09, 2.17 - k * 0.19, 0.017, white, False)
for x in (-5.8, 5.9):
    b.box((x, -1.0, 0.74), (1.3, 0.8, 0.06), wood)
    for s in (-1, 1):
        b.box((x, -1.0 + s * 0.62, 0.45), (1.3, 0.26, 0.05), wood)
        b.box((x + s * 0.5, -1.0, 0.38), (0.06, 1.2, 0.72), metal)
for k in range(9):  # string of bulbs
    x = -4.4 + k * 1.1
    b.cyl((x, -0.5, 2.86 - 0.10 * math.sin(math.pi * (k % 3) / 2)), (x, -0.5, 2.96), 0.045, 0.03, lamp, 6)
b.build("canteen")

# --- Props ---------------------------------------------------------------------
b = Batch()  # tall floodlight
b.box((0, 0, 0.25), (0.7, 0.7, 0.5), wall, 0.8)
b.cyl((0, 0, 0.4), (0, 0, 7.6), 0.11, 0.07, metal, 8)
b.box((0, -0.3, 7.6), (1.7, 0.10, 0.10), metal)
for x in (-0.6, 0.6):
    b.box((x, -0.45, 7.50), (0.62, 0.30, 0.36), dark)
    b.quad([(x - 0.26, -0.61, 7.36), (x + 0.26, -0.61, 7.36), (x + 0.26, -0.61, 7.64), (x - 0.26, -0.61, 7.64)], lamp)
for k in range(6):
    b.box((0, -0.10 + 0.02, 0.75 + k * 0.16), (0.24, 0.16, 0.08), yellow if k % 2 else dark)
b.build("mast")

b = Batch()  # freight wagon, full of something brown
for x in (-4.6, -3.2, 3.2, 4.6):
    for s in (-1, 1):
        b.cyl((x, s * 0.72 - 0.05, 0.46), (x, s * 0.72 + 0.05, 0.46), 0.46, 0.46, rust2, 14)
        b.cyl((x, s * 0.72 - 0.07, 0.46), (x, s * 0.72 + 0.07, 0.46), 0.16, 0.16, metal, 8)
for x in (-3.9, 3.9):
    b.box((x, -0.82, 0.55), (2.3, 0.10, 0.34), dark)
b.box((0, 0, 1.12), (12.4, 2.5, 0.28), dark)
b.box((0, 0, 2.30), (12.0, 2.8, 2.1), boxes[1])
for i in range(11):
    b.box((-5.8 + i * 1.16, -1.43, 2.30), (0.12, 0.08, 2.1), rust2)
b.box((0, 0, 3.38), (12.2, 2.95, 0.12), rust2)
for k in range(6):
    blob(b, (-4.8 + k * 1.9, 0, 3.3), 1.0, ballast, 0.2, 0.45)
for s in (-1, 1):
    b.cyl((s * 6.2, -0.8, 1.12), (s * 6.6, -0.8, 1.12), 0.20, 0.24, metal, 10)
lettering(b, "4077 112-9", -3.2, -1.49, 1.70, 0.045, white)
lettering(b, "SLOW", 3.4, -1.49, 2.1, 0.13, tag, True, 0.25)
b.build("wagon")

b = Batch()  # forklift
b.box((0.1, 0, 0.55), (1.5, 0.95, 0.62), orange, 0.92)
b.box((0.65, 0, 0.95), (0.55, 0.92, 0.30), dark)
b.box((0.10, 0, 1.00), (0.45, 0.50, 0.14), dark)
b.box((0.28, 0, 1.25), (0.10, 0.48, 0.45), dark)
for x in (-0.45, 0.55):
    for s in (-1, 1):
        b.box((x, s * 0.42, 1.45), (0.06, 0.06, 1.25), dark)
b.box((0.05, 0, 2.08), (1.15, 0.95, 0.06), dark)
for x, r in ((-0.45, 0.30), (0.62, 0.25)):
    for s in (-1, 1):
        b.cyl((x, s * 0.36, r), (x, s * 0.54, r), r, r, dark, 12)
        b.cyl((x, s * 0.54, r), (x, s * 0.55, r), r * 0.5, r * 0.5, white, 8)
for s in (-1, 1):
    b.box((-0.82, s * 0.28, 1.15), (0.08, 0.10, 2.2), metal)
    b.box((-1.35, s * 0.24, 0.14), (1.0, 0.12, 0.05), metal)
b.box((-1.35, 0, 0.28), (1.0, 1.1, 0.12), wood)
b.box((-1.35, 0, 0.72), (0.9, 1.0, 0.75), sheet[2])
b.cyl((0.3, 0, 2.10), (0.3, 0, 2.22), 0.07, 0.06, lamp, 8)
b.build("forklift")

b = Batch()
for k in range(6):
    for x in (-0.5, 0, 0.5):
        b.box((x, 0, 0.05 + k * 0.145), (0.10, 1.0, 0.08), wood)
    for y in range(5):
        b.box((0, -0.42 + y * 0.21, 0.105 + k * 0.145), (1.2, 0.13, 0.025), wood)
b.box((1.5, 0.1, 0.42), (1.1, 1.0, 0.80), sheet[2])
b.box((1.5, -0.41, 0.42), (0.10, 0.02, 0.80), orange)
b.build("pallets")

b = Batch()
for x, y, m, lie in ((0, 0, blue, 0), (0.66, 0.1, rust, 0), (0.30, 0.60, orange, 0), (1.5, -0.1, blue, 1)):
    if lie:
        b.cyl((x - 0.1, y, 0.30), (x + 0.8, y, 0.30), 0.30, 0.30, m, 12)
        b.cyl((x + 0.8, y, 0.30), (x + 0.81, y, 0.30), 0.26, 0.26, dark, 12)
    else:
        b.cyl((x, y, 0), (x, y, 0.9), 0.30, 0.30, m, 12)
        for z in (0.3, 0.6):
            b.cyl((x, y, z - 0.02), (x, y, z + 0.02), 0.315, 0.315, m, 12)
        b.cyl((x, y, 0.9), (x, y, 0.91), 0.27, 0.27, metal, 12)
b.build("barrels")

b = Batch()  # cable drum
for y in (-0.5, 0.5):
    b.cyl((0, y - 0.05, 0.95), (0, y + 0.05, 0.95), 0.95, 0.95, wood, 18)
b.cyl((0, -0.45, 0.95), (0, 0.45, 0.95), 0.62, 0.62, dark, 16)
b.cyl((0, -0.57, 0.95), (0, -0.55, 0.95), 0.14, 0.14, dark, 8)
b.build("drum")

b = Batch()  # concrete barriers
for k in range(3):
    x = (k - 1) * 2.1
    b.box((x, 0, 0.16), (2.0, 0.62, 0.32), white if k % 2 else wall)
    b.box((x, 0, 0.56), (2.0, 0.40, 0.50), red if k % 2 else white, 0.62)
b.build("barriers")

b = Batch()  # ten metres of fence
wire = mat("wire", (120, 128, 132), 0.7)
for i in range(5):
    b.cyl((i * 2.5 - 5, 0, 0), (i * 2.5 - 5, 0, 2.2), 0.035, 0.035, metal, 6)
    b.cyl((i * 2.5 - 5, 0, 2.2), (i * 2.5 - 5, -0.28, 2.5), 0.025, 0.025, metal, 5)
for k in range(11):
    b.box((0, 0, 0.15 + k * 0.20), (10, 0.010, 0.012), wire)
for k in range(41):
    b.box((-5 + k * 0.25, 0, 1.15), (0.012, 0.010, 2.1), wire)
for k in range(3):
    b.box((0, -0.08 - k * 0.09, 2.28 + k * 0.09), (10, 0.012, 0.014), wire)
b.box((-2.4, -0.03, 1.45), (0.75, 0.02, 0.52), yellow)
lettering(b, "DOG", -2.4, -0.05, 1.44, 0.030, ink)
lettering(b, "(SMALL)", -2.4, -0.05, 1.27, 0.014, ink)
b.build("fence")

b = Batch()
b.cyl((0, 0, 0), (0, 0, 2.6), 0.035, 0.035, metal, 6)
for r, m, y in ((0.36, red, -0.04), (0.28, white, -0.045)):
    b.quad([(math.cos(math.tau * k / 18) * r, y, 2.45 + math.sin(math.tau * k / 18) * r) for k in range(18)], m)
lettering(b, "10", 0, -0.05, 2.32, 0.036, ink)
b.box((0, -0.04, 1.90), (0.74, 0.02, 0.24), white)
lettering(b, "WE MEAN IT", 0, -0.055, 1.85, 0.0125, ink)
b.build("speed_sign")

for name, back, lines in (("billboard_jobs", glow_white, (("NIGHT SHIFT", 0.062, 1.62), ("SEEKS NIGHT SHIFT", 0.040, 1.10), ("COFFEE INCLUDED", 0.034, 0.60))),
                          ("billboard_rain", glow_yellow, (("BADYEAR", 0.080, 1.50), ("RAIN TIRES.", 0.044, 0.98), ("IT WILL RAIN.", 0.044, 0.56)))):
    b = Batch()
    for x in (-1.9, 1.9):
        b.box((x, 0.15, 1.6), (0.14, 0.14, 3.2), rust)
    b.box((0, 0.05, 2.4), (4.9, 0.14, 2.5), ink)
    rect(b, -2.35, 2.35, 1.25, 3.55, -0.03, back)
    for text, dot, z in lines:
        lettering(b, text, 0, -0.04, z + 1.15, dot, ink)
    for x in (-1.5, 1.5):
        b.box((x, -0.45, 3.80), (0.10, 0.9, 0.05), metal)
        b.box((x, -0.85, 3.76), (0.34, 0.12, 0.06), lamp)
    b.build(name)

b = Batch()
bush(b, 0, 0, 2.6, 0.8, mat("leaf", (78, 88, 54), 1.0), mat("leaf_light", (110, 112, 66), 1.0))
for k in range(10):
    tall_grass(b, random.uniform(-1.8, 1.8), -0.3, weed, 6, 0.55)
b.build("scrub")

b = Batch()  # the zone far away: chimneys, towers and smoke that never stops
far = [mat("far_wall_a", (66, 70, 92), 1.0), mat("far_wall_b", (58, 60, 82), 1.0), mat("far_wall_c", (74, 74, 94), 1.0)]
far_lit, smoke = mat("far_window", (255, 206, 130), 0.5, glow=0.8), mat("far_smoke", (108, 110, 132), 1.0)
x = -60.0
while x < 60.0:
    w, h, y = random.uniform(10, 24), random.uniform(6, 15), random.uniform(0, 10)
    m = random.choice(far)
    b.box((x + w / 2, y + 4, h / 2), (w, 8, h), m)
    if random.random() < 0.5:
        for i in range(int(w / 4)):
            b.quad([(x + i * 4, y, h), (x + i * 4 + 4, y, h), (x + i * 4 + 0.4, y, h + 2.2)], m)
    for i in range(int(w / 2.2)):
        for k in range(max(int(h / 4), 1)):
            if random.random() < 0.35:
                px, pz = x + 1.1 + i * 2.2, 2.0 + k * 4
                rect(b, px - 0.7, px + 0.7, pz - 0.4, pz + 0.4, y - 0.03, far_lit)
    if random.random() < 0.75:
        px, top = x + random.uniform(2, w - 2), random.uniform(20, 34)
        b.cyl((px, y + 5, 0), (px, y + 5, top), 1.3, 0.8, random.choice(far), 10)
        b.cyl((px, y + 4, top - 0.6), (px, y + 4, top), 0.35, 0.35, beacon, 6)
        for k in range(6):
            blob(b, (px + 1.2 + k * 2.1 + k * k * 0.22, y + 6, top + 1.6 + k * 1.25), 1.1 + k * 0.52, smoke, 0.18, 0.75)
    x += w + random.uniform(-1, 4)
for px in (-34.0, -22.0, 31.0):  # cooling towers
    rings = [(0, 6.4), (5, 5.2), (11, 4.2), (16, 4.0), (20, 4.5)]
    for (z0, r0), (z1, r1) in zip(rings, rings[1:]):
        b.cyl((px, 16, z0), (px, 16, z1), r0, r1, far[2], 16, caps=False)
    for k in range(5):
        blob(b, (px + k * 2.6, 16, 22 + k * 2.4), 3.4 + k * 0.7, smoke, 0.16, 0.7)
b.build("skyline_zone")
kit.save("industrial")
