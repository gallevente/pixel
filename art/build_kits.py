"""A fitted body kit for each car: lip, side skirts, diffuser and spoiler. bumpers.py adds the sport trim and the aftermarket.
Run: blender --background --factory-startup --python art/build_kits.py

Every piece is measured from the car's own bodywork, so it can't float or sink in.
check() then tests it against every wheel that fits, at the highest and lowest ride height."""
import json
import math
import os
import sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy
from mathutils import Vector
import kit
from kit import Batch, empty, loft
import bumpers
from build_cars import CARS
from build_wheels import DATA, dims

INFO = json.load(open(os.path.join(kit.ROOT, "game", "data", "cars.json"), encoding="utf-8"))
UP = Vector((0, 0, 1))


def line(a, b, n):
    return [a + (b - a) * i / (n - 1) for i in range(n)]


def flat(v):
    v = Vector((v.x, v.y, 0))
    return v.normalized()


class Kit:
    def __init__(self, car):
        self.car = car
        self.root = empty(car.name + "_kit", (0, 0, 0))
        self.pieces = {p: empty(p, (0, 0, 0), self.root) for p in ("lip", "skirts", "diffuser", "wing")}
        self.was = {}  # where the car's own kit sits, for the other kits

    def _edge(self, view, p, z=0.300):
        hit, n = self.car._cast(*self.car._ray(view, p, z))
        return hit, flat(n)

    def _strip(self, piece, view, points, out, bottom, material, top=0.312):
        """A solid apron along the bodywork. out and bottom are functions of the position, 0 to 1."""
        rings = []
        for i, p in enumerate(points):
            f = i / (len(points) - 1)
            hit, n = self._edge(view, p)
            o, z = out(f), bottom(f)
            at = lambda reach, zz: tuple(Vector((hit.x, hit.y, 0)) + n * reach + UP * zz)
            rings.append([at(0.026, top), at(0.034 + o * 0.35, top - 0.032), at(0.030 + o, z + 0.022), at(0.024 + o, z), at(-0.07, z + 0.012)])
        loft(f"{piece}_{view}_{points[0]:.2f}", rings, material, self.pieces[piece])

    # --- front

    def lip(self, reach, out, bottom, material=None, splitter=0.0, canards=0):
        c = self.car
        m = material or c.plastic
        self.was.setdefault("lip", {"reach": reach, "low": min(bottom(i / 20) for i in range(21))})
        self._strip("lip", "front", line(-reach, reach, 33), out, bottom, m)
        if splitter:
            rings = []
            for i, u in enumerate(line(-reach * 0.94, reach * 0.94, 33)):
                f = i / 32
                hit, n = self._edge("front", u)
                z = bottom(f)
                at = lambda r, zz: tuple(Vector((hit.x, hit.y, 0)) + n * r + UP * zz)
                o = 0.03 + out(f) + splitter * math.sin(math.pi * min(max(f, 0.06), 0.94)) ** 0.4
                rings.append([at(o, z + 0.006), at(o, z - 0.008), at(-0.04, z - 0.008), at(-0.04, z + 0.006)])
            loft("splitter", rings, c.dark, self.pieces["lip"])
        for k in range(canards):  # little winglets on the corners
            for s in (-1, 1):
                a, na = self._edge("front", s * 0.72, 0.36 + k * 0.07)
                b, nb = self._edge("front", s * 0.94, 0.39 + k * 0.07)
                up = UP * 0.010
                A0, B0 = a + na * 0.018, b + nb * 0.018
                A1, B1 = a + na * 0.070 + UP * -0.012, b + nb * 0.055 + UP * 0.02
                loft(f"canard_{k}_{s}", [[tuple(A0), tuple(A1), tuple(A1 + up), tuple(A0 + up)], [tuple(B0), tuple(B1), tuple(B1 + up), tuple(B0 + up)]], m, self.pieces["lip"])

    # --- sides

    def skirts(self, out, bottom, material=None, fin=0.0):
        c = self.car
        self.was.setdefault("skirts", {"low": min(bottom(i / 20) for i in range(21))})
        y0, y1 = c.axles[0] + c.arch_r + 0.035, c.axles[1] - c.arch_r - 0.035
        for view in ("left", "right"):
            self._strip("skirts", view, line(y0, y1, 22), out, bottom, material or c.plastic)
            if fin:
                rings = []
                for i, y in enumerate(line(y0 + 0.05, y1 - 0.05, 22)):
                    f = i / 21
                    hit, n = self._edge(view, y)
                    z = bottom(f)
                    at = lambda r, zz: tuple(Vector((hit.x, hit.y, 0)) + n * r + UP * zz)
                    rings.append([at(0.03 + out(f) + fin, z + 0.004), at(0.03 + out(f) + fin, z - 0.008), at(-0.04, z - 0.008), at(-0.04, z + 0.004)])
                loft("skirt_fin_" + view, rings, c.dark, self.pieces["skirts"])

    # --- rear. One piece, cut out above the exhaust on both sides

    def diffuser(self, reach, out, bottom, fins=4, material=None, width=0.27):
        c = self.car
        m = material or c.plastic
        self.was.setdefault("diffuser", {"reach": reach, "low": min(bottom(i / 20) for i in range(21)), "width": width})

        def low(f):
            u = abs(2 * f - 1) * reach
            cut = min(max((u - width - 0.02) / 0.05, 0.0), 1.0) * min(max((0.64 - u) / 0.05, 0.0), 1.0)
            return bottom(f) + (0.264 - bottom(f)) * cut
        self._strip("diffuser", "rear", line(-reach, reach, 49), out, low, m)
        b = Batch()
        for i in range(fins):  # upright fins in the middle
            x = -width * 0.86 + 2 * width * 0.86 * i / (fins - 1)
            hit, _ = self._edge("rear", x)
            b.box((x, hit.y + 0.015 + out(0.5) * 0.5, bottom(0.5) + 0.045), (0.016, 0.10 + out(0.5), 0.12), c.dark)
        b.build("fins", self.pieces["diffuser"])
    # --- spoilers

    def roof_spoiler(self, y, length, lift, w, material=None, gap=0.0, sweep=0.04):
        """Continues the roof over the rear window."""
        c = self.car
        self.was.setdefault("roof", (y, length, w))
        sides = ((-w, -gap), (gap, w)) if gap else ((-w, w),)
        for a, b in sides:
            rings = []
            for x in line(a, b, 13):
                p, _ = c._cast((x, y, 4), (0, 0, -1))
                q, _ = c._cast((x, y + 0.05, 4), (0, 0, -1))
                t = abs(x) / w
                tip = Vector((x, y + length - sweep * t * t, p.z + lift - 0.02 * t * t))
                rings.append([tuple(p + UP * 0.014), tuple(tip), tuple(tip - UP * 0.020), tuple(q + UP * 0.004), tuple(p - UP * 0.015)])
            loft(f"spoiler_{a:.2f}", rings, material or c.paint, self.pieces["wing"])

    def wing(self, y, w, height, chord, post, material=None, plates=0.10, decks=1, bow=0.0):
        """A proper wing on two posts."""
        c = self.car
        m = material or c.plastic
        self.was.setdefault("wing", (y, w, post))
        base, _ = c._cast((post, y, 4), (0, 0, -1))
        b = Batch()
        for s in (-1, 1):
            foot, _ = c._cast((s * post, y, 4), (0, 0, -1))
            z0, z1 = foot.z - 0.02, base.z + height
            b.box((s * post, y + chord * 0.1, (z0 + z1) / 2), (0.022, chord * 0.62, z1 - z0), m, 0.8)
        for d in range(decks):
            z = base.z + height + d * 0.075
            rings = []
            for x in line(-w, w, 15):
                t = abs(x) / w
                yy, zz = y + d * 0.05 + bow * t * t, z - bow * 0.35 * t * t
                k = chord * (1.0 - 0.35 * d)
                rings.append([(x, yy - k * 0.45, zz), (x, yy - k * 0.10, zz + 0.022), (x, yy + k * 0.55, zz + 0.030), (x, yy + k * 0.55, zz + 0.020), (x, yy - k * 0.10, zz - 0.006)])
            loft(f"blade_{d}", rings, m, self.pieces["wing"])
        for s in (-1, 1):
            yy, zz = y + bow, base.z + height - bow * 0.35
            b.box((s * (w + 0.006), yy + chord * 0.06, zz + 0.02 + (decks - 1) * 0.035), (0.016, chord * 1.15, plates + (decks - 1) * 0.07), m)
        b.build("posts", self.pieces["wing"])

    # --- does anything touch?

    def check(self):
        c, info = self.car, INFO[self.car.name]
        sizes = [dims(s) for s in info["sizes"]]
        tall, short = max(s[2] for s in sizes), min(s[2] for s in sizes)
        problems = []
        lowest = min((ob.matrix_world @ v.co).z for ob in self.root.children_recursive if ob.type == "MESH" for v in ob.data.vertices)
        clearance = lowest + (short - c.radius) - 0.08
        if clearance < 0.01:
            problems.append(f"drags on the ground by {-clearance:.3f}")
        closest = 1.0
        for ob in self.root.children_recursive:
            if ob.type != "MESH":
                continue
            pts = [v.co for v in ob.data.vertices]
            pts += [(ob.data.vertices[e.vertices[0]].co + ob.data.vertices[e.vertices[1]].co) / 2 for e in ob.data.edges]
            for p in pts:
                if abs(p.x) > c.track + 0.095 or abs(p.x) < c.track - 0.16:
                    continue
                for axle in c.axles:
                    for drop in (0.08, 0.0, -0.02):  # slammed, stock, raised
                        d = math.hypot(p.y - axle, p.z - (c.radius + drop)) - tall
                        closest = min(closest, d)
                        if d < 0.004:
                            problems.append(f"{ob.parent.name} touches a wheel ({d:.3f})")
        # The big sport exhaust hangs free
        ex, ey, ez = c.exhaust
        for ob in self.root.children_recursive:
            for v in ob.data.vertices if ob.type == "MESH" and ob.parent.name.endswith(("diffuser", "rbumper")) else ():
                if ey - 0.36 < v.co.y < ey + 0.21 and math.hypot(v.co.x - ex, v.co.z - ez) < 0.067:
                    problems.append(f"{ob.parent.name} touches the exhaust")
        if ez - 0.064 + (short - c.radius) - 0.08 < 0.005:
            problems.append("exhaust drags")
        # The tire must stay inside the arch, even slammed
        for axle in c.axles:
            for z in (c.radius + c.arch_r + 0.01, c.radius + c.arch_r + 0.05):
                hit, _ = c._cast((4, axle, z), (-1, 0, 0))
                if hit.x < c.track + 0.085 + 0.002:
                    problems.append(f"tire sticks out of the arch by {c.track + 0.085 - hit.x:.3f}")
        tris = sum(len(p.vertices) - 2 for ob in self.root.children_recursive if ob.type == "MESH" for p in ob.data.polygons)
        print(f"{c.name}: kit {tris} triangles, {closest * 1000:.0f} mm from the nearest wheel, {clearance * 1000:.0f} mm off the ground when slammed:", "OK" if not problems else sorted(set(problems)))
        return not problems

    def done(self):
        for ob in self.root.children_recursive:
            if ob.type == "MESH":
                ob.data.shade_smooth()
                ob.data.set_sharp_from_angle(angle=math.radians(35))
        return self


