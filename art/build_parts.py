"""The loose parts you can fit, pull out or see in shops and ads.
Run: blender --background --factory-startup --python art/build_parts.py
Car parts use the car's axes: the car faces -Y."""
import math
import os
import sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit
from kit import Batch, mat
kit.reset()
fabric = mat("fabric", (86, 88, 104), 1.0)
fabric2 = mat("fabric_dark", (62, 64, 78), 1.0)
rubber = mat("rubber", (30, 30, 34), 1.0)
steel = mat("steel", (96, 98, 104), 0.6, 0.3)
rust = mat("rust", (128, 70, 40), 1.0)
alloy = mat("alloy", (188, 192, 200), 0.35, 0.5)
fake = mat("alloy_fake", (206, 178, 96), 0.4, 0.4)
dark = mat("dark", (22, 22, 28), 1.0)
plastic = mat("plastic", (40, 42, 48), 0.85)
chrome = mat("chrome", (206, 210, 218), 0.2, 0.8)
carpet = mat("carpet", (74, 68, 70), 1.0)

b = Batch()  # rear bench, dumped on the lawn
b.box((0, 0, 0.20), (1.20, 0.50, 0.20), fabric)
b.box((0, 0.26, 0.48), (1.20, 0.16, 0.52), fabric)
for x in (-0.2, 0.2):
    b.box((x, -0.02, 0.205), (0.03, 0.50, 0.21), fabric2)
b.build("pile_seats")

b = Batch()
b.cyl((0, 0, 0), (0, 0, 0.14), 0.28, 0.28, rubber, 14)
b.cyl((0, 0, 0.10), (0, 0, 0.145), 0.18, 0.18, steel, 10)
b.cyl((0, 0, 0.14), (0, 0, 0.155), 0.08, 0.06, rust, 8)
b.build("pile_spare")

b = Batch()
for i, (x, r) in enumerate(((0, 0.15), (0.30, 0.13), (0.14, 0.12))):
    b.cyl((x, -0.55, r + (0.2 if i == 2 else 0)), (x, 0.55, r + (0.2 if i == 2 else 0)), r, r, carpet, 7)
b.build("pile_carpet")


b = Batch()  # the obligatory oversized exhaust
b.cyl((0, -0.35, 0), (0, 0.06, 0), 0.064, 0.064, steel, 10)
b.cyl((0, 0.04, 0), (0, 0.19, 0), 0.048, 0.062, chrome, 10)
b.cyl((0, 0.185, 0), (0, 0.195, 0), 0.050, 0.050, dark, 10)
b.build("exhaust")
# --- Parts that only show up in photos and shops. Origin in the middle, about half a metre wide.
brass = mat("brass", (186, 150, 78), 0.5, 0.5)
foam = mat("foam", (196, 58, 48), 1.0)
spring = mat("spring", (214, 164, 44), 0.6)
label = mat("label", (226, 222, 206), 0.8)
board = mat("board", (46, 96, 70), 0.7)

b = Batch()  # pressure plate and disc
b.cyl((-0.05, 0, 0), (0.0, 0, 0), 0.22, 0.20, steel, 14)
b.cyl((0.0, 0, 0), (0.02, 0, 0), 0.17, 0.17, rust, 14)
b.cyl((0.02, 0, 0), (0.05, 0, 0), 0.07, 0.05, steel, 10)
for k in range(6):
    t = math.tau * k / 6
    b.box((0.03, math.cos(t) * 0.115, math.sin(t) * 0.115), (0.03, 0.05, 0.05), dark)
b.build("clutch")

b = Batch()
b.cyl((-0.42, 0, 0), (0.42, 0, 0), 0.025, 0.025, steel, 8)
for s in (-1, 1):
    b.cyl((s * 0.24, 0, 0), (s * 0.36, 0, 0), 0.045, 0.085, rubber, 8)
    b.cyl((s * 0.36, 0, 0), (s * 0.46, 0, 0), 0.075, 0.06, steel, 8)
    b.cyl((s * 0.46, 0, 0), (s * 0.54, 0, 0), 0.025, 0.02, steel, 6)
b.build("shaft")

