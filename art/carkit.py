"""Builds a low-poly car from a side profile and features wrapped onto its skin.

Axes: the car faces -Y, its right-hand side is -X, 1 unit = 1 m.
Features are given in flat coordinates and projected onto the bodywork:
  side (y, z)      seen from the side
  front/rear (u, z) u = distance from the middle, measured along the bumper, so it wraps round corners
  top (x, y)       seen from above
"""
import math
import os
import bpy
from mathutils import Vector
from mathutils.bvhtree import BVHTree
import kit
from kit import Batch, empty, loft, mat


def smooth(keys, samples):
    """Monotone cubic through rows of (position, value, value, ...): rounded, but never overshooting."""
    xs = [k[0] for k in keys]
    grid = sorted(set(xs) | {xs[0] + (xs[-1] - xs[0]) * i / (samples - 1) for i in range(samples)})
    grid = [g for i, g in enumerate(grid) if i == 0 or g in xs or g - grid[i - 1] > 0.02]
    cols = []
    for c in range(1, len(keys[0])):
        v = [k[c] for k in keys]
        d = [(v[i + 1] - v[i]) / (xs[i + 1] - xs[i]) for i in range(len(xs) - 1)]
        m = [d[0]] + [0.0 if d[i - 1] * d[i] <= 0 else 2 * d[i - 1] * d[i] / (d[i - 1] + d[i]) for i in range(1, len(d))] + [d[-1]]
        out = []
        for g in grid:
            i = min(max(sum(x <= g for x in xs) - 1, 0), len(xs) - 2)
            h = xs[i + 1] - xs[i]
            t = (g - xs[i]) / h
            out.append((2 * t**3 - 3 * t**2 + 1) * v[i] + (t**3 - 2 * t**2 + t) * h * m[i]
                       + (-2 * t**3 + 3 * t**2) * v[i + 1] + (t**3 - t**2) * h * m[i + 1])
        cols.append(out)
    return list(zip(grid, *cols))


def at(rows, y):
    """Linear lookup in the output of smooth()."""
    y = min(max(y, rows[0][0]), rows[-1][0])
    for a, b in zip(rows, rows[1:]):
        if y <= b[0]:
            f = (y - a[0]) / (b[0] - a[0])
            return [p + (q - p) * f for p, q in zip(a[1:], b[1:])]


SILL = 0.05  # how far the window line lies below the line from hood to boot


def waistline(rows, front, rear):
    """Lowers the body between windscreen and rear window, so the side windows get their real height."""
    ease = lambda f: (lambda g: g * g * (3 - 2 * g))(min(max(f, 0.0), 1.0))
    return [(y, low, belt - SILL * ease((y - front) / 0.45) * ease((rear - y) / 0.45), w, crown) for y, low, belt, w, crown in rows]


def round_tail(rows, r=0.15):
    """Seen from above, the last bit of the body runs round the corner instead of ending square."""
    end = rows[-1][0]
    extra = [end - r * (1 - math.sin(math.radians(a))) for a in (0, 25, 45, 60, 72, 82, 90)]
    out = []
    for y in sorted({row[0] for row in rows} | set(extra)):
        if out and y - out[-1][0] < 0.004:
            continue
        low, belt, w, crown = at(rows, y)
        if y > end - r:
            w -= r - math.sqrt(max(r * r - (y - end + r) ** 2, 0.0))
        out.append((y, low, belt, w, crown))
    return out


def spread(poly, n):
    """n points evenly along a polyline."""
    if len(poly) == 1:
        return poly * n
    d = [0.0]
    for a, b in zip(poly, poly[1:]):
        d.append(d[-1] + math.dist(a, b))
    out = []
    for i in range(n):
        s = d[-1] * i / (n - 1)
        k = min(max(sum(x <= s + 1e-9 for x in d) - 1, 0), len(poly) - 2)
        f = (s - d[k]) / max(d[k + 1] - d[k], 1e-9)
        out.append(tuple(p + (q - p) * f for p, q in zip(poly[k], poly[k + 1])))
    return out