# out/bottom get f from 0 to 1 along the piece; mid is 1 in the middle and 0 at the ends
mid = lambda f: math.sin(math.pi * f)
ends = lambda f: abs(2 * f - 1) ** 2


def corsetta(c):
    """Big dreams, small car: flared corners and a wing from a much faster one."""
    k = Kit(c)
    k.lip(0.82, lambda f: 0.030 + 0.030 * ends(f), lambda f: 0.165 - 0.020 * ends(f))
    k.skirts(lambda f: 0.020 + 0.030 * f, lambda f: 0.160)
    k.diffuser(0.78, lambda f: 0.030, lambda f: 0.170, fins=3, width=0.24)
    k.wing(1.24, 0.60, 0.13, 0.24, 0.40, c.plastic, plates=0.11)
    return k


def swallow(c):
    """Slim and cheeky, with a split roof spoiler."""
    k = Kit(c)
    k.lip(0.78, lambda f: 0.026 + 0.020 * mid(f), lambda f: 0.180, c.paint)
    k.skirts(lambda f: 0.018, lambda f: 0.175, c.paint)
    k.diffuser(0.74, lambda f: 0.020, lambda f: 0.185, fins=3)
    k.roof_spoiler(0.98, 0.22, 0.005, 0.54, c.paint, gap=0.05)
    return k


