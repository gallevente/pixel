"""Every tire size in game/data/tires.json at its true size, and every rim design.
Run: blender --background --factory-startup --python art/build_wheels.py

The axle is X and the pretty side faces +X. Tires are in metres, centred on x = 0.
Rims are one unit wide with a radius of one; the game stretches them to fit the tire.
The white writing of the premium brands is made for a tire with a radius of one, and lies flat at x = 0."""
import json
import math
import os
import re
import sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy
import kit
from kit import Batch, mat, mesh
from build_font import glyphs

DATA = json.load(open(os.path.join(kit.ROOT, "game", "data", "tires.json"), encoding="utf-8"))
SIDES = 26
PREMIUM = ("Mochalen", "Badyear", "Toya", "Pirello")  # brands with white writing, all others are plain black


def dims(size):
    """Width, rim radius and outer radius in metres for something like 195/55 R16."""
    w, a, r = map(int, re.match(r"(\d+)/(\d+) R(\d+)", size).groups())
    rim = r * 0.0127
    return w / 1000, rim, rim + w * a / 100000


def spin(name, profile, material, parent=None):
    """Turns a list of (x, radius) into a ring round the axle."""
    n = len(profile)
    verts, faces = [], []
    for k in range(SIDES):
        t = math.tau * k / SIDES
        verts += [(x, math.cos(t) * r, math.sin(t) * r) for x, r in profile]
    for k in range(SIDES):
        j = (k + 1) % SIDES
        for i in range(n - 1):
            faces.append((k * n + i, k * n + i + 1, j * n + i + 1, j * n + i))
    return mesh(name, verts, faces, material, parent)


def tire(name, size, parent=None):
    rubber = mat("rubber", (28, 28, 32), 1.0)
    w, rim, r = dims(size)
    h, wall = w / 2, r - rim
    side = [(h * 0.86, rim), (h * 0.97, rim + wall * 0.30), (h, rim + wall * 0.55), (h * 0.96, r - min(0.012, wall * 0.2)), (h * 0.84, r)]
    ob = spin(name, side + [(-x, rr) for x, rr in reversed(side)], rubber, parent)
    return ob


def writing(brand):
    """The name twice round the sidewall, in the letters of our own font. Fits the lowest tire there is."""
    white, art = mat("tire_writing", (236, 236, 230), 0.9), glyphs()
    rows = [".".join(art[c][k] for c in brand.upper()) for k in range(7)]
    top, dot = 0.945, 0.022
    wide = dot * 1.35 / 0.87
    b = Batch()
    for turn in (0.0, math.pi):
        for k, row in enumerate(rows):
            for run in re.finditer("#+", row):
                t0, t1 = (turn + (c - len(row) / 2) * wide for c in run.span())
                r0, r1 = top - dot * k, top - dot * (k + 1)
                b.quad([(0, math.sin(t) * r, math.cos(t) * r) for t, r in ((t0, r0), (t1, r0), (t1, r1), (t0, r1))], white)
    return b.build("writing_" + brand)