b = Batch()
b.cyl((-0.26, 0, 0), (-0.08, 0, 0), 0.24, 0.17, alloy, 9)
b.box((0.10, 0, 0), (0.38, 0.28, 0.28), alloy, 0.85)
for i in range(4):
    b.box((-0.02 + i * 0.08, 0, 0.0), (0.02, 0.31, 0.30), steel)
b.cyl((0.28, 0, 0.02), (0.40, 0, 0.02), 0.05, 0.04, steel, 7)
b.cyl((0.06, 0, 0.14), (0.06, 0, 0.30), 0.02, 0.02, steel, 5)
b.build("gearbox")

b = Batch()
b.cyl((-0.22, 0, 0), (0.02, 0, 0), 0.13, 0.09, foam, 12)
b.cyl((-0.23, 0, 0), (-0.21, 0, 0), 0.12, 0.12, chrome, 12)
b.cyl((0.02, 0, 0), (0.20, 0, 0.04), 0.05, 0.05, chrome, 8)
b.cyl((0.20, 0, 0.04), (0.32, 0, 0.16), 0.05, 0.05, chrome, 8)
b.build("intake")

b = Batch()
b.cyl((0, 0, -0.32), (0, 0, 0.0), 0.05, 0.05, steel, 8)
b.cyl((0, 0, 0.0), (0, 0, 0.26), 0.02, 0.02, chrome, 6)
b.cyl((0, 0, 0.26), (0, 0, 0.31), 0.09, 0.07, dark, 8)
b.cyl((0, 0, -0.12), (0, 0, -0.09), 0.085, 0.085, brass, 10)
for i in range(6):
    z = -0.07 + i * 0.055
    for k in range(8):
        t0, t1 = math.tau * k / 8, math.tau * (k + 1) / 8
        b.cyl((math.cos(t0) * 0.085, math.sin(t0) * 0.085, z + 0.055 * k / 8), (math.cos(t1) * 0.085, math.sin(t1) * 0.085, z + 0.055 * (k + 1) / 8), 0.013, 0.013, spring, 4, False)
b.build("coilover")

b = Batch()
for x, r, n in ((-0.08, 0.21, 16), (0.12, 0.09, 9)):
    y = 0.0 if x < 0 else 0.26
    b.cyl((x - 0.04, y, 0), (x + 0.04, y, 0), r, r, steel, n)
    b.cyl((x + 0.04, y, 0), (x + 0.05, y, 0), r * 0.4, r * 0.4, dark, 8)
    for k in range(n):
        t = math.tau * k / n
        b.box((x, y + math.cos(t) * r, math.sin(t) * r), (0.07, 0.035, 0.035), steel)
b.build("gearset")

b = Batch()
b.box((0, 0, 0), (0.36, 0.26, 0.07), alloy)
b.box((0, -0.02, 0.04), (0.22, 0.12, 0.01), label)
b.box((0.0, -0.15, 0), (0.26, 0.05, 0.05), dark)
b.box((0.10, 0.06, 0.04), (0.08, 0.04, 0.012), board)
b.build("ecu")

b = Batch()
b.box((0, 0, 0), (0.24, 0.14, 0.34), foam, 0.94)
b.box((0, -0.072, -0.02), (0.18, 0.01, 0.18), label)
b.cyl((0.06, 0, 0.17), (0.06, 0, 0.22), 0.03, 0.03, dark, 7)
b.box((-0.05, 0, 0.21), (0.10, 0.03, 0.03), foam)
b.build("oil")

b = Batch()
pts = [(math.cos(math.tau * k / 14) * 0.26, math.sin(math.tau * k / 14) * (0.15 if k % 7 else 0.11)) for k in range(14)]
for (x0, z0), (x1, z1) in zip(pts, pts[1:] + pts[:1]):
    b.cyl((x0, 0, z0), (x1, 0, z1), 0.022, 0.022, rubber, 4)