def gulf(c):
    """Straight lines and no jokes."""
    k = Kit(c)
    k.lip(0.92, lambda f: 0.045, lambda f: 0.150, c.paint, splitter=0.030)
    k.skirts(lambda f: 0.035, lambda f: 0.150, c.paint)
    k.diffuser(0.88, lambda f: 0.035, lambda f: 0.160, fins=5, material=c.paint)
    k.roof_spoiler(1.46, 0.26, 0.000, 0.63, c.paint, sweep=0.02)
    return k


def civet(c):
    """Pointed chin, tall wing, loud opinions."""
    k = Kit(c)
    k.lip(0.92, lambda f: 0.020 + 0.055 * mid(f) ** 2, lambda f: 0.155, c.plastic)
    k.skirts(lambda f: 0.018 + 0.030 * (1 - f) ** 3 + 0.030 * f ** 3, lambda f: 0.160)
    k.diffuser(0.96, lambda f: 0.030, lambda f: 0.165, fins=4)
    k.wing(1.96, 0.66, 0.20, 0.22, 0.46, c.paint, plates=0.07, bow=0.05)
    return k


def alba(c):
    """Opens round the shield, curves everywhere else."""
    k = Kit(c)
    shield = lambda f: max(0.0, 1 - abs(f - 0.5) / 0.09)
    k.lip(0.94, lambda f: 0.050 - 0.030 * shield(f) - 0.020 * ends(f), lambda f: 0.150 + 0.070 * shield(f), c.paint)
    k.skirts(lambda f: 0.020 + 0.030 * mid(f), lambda f: 0.165 - 0.015 * mid(f), c.paint)
    k.diffuser(0.84, lambda f: 0.035, lambda f: 0.165, fins=4)
    k.roof_spoiler(1.38, 0.24, 0.015, 0.56, c.paint, sweep=0.07)
    return k