class Car:
    def __init__(self, name, body, cabin, axles, radius, track, colour, lean=0.28, arch=0.06, roof=None):
        """body rows: (y, bottom, belt, half width, crown). cabin rows: (y, height, half width at the belt). roof: its colour, when it is made of cloth."""
        kit._mats.clear()
        self.name, self.axles, self.radius, self.track = name, axles, radius, track
        self.paint = mat("paint", colour, 0.5)
        self.plastic = mat("plastic", (44, 46, 52), 0.9)
        self.dark = mat("dark", (20, 20, 26), 1.0)
        self.gap = mat("gap", tuple(int(c * 0.35) for c in colour), 1.0)
        self.glass = mat("glass", (46, 64, 84), 0.15)
        self.shine = mat("glass_shine", (112, 142, 164), 0.2)
        self.inside = mat("interior", (24, 31, 43), 0.9)
        self.rubber = mat("rubber", (28, 28, 32), 1.0)
        self.silver = mat("hubcap", (182, 186, 192), 0.45, 0.3)
        self.steel = mat("steel", (92, 94, 100), 0.6, 0.3)
        self.chrome = mat("chrome", (214, 218, 224), 0.2, 0.6)
        self.lens = mat("lens", (150, 164, 176), 0.2)
        self.lamp = mat("headlight", (255, 242, 204), 0.3, glow=1.5)
        self.tail = mat("taillight", (206, 32, 34), 0.4, glow=0.8)
        self.amber = mat("indicator", (238, 138, 36), 0.4)
        self.plate = mat("plate", (232, 230, 216), 0.7)
        self.blue = mat("plate_blue", (44, 84, 164), 0.7)
        self.root = empty(name, (0, 0, 0))
        self.sheets = {}
        self.into, self.lift = "details", None  # build_kits.py draws on top of a new bumper: which sheet, and how far that bumper stands out at (u, z)
        self.seen, self.bumpers = [], {}  # what lies on nose and tail: (view, low, high, out, material)

        self.body_rows = waistline(round_tail(smooth(body, 30)), cabin[0][0] - 0.05, cabin[-1][0] - 0.10)
        rings = []
        for y, low, belt, w, crown in self.body_rows:
            h = belt - low
            s = min(h / 0.6, 1.0)
            half = [(w * 0.86, low), (w * 0.965, low + 0.05 * s), (w, low + 0.17 * s), (w, low + h * 0.56),
                    (w * 0.985, belt - 0.11 * s), (w * 0.945, belt - 0.035 * s), (w * 0.86, belt),
                    (w * 0.5, belt + crown * 0.78), (0.0, belt + crown)]
            rings.append([(x, y, z) for x, z in half] + [(-x, y, z) for x, z in reversed(half[:-1])])
        self.body = loft("body", rings, [self.paint, self.dark], self.root)

        self.cabin_rows = smooth(cabin, 30)
        rings = []
        for y, top, w in self.cabin_rows:
            base = at(self.body_rows, y)[1] - 0.05
            t = max(top - base, 0.01)
            k = min(t / 0.35, 1.0)
            half = [(w, base), (w - lean * t * 0.42, base + t * 0.5), (w - lean * t * 0.86, base + t * 0.86),
                    (w - lean * t - 0.045 * k, base + t * 0.965), (w * 0.45, top + 0.012 * k), (0.0, top + 0.02 * k)]
            rings.append([(x, y, z) for x, z in half] + [(-x, y, z) for x, z in reversed(half[:-1])])
        self.cabin = loft("cabin", rings, mat("cloth", roof, 1.0) if roof else self.paint, self.root)

        verts, polys = [], []
        for ob in (self.body, self.cabin):
            o = len(verts)
            verts += [v.co.copy() for v in ob.data.vertices]
            polys += [tuple(o + i for i in p.vertices) for p in ob.data.polygons]
        self.skin = BVHTree.FromPolygons(verts, polys)
        self._outline = {end: self._measure(end) for end in (-1, 1)}
        self._arches(radius + arch)

    # --- projection

    def _cast(self, origin, direction):
        hit, normal, _, _ = self.skin.ray_cast(Vector(origin), Vector(direction))
        if hit is None:
            hit, normal, _, _ = self.skin.find_nearest(Vector(origin) + Vector(direction) * 3.0)
        if normal.dot(Vector(direction)) > 0:
            normal = -normal
        return hit, normal

    def _measure(self, end, z=0.55):
        """Arc length along the bumper for each angle round the axle."""
        pivot = self.axles[0 if end < 0 else 1]
        rows, last, length = [], None, 0.0
        for deg in range(0, 101, 2):
            a = math.radians(deg)
            d = Vector((math.sin(a), end * math.cos(a), 0))
            p, _ = self._cast(Vector((0, pivot, z)) + d * 4.0, -d)
            if last is not None:
                length += (p - last).length
            rows.append((length, a))
            last = p
        return rows

    def _ray(self, view, p, q):
        if view in ("front", "rear"):
            end = -1 if view == "front" else 1
            rows = self._outline[end]
            a = math.copysign(at([(l, a) for l, a in rows], abs(p))[0], p)
            d = Vector((math.sin(a), end * math.cos(a), 0))
            return Vector((0, self.axles[0 if end < 0 else 1], q)) + d * 4.0, -d
        if view == "left":
            return (4, p, q), (-1, 0, 0)
        if view == "right":
            return (-4, p, q), (1, 0, 0)
        if view == "ahead":
            return (p, -5, q), (0, 1, 0)
        if view == "behind":
            return (p, 5, q), (0, -1, 0)
        return (p, q, 4), (0, 0, -1)  # top

    def spot(self, view, p, q, out=0.0):
        """A point this far off the skin, or off the new bumper that covers it."""
        if not self.lift:
            hit, n = self._cast(*self._ray(view, p, q))
            return hit + n * out, n
        high = max(q, 0.300)
        hit = self._cast(*self._ray(view, p, high))[0]
        # the average direction round here: where two faces of the body meet, the skin would tear
        n = sum((self._cast(*self._ray(view, p + a, max(high + b, 0.300)))[1] for a in (-0.05, -0.025, 0, 0.025, 0.05) for b in (-0.04, 0, 0.04)), Vector())
        if q < 0.300:  # no bodywork down there: straight down from the lowest edge
            hit, n.z = Vector((hit.x, hit.y, q)), 0
        n.normalize()
        return hit + n * (out + self.lift(p, q)), n

    def patch(self, view, top, bottom, material, out=0.008, rows=3, cols=8, part=None):
        """Fills the area between two lines and lays it on the bodywork. rows: how many, or where they start and end from 0 to 1."""
        cuts = rows if isinstance(rows, list) else [r / rows for r in range(rows + 1)]
        part = part or self.into
        if part == "details" and view in ("front", "rear"):
            self.seen.append((view, min(q for _, q in top + bottom), max(q for _, q in top + bottom), out, material.name))
        if view in ("front", "rear"):  # fine enough to follow the corner of a bumper
            wide = max(p for p, _ in top + bottom) - min(p for p, _ in top + bottom)
            cols = max(cols, int(wide / (0.022 if self.lift else 0.045)) + 2)
        a, b = spread(top, cols), spread(bottom, cols)
        sheet = self.sheets.setdefault(part, ([], [], []))
        verts, faces, mats = sheet
        o = len(verts)
        normals = []
        for f in cuts:
            for p, q in zip(a, b):
                v, n = self.spot(view, p[0] + (q[0] - p[0]) * f, p[1] + (q[1] - p[1]) * f, out)
                verts.append(v)
                normals.append(n)
        if material not in mats:
            mats.append(material)
        for r in range(len(cuts) - 1):
            for c in range(cols - 1):
                i = r * cols + c
                quad = [o + i, o + i + 1, o + i + cols + 1, o + i + cols]
                v = [verts[k] for k in quad]
                facing = (v[2] - v[0]).cross(v[3] - v[1])
                if facing.length < 1e-9:
                    continue
                if facing.dot(normals[i]) < 0:
                    quad.reverse()
                faces.append((quad, mats.index(material)))

    def both(self, view, top, bottom, material, **kw):
        """The same patch on both sides of the car."""
        if view == "side":
            self.patch("left", top, bottom, material, **kw)
            self.patch("right", top, bottom, material, **kw)
        else:
            self.patch(view, top, bottom, material, **kw)
            self.patch(view, [(-p, q) for p, q in top], [(-p, q) for p, q in bottom], material, **kw)

    def rect(self, view, p0, p1, q0, q1, material, mirror=False, **kw):
        (self.both if mirror else self.patch)(view, [(p0, q1), (p1, q1)], [(p0, q0), (p1, q0)], material, **kw)

    def disc(self, view, p, q, r, material, mirror=True, squash=1.0, **kw):
        arc = [math.pi * i / 8 for i in range(9)]
        top = [(p - math.cos(t) * r * squash, q + math.sin(t) * r) for t in arc]
        bottom = [(p - math.cos(t) * r * squash, q - math.sin(t) * r) for t in arc]
        (self.both if mirror else self.patch)(view, top, bottom, material, **{"rows": 2, "cols": 9, **kw})

    # --- parts every car has

    def _arches(self, r):
        for y in self.axles:
            for s in (-1, 1):
                cut = Batch().cyl((s * 0.40, y, self.radius), (s * 1.2, y, self.radius), r, r, self.dark, 20).build("cut")
                mod = self.body.modifiers.new("arch", "BOOLEAN")
                mod.operation, mod.object = "DIFFERENCE", cut
                if hasattr(mod, "material_mode"):
                    mod.material_mode = "TRANSFER"
                bpy.context.view_layer.update()
                done = bpy.data.meshes.new_from_object(self.body.evaluated_get(bpy.context.evaluated_depsgraph_get()))
                self.body.modifiers.clear()
                self.body.data = done
                bpy.data.objects.remove(cut)
        self.arch_r = r

    def arch_trim(self, width=0.05, material=None):
        for y in self.axles:
            arc = [math.radians(a) for a in range(-12, 193, 12)]
            ring = lambda r: [(y - math.cos(t) * r, self.radius + math.sin(t) * r) for t in arc]
            self.both("side", ring(self.arch_r + width), ring(self.arch_r + 0.002), material or self.plastic, out=0.016, rows=1, cols=len(arc))

    def panel(self, part, view, top, bottom, material=None, rows=6, cols=10):
        """A door or hood: a separate painted sheet with a dark gap round it."""
        if view in ("left", "right"):
            top = [(p, q - SILL) for p, q in top]
        cx = sum(p[0] for p in top + bottom) / len(top + bottom)
        cz = sum(p[1] for p in top + bottom) / len(top + bottom)
        grow = lambda line: [(p + math.copysign(0.020, p - cx), q + math.copysign(0.020, q - cz)) for p, q in line]
        self.patch(view, grow(top), grow(bottom), self.gap, out=0.009, rows=rows * 2, cols=cols * 2)
        self.patch(view, top, bottom, material or self.paint, out=0.019, rows=rows * 2, cols=cols * 2, part=part)

    def window(self, top, bottom, frame=0.022, shine=None):
        """Side glass with a black surround."""
        deep, high = min(q for _, q in bottom), max(q for _, q in top)
        top = [(p, q - SILL * (1 - (q - deep) / (high - deep)) + 0.012 * (q - deep) / (high - deep)) for p, q in top]
        bottom = [(p, q - SILL) for p, q in bottom]
        cy = sum(p[0] for p in top + bottom) / len(top + bottom)
        cz = sum(p[1] for p in top + bottom) / len(top + bottom)
        grow = lambda line: [(p + math.copysign(frame, p - cy), q + math.copysign(frame * 0.8, q - cz)) for p, q in line]
        self.both("side", grow(top), grow(bottom), self.dark, out=0.007, rows=5, cols=12)
        self.both("side", top, bottom, self.glass, out=0.013, rows=5, cols=12)
        # somebody has to sit in there: shoulders and headrest of a seat
        y = bottom[0][0] + (bottom[-1][0] - bottom[0][0]) * 0.52
        z, high = at(bottom, y)[0], at(top, y)[0]
        seat = z + (high - z) * 0.40
        self.both("side", [(y - 0.01, seat), (y + 0.20, seat)], [(y - 0.05, z + 0.006), (y + 0.17, z + 0.006)], self.inside, out=0.0155, rows=2, cols=3)
        self.both("side", [(y + 0.07, z + (high - z) * 0.78), (y + 0.18, z + (high - z) * 0.78)], [(y + 0.05, seat + 0.015), (y + 0.17, seat + 0.015)], self.inside, out=0.0155, rows=2, cols=3)
        if shine:
            y, z0, z1 = shine
            self.both("side", [(y + 0.16, z1), (y + 0.25, z1)], [(y - 0.06, z0), (y + 0.03, z0)], self.shine, out=0.018, rows=4, cols=2)

    def screens(self, front, rear):
        """(z low, z high, half width low, half width high) for windscreen and rear window."""
        for view, (z0, z1, w0, w1) in (("ahead", front), ("behind", rear)):
            for grow, material, out in ((0.022, self.dark, 0.007), (0.0, self.glass, 0.013)):
                top = [(-w1 - grow, z1 + grow - 0.012), (0, z1 + grow), (w1 + grow, z1 + grow - 0.012)]
                bottom = [(-w0 - grow, z0 - grow + 0.012), (0, z0 - grow), (w0 + grow, z0 - grow + 0.012)]
                self.patch(view, top, bottom, material, out=out, rows=6, cols=13)
            h, w = z1 - z0, w0 * 0.52
            for s in (-1, 1):  # headrests
                self.patch(view, [(s * w - 0.10, z0 + h * 0.58), (s * w + 0.10, z0 + h * 0.58)], [(s * w - 0.15, z0 + 0.03), (s * w + 0.15, z0 + 0.03)], self.inside, out=0.0155, rows=3, cols=4)
            self.patch(view, [(-w0 + 0.05, z0 + h * 0.16), (w0 - 0.05, z0 + h * 0.16)], [(-w0 + 0.02, z0 + 0.01), (w0 - 0.02, z0 + 0.01)], self.inside, out=0.016, rows=1, cols=9)
            if view == "ahead":
                self.rect(view, -0.07, 0.07, z1 - 0.055, z1 - 0.025, self.dark, out=0.017, rows=1, cols=3)  # mirror
                self.disc(view, w, z0 + 0.10, 0.075, self.dark, mirror=False, squash=1.2, out=0.0165)  # steering wheel
                for x in (-0.04, w0 * 0.62):  # wipers
                    self.patch(view, [(x - w0 * 0.60, z0 + 0.052), (x, z0 + 0.016)], [(x - w0 * 0.60, z0 + 0.040), (x, z0 - 0.002)], self.dark, out=0.030, rows=1, cols=6)
            else:
                self.rect(view, -0.11, 0.11, z1 - 0.040, z1 - 0.018, self.tail, out=0.018, rows=1, cols=4)  # third brake light

    def plates(self, front=(0.0, 0.40), rear=(0.0, 0.62), out=0.03, views=("front", "rear")):
        self.plate_at, seen = {"front": front, "rear": rear, "out": out}, len(self.seen)
        for view, (u, z) in (("front", front), ("rear", rear)):
            if view not in views:
                continue
            self.rect(view, u - 0.26, u + 0.26, z - 0.06, z + 0.06, self.dark, out=out - 0.004, rows=1, cols=5)
            self.rect(view, u - 0.245, u + 0.245, z - 0.05, z + 0.05, self.plate, out=out, rows=1, cols=5)
            for k, wide in enumerate((0.030, 0.030, 0, 0.030, 0.014, 0.030, 0.030)):  # letters and numbers, too small to read
                if wide:
                    x = (u - 0.205 + k * 0.053) if view == "front" else (u - 0.185 + k * 0.055)
                    self.rect(view, x, x + wide, z - 0.030, z + 0.030, self.dark, out=out + 0.003, rows=1, cols=2)
            edge = u + 0.215 if view == "front" else u - 0.245  # the blue band is on the reader's left
            self.rect(view, edge, edge + 0.03, z - 0.05, z + 0.05, self.blue, out=out + 0.003, rows=1, cols=2)
        del self.seen[seen:]  # a new bumper brings the plate along instead of covering it

    def reach(self, view):
        """How far a bumper runs round the corner: up to the wheel arch."""
        end = -1 if view == "front" else 1
        pivot, best = self.axles[0 if end < 0 else 1], 0.6
        for length, a in self._outline[end]:
            d = Vector((math.sin(a), end * math.cos(a), 0))
            p, _ = self._cast(Vector((0, pivot, 0.55)) + d * 4.0, -d)
            if abs(p.y - pivot) > self.arch_r + 0.065:
                best = length
        return best

    def bumper(self, part, view, z0, z1, reach=None, material=None, out=0.022):
        """The bumper skin, wrapped from one wheel arch to the other."""
        reach = self.reach(view)
        self.bumpers[view] = (z0, z1, out)
        z0 = max(z0, 0.275)  # below that there is no bodywork to lie on
        self.patch(view, [(-reach, z1), (0, z1), (reach, z1)], [(-reach, z0), (0, z0), (reach, z0)], material or self.paint, out=out, rows=4, cols=25, part=part)

    def mirrors(self, y, z, material, size=(0.19, 0.11, 0.12)):
        b = Batch()
        for s in (-1, 1):
            p, _ = self._cast((s * 4, y, z), (-s, 0, 0))
            b.box((p.x + s * 0.03, y, z - 0.01), (0.10, 0.06, 0.05), self.plastic)
            b.box((p.x + s * 0.125, y, z + 0.02), size, material, 0.82)
        b.build("mirrors", self.root)

    def handles(self, spots, material, round_=False):
        for y, z in spots:
            z -= SILL * 0.6
            if round_:
                self.disc("left", y, z, 0.042, material, mirror=False, squash=1.15, out=0.030)
                self.disc("right", y, z, 0.042, material, mirror=False, squash=1.15, out=0.018)
            else:
                self.rect("side", y - 0.065, y + 0.065, z - 0.016, z + 0.018, material, mirror=True, out=0.032, rows=1, cols=3)

    def antenna(self, y, back=0.30):
        z = at(self.cabin_rows, y)[0]
        Batch().cyl((0, y, z), (0, y + back, z + 0.36), 0.010, 0.006, self.dark, 3).build("antenna", self.root)

    def pipes(self, xs, r=0.033):
        b, y = Batch(), self.body_rows[-1][0]
        for x in xs:
            z = self.body_rows[-1][1] - r - 0.006  # hangs under the bumper, never through it
            b.cyl((x, y - 0.30, z), (x, y + 0.04, z), r, r, self.steel, 8)
            b.cyl((x, y + 0.035, z), (x, y + 0.045, z), r * 0.7, r * 0.7, self.dark, 8)
        b.build("pipes", self.root)

    # --- wheels

    def wheels(self, style, size, odd=None):
        """Shown in Blender only; the game fits its own. odd: {"rr": style} for a wheel that doesn't match."""
        from build_wheels import assemble
        for i, y in enumerate(self.axles):
            for s, side in ((1, "l"), (-1, "r")):
                name = "fr"[i] + side
                mount = empty(f"mount_wheel_{name}", (s * self.track, y, self.radius), self.root)
                assemble(f"wheel_{name}", (odd or {}).get(name, style), size, self.radius, s, mount)
    # --- finish

    def gate(self, u0, u1, z0, z1, deck=None):
        """Seams of the tailgate or boot lid: u0 wide at height z0, u1 at z1. deck: (y at the glass, y at the edge, half width) on top."""
        end = deck[0] if deck else self.cabin_rows[-1][0]
        self.lid = {"low": [round(self.spot("rear", u0, z0)[0].x, 3), z0], "high": [round(self.spot("rear", u1, z1)[0].x, 3), z1],  # the game paints a carbon lid between these
                    "wide": deck[2] if deck else abs(round(self.spot("rear", u1, z1)[0].x, 3)), "from": round(-end, 3), "hatch": deck is None and self.body_rows[-1][0] - end < 0.25}
        t = 0.007
        self.both("rear", [(u1 - t, z1), (u1 + t, z1)], [(u0 - t, z0), (u0 + t, z0)], self.gap, out=0.009, rows=7, cols=2)
        self.rect("rear", -u0, u0, z0 - t, z0 + t, self.gap, out=0.009, rows=1, cols=13)
        if deck:
            y0, y1, x = deck
            self.both("top", [(x - t, y0), (x - t, y1)], [(x + t, y0), (x + t, y1)], self.gap, out=0.008, rows=1, cols=7)
            self.rect("top", -x, x, y0 - t, y0 + t, self.gap, out=0.008, rows=1, cols=11)

    def flap_spot(self):
        """Middle of the fuel flap, 16 cm square: up to the shoulder first, then back behind the wheel, until even the widest arch of a body kit (8 cm) stays clear of it."""
        rear, belt = self.axles[1], lambda y: at(self.body_rows, y)[1]
        y, drop = rear + 0.06, 0.17
        while math.hypot(max(y - rear - 0.082, 0), belt(y) - drop - 0.082 - self.radius) < self.arch_r + 0.085:
            if drop > 0.130:  # any higher and it folds over the shoulder
                drop -= 0.01
            else:
                y += 0.01
        return y, belt(y) - drop

    def trimmings(self):
        """The small things every car has: seams, fuel flap, side indicators."""
        front, rear = self.axles
        belt = lambda y: at(self.body_rows, y)[1]
        y = front + 0.20
        self.rect("side", y, y + 0.055, belt(y) - 0.165, belt(y) - 0.135, self.amber, mirror=True, out=0.016, rows=1, cols=2)
        y, z = self.flap_spot()
        self.rect("right", y - 0.082, y + 0.082, z - 0.082, z + 0.082, self.gap, out=0.009, rows=4, cols=4)
        self.rect("right", y - 0.070, y + 0.070, z - 0.070, z + 0.070, self.paint, out=0.014, rows=4, cols=4, part="body_flap")
        y0, y1 = self.cabin_rows[len(self.cabin_rows) // 3][0], self.cabin_rows[-5][0]  # roof seams
        x = self.cabin_rows[len(self.cabin_rows) // 2][2] * 0.66
        self.both("top", [(x - 0.007, y0), (x - 0.007, y1)], [(x + 0.007, y0), (x + 0.007, y1)], self.gap, out=0.006, rows=1, cols=10)

    def underside(self, exhaust_x):
        """What you see when it is on a lift: floor, engine, gearbox, exhaust, axles."""
        spec = open(os.path.join(kit.ROOT, "game", "data", self.name + ".tres"), encoding="utf-8").read()
        drive = int(spec.split("\ndrive = ")[1][0]) if "\ndrive = " in spec else 0  # 0 front, 1 rear, 2 all
        pan, rust = mat("underbody", (52, 52, 58), 1.0), mat("exhaust_old", (74, 58, 50), 1.0)
        front, rear = self.axles
        low = lambda y: at(self.body_rows, y)[0]
        b = Batch()
        n = 22
        y0, y1 = self.body_rows[1][0], self.body_rows[-2][0]
        for i in range(n):  # stays clear of the wheels
            y = y0 + (y1 - y0) * (i + 0.5) / n
            near = min(abs(y - front), abs(y - rear)) < self.arch_r + 0.08
            half = 0.46 if near else at(self.body_rows, y)[2] * 0.83
            b.box((0, y, low(y) - 0.004), (half * 2, (y1 - y0) / n + 0.004, 0.012), pan)
        z = low(0) - 0.02
        for s in (-1, 1):
            b.box((s * 0.40, (front + rear) / 2, z), (0.09, rear - front - 0.5, 0.05), self.dark)
        b.box((0.06, front - 0.02, z - 0.02), (0.44, 0.36, 0.12), self.steel)              # sump
        b.box((0.06, front - 0.02, z - 0.085), (0.34, 0.28, 0.02), self.dark)
        if drive == 0:
            b.box((-0.30, front + 0.02, z - 0.01), (0.26, 0.30, 0.12), self.steel)          # gearbox beside the engine
        else:
            b.cyl((0.04, front + 0.16, z - 0.01), (0.02, front + 0.80, z), 0.12, 0.06, self.steel, 8)
            b.cyl((0.02, front + 0.80, z), (0, rear - 0.10, z), 0.032, 0.032, self.steel, 8)  # driveshaft
            b.cyl((0, rear - 0.12, z + 0.01), (0, rear + 0.10, z + 0.01), 0.10, 0.08, self.steel, 8)
        for s in (-1, 1):
            hub = (s * (self.track - 0.19), self.radius)
            for y, driven in ((front, drive != 1), (rear, drive != 0)):
                b.cyl((s * 0.22, y + 0.06, z + 0.01), (hub[0], y, hub[1] - 0.10), 0.026, 0.026, self.dark, 5)
                if driven:
                    b.cyl((s * 0.16, y, z + 0.03), (hub[0], y, hub[1]), 0.022, 0.022, self.steel, 6)
        b.cyl((-0.50, rear + 0.05, z + 0.04), (0.50, rear + 0.05, z + 0.04), 0.040, 0.040, self.dark, 6)
        b.box((0.16, rear - 0.52, z), (0.62, 0.40, 0.09), self.dark)                       # fuel tank
        ez, tail = z - 0.012, self.body_rows[-1][0]
        x = math.copysign(0.20, exhaust_x)
        b.cyl((0.0, front + 0.14, ez), (x, front + 0.60, ez), 0.026, 0.026, rust, 7)
        b.cyl((x, front + 0.60, ez), (x, rear - 0.30, ez), 0.026, 0.026, rust, 7)
        b.cyl((x, front + 0.74, ez), (x, front + 1.02, ez), 0.055, 0.055, self.steel, 8)     # catalyst
        b.cyl((x, rear - 0.30, ez), (exhaust_x, rear + 0.24, ez + 0.02), 0.026, 0.026, rust, 7)
        b.cyl((exhaust_x, rear + 0.22, ez + 0.02), (exhaust_x, min(rear + 0.52, tail - 0.28), ez + 0.02), 0.058, 0.058, rust, 9)
        b.build("underside", self.root)

    def hang(self, parent):
        """Turns the patches drawn so far into objects."""
        for part, (verts, faces, mats) in self.sheets.items():
            me = bpy.data.meshes.new(part)
            me.from_pydata(verts, [], [f for f, _ in faces])
            for m in mats:
                me.materials.append(m)
            for poly, (_, i) in zip(me.polygons, faces):
                poly.material_index = i
            ob = bpy.data.objects.new(part, me)
            bpy.context.scene.collection.objects.link(ob)
            ob.parent = parent
        self.sheets = {}

    def done(self, wing, lip_z=0.22, exhaust_x=-0.42):
        self.trimmings()
        self.underside(exhaust_x)
        self.hang(self.root)
        for ob in self.root.children_recursive:
            if ob.type == "MESH" and not ob.name.startswith("wheel"):
                ob.data.shade_smooth()
                ob.data.set_sharp_from_angle(angle=math.radians(38))
        nose, tail = self.body_rows[0][0], self.body_rows[-1][0]
        empty("mount_engine", (0, self.axles[0], 0.5), self.root)
        empty("mount_wing", (0, *wing), self.root)
        empty("mount_lip", (0, nose + 0.30, lip_z), self.root)
        self.exhaust = (exhaust_x, tail - 0.04, self.body_rows[-1][1] - 0.072)
        empty("mount_exhaust", self.exhaust, self.root)
        empty("mount_nose", (0, nose, 0.5), self.root)
        return self