b.cyl((-0.02, -0.03, -0.02), (-0.02, 0.03, -0.02), 0.06, 0.06, steel, 10)
b.build("belt")
b = Batch()  # Kevin's pride
purple = mat("purple", (122, 60, 192), 0.8)
b.box((0, 0, 0.26), (0.86, 0.42, 0.52), carpet)
for s in (-1, 1):
    b.cyl((s * 0.21, -0.20, 0.27), (s * 0.21, -0.225, 0.27), 0.185, 0.185, chrome, 16)
    b.cyl((s * 0.21, -0.222, 0.27), (s * 0.21, -0.235, 0.27), 0.165, 0.160, dark, 16)
    b.cyl((s * 0.21, -0.230, 0.27), (s * 0.21, -0.250, 0.27), 0.070, 0.050, purple, 12)
b.build("subwoofer")

# --- Engines, complete with gearbox. The front is -X, so the long side faces the camera.
paint_red = mat("cover_red", (176, 52, 44), 0.6)
cover = mat("cover_black", (40, 42, 48), 0.7)
hose = mat("hose", (52, 84, 150), 0.8)
block = mat("block", (120, 122, 128), 0.7, 0.3)
snail = mat("turbo_housing", (150, 112, 84), 0.7, 0.4)


def turbocharger(b, x, y, z, k=1.0):
    """The snail: a cold half, a hot half and the shaft between them."""
    b.cyl((x - 0.085 * k, y, z), (x - 0.025 * k, y, z), 0.090 * k, 0.100 * k, alloy, 12)
    b.cyl((x + 0.025 * k, y, z), (x + 0.085 * k, y, z), 0.095 * k, 0.085 * k, snail, 12)
    b.cyl((x - 0.03 * k, y, z), (x + 0.03 * k, y, z), 0.045 * k, 0.045 * k, steel, 8)
    b.cyl((x - 0.13 * k, y, z), (x - 0.08 * k, y, z), 0.055 * k, 0.050 * k, alloy, 10)
    b.cyl((x - 0.132 * k, y, z), (x - 0.128 * k, y, z), 0.042 * k, 0.042 * k, dark, 10)
    b.cyl((x - 0.055 * k, y, z + 0.06 * k), (x - 0.055 * k, y - 0.11 * k, z + 0.10 * k), 0.036 * k, 0.036 * k, alloy, 8)
    b.cyl((x + 0.055 * k, y, z + 0.05 * k), (x + 0.055 * k, y + 0.11 * k, z + 0.05 * k), 0.040 * k, 0.040 * k, snail, 8)