def bayern(c):
    """Splitter corners, deep skirts and a double wing."""
    k = Kit(c)
    k.lip(0.88, lambda f: 0.030 + 0.030 * ends(f), lambda f: 0.150, c.plastic, splitter=0.045, canards=1)
    k.skirts(lambda f: 0.040, lambda f: 0.145, c.paint, fin=0.018)
    k.diffuser(0.94, lambda f: 0.040, lambda f: 0.160, fins=5)
    k.wing(1.90, 0.68, 0.12, 0.22, 0.48, c.paint, plates=0.10, decks=2)
    return k


def audax(c):
    """Understatement with a ducktail."""
    k = Kit(c)
    k.lip(0.96, lambda f: 0.040 + 0.015 * mid(f), lambda f: 0.155, c.paint)
    k.skirts(lambda f: 0.026, lambda f: 0.155, c.paint)
    k.diffuser(1.00, lambda f: 0.030, lambda f: 0.160, fins=6, width=0.30)
    k.roof_spoiler(1.96, 0.20, 0.050, 0.68, c.paint, sweep=0.06)
    return k


def loganov(c):
    """Straight from a cup car, minus the sponsors."""
    k = Kit(c)
    k.lip(0.88, lambda f: 0.032 + 0.018 * mid(f), lambda f: 0.165, c.plastic)
    k.skirts(lambda f: 0.022, lambda f: 0.165)
    k.diffuser(0.84, lambda f: 0.028, lambda f: 0.175, fins=3)
    k.wing(1.88, 0.64, 0.15, 0.22, 0.44, c.plastic, plates=0.09)
    return k


