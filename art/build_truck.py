"""Brunhilde, Frau Diesel's truck: a cab-over tractor without its trailer. 5.9 m long, 2.5 m wide.
Run: blender --background --factory-startup --python art/build_truck.py

Same axes as the cars: it faces -Y, its right-hand side is -X. Same part names too, so the game treats it as a car."""
import math
import os
import sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit
from kit import Batch, empty, loft, mat
from scenery import lettering

FRONT, REAR, RADIUS, TRACK = -1.62, 2.02, 0.5314, 1.145
NOSE, BACK = -2.95, -0.78  # the cab
FLOOR, ROOF = 0.98, 2.92


def truck():
    paint = mat("paint", (140, 44, 48), 0.5)
    gap = mat("gap", (49, 15, 17), 1.0)
    cream = mat("stripe", (226, 214, 186), 0.6)
    plastic, dark = mat("plastic", (44, 46, 52), 0.9), mat("dark", (20, 20, 26), 1.0)
    glass, shine = mat("glass", (46, 64, 84), 0.15), mat("glass_shine", (112, 142, 164), 0.2)
    inside = mat("interior", (24, 31, 43), 0.9)
    steel, chrome = mat("steel", (92, 94, 100), 0.6, 0.3), mat("chrome", (214, 218, 224), 0.2, 0.6)
    lens, lamp = mat("lens", (150, 164, 176), 0.2), mat("headlight", (255, 242, 204), 0.3, glow=1.5)
    tail, amber = mat("taillight", (206, 32, 34), 0.4, glow=0.8), mat("indicator", (238, 138, 36), 0.4, glow=0.9)
    plate, blue = mat("plate", (232, 230, 216), 0.7), mat("plate_blue", (44, 84, 164), 0.7)
    rubber = mat("rubber", (28, 28, 32), 1.0)
    root = empty("truck", (0, 0, 0))

    # The cab: rounded corners when seen from above, windscreen leaning back a little
    def ring(z, front, half, r=0.20):
        pts = [(-half, BACK), (half, BACK)]
        for k in range(5):
            a = math.pi / 2 * k / 4
            pts.append((half - r + math.cos(a) * r, front + r - math.sin(a) * r))
        for k in range(5):
            a = math.pi / 2 * k / 4
            pts.append((-half + r - math.sin(a) * r, front + r - math.cos(a) * r))
        return [(x, y, z) for x, y in pts]
    loft("cabin", [ring(FLOOR, NOSE + 0.05, 1.19), ring(1.10, NOSE + 0.01, 1.225), ring(1.66, NOSE, 1.235), ring(1.74, NOSE + 0.015, 1.23),
                   ring(2.56, NOSE + 0.17, 1.17), ring(2.80, NOSE + 0.26, 1.13, 0.24), ring(2.89, NOSE + 0.36, 1.08, 0.28), ring(ROOF, NOSE + 0.52, 0.98, 0.32)], paint, root)
    face = lambda z: NOSE + 0.015 + max(z - 1.74, 0) * 0.189  # the front at this height
    side = lambda z: 1.23 - max(z - 1.74, 0) * 0.0732

    b = Batch()
    flat = lambda x0, x1, z0, z1, out, m: b.quad([(x0, face(z0) - out, z0), (x1, face(z0) - out, z0), (x1, face(z1) - out, z1), (x0, face(z1) - out, z1)], m)
    flat(-1.02, 1.02, 1.74, 2.50, 0.006, dark)                           # windscreen
    flat(-0.98, 0.98, 1.78, 2.46, 0.012, glass)
    for s in (-1, 1):
        flat(s * 0.50 - 0.17, s * 0.50 + 0.17, 1.80, 2.18, 0.015, inside)  # seats
        flat(s * 0.50 - 0.10, s * 0.50 + 0.10, 2.20, 2.34, 0.015, inside)
    for x in (-0.74, -0.10):                                             # light on the glass
        b.quad([(x, face(1.80) - 0.018, 1.80), (x + 0.10, face(1.80) - 0.018, 1.80), (x + 0.30, face(2.44) - 0.018, 2.44), (x + 0.20, face(2.44) - 0.018, 2.44)], shine)
    flat(-0.015, 0.015, 1.76, 2.47, 0.020, dark)
    for x in (-0.84, 0.04):                                              # wipers
        b.cyl((x, face(1.78) - 0.035, 1.79), (x + 0.72, face(1.86) - 0.035, 1.87), 0.012, 0.012, dark, 4)
    b.box((0, face(2.56) - 0.13, 2.60), (2.22, 0.30, 0.05), paint)        # sun visor, with her name on it
    b.box((0, face(2.56) - 0.27, 2.54), (2.22, 0.03, 0.17), dark)
    lettering(b, "BRUNHILDE", 0, face(2.56) - 0.29, 2.485, 0.0165, cream)
    for k in range(5):                                                   # lamps on the roof
        x = -0.80 + k * 0.40
        b.cyl((x, NOSE + 0.42, 2.97), (x, NOSE + 0.35, 2.97), 0.095, 0.095, chrome, 12)
        b.cyl((x, NOSE + 0.352, 2.97), (x, NOSE + 0.335, 2.97), 0.078, 0.070, lamp, 12)
    b.cyl((-1.0, NOSE + 0.45, 2.90), (1.0, NOSE + 0.45, 2.90), 0.025, 0.025, chrome, 6)
    for s in (-1, 1):                                                    # air horns
        b.cyl((s * 0.20, NOSE + 0.62, 3.02), (s * 0.20, NOSE + 1.05, 3.02), 0.065, 0.020, chrome, 8)

    # front: grille, cream band, bumper with lamps
    flat(-1.10, 1.10, 1.56, 1.69, 0.008, cream)
    flat(-0.82, 0.82, 1.02, 1.52, 0.010, dark)
    for k in range(6):
        b.box((0, NOSE - 0.015, 1.07 + k * 0.083), (1.62, 0.03, 0.030), chrome)
    b.cyl((0, NOSE - 0.02, 1.28), (0, NOSE - 0.05, 1.28), 0.13, 0.11, cream, 12)   # a plain badge: nothing on it
    b.box((0, NOSE + 0.14, 0.66), (2.46, 0.36, 0.60), paint, 0.97)
    b.box((0, NOSE + 0.12, 0.36), (2.36, 0.34, 0.12), plastic)
    b.box((0, NOSE - 0.045, 0.62), (0.96, 0.02, 0.24), dark)
    for s in (-1, 1):
        b.box((s * 0.86, NOSE - 0.045, 0.70), (0.58, 0.03, 0.27), dark)
        b.cyl((s * 0.74, NOSE - 0.05, 0.70), (s * 0.74, NOSE - 0.075, 0.70), 0.105, 0.095, lamp, 12)
        b.cyl((s * 0.99, NOSE - 0.05, 0.70), (s * 0.99, NOSE - 0.075, 0.70), 0.095, 0.085, lens, 12)
        b.box((s * 1.215, NOSE + 0.06, 0.70), (0.05, 0.18, 0.16), amber)
        b.cyl((s * 0.55, NOSE - 0.04, 0.40), (s * 0.55, NOSE - 0.06, 0.40), 0.06, 0.055, lamp, 10)
    b.cyl((-1.02, NOSE - 0.10, 0.92), (1.02, NOSE - 0.10, 0.92), 0.030, 0.030, chrome, 8)   # bull bar
    b.cyl((-1.02, NOSE - 0.10, 0.50), (1.02, NOSE - 0.10, 0.50), 0.030, 0.030, chrome, 8)
    for s in (-1, 1):
        b.cyl((s * 1.02, NOSE - 0.10, 0.50), (s * 1.02, NOSE - 0.10, 0.92), 0.030, 0.030, chrome, 8)
        b.cyl((s * 0.46, NOSE - 0.10, 0.50), (s * 0.46, NOSE - 0.10, 0.92), 0.022, 0.022, chrome, 6)
    b.box((0, NOSE - 0.12, 0.70), (0.52, 0.015, 0.12), plate)
    b.box((0.235, NOSE - 0.13, 0.70), (0.04, 0.01, 0.11), blue)
    for k in range(6):
        b.box((-0.20 + k * 0.068, NOSE - 0.13, 0.70), (0.035, 0.01, 0.07), dark)

    # sides: door, window, steps, mirrors, a stripe that rises to the back
    for s in (-1, 1):
        wall = lambda y0, y1, z0, z1, out, m: b.quad([(s * (side(z0) + out), y0, z0), (s * (side(z0) + out), y1, z0), (s * (side(z1) + out), y1, z1), (s * (side(z1) + out), y0, z1)], m)
        wall(-2.62, -1.42, 1.00, 2.52, 0.006, gap)
        wall(-2.60, -1.44, 1.02, 1.78, 0.012, paint)
        wall(-2.60, -1.44, 1.78, 2.50, 0.010, dark)
        wall(-2.55, -1.49, 1.82, 2.45, 0.016, glass)
        b.quad([(s * (side(1.84) + 0.020), -2.10, 1.84), (s * (side(1.84) + 0.020), -2.00, 1.84), (s * (side(2.43) + 0.020), -1.80, 2.43), (s * (side(2.43) + 0.020), -1.90, 2.43)], shine)
        wall(-2.02, -1.72, 1.82, 2.16, 0.018, inside)
        wall(-1.30, -0.94, 1.86, 2.36, 0.008, dark)                      # window of the sleeper
        wall(-1.26, -0.98, 1.90, 2.32, 0.014, glass)
        wall(-2.72, -0.80, 1.56, 1.69, 0.016, cream)
        b.box((s * 1.255, -1.54, 1.50), (0.03, 0.16, 0.04), dark)        # handle
        b.box((s * 1.10, -2.30, 0.62), (0.30, 0.52, 0.10), steel)        # steps
        b.box((s * 1.14, -2.30, 0.86), (0.24, 0.52, 0.06), steel)
        b.box((s * 1.16, -2.30, 0.74), (0.12, 0.56, 0.50), dark)
        for z in (2.30, 1.88):                                           # mirrors
            b.box((s * 1.40, -2.70, z), (0.22, 0.09, 0.34 if z > 2 else 0.22), dark, 0.9)
        b.cyl((s * 1.20, -2.62, 2.46), (s * 1.40, -2.70, 2.46), 0.018, 0.018, dark, 5)
        b.cyl((s * 1.20, -2.62, 1.80), (s * 1.40, -2.70, 1.80), 0.018, 0.018, dark, 5)
        # wheel arch of the front axle, and the fender over the rear wheels
        for y, r, w, m in ((FRONT, 0.66, 0.36, paint), (REAR, 0.66, 0.62, plastic)):
            for k in range(8):
                a0, a1 = math.pi * k / 8, math.pi * (k + 1) / 8
                x0, x1 = s * (1.245 - w), s * 1.245
                p = lambda a, rr: (y - math.cos(a) * rr, RADIUS + math.sin(a) * rr)
                (ya, za), (yb, zb), (yc, zc), (yd, zd) = p(a0, r), p(a1, r), p(a1, r - 0.04), p(a0, r - 0.04)
                b.quad([(x0, ya, za), (x1, ya, za), (x1, yb, zb), (x0, yb, zb)], m)
                b.quad([(x1, ya, za), (x1, yd, zd), (x1, yc, zc), (x1, yb, zb)], m)
                b.quad([(x0, yd, zd), (x1, yd, zd), (x1, yc, zc), (x0, yc, zc)], dark)
        b.box((s * 1.10, BACK - 0.06, 0.78), (0.26, 0.12, 0.50), paint)  # behind the front wheel
        # tank, side skirt, batteries
        b.cyl((s * 0.92, -0.72, 0.64), (s * 0.92, 0.78, 0.64), 0.33, 0.33, chrome, 14)
        for y in (-0.40, 0.46):
            b.cyl((s * 0.92, y - 0.03, 0.64), (s * 0.92, y + 0.03, 0.64), 0.34, 0.34, dark, 14)
        b.box((s * 0.92, 1.02, 0.66), (0.44, 0.40, 0.46), steel)
        b.box((s * 0.95, REAR + 0.86, 0.62), (0.56, 0.02, 0.44), rubber)   # mud flaps
        b.box((s * 0.95, REAR + 0.90, 0.98), (0.46, 0.06, 0.16), dark)
        b.box((s * 1.02, REAR + 0.935, 0.98), (0.26, 0.02, 0.12), tail)
        b.box((s * 0.80, REAR + 0.935, 0.98), (0.12, 0.02, 0.12), amber)
        # twin stacks behind the cab
        b.cyl((s * 1.00, -0.60, 0.95), (s * 1.00, -0.60, 3.25), 0.085, 0.085, chrome, 12)
        b.cyl((s * 1.00, -0.60, 1.30), (s * 1.00, -0.60, 2.35), 0.125, 0.125, steel, 12)
        b.cyl((s * 1.00, -0.60, 3.24), (s * 1.00, -0.50, 3.44), 0.085, 0.085, chrome, 12)
        b.cyl((s * 1.00, -0.505, 3.43), (s * 1.00, -0.495, 3.45), 0.070, 0.070, dark, 10)

    # frame, engine bulge, fifth wheel
    for s in (-1, 1):
        b.box((s * 0.40, 0.45, 0.86), (0.09, 5.2, 0.24), dark)
    for y in (-0.5, 0.7, 1.5, 2.7):
        b.box((0, y, 0.86), (0.80, 0.10, 0.16), dark)
    b.box((0, -1.70, 0.74), (0.74, 1.40, 0.42), steel)
    b.box((0, NOSE + 0.40, 0.62), (2.20, 0.40, 0.50), dark)
    b.box((0, -0.10, 1.03), (0.84, 0.70, 0.12), steel)                    # catwalk
    b.cyl((0, REAR - 0.06, 1.02), (0, REAR - 0.06, 1.10), 0.50, 0.48, steel, 14)
    b.box((0, REAR + 0.42, 1.06), (0.16, 0.40, 0.09), dark)
    b.box((0, REAR + 0.92, 0.80), (1.10, 0.08, 0.12), dark)
    b.box((0, REAR + 0.97, 0.80), (0.50, 0.015, 0.11), plate)
    for y in (FRONT, REAR):
        b.cyl((-0.95, y, RADIUS), (0.95, y, RADIUS), 0.085, 0.085, dark, 8)
    b.cyl((0, REAR, RADIUS - 0.02), (0, REAR + 0.22, RADIUS), 0.24, 0.12, steel, 10)
    for s in (-1, 1):  # the inner tire of each pair, standing in for a wheel you hardly see
        b.cyl((s * 0.60, REAR, RADIUS), (s * 0.88, REAR, RADIUS), RADIUS - 0.004, RADIUS - 0.004, rubber, 22)
    for k in range(3):  # air lines, curled up because there is no trailer
        for i in range(7):
            b.cyl((-0.24 + k * 0.24, BACK + 0.06 + 0.03 * (i % 2), 1.30 + i * 0.06), (-0.24 + k * 0.24, BACK + 0.06 + 0.03 * ((i + 1) % 2), 1.36 + i * 0.06), 0.018, 0.018, (tail, blue, amber)[k], 4)
    body = b.build("body", root)

    for ob in root.children_recursive:
        if ob.type == "MESH":
            ob.data.shade_smooth()
            ob.data.set_sharp_from_angle(angle=math.radians(32))
    from build_wheels import assemble
    for y, n in ((FRONT, "f"), (REAR, "r")):
        for s, side_ in ((1, "l"), (-1, "r")):
            mount = empty(f"mount_wheel_{n}{side_}", (s * TRACK, y, RADIUS), root)
            assemble(f"wheel_{n}{side_}", "truck", "315/80 R22", RADIUS, s, mount)
    empty("mount_engine", (0, -1.7, 0.8), root)
    empty("mount_wing", (0, -1.0, ROOF), root)
    empty("mount_lip", (0, NOSE, 0.30), root)
    empty("mount_exhaust", (1.0, -0.46, 3.46), root)  # the soot comes out of the top
    empty("mount_nose", (0, NOSE - 0.12, 0.6), root)
    return body


if __name__ == "__main__":
    kit.reset()
    truck()
    kit.save("truck", skip="wheel_")