def rim(name, style, parent=None):
    silver = mat("hubcap", (182, 186, 192), 0.45, 0.3)
    dark = mat("dark", (20, 20, 26), 1.0)
    steel = mat("steel", (92, 94, 100), 0.6, 0.3)
    chrome = mat("chrome", (214, 218, 224), 0.2, 0.6)
    black = mat("black_steel", (44, 46, 52), 0.8)
    gold = mat("alloy_fake", (206, 178, 96), 0.4, 0.4)
    rust = mat("rust", (128, 70, 40), 1.0)
    b = Batch()
    body = {"rusty": steel, "steel_black": black, "replica": gold}.get(style, silver)

    def ring(r0, r1, x, material):
        for k in range(SIDES):
            t0, t1 = math.tau * k / SIDES, math.tau * (k + 1) / SIDES
            b.quad([(x, math.cos(t) * r, math.sin(t) * r) for t, r in ((t0, r0), (t0, r1), (t1, r1), (t1, r0))], material)

    def disc(r, x, material, sides=SIDES):
        b.quad([(x, math.cos(math.tau * k / sides) * r, math.sin(math.tau * k / sides) * r) for k in range(sides)], material)

    def spoke(t, r0, x0, half0, r1, x1, half1, material, thick=0.05):
        """A bar from the hub to the lip, deep in the middle."""
        c, s = math.cos(t), math.sin(t)
        at = lambda r, o, x: (x, c * r - s * o, s * r + c * o)
        b.quad([at(r0, -half0, x0), at(r1, -half1, x1), at(r1, half1, x1), at(r0, half0, x0)], material)
        for sgn in (-1, 1):
            b.quad([at(r0, sgn * half0, x0), at(r1, sgn * half1, x1), at(r1, sgn * half1, x1 - thick), at(r0, sgn * half0, x0 - thick)], material)

    def hole(t, r0, r1, half0, half1, x):
        spoke(t, r0, x, half0, r1, x, half1, dark, 0.0)

    ring(0.92, 1.03, 0.495, body)                       # lip
    b.cyl((-0.48, 0, 0), (0.49, 0, 0), 0.99, 0.95, body, SIDES, caps=False)
    if style == "truck":                                # flat disc, ten holes, a hub you could sit on
        disc(0.93, 0.30, body)
        ring(0.62, 0.92, 0.34, body)
        for k in range(10):
            t = math.tau * k / 10
            y, z = math.cos(t) * 0.74, math.sin(t) * 0.74
            b.cyl((0.335, y, z), (0.352, y, z), 0.095, 0.095, dark, 8)
        b.cyl((0.30, 0, 0), (0.40, 0, 0), 0.56, 0.52, steel, 16)
        for k in range(10):
            t = math.tau * (k + 0.5) / 10
            y, z = math.cos(t) * 0.44, math.sin(t) * 0.44
            b.cyl((0.40, y, z), (0.45, y, z), 0.035, 0.030, chrome, 6)
        b.cyl((0.38, 0, 0), (0.56, 0, 0), 0.28, 0.22, chrome, 12)
    elif style in ("cap7", "cap8", "dial", "steel", "steel_black", "rusty", "moon", "holes"):
        disc(0.935, 0.45, body)
        if style in ("steel", "steel_black"):
            for k in range(8):
                hole(math.tau * k / 8, 0.56, 0.84, 0.045, 0.085, 0.47)
            b.cyl((0.44, 0, 0), (0.52, 0, 0), 0.26, 0.20, dark if style == "steel" else steel, 10)
        elif style == "rusty":
            for k in range(8):
                hole(math.tau * k / 8, 0.60, 0.84, 0.06, 0.08, 0.47)
            b.cyl((0.44, 0, 0), (0.50, 0, 0), 0.34, 0.26, rust, 10)
        elif style == "moon":                           # steel wheel with a chrome hubcap
            ring(0.66, 0.90, 0.46, steel)
            for k in range(12):
                hole(math.tau * k / 12, 0.72, 0.84, 0.05, 0.06, 0.475)
            b.cyl((0.44, 0, 0), (0.54, 0, 0), 0.62, 0.44, chrome, SIDES)
            b.cyl((0.54, 0, 0), (0.57, 0, 0), 0.40, 0.20, chrome, 16)
        elif style == "holes":                          # a flat disc with fifteen round holes
            for k in range(15):
                t = math.tau * k / 15
                y, z = math.cos(t) * 0.76, math.sin(t) * 0.76
                b.cyl((0.45, y, z), (0.47, y, z), 0.085, 0.085, dark, 8)
            b.cyl((0.44, 0, 0), (0.50, 0, 0), 0.50, 0.40, silver, SIDES)
            b.cyl((0.50, 0, 0), (0.52, 0, 0), 0.20, 0.16, chrome, 12)
        elif style == "dial":
            for k in range(10):
                t = math.tau * k / 10
                y, z = math.cos(t) * 0.71, math.sin(t) * 0.71
                b.cyl((0.45, y, z), (0.47, y, z), 0.165, 0.165, dark, 8)
            b.cyl((0.44, 0, 0), (0.51, 0, 0), 0.24, 0.20, chrome, 10)
        else:
            n = 7 if style == "cap7" else 8
            for k in range(n):
                t = math.tau * (k + 0.5) / n
                hole(t, 0.74 if n == 7 else 0.55, 0.92, 0.09 if n == 7 else 0.035, 0.14 if n == 7 else 0.13, 0.47)
            b.cyl((0.44, 0, 0), (0.51, 0, 0), 0.30, 0.24, chrome, 10)
    else:
        disc(0.94, 0.02, dark)
        ring(0.26, 0.66, 0.06, steel)                   # brake disc
        hub = 0.30
        if style == "twin":
            for k in range(5):
                for o in (-0.19, 0.19):
                    spoke(math.tau * k / 5 + 0.3 + o, 0.16, hub, 0.07, 0.95, 0.46, 0.06, silver)
        elif style == "ten":                            # ten thin ones
            for k in range(10):
                spoke(math.tau * k / 10, 0.16, hub, 0.055, 0.95, 0.46, 0.050, silver)
        elif style == "replica":                        # five fat gold spokes
            for k in range(5):
                spoke(math.tau * k / 5 + 0.3, 0.12, hub, 0.17, 0.95, 0.46, 0.13, gold)
        elif style == "original":                       # five spokes that split near the lip
            for k in range(5):
                t = math.tau * k / 5 + 0.3
                spoke(t, 0.12, hub, 0.11, 0.55, 0.40, 0.09, silver)
                for o in (-0.17, 0.17):
                    spoke(t + o * 0.55, 0.50, 0.39, 0.05, 0.96, 0.46, 0.05, silver)
        elif style == "mesh":                           # crossing bars, gold inside, bright lip
            for k in range(10):
                t = math.tau * k / 10
                for o in (-0.30, 0.30):
                    c0, c1 = t, t + o
                    p0 = (hub + 0.04, math.cos(c0) * 0.18, math.sin(c0) * 0.18)
                    p1 = (0.45, math.cos(c1) * 0.95, math.sin(c1) * 0.95)
                    b.cyl(p0, p1, 0.030, 0.030, gold, 4, caps=False)
            ring(0.90, 1.03, 0.50, chrome)
        elif style == "deep5":                          # Brown's: five curved spokes set deep, a wide polished lip with rivets
            ring(0.70, 1.03, 0.495, chrome)
            b.cyl((0.12, 0, 0), (0.49, 0, 0), 0.70, 0.70, chrome, SIDES, caps=False)
            for k in range(20):
                t = math.tau * k / 20
                y, z = math.cos(t) * 0.75, math.sin(t) * 0.75
                b.cyl((0.495, y, z), (0.53, y, z), 0.028, 0.022, steel, 5)
            for k in range(5):
                t = math.tau * k / 5 + 0.3
                spoke(t, 0.12, 0.22, 0.12, 0.42, 0.18, 0.15, silver)
                spoke(t + 0.16, 0.40, 0.18, 0.15, 0.71, 0.13, 0.12, silver)
            hub = 0.24
        else:                                           # "five"
            for k in range(5):
                spoke(math.tau * k / 5 + 0.3, 0.12, hub, 0.15, 0.95, 0.46, 0.12, silver)
        b.cyl((hub - 0.08, 0, 0), (hub + 0.10, 0, 0), 0.24, 0.17, gold if style in ("replica", "mesh") else silver, 10)
    return b.build(name, parent)


STYLES = ("cap7", "cap8", "dial", "steel", "rusty", "five", "twin", "steel_black", "replica", "original", "mesh", "truck", "moon", "holes", "ten", "deep5")


def assemble(name, style, size, radius, side, mount):
    """Tire and rim on a car in Blender, the way the game puts them together."""
    w, rr, r = dims(size)
    x = 0.085 - w / 2  # the outside of the tire stays flush with the bodywork
    a = tire(f"{name}_tire", size, mount)
    b = rim(f"{name}_rim", style, mount)
    for ob in (a, b):
        ob.location = (side * x, 0, 0)
        ob.rotation_euler = (0, 0, 0 if side > 0 else math.pi)
    b.scale = (w * 0.96, rr, rr)


if __name__ == "__main__":
    kit.reset()
    for s in DATA["sizes"]:
        tire("tire_" + re.sub(r"\D+", "_", s), s)
    for s in STYLES:
        rim("rim_" + s, s)
    for s in PREMIUM:
        assert any(l["brand"] == s for l in DATA["lines"]), s
        writing(s)
    for ob in bpy.data.objects:
        ob.data.shade_smooth()
        ob.data.set_sharp_from_angle(angle=math.radians(40))
    kit.save("wheels")