def volta(c):
    """As square as the car itself."""
    k = Kit(c)
    k.lip(0.92, lambda f: 0.046, lambda f: 0.155, c.plastic, splitter=0.028)
    k.skirts(lambda f: 0.032, lambda f: 0.155)
    k.diffuser(0.90, lambda f: 0.036, lambda f: 0.165, fins=4)
    k.roof_spoiler(1.80, 0.26, 0.004, 0.66, c.paint, sweep=0.01)
    return k


def trabent(c):
    """As much aero as two strokes deserve."""
    k = Kit(c)
    k.lip(0.70, lambda f: 0.026 + 0.012 * mid(f), lambda f: 0.200, c.plastic)
    k.skirts(lambda f: 0.016, lambda f: 0.190)
    k.diffuser(0.68, lambda f: 0.020, lambda f: 0.205, fins=2, width=0.20)
    k.wing(1.58, 0.52, 0.13, 0.20, 0.34, c.plastic, plates=0.09)
    return k


def semyorka(c):
    """Seen on every second one at the edge of town. Matt black, always."""
    k = Kit(c)
    k.lip(0.78, lambda f: 0.036, lambda f: 0.170, c.plastic, splitter=0.030)
    k.skirts(lambda f: 0.026, lambda f: 0.165)
    k.diffuser(0.74, lambda f: 0.026, lambda f: 0.180, fins=3, width=0.24)
    k.wing(1.86, 0.60, 0.12, 0.22, 0.42, c.plastic, plates=0.10)
    return k


def klassik(c):
    """Deep, square and in the colour of the car, as a tuner from Affalterbach would do it."""
    k = Kit(c)
    k.lip(0.92, lambda f: 0.044, lambda f: 0.155, c.paint)
    k.skirts(lambda f: 0.036, lambda f: 0.155, c.paint)
    k.diffuser(0.94, lambda f: 0.034, lambda f: 0.165, fins=3, material=c.paint)
    k.roof_spoiler(2.02, 0.20, 0.045, 0.70, c.paint, sweep=0.02)
    return k


def oktavia(c):
    """The spoiler that tells taxis from the other kind."""
    k = Kit(c)
    k.lip(0.92, lambda f: 0.040 + 0.012 * mid(f), lambda f: 0.155, c.paint)
    k.skirts(lambda f: 0.026, lambda f: 0.155, c.paint)
    k.diffuser(0.88, lambda f: 0.032, lambda f: 0.165, fins=4)
    k.wing(2.00, 0.66, 0.085, 0.20, 0.52, c.paint, plates=0.05, bow=-0.06)
    return k


def passage(c):
    """Nobody at the office notices."""
    k = Kit(c)
    k.lip(0.94, lambda f: 0.034, lambda f: 0.160, c.paint)
    k.skirts(lambda f: 0.024, lambda f: 0.160, c.paint)
    k.diffuser(0.92, lambda f: 0.028, lambda f: 0.165, fins=5, width=0.28)
    k.roof_spoiler(2.00, 0.20, 0.040, 0.66, c.paint, sweep=0.06)
    return k


