"""Things that stand around in more than one place: trees, bushes, people, windows and lettering."""
import math
import random
from mathutils import Vector
from kit import Batch, mat
from build_font import glyphs

LETTERS = glyphs()


def ground(b, x0, x1, y0, y1, z, m):
    b.quad([(x0, y0, z), (x1, y0, z), (x1, y1, z), (x0, y1, z)], m)


def lettering(b, text, x, y, z, dot, m, centre=True, lean=0.0):
    """Writes with the game's own font on a wall that faces the camera. (x, z) is the bottom of the line."""
    width = sum(len(LETTERS[c][0]) + 1 for c in text) - 1
    if centre:
        x -= width * dot / 2
    for c in text:
        for r, row in enumerate(LETTERS[c]):
            k = 0
            while k < len(row):
                if row[k] != "#":
                    k += 1
                    continue
                start = k
                while k < len(row) and row[k] == "#":
                    k += 1
                z0, z1 = z + (6 - r) * dot, z + (7 - r) * dot
                s0, s1 = lean * (z0 - z), lean * (z1 - z)
                b.quad([(x + start * dot + s0, y, z0), (x + k * dot + s0, y, z0), (x + k * dot + s1, y, z1), (x + start * dot + s1, y, z1)], m)
        x += (len(LETTERS[c][0]) + 1) * dot


_ball = None


def blob(b, centre, r, m, rough=0.16, flat=1.0):
    """A lumpy ball of 80 triangles."""
    global _ball
    if _ball is None:
        import bmesh
        bm = bmesh.new()
        bmesh.ops.create_icosphere(bm, subdivisions=2, radius=1.0)
        _ball = ([v.co.copy() for v in bm.verts], [tuple(v.index for v in f.verts) for f in bm.faces])
        bm.free()
    verts, faces = _ball
    o, s = len(b.v), b._slot(m)
    for v in verts:
        k = r * random.uniform(1 - rough, 1 + rough)
        b.v.append((centre[0] + v.x * k, centre[1] + v.y * k, centre[2] + v.z * k * flat))
    b.f += [(tuple(o + i for i in f), s) for f in faces]


def tufts(b, centre, r, m, count, size=0.16, flat=1.0):
    """Loose leaves round a blob, so its outline is not a smooth curve."""
    for _ in range(count):
        d = Vector((random.gauss(0, 1), random.gauss(0, 1), random.gauss(0, 1))).normalized()
        p = Vector(centre) + Vector((d.x, d.y, d.z * flat)) * r * random.uniform(0.95, 1.16)
        u, w = d.orthogonal().normalized() * size, d.cross(d.orthogonal()).normalized() * size
        a = random.uniform(0, math.tau)
        u, w = u * math.cos(a) + w * math.sin(a), w * math.cos(a) - u * math.sin(a)
        b.quad([tuple(p - u), tuple(p + w * 0.6), tuple(p + u), tuple(p - w * 0.6)], m)


def tree(b, bark, leaf, leaf_light, height=4.6, x=0.0, y=0.0):
    top = Vector((x + 0.12, y, height * 0.50))
    b.cyl((x, y, 0), tuple(top), 0.17, 0.11, bark, 7)
    for a in range(5):
        t = math.tau * a / 5 + random.uniform(-0.3, 0.3)
        tip = top + Vector((math.cos(t) * 0.85, math.sin(t) * 0.75, random.uniform(0.5, 1.2)))
        b.cyl(tuple(top - Vector((0, 0, 0.3))), tuple(tip), 0.07, 0.03, bark, 4)
        r = random.uniform(0.62, 0.85)
        blob(b, tip, r, leaf if a % 2 else leaf_light)
        tufts(b, tip, r, leaf_light if a % 2 else leaf, 16)
    for dz, r in ((1.15, 0.95), (1.85, 0.70)):
        c = top + Vector((random.uniform(-0.15, 0.15), 0, dz))
        blob(b, c, r, leaf_light if dz > 1.5 else leaf)
        tufts(b, c, r, leaf_light, 22)


def bush(b, x, y, w, h, leaf, leaf_light):
    for i in range(max(int(w / 0.5), 2)):
        c = (x - w / 2 + 0.3 + i * 0.5 + random.uniform(-0.1, 0.1), y + random.uniform(-0.12, 0.12), h * 0.42)
        blob(b, c, h * random.uniform(0.50, 0.62), leaf if i % 2 else leaf_light)
        tufts(b, c, h * 0.56, leaf_light, 8, 0.10)


def tall_grass(b, x, y, m, count=6, size=0.22):
    for _ in range(count):
        px, py, lean = x + random.uniform(-0.22, 0.22), y + random.uniform(-0.12, 0.12), random.uniform(-0.08, 0.08)
        b.quad([(px - 0.018, py, 0.0), (px + 0.018, py, 0.0), (px + lean, py, size * random.uniform(0.6, 1.2))], m)