def engine(name, cylinders, top, vee=False, turbo=False):
    b = Batch()
    n = cylinders // 2 if vee else cylinders
    long = 0.11 * n + 0.10
    b.box((0, 0, 0.0), (long, 0.24, 0.26), block)
    b.box((0, 0, -0.18), (long * 0.9, 0.22, 0.12), steel, 1.1)                      # sump hangs below
    for i in range(n + 1):
        b.box((-long / 2 + 0.05 + i * 0.11, -0.122, 0.0), (0.015, 0.01, 0.22), steel)
    for s in ((-1, 1) if vee else (0,)):
        y = s * 0.115
        b.box((0, y, 0.19), (long * 0.98, 0.17 if vee else 0.22, 0.14), alloy)        # head
        b.box((0, y, 0.285), (long * 0.94, 0.13 if vee else 0.18, 0.06), top, 0.85)   # valve cover
        for i in range(n):
            b.cyl((-long / 2 + 0.10 + i * 0.11, y, 0.31), (-long / 2 + 0.10 + i * 0.11, y, 0.335), 0.018, 0.016, dark, 6)
            b.cyl((-long / 2 + 0.10 + i * 0.11, y + (0.11 if s >= 0 else -0.11), 0.19), (-long / 2 + 0.10 + i * 0.11, y + (0.19 if s >= 0 else -0.19), 0.06), 0.022, 0.022, rust, 6)
    if vee:                                                                          # six chrome pipes in the valley
        for i in range(n):
            for s in (-1, 1):
                x = -long / 2 + 0.10 + i * 0.11 + s * 0.02
                b.cyl((x, s * 0.07, 0.33), (x, 0, 0.40), 0.020, 0.020, chrome, 6)
        b.box((0, 0, 0.415), (long * 0.8, 0.09, 0.06), chrome)
    else:
        b.box((0, -0.20, 0.20), (long * 0.85, 0.09, 0.09), alloy)                     # intake manifold
        for i in range(n):
            b.cyl((-long / 2 + 0.10 + i * 0.11, -0.11, 0.19), (-long / 2 + 0.10 + i * 0.11, -0.18, 0.20), 0.026, 0.026, alloy, 7)
    x = -long / 2 - 0.03                                                             # pulleys and belt at the front
    for y, z, r in ((0, -0.08, 0.075), (-0.10, 0.10, 0.045), (0.10, 0.08, 0.050), (0, 0.21, 0.065)):
        b.cyl((x - 0.02, y, z), (x + 0.03, y, z), r, r, dark, 12)
        b.cyl((x - 0.025, y, z), (x - 0.02, y, z), r * 0.5, r * 0.5, steel, 8)
    x = long / 2                                                                     # bell housing and gearbox
    b.cyl((x, 0, -0.02), (x + 0.11, 0, -0.02), 0.20, 0.15, alloy, 12)
    b.box((x + 0.24, 0, -0.04), (0.28, 0.20, 0.20), alloy, 0.85)
    for i in range(3):
        b.box((x + 0.16 + i * 0.07, 0, -0.04), (0.015, 0.22, 0.22), steel)
    b.cyl((x + 0.37, 0, -0.04), (x + 0.45, 0, -0.04), 0.045, 0.035, steel, 8)
    if turbo:
        turbocharger(b, -0.04, -0.25, 0.02, 1.05)
        b.cyl((-0.10, -0.34, 0.10), (-long / 2 - 0.02, -0.28, 0.20), 0.036, 0.036, hose, 8)
    for i in range(3):                                                               # wires that go nowhere yet
        b.cyl((0.02 + i * 0.07, -0.13, 0.14 + i * 0.02), (0.10 + i * 0.07, -0.16, -0.12), 0.008, 0.008, (dark, foam, hose)[i], 4)
    b.build(name)


engine("engine_4", 4, paint_red)
engine("engine_4t", 4, cover, turbo=True)
engine("engine_6", 6, cover)
engine("engine_v6", 6, paint_red, vee=True)
engine("engine_3", 3, cover)
engine("engine_5", 5, cover)
engine("engine_v8", 8, cover, vee=True)

b = Batch()  # a rotary with its two turbos: short, flat, and nearly all housing
housing = mat("rotor_housing", (150, 154, 160), 0.6, 0.4)
for k, x in enumerate((-0.10, 0.06)):
    b.cyl((x, 0, 0.0), (x + 0.15, 0, 0.0), 0.20, 0.20, housing, 14)
    b.cyl((x + 0.15, 0, 0.0), (x + 0.16, 0, 0.0), 0.205, 0.205, dark, 14)
b.cyl((-0.14, 0, 0.0), (-0.10, 0, 0.0), 0.21, 0.21, dark, 14)
b.cyl((0.22, 0, 0.0), (0.42, 0, -0.02), 0.13, 0.11, steel, 10)                       # gearbox bell
b.box((-0.04, 0, 0.26), (0.30, 0.22, 0.10), cover)                                  # intake
turbocharger(b, 0.04, -0.27, -0.02, 0.95)
turbocharger(b, -0.10, -0.25, 0.12, 0.85)
b.cyl((-0.10, -0.32, 0.10), (-0.30, -0.20, 0.24), 0.034, 0.034, hose, 8)
b.build("engine_r")

b = Batch()
turbocharger(b, 0, 0, 0, 2.2)
b.cyl((0.12, 0.23, 0.11), (0.12, 0.34, 0.02), 0.085, 0.075, rust, 8)
b.build("turbo")