def fiver(c):
    """What the bodyguards order."""
    k = Kit(c)
    k.lip(0.94, lambda f: 0.036 + 0.020 * ends(f), lambda f: 0.150, c.paint, splitter=0.030)
    k.skirts(lambda f: 0.034, lambda f: 0.150, c.paint)
    k.diffuser(0.96, lambda f: 0.036, lambda f: 0.160, fins=5)
    k.roof_spoiler(2.04, 0.19, 0.050, 0.70, c.paint, sweep=0.05)
    return k


def audax6(c):
    """A little lower, a little wider, not a word about it."""
    k = Kit(c)
    k.lip(0.98, lambda f: 0.042 + 0.012 * mid(f), lambda f: 0.155, c.paint)
    k.skirts(lambda f: 0.028, lambda f: 0.155, c.paint)
    k.diffuser(1.00, lambda f: 0.032, lambda f: 0.160, fins=6, width=0.30)
    k.roof_spoiler(2.06, 0.20, 0.050, 0.70, c.paint, sweep=0.07)
    return k


def avantgard(c):
    """Three letters on the boot, and everything else to match."""
    k = Kit(c)
    k.lip(0.98, lambda f: 0.040 + 0.018 * ends(f), lambda f: 0.155, c.paint, splitter=0.025)
    k.skirts(lambda f: 0.034 + 0.010 * f, lambda f: 0.150, c.paint)
    k.diffuser(1.00, lambda f: 0.036, lambda f: 0.160, fins=4, width=0.30)
    k.roof_spoiler(2.06, 0.18, 0.040, 0.70, c.paint, sweep=0.05)
    return k


def julietta(c):
    """Opens round the shield, like the big sister's."""
    k = Kit(c)
    shield = lambda f: max(0.0, 1 - abs(f - 0.5) / 0.09)
    k.lip(0.98, lambda f: 0.048 - 0.028 * shield(f) - 0.016 * ends(f), lambda f: 0.150 + 0.070 * shield(f), c.plastic)
    k.skirts(lambda f: 0.022 + 0.026 * mid(f), lambda f: 0.160 - 0.012 * mid(f), c.paint)
    k.diffuser(0.90, lambda f: 0.038, lambda f: 0.165, fins=5)
    k.roof_spoiler(1.46, 0.24, 0.010, 0.58, c.paint, sweep=0.07)
    return k


def imprezza(c):
    """Gravel would like a word with this lip."""
    k = Kit(c)
    k.lip(0.92, lambda f: 0.040 + 0.016 * ends(f), lambda f: 0.155, c.paint, splitter=0.030, canards=1)
    k.skirts(lambda f: 0.030, lambda f: 0.155, c.paint)
    k.diffuser(0.92, lambda f: 0.034, lambda f: 0.165, fins=4)
    k.wing(1.92, 0.70, 0.22, 0.22, 0.52, c.paint, plates=0.12)
    return k


def bokster(c):
    """Borrowed from the race taxi."""
    k = Kit(c)
    k.lip(0.92, lambda f: 0.034 + 0.016 * ends(f), lambda f: 0.140, c.plastic, splitter=0.030)
    k.skirts(lambda f: 0.026 + 0.018 * f, lambda f: 0.145, c.paint)
    k.diffuser(0.90, lambda f: 0.034, lambda f: 0.160, fins=5)
    k.wing(1.74, 0.64, 0.20, 0.22, 0.40, c.paint, plates=0.08, bow=0.04)
    return k


def neo(c):
    """Carbon, or something that looks like it from the next lane."""
    k = Kit(c)
    k.lip(0.94, lambda f: 0.034 + 0.026 * ends(f), lambda f: 0.145, c.plastic, splitter=0.040)
    k.skirts(lambda f: 0.036, lambda f: 0.145, c.paint, fin=0.016)
    k.diffuser(0.96, lambda f: 0.042, lambda f: 0.160, fins=6, width=0.30)
    k.roof_spoiler(1.98, 0.18, 0.045, 0.68, c.plastic, sweep=0.06)
    return k


