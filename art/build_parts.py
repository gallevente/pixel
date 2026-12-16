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
kit.save("parts")