b = Batch()  # a bottle of nitrous in its bracket, with the hose to the engine
bottle = mat("nitrous_blue", (44, 92, 176), 0.5)
b.cyl((-0.26, 0, 0.11), (0.20, 0, 0.16), 0.095, 0.095, bottle, 16)
b.cyl((0.20, 0, 0.16), (0.27, 0, 0.168), 0.095, 0.035, bottle, 16)
b.cyl((0.27, 0, 0.168), (0.33, 0, 0.174), 0.030, 0.030, chrome, 8)
b.cyl((0.30, 0, 0.17), (0.30, 0, 0.25), 0.014, 0.014, chrome, 6)
b.cyl((0.30, -0.035, 0.25), (0.30, 0.035, 0.25), 0.030, 0.030, paint_red, 8)
b.cyl((-0.10, 0, 0.127), (0.02, 0, 0.140), 0.098, 0.098, mat("nitrous_label", (236, 234, 226), 0.8), 16)
for x in (-0.16, 0.10):
    b.cyl((x - 0.015, 0, 0.12 + x * 0.11), (x + 0.015, 0, 0.123 + x * 0.11), 0.104, 0.104, dark, 16)
    b.box((x, 0, 0.02), (0.05, 0.22, 0.05), dark)
b.cyl((0.33, 0, 0.174), (0.42, -0.06, 0.10), 0.012, 0.012, hose, 6)
b.cyl((0.42, -0.06, 0.10), (0.34, -0.16, 0.02), 0.012, 0.012, hose, 6)
b.build("nitrous")

b = Batch()  # two trumpets and a compressor
for y, l in ((-0.09, 0.62), (0.09, 0.50)):
    b.cyl((-0.26, y, 0.10), (-0.26 + l * 0.75, y, 0.10), 0.018, 0.032, chrome, 10)
    b.cyl((-0.26 + l * 0.75, y, 0.10), (-0.26 + l, y, 0.10), 0.032, 0.095, chrome, 14)
    b.cyl((-0.262 + l, y, 0.10), (-0.258 + l, y, 0.10), 0.080, 0.080, dark, 14)
    b.box((-0.02, y, 0.04), (0.04, 0.05, 0.10), dark)
b.box((0.0, 0, -0.02), (0.60, 0.30, 0.03), dark)
b.cyl((-0.34, -0.06, 0.06), (-0.34, 0.10, 0.06), 0.06, 0.06, paint_red, 10)
b.build("horn")

b = Batch()  # engine hoist. Its hook hangs over x = y = 0, 1.75 m up; the legs point to -X
yellow = mat("hoist", (214, 152, 40), 0.7)
for s in (-1, 1):
    b.box((0.35, s * 0.42, 0.14), (1.75, 0.08, 0.09), yellow)
    for x in (-0.48, 1.18):
        b.cyl((x, s * 0.42 - 0.03, 0.06), (x, s * 0.42 + 0.03, 0.06), 0.06, 0.06, dark, 10)
b.box((1.10, 0, 0.14), (0.10, 0.90, 0.09), yellow)
b.box((1.10, 0, 0.98), (0.10, 0.10, 1.62), yellow)
b.cyl((1.10, 0, 1.76), (-0.06, 0, 1.98), 0.055, 0.045, yellow, 4)
b.cyl((1.06, 0, 0.62), (0.52, 0, 1.82), 0.050, 0.050, dark, 8)
b.cyl((0.80, 0, 1.20), (0.52, 0, 1.82), 0.028, 0.028, chrome, 8)
for s in (-1, 1):
    b.cyl((1.14, s * 0.40, 0.18), (1.12, s * 0.05, 1.00), 0.022, 0.022, yellow, 4)
b.cyl((0, 0, 1.96), (0, 0, 1.75), 0.010, 0.010, steel, 4)
b.cyl((0, 0, 1.78), (0, 0, 1.70), 0.030, 0.012, steel, 6)
b.build("hoist")
# --- The Harbour: containers, what comes out of them, carbon and a race gearbox
weave = mat("carbon", (34, 36, 40), 0.35, 0.2)
weave2 = mat("carbon_light", (58, 60, 66), 0.3, 0.2)
clear = mat("plexi", (170, 196, 210), 0.1)
wood = mat("crate", (168, 128, 82), 1.0)
wood2 = mat("crate_dark", (128, 94, 60), 1.0)
box_blue = mat("container_blue", (44, 86, 140), 0.8)
box_rust = mat("container_rust", (124, 70, 44), 1.0)