def evo(c):
    """It came with a wing. This is the bigger one."""
    k = Kit(c)
    k.lip(0.94, lambda f: 0.040 + 0.018 * ends(f), lambda f: 0.140, c.plastic, splitter=0.040, canards=2)
    k.skirts(lambda f: 0.030, lambda f: 0.145, c.paint, fin=0.016)
    k.diffuser(0.96, lambda f: 0.040, lambda f: 0.160, fins=6, width=0.30)
    k.wing(1.96, 0.74, 0.23, 0.24, 0.54, c.paint, plates=0.15)
    return k


def karolla(c):
    """The homologation special, for a car nobody homologated anything for."""
    k = Kit(c)
    k.lip(0.84, lambda f: 0.030 + 0.020 * mid(f), lambda f: 0.165, c.paint)
    k.skirts(lambda f: 0.024, lambda f: 0.165, c.paint)
    k.diffuser(0.80, lambda f: 0.028, lambda f: 0.175, fins=3)
    k.roof_spoiler(1.30, 0.24, 0.010, 0.60, c.paint, sweep=0.03)
    return k


def hachi(c):
    """What the tofu shop's son would bolt on, if he had money."""
    k = Kit(c)
    k.lip(0.80, lambda f: 0.030 + 0.020 * ends(f), lambda f: 0.180, c.plastic)
    k.skirts(lambda f: 0.022, lambda f: 0.180, c.plastic)
    k.diffuser(0.78, lambda f: 0.026, lambda f: 0.190, fins=3)
    k.roof_spoiler(1.86, 0.16, 0.040, 0.60, c.plastic, sweep=0.02)
    return k


def sylvie(c):
    """Deep lip, square skirts and a wing on stilts, as every drift video wants it."""
    k = Kit(c)
    k.lip(0.92, lambda f: 0.040 + 0.020 * ends(f), lambda f: 0.140, c.paint, splitter=0.030)
    k.skirts(lambda f: 0.034, lambda f: 0.140, c.paint)
    k.diffuser(0.92, lambda f: 0.036, lambda f: 0.160, fins=5)
    k.wing(2.00, 0.68, 0.17, 0.22, 0.48, c.paint, plates=0.08)
    return k


def gtzero(c):
    """Its own spoilers moved by themselves. These ones stay put."""
    k = Kit(c)
    k.lip(0.98, lambda f: 0.036 + 0.020 * ends(f), lambda f: 0.140, c.paint, splitter=0.030)
    k.skirts(lambda f: 0.030, lambda f: 0.145, c.paint)
    k.diffuser(0.98, lambda f: 0.036, lambda f: 0.160, fins=6, width=0.30)
    k.wing(2.06, 0.76, 0.10, 0.24, 0.54, c.paint, plates=0.07)
    return k


def zett350(c):
    """Lower, wider, and a lip that finds every speed bump in town."""
    k = Kit(c)
    k.lip(0.96, lambda f: 0.040 + 0.024 * ends(f), lambda f: 0.140, c.paint, splitter=0.035)
    k.skirts(lambda f: 0.032, lambda f: 0.145, c.paint)
    k.diffuser(0.96, lambda f: 0.040, lambda f: 0.160, fins=6, width=0.30)
    k.roof_spoiler(1.98, 0.14, 0.030, 0.70, c.paint, sweep=0.05)
    return k


def zett370(c):
    """The racing department's version, with a tail that turns up at the end."""
    k = Kit(c)
    k.lip(0.98, lambda f: 0.044 + 0.024 * ends(f), lambda f: 0.140, c.plastic, splitter=0.040)
    k.skirts(lambda f: 0.034, lambda f: 0.145, c.paint, fin=0.014)
    k.diffuser(0.98, lambda f: 0.042, lambda f: 0.160, fins=6, width=0.32)
    k.wing(1.96, 0.72, 0.10, 0.22, 0.50, c.plastic, plates=0.07)
    return k