def pane(b, x, z, w, h, glass, frame, sill, y=0.0, split=2, curtain=None, blind=None, down=0.0, depth=0.07):
    """A window on a wall at depth y: frame, glass, bars, sill, and what hangs behind it."""
    front = y - depth
    ground_ = lambda x0, x1, z0, z1, yy, m: b.quad([(x0, yy, z0), (x1, yy, z0), (x1, yy, z1), (x0, yy, z1)], m)
    ground_(x - w / 2, x + w / 2, z - h / 2, z + h / 2, y - 0.02, glass)
    if curtain:
        for s in (-1, 1):
            wide = w * random.uniform(0.14, 0.26)
            x0, x1 = sorted((x + s * w / 2, x + s * (w / 2 - wide)))
            ground_(x0, x1, z - h / 2, z + h / 2, y - 0.026, curtain)
        ground_(x - w / 2, x + w / 2, z + h / 2 - 0.12, z + h / 2, y - 0.028, curtain)
    if blind and down > 0.0:
        n = max(int(h * down / 0.11), 1)
        for i in range(n):
            ground_(x - w / 2, x + w / 2, z + h / 2 - (i + 1) * 0.11 + 0.016, z + h / 2 - i * 0.11, y - 0.034, blind)
    for s in (-1, 1):
        b.box((x + s * (w / 2 + 0.03), y - depth / 2, z), (0.07, depth, h + 0.13), frame)
        b.box((x, y - depth / 2, z + s * (h / 2 + 0.03)), (w + 0.13, depth, 0.07), frame)
    for k in range(1, split):
        b.box((x - w / 2 + w * k / split, y - depth / 2, z), (0.05, depth, h), frame)
    b.box((x, front - 0.03, z - h / 2 - 0.085), (w + 0.24, depth + 0.12, 0.05), sill)


def person(name, skin, hair, top, legs, shoes, pose="stand", phone=None, hood=False, height=1.0, long_hair=False, cap=None):
    """Somebody in the crowd, looking at the road. pose: stand, cheer, film, pockets or crossed."""
    b = Batch()
    h = height
    for s in (-1, 1):
        step = 0.05 * s
        b.box((s * 0.10, step - 0.03, 0.045), (0.11, 0.27, 0.09), shoes, 0.85)
        b.cyl((s * 0.10, step, 0.08), (s * 0.095, 0, 0.47 * h), 0.062, 0.075, legs, 6)
        b.cyl((s * 0.095, 0, 0.47 * h), (s * 0.085, 0, 0.88 * h), 0.076, 0.092, legs, 6)
    b.box((0, 0, 0.90 * h), (0.35, 0.21, 0.12), legs)
    b.box((0, 0, 1.12 * h), (0.36, 0.22, 0.44), top)                    # body, wider at the shoulders
    b.box((0, 0, 1.37 * h), (0.43, 0.23, 0.13), top, 0.72)
    b.quad([(-0.012, -0.114, 0.94 * h), (0.012, -0.114, 0.94 * h), (0.012, -0.118, 1.40 * h), (-0.012, -0.118, 1.40 * h)], shoes)  # zip
    if hood:
        b.box((0, 0.10, 1.42 * h), (0.27, 0.15, 0.13), top, 0.8)
    b.cyl((0, 0, 1.42 * h), (0, -0.01, 1.50 * h), 0.055, 0.050, skin, 6)
    z = 1.49 * h
    b.cyl((0, -0.01, z), (0, -0.015, z + 0.10), 0.070, 0.102, skin, 8)
    b.cyl((0, -0.015, z + 0.10), (0, -0.01, z + 0.20), 0.102, 0.088, skin, 8)
    b.box((0, -0.118, z + 0.085), (0.026, 0.03, 0.045), skin)            # nose
    for s in (-1, 1):
        b.box((s * 0.042, -0.112, z + 0.115), (0.024, 0.012, 0.022), shoes)
    if cap:
        b.cyl((0, 0, z + 0.14), (0, 0.005, z + 0.235), 0.112, 0.085, cap, 8)
        b.box((0, -0.15, z + 0.15), (0.15, 0.12, 0.02), cap)
    else:
        b.cyl((0, 0.012, z + 0.145), (0, 0.016, z + 0.235), 0.112, 0.070, hair, 8)
        b.box((0, 0.065, z + 0.10), (0.18, 0.09, 0.15), hair)
        if long_hair:
            b.box((0, 0.085, z - 0.04), (0.21, 0.07, 0.30), hair, 1.15)
    for s in (-1, 1):
        shoulder = (s * 0.215, 0, 1.36 * h)
        if pose == "cheer" or (pose == "film" and s > 0):
            elbow = (s * 0.33, -0.10, 1.40 * h) if pose == "cheer" else (0.27, -0.20, 1.26 * h)
            hand = (s * 0.31, -0.10, 1.70 * h) if pose == "cheer" else (0.13, -0.34, 1.48 * h)
        elif pose == "crossed":
            elbow, hand = (s * 0.27, -0.08, 1.14 * h), (-s * 0.08, -0.19, 1.19 * h)
        elif pose == "pockets":
            elbow, hand = (s * 0.31, 0.05, 1.13 * h), (s * 0.19, -0.06, 0.95 * h)
        else:
            elbow, hand = (s * 0.27, 0.02, 1.12 * h), (s * 0.28, -0.06, 0.89 * h)
        b.cyl(shoulder, elbow, 0.060, 0.050, top, 6)
        b.cyl(elbow, hand, 0.050, 0.040, top, 6)
        b.box(hand, (0.065, 0.065, 0.080), skin)
        if pose == "film" and s > 0 and phone:
            b.box((hand[0], hand[1] - 0.02, hand[2] + 0.07), (0.15, 0.015, 0.08), shoes)
            b.quad([(hand[0] - 0.066, hand[1] - 0.030, hand[2] + 0.036), (hand[0] + 0.066, hand[1] - 0.030, hand[2] + 0.036), (hand[0] + 0.066, hand[1] - 0.030, hand[2] + 0.104), (hand[0] - 0.066, hand[1] - 0.030, hand[2] + 0.104)], phone)
    return b.build(name)