b = Batch()  # a sealed container, as it stands on the quay
b.box((0, 0, 0.30), (1.20, 0.50, 0.50), box_blue)
for i in range(13):
    b.box((-0.57 + i * 0.095, -0.256, 0.30), (0.035, 0.012, 0.46), box_rust if i % 5 == 2 else box_blue, 0.9)
b.box((0.61, 0, 0.30), (0.02, 0.48, 0.48), box_rust)
for z in (0.06, 0.54):
    b.box((0, 0, z), (1.22, 0.52, 0.03), dark)
b.box((0.625, -0.06, 0.30), (0.01, 0.015, 0.40), steel)
b.box((0.625, 0.06, 0.30), (0.01, 0.015, 0.40), steel)
b.build("container")

b = Batch()  # a crate of something nobody wanted
b.box((0, 0, 0.18), (0.56, 0.42, 0.34), wood)
for z in (0.05, 0.18, 0.31):
    b.box((0, -0.214, z), (0.58, 0.01, 0.06), wood2)
for x in (-0.25, 0.25):
    b.box((x, -0.216, 0.18), (0.05, 0.01, 0.34), wood2)
b.build("crate")

b = Batch()  # carbon hood: black weave, a lighter check across it
b.box((0, 0, 0.02), (0.56, 0.44, 0.02), weave, 0.9)
for i in range(7):
    b.box((-0.24 + i * 0.08, 0, 0.032), (0.012, 0.42, 0.004), weave2)
b.box((0, -0.20, 0.035), (0.30, 0.03, 0.01), weave2)
b.build("carbon_hood")

b = Batch()  # a carbon door, inside out: no handle, no armrest, a strap to close it
b.box((0, 0, 0.22), (0.58, 0.05, 0.40), weave, 0.92)
b.box((0, -0.03, 0.32), (0.40, 0.01, 0.16), dark)
b.box((0.10, -0.035, 0.16), (0.16, 0.012, 0.02), mat("strap", (196, 44, 40), 0.9))
b.build("carbon_door")

b = Batch()
b.box((0, 0, 0.02), (0.52, 0.30, 0.02), weave, 0.85)
b.box((0, 0.14, 0.035), (0.50, 0.02, 0.012), weave2)
b.build("carbon_lid")

b = Batch()  # plastic windows, still in their film
b.box((0, 0, 0.18), (0.50, 0.012, 0.32), clear, 0.9)
b.box((0.10, 0, 0.18), (0.18, 0.016, 0.28), mat("film", (220, 226, 230), 0.4))
b.build("plexi")

b = Batch()  # bucket seat
red_cloth = mat("bucket", (40, 40, 46), 1.0)
b.box((0, 0, 0.08), (0.44, 0.46, 0.10), red_cloth)
b.box((0, 0.20, 0.38), (0.44, 0.10, 0.58), red_cloth, 0.85)
for x in (-0.20, 0.20):
    b.box((x, 0.02, 0.24), (0.06, 0.40, 0.26), red_cloth)
b.box((0, 0.20, 0.56), (0.12, 0.11, 0.06), dark)
b.box((0, -0.03, 0.15), (0.20, 0.20, 0.02), mat("bucket_red", (176, 36, 34), 1.0))
b.build("bucket")

b = Batch()  # race gearbox: a fat alloy case with cooling fins
case = mat("race_case", (150, 154, 162), 0.3, 0.6)
b.cyl((-0.26, 0, 0), (-0.06, 0, 0), 0.24, 0.20, case, 10)
b.box((0.10, 0, 0), (0.36, 0.30, 0.30), case, 0.9)
for i in range(6):
    b.box((-0.02 + i * 0.055, 0, 0.16), (0.02, 0.28, 0.04), steel)
b.cyl((0.28, 0, 0.02), (0.40, 0, 0.02), 0.05, 0.04, steel, 7)
b.cyl((0.06, 0, 0.15), (0.06, 0, 0.34), 0.03, 0.03, mat("knob_red", (196, 40, 36), 0.6), 6)
b.build("gearbox_race")
kit.save("parts")