def rz7(c):
    """From a rotary shop that will also sell you a spare engine."""
    k = Kit(c)
    k.lip(0.90, lambda f: 0.036 + 0.030 * mid(f), lambda f: 0.140, c.paint, splitter=0.030)
    k.skirts(lambda f: 0.030, lambda f: 0.140, c.paint)
    k.diffuser(0.92, lambda f: 0.036, lambda f: 0.155, fins=5)
    k.wing(1.92, 0.72, 0.13, 0.22, 0.50, c.paint, plates=0.08, bow=0.04)
    return k


def skyliner(c):
    """What the tuning house put on the ones that went to the Nurburgring."""
    k = Kit(c)
    k.lip(0.94, lambda f: 0.040 + 0.020 * ends(f), lambda f: 0.140, c.plastic, splitter=0.040, canards=1)
    k.skirts(lambda f: 0.034, lambda f: 0.145, c.paint, fin=0.016)
    k.diffuser(0.96, lambda f: 0.040, lambda f: 0.160, fins=6, width=0.30)
    k.wing(2.04, 0.70, 0.15, 0.24, 0.50, c.paint, plates=0.08)
    return k


def suprema(c):
    """It came with the hoop wing. This one is the hoop wing, a lip and skirts to match."""
    k = Kit(c)
    k.lip(0.96, lambda f: 0.036 + 0.020 * ends(f), lambda f: 0.140, c.paint, splitter=0.030)
    k.skirts(lambda f: 0.030, lambda f: 0.145, c.paint)
    k.diffuser(0.96, lambda f: 0.036, lambda f: 0.160, fins=6, width=0.30)
    k.wing(1.98, 0.78, 0.22, 0.24, 0.62, c.paint, plates=0.06, bow=0.08)
    return k


def junior(c):
    """The second evolution: a wing you can adjust with a spanner, and a chin to match."""
    k = Kit(c)
    k.lip(0.92, lambda f: 0.050 + 0.030 * ends(f), lambda f: 0.150, c.paint, splitter=0.030)
    k.skirts(lambda f: 0.040, lambda f: 0.150, c.paint)
    k.diffuser(0.88, lambda f: 0.036, lambda f: 0.165, fins=4)
    k.wing(1.98, 0.72, 0.17, 0.26, 0.50, c.paint, plates=0.10, decks=2)
    return k


def civic89(c):
    """Osaka loop style: a black chin, plain skirts and a small lip on the boot. Nothing that would slow it down on a night run."""
    k = Kit(c)
    k.lip(0.86, lambda f: 0.034 + 0.018 * ends(f), lambda f: 0.160, c.plastic, splitter=0.025)
    k.skirts(lambda f: 0.026, lambda f: 0.160, c.paint)
    k.diffuser(0.82, lambda f: 0.030, lambda f: 0.170, fins=3)
    k.roof_spoiler(1.98, 0.10, 0.025, 0.62, c.paint, sweep=0.03)
    return k


KITS = {f.__name__: f for f in (corsetta, swallow, gulf, civet, alba, bayern, audax, loganov, volta, trabent, semyorka, klassik, oktavia, passage, fiver, audax6, avantgard, julietta, imprezza, bokster, neo, evo,
                                karolla, hachi, sylvie, gtzero, zett350, zett370, rz7, skyliner, suprema, junior, civic89)}

if __name__ == "__main__":
    wanted = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else list(KITS)
    good = True
    for name in wanted:
        kit.reset()
        c = CARS[name]()
        k = KITS[name](c)
        bumpers.dress(k)
        good = k.done().check() and good
        for ob in [c.root, *c.root.children_recursive]:
            bpy.data.objects.remove(ob)
        kit.save(name + "_kit")
    print("ALL KITS FIT" if good else "SOMETHING TOUCHES")
