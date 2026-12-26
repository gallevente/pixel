"""Bumpers, and three more kits for every car: its real sport trim from the factory, and two from the aftermarket.
build_kits.py calls dress() once the car's own kit has said where a lip, a diffuser and a wing sit.

Every new bumper goes over the old one and ends in the same lower edge, so any lip and any diffuser of that car fits under it.
Places on a bumper: U from the middle (0) to where the lip ends (1), Z from the lowest edge (0) to the top (1).
A hole is (U0, U1, Z0, Z1, how far the top leans in, how far the bottom leans out)."""
import math
from mathutils import Vector
from carkit import at
from kit import Batch, empty, loft, mat

UP = Vector((0, 0, 1))
line = lambda a, b, n: [a + (b - a) * i / (n - 1) for i in range(n)]
clamp = lambda v, a=0.0, b=1.0: min(max(v, a), b)
ends = lambda f: abs(2 * f - 1) ** 2

EDGE = 0.285  # from here down it is the chin, which hides behind every lip
CHIN = 0.034
SHIELD = {"alba": [(0.235, 0.0), (0.262, 0.066), (0.70, 0.190)], "julietta": [(0.265, 0.0), (0.290, 0.070), (0.74, 0.200)]}  # (height, half width) of the grille that runs down through the bumper

TOP = {"loganov": {"front": 0.590, "rear": 0.645}}  # higher than the old bumper: painted, over the black belt

COLOURS = {"red": (206, 32, 40), "sky": (92, 168, 220), "navy": (30, 52, 120), "green": (32, 128, 72), "pink": (224, 72, 132), "silver": (200, 204, 210), "gold": (200, 164, 84), "black": (26, 26, 32)}

# The sport trims. What the real one looks like:
#   front: holes, fogs (U, Z, radius), slats, line (a coloured stripe along the lower edge), swell (how round)
#   rear:  (half width of the dark insert, its height, fins, vents on the corners, colour of a stripe)
#   wing:  lip (length, lift), wing (height, chord, decks), hoop (height, chord)
SPORT = {
    # Corsa GSi: a wide mouth and round fog lamps in the corners
    "corsetta": dict(holes=[(0, .50, .12, .56, -.04, .04)], fogs=[(.72, .34, .045)], slats=1, rear=(.40, .26, 0, 0, None), wing=("lip", .20, .006), badge=["silver", "red"]),
    # Swift GTi: restyled bars front and rear, a lip and a roof spoiler
    "swallow": dict(holes=[(0, .56, .14, .51, 0, 0)], fogs=[(.74, .27, .040)], slats=1, line="red", rear=(.36, .24, 0, 0, "red"), wing=("lip", .20, .012), badge=["red", "silver"]),
    # Golf R32: three intakes side by side with bars in them, one fat insert at the back
    "gulf": dict(holes=[(0, .33, .12, .74, 0, 0), (.39, .86, .12, .74, 0, 0)], slats=2, rear=(.46, .34, 0, 0, None), wing=("lip", .24, .010), badge=["sky", "silver"], swell=.022),
    # Civic Type R: no fog lamps, one open mouth, a hoop on the boot
    "civet": dict(holes=[(0, .62, .14, .61, -.10, 0)], rear=(.40, .22, 0, 0, None), wing=("hoop", .11, .20), badge=["red"], line="red"),
    # 147 Ti: the wing and the 17s of the GTA, big square intakes beside the shield
    "alba": dict(holes=[(.20, .68, .12, .61, 0, .02)], fogs=[(.82, .30, .040)], slats=1, rear=(.44, .30, 3, 0, None), wing=("lip", .27, .022), badge=["red", "silver"], vent=True, swell=.024),
    # A4 RS4 B7: square honeycomb intakes with a bright frame, and wider arches
    "audax": dict(holes=[(0, .36, .10, .58, 0, 0), (.42, .88, .10, .81, 0, 0)], frame="silver", rear=(.50, .36, 5, 0, "silver"), wing=("lip", .14, .030), badge=["red", "silver"], flares=(.060, .024), swell=.022),
    # E36 M3: one wide mouth, fog lamps in the corner ducts
    "bayern": dict(holes=[(0, .42, .14, .63, 0, .04), (.52, .84, .16, .58, .05, 0)], fogs=[(.68, .30, .032)], slats=1, rear=(.42, .30, 0, 0, None), wing=("lip", .14, .024), badge=["sky", "navy", "red"]),
    # Dacia Sport 1410, and the cup cars: one honest hole and two fog lamps
    "loganov": dict(holes=[(0, .58, .12, .66, -.04, 0)], fogs=[(.77, .34, .042)], slats=2, line="sky", rear=(.36, .30, 0, 0, None), wing=("lip", .16, .026), badge=["sky", "silver"]),
    # 850 T-5R and R: a lower chin with three square holes, and a spoiler over the glass
    "volta": dict(holes=[(0, .38, .12, .58, 0, 0), (.46, .86, .12, .58, 0, 0)], fogs=[(.68, .28, .038)], rear=(.40, .28, 0, 0, None), wing=("lip", .28, .010), badge=["navy", "silver"]),
    # Trabant P 800 RS, the rally car from Zwickau: spare lamps and wide arches
    "trabent": dict(holes=[(0, .40, .10, .69, 0, 0)], slats=2, lamps=2, rear=(.30, .34, 0, 0, None), wing=("lip", .14, .020), badge=["red", "silver"], flares=(.050, .032)),
    # Lada VFTS from Vilnius: no bumper to speak of, an air dam, and arches you can sit on
    "semyorka": dict(holes=[(0, .32, .12, .58, 0, 0), (.42, .70, .12, .58, 0, 0)], rear=(.34, .30, 0, 0, None), wing=("lip", .16, .034), badge=["red", "gold"], flares=(.075, .050), swell=.010),
    # W124 with the AMG kit and the arches of the 500 E: square, deep, body colour
    "klassik": dict(holes=[(0, .46, .10, .46, 0, 0), (.54, .84, .12, .48, 0, 0)], fogs=[(.69, .24, .034)], slats=1, rear=(.44, .22, 0, 0, None), wing=("lip", .15, .030), badge=["silver", "black"], flares=(.050, .018), swell=.014),
    # Octavia RS: a wide slatted mouth and fog lamps in their own holes
    "oktavia": dict(holes=[(0, .58, .12, .56, 0, 0), (.65, .88, .14, .58, .03, 0)], fogs=[(.77, .30, .034)], slats=2, rear=(.42, .26, 0, 0, None), wing=("wing", .060, .16, 1), badge=["green", "red"]),
    # Passat R-Line: low and wide, with a bright line under it
    "passage": dict(holes=[(0, .46, .10, .51, -.02, .02), (.54, .90, .10, .46, .06, 0)], line="silver", slats=1, rear=(.50, .28, 0, 0, "silver"), wing=("lip", .13, .022), badge=["silver", "sky"]),
    # E39 M5: a mouth right across, oval lamps, four flaps under the tail
    "fiver": dict(holes=[(0, .52, .10, .56, -.03, .03), (.59, .88, .12, .56, .04, 0)], fogs=[(.73, .28, .038)], rear=(.44, .32, 4, 0, None), wing=("lip", .12, .020), badge=["sky", "navy", "red"], swell=.022),
    # RS6 C5: two huge honeycombs, a sharp edge on the boot, arches four centimetres wider
    "audax6": dict(holes=[(0, .40, .12, .61, 0, 0), (.47, .90, .12, .81, .05, 0)], slats=1, rear=(.52, .34, 4, 0, None), wing=("lip", .13, .036), badge=["red", "silver"], flares=(.065, .032), swell=.022),
    # E55 AMG: twin cutouts at the back, wide mouth, round lamps
    "avantgard": dict(holes=[(0, .44, .10, .61, -.03, .04), (.52, .88, .10, .58, .06, 0)], fogs=[(.73, .27, .034)], slats=1, rear=(.46, .26, 0, 0, None), wing=("lip", .12, .024), badge=["silver", "black"], swell=.022),
    # Giulietta Quadrifoglio Verde: satin blades under both ends, a clover on the side
    "julietta": dict(holes=[(.22, .76, .10, .63, 0, .04)], fogs=[(.87, .30, .034)], line="silver", rear=(.50, .34, 5, 0, "silver"), wing=("lip", .27, .014), badge=["green", "silver"], vent=True, swell=.024),
    # WRX STI: covers where the fog lamps were, and the tall wing
    "imprezza": dict(holes=[(0, .46, .14, .76, -.05, 0)], fogs=[(.72, .36, .058)], covers=True, slats=1, rear=(.40, .28, 0, 0, None), wing=("hoop", .24, .24), badge=["pink"]),
    # Boxster S: the third intake in the middle, and one pipe that turned into two
    "bokster": dict(holes=[(0, .20, .10, .48, 0, .02), (.32, .88, .12, .61, .05, 0)], slats=1, rear=(.30, .34, 2, 0, None), wing=("lip", .15, .034), badge=["red", "silver"], swell=.026),
    # E92 M3: three great holes, no fog lamps, gills
    "neo": dict(holes=[(0, .38, .08, .79, -.05, .05), (.46, .92, .10, .74, .10, 0)], posts=[(.70, .10, .50)], rear=(.42, .34, 2, 1, None), wing=("lip", .10, .018), badge=["sky", "navy", "red"], flares=(.055, .016), swell=.028),
    # Evo VIII MR: everything open, everything cooled
    "evo": dict(holes=[(0, .52, .08, .86, -.06, .04), (.62, .88, .12, .61, .06, 0)], slats=1, rear=(.46, .34, 4, 0, None), wing=("wing", .20, .24, 1), badge=["red", "silver"], swell=.022),
    # Corolla G6R: a lip, fog lamps and six gears
    "karolla": dict(holes=[(0, .54, .12, .58, -.04, 0)], fogs=[(.74, .34, .044)], slats=1, rear=(.36, .24, 0, 0, None), wing=("lip", .21, .014), badge=["red", "silver"]),
    # AE86 GT-Apex: black plastic, square, a thin lip on the hatch
    "hachi": dict(holes=[(0, .66, .10, .48, 0, 0)], slats=1, material="plastic", rear=(.40, .24, 0, 0, None), wing=("lip", .13, .024), badge=["red"], swell=.010),
    # Silvia K's Aero: deeper all round, and the wing on two posts
    "sylvie": dict(holes=[(0, .50, .08, .61, -.05, .05), (.60, .86, .12, .56, .05, 0)], fogs=[(.73, .27, .034)], rear=(.40, .24, 0, 0, None), wing=("wing", .12, .19, 1), badge=["silver", "red"], swell=.024),
    # 3000GT VR-4: an air dam that comes down by itself, and the arched wing
    "gtzero": dict(holes=[(0, .36, .10, .61, 0, 0), (.43, .90, .12, .61, .02, 0)], fogs=[(.66, .29, .040)], line="black", rear=(.46, .28, 0, 0, None), wing=("hoop", .08, .20), badge=["red", "silver"], vent=True, swell=.022),
    # 350Z Nismo: longer nose, one mouth, a red line round it
    "zett350": dict(holes=[(0, .60, .08, .86, -.12, .02), (.72, .92, .10, .56, .04, 0)], line="red", rear=(.46, .36, 5, 0, "red"), wing=("wing", .075, .17, 1), badge=["silver", "red"], swell=.028),
    # 370Z Nismo: the same with teeth
    "zett370": dict(holes=[(0, .56, .06, .86, -.16, .04), (.68, .92, .14, .79, .08, 0)], posts=[(.30, .06, .40)], line="red", rear=(.48, .38, 6, 1, "red"), wing=("wing", .095, .18, 1), badge=["silver", "red"], swell=.030),
    # RX-7 Spirit R: a small chin, big cooling holes, the adjustable wing
    "rz7": dict(holes=[(0, .46, .06, .61, -.06, 0), (.54, .86, .10, .56, 0, .05)], rear=(.42, .30, 0, 0, None), wing=("wing", .085, .17, 1), badge=["silver", "red"], swell=.020),
    # R34 GT-R: a square mouth as wide as the engine is long, wide arches, the wing with the flat blade
    "skyliner": dict(holes=[(0, .58, .08, .84, 0, 0), (.66, .90, .12, .56, .03, 0)], slats=1, rear=(.48, .34, 5, 0, None), wing=("wing", .13, .21, 1), badge=["red"], flares=(.060, .026), swell=.022),
    # Supra RZ: round holes, and the hoop
    "suprema": dict(holes=[(0, .40, .10, .66, -.05, .04), (.48, .90, .08, .63, .08, 0)], fogs=[(.75, .33, .034)], rear=(.42, .26, 0, 0, None), wing=("hoop", .20, .22), badge=["silver"], swell=.026),
    # 190 E 2.3-16: the Cosworth. Skirts, arches and a small wing, all in one colour
    "junior": dict(holes=[(0, .48, .10, .48, 0, 0)], fogs=[(.68, .26, .040)], slats=1, rear=(.42, .22, 0, 0, None), wing=("wing", .055, .15, 1), badge=["silver", "black"], flares=(.045, .018), swell=.012),
    # Civic SiR: black below, red letters, nothing else
    "civic89": dict(holes=[(0, .62, .12, .53, 0, 0)], slats=1, line="black", rear=(.38, .24, 0, 0, None), wing=("lip", .11, .028), badge=["red"], swell=.012),
}

# The aftermarket. Each style adapts itself to the car it is made for.
STREET = {
    "riegel": dict(holes=[(0, .44, .30, .90, -.03, .03), (.51, .92, .30, .84, .08, 0)], slats=3, rear=(.44, .40, 5, 1, None), swell=.030,
                   lip=(.034, .020, "paint", .018), skirts=(.036, "paint", 0), vent=True, wing=("lip", .20, .066)),
    "bmsports": dict(holes=[(0, .62, .16, .92, -.10, .04), (.72, .94, .24, .80, .06, 0)], posts=[(.34, .16, .92)], rear=(.30, .20, 0, 1, None), swell=.034,
                     lip=(.030, .044, "dark", .030), skirts=(.040, "paint", .014), vent=True, wing=("wing", .15, .20, 1)),
    "garazs": dict(holes=[(0, .28, .32, .72, 0, 0), (.34, .56, .32, .72, 0, 0)], boxes=[(.64, .88, .36, .66)], rear=(.32, .34, 3, 0, None), swell=.008,
                   lip=(.040, .0, "plastic", .0), skirts=(.026, "plastic", 0), wing=("wing", .10, .20, 1), blade="steel"),
}
RACE = {
    "rabbit": dict(holes=[(0, .56, .28, .92, 0, 0), (.64, .84, .30, .56, 0, 0)], canards=2, rivets=True, rear=(.50, .46, 6, 1, None), swell=.012, flares=(.080, .056),
                   lip=(.040, .020, "plastic", .060), skirts=(.040, "plastic", .030), diffuser=(.040, 6), wing=("wing", .26, .27, 1)),
    "gruppe": dict(holes=[(0, .34, .28, .80, 0, 0), (.44, .84, .28, .62, 0, 0)], slats=1, lamps=4, flaps=True, rear=(.36, .30, 0, 1, None), swell=.016, flares=(.055, .030),
                   lip=(.030, .0, "steel", .0), skirts=(.022, "plastic", 0), diffuser=(.022, 3), wing=("wing", .20, .24, 2)),
    "dtw": dict(holes=[(0, .88, .28, .56, 0, 0), (0, .40, .62, .92, -.04, 0)], posts=[(.30, .28, .56), (.60, .28, .56)], canards=2, hook="red", rear=(.52, .42, 7, 0, None), swell=.014,
                lip=(.034, .016, "plastic", .056), skirts=(.044, "paint", .024), diffuser=(.036, 7), wing=("wing", .19, .25, 2)),
}
MADE_BY = {  # who makes parts for this car: (street, race)
    "corsetta": ("riegel", "gruppe"), "swallow": ("bmsports", "gruppe"), "alba": ("riegel", "dtw"), "gulf": ("riegel", "rabbit"), "civet": ("bmsports", "dtw"), "audax": ("riegel", "dtw"),
    "bayern": ("riegel", "rabbit"), "loganov": ("garazs", "gruppe"), "volta": ("garazs", "dtw"), "trabent": ("garazs", "gruppe"), "semyorka": ("garazs", "gruppe"), "klassik": ("riegel", "dtw"),
    "oktavia": ("riegel", "gruppe"), "passage": ("riegel", "dtw"), "fiver": ("riegel", "dtw"), "audax6": ("riegel", "rabbit"), "avantgard": ("riegel", "rabbit"), "julietta": ("riegel", "dtw"),
    "imprezza": ("bmsports", "gruppe"), "bokster": ("riegel", "rabbit"), "neo": ("riegel", "rabbit"), "evo": ("bmsports", "gruppe"), "karolla": ("bmsports", "gruppe"), "hachi": ("bmsports", "rabbit"),
    "sylvie": ("bmsports", "rabbit"), "gtzero": ("bmsports", "rabbit"), "zett350": ("bmsports", "rabbit"), "zett370": ("bmsports", "rabbit"), "rz7": ("bmsports", "rabbit"), "skyliner": ("bmsports", "rabbit"),
    "suprema": ("bmsports", "rabbit"), "junior": ("riegel", "dtw"), "civic89": ("bmsports", "gruppe"),
}


class Bumper:
    """One new bumper skin. After making it, everything the car draws lies on top of it."""

    def __init__(self, k, view, piece, material, swell=0.018):
        c = self.car = k.car
        self.k, self.view, self.node, self.material, self.swell = k, view, k.pieces[piece], material, swell
        z0, z1, out = c.bumpers[view]
        own = [s for s in c.seen if s[0] == view]
        above = min([s[1] for s in own if s[1] >= z1 + 0.02] or [9.0])
        self.top = TOP.get(c.name, {}).get(view) or clamp(above - 0.012, z1, z1 + 0.035)
        self.base = max([out] + [s[3] for s in own if s[1] < self.top and EDGE < s[2] <= self.top + 0.005]) + 0.011  # over everything that is there now
        self.reach = c.reach(view)
        part = k.was["lip" if view == "front" else "diffuser"]
        self.wide, self.low, self.gap = part["reach"], part["low"] + 0.030, part.get("width")
        c.lift, c.into = self.lift, piece + "_cut"
        self._skin()

    def lift(self, u, z):
        if z < EDGE:
            return CHIN + (self.base - CHIN) * clamp((z - EDGE + 0.023) / 0.023)
        f = (z - EDGE) / (self.top - EDGE)
        round_ = at([(0.0, 0.35), (0.30, 1.0), (0.62, 1.0), (0.90, 0.45), (1.0, 0.0)], f)[0]
        return self.base + self.swell * round_ * clamp((self.reach - abs(u)) / 0.10)

    def lowest(self, u):
        """The chin ends where the lip ends. At the back it leaves room for the exhaust."""
        t = abs(u)
        up = clamp((t - self.wide + 0.03) / 0.07)
        if self.gap:
            up = max(up, clamp((t - self.gap - 0.02) / 0.05) * clamp((0.64 - t) / 0.05))
        return self.low + (0.266 - self.low) * up

    def _skin(self):
        c, top = self.car, self.top
        self.bends = [top - 0.014, *(top - 0.014 + (EDGE + 0.004 - top + 0.014) * f for f in (0.05, 0.10, 0.15, 0.20, 0.27, 0.40, 0.70, 1.0)), 0.262]
        heights = [top, *self.bends, 0.0, -1.0]
        shield = SHIELD.get(c.name) if self.view == "front" else None

        def ring(u_of):
            pts = []
            for z in heights:
                low = self.lowest(u_of(0.25))
                zz = low if z < 0.0 else low + 0.014 if z == 0.0 else max(z, low + 0.016)
                pts.append(tuple(c.spot(self.view, u_of(zz), zz)[0]))
            inside, n = c._cast(*c._ray(self.view, u_of(0.30), 0.300))
            n = Vector((n.x, n.y, 0)).normalized()
            pts.append((inside.x - n.x * 0.07, inside.y - n.y * 0.07, self.lowest(u_of(0.25)) + 0.012))
            hit, n = c._cast(*c._ray(self.view, u_of(top), top))
            pts.append(tuple(hit - n * 0.01))
            return pts
        if shield:  # two halves, one on each side of the grille
            for s in (-1, 1):
                loft("skin", [ring(lambda z, t=t, s=s: s * (at(shield, z)[0] + (self.reach - at(shield, z)[0]) * t)) for t in [u / self.reach for u in self._spots(0.0, self.reach)]], self.material, self.node)
        else:
            loft("skin", [ring(lambda z, u=u: u) for u in self._spots(-self.reach, self.reach)], self.material, self.node)

    def _spots(self, a, b):
        """Places along the bumper, closer together where the body turns a corner."""
        c = self.car
        turn = lambda u: Vector((*c._cast(*c._ray(self.view, u, 0.45))[1].xy, 0)).normalized()
        out = [a]
        for p, q in zip(line(a, b, 34), line(a, b, 34)[1:]):
            n = 1 + min(int(turn(p).angle(turn(q)) / math.radians(7)), 5)
            out += [p + (q - p) * (i + 1) / n for i in range(n)]
        return out

    # --- what goes on it

    def z(self, f):
        return self.low + (self.top - self.low) * f

    def hole(self, h, material, out=0.010, grow=0.0):
        u0, u1, z0, z1, a, b = h
        w = self.wide
        shield = SHIELD.get(self.car.name) if self.view == "front" else None
        if shield and not u0:
            z1 = min(z1, 0.72)  # no higher than the plate, which sits beside the grille
        high, low = self.z(z1) + grow, self.z(z0) - grow
        rows = [0.0, *((high - z) / (high - low) for z in self.bends if low + 0.004 < z < high - 0.004), 1.0]  # bends where the bumper bends
        shape = ([(u0 * w - (grow if u0 else 0), self.z(z1) + grow), ((u1 + (a if not u0 else 0)) * w + grow, self.z(z1) + grow)],
                 [(u0 * w - (grow if u0 else 0), self.z(z0) - grow), ((u1 + b) * w + grow, self.z(z0) - grow)])
        if shield and not u0:
            shape[0][0], shape[1][0] = ((at(shield, y)[0] + 0.025, y) for y in (shape[0][0][1], shape[1][0][1]))
            self.car.both(self.view, *shape, material, out=out, rows=rows)
        elif u0:
            shape[0][0] = (shape[0][0][0] + a * w, shape[0][0][1])
            self.car.both(self.view, *shape, material, out=out, rows=rows)
        else:
            (_, t), (x, _) = shape[0]
            (_, l), (y, _) = shape[1]
            self.car.patch(self.view, [(-x, t), (x, t)], [(-y, l), (y, l)], material, out=out, rows=rows)

    def bars(self, h, n, material):
        """Flat slats across a hole."""
        for i in range(n):
            f = (i + 1) / (n + 1)
            z = h[2] + (h[3] - h[2]) * f
            lean = lambda low, high: low + (high - low) * f
            t = 0.007 / (self.top - self.low)
            u0, u1 = (lean(h[0], h[0] + h[4]), lean(h[1] + h[5], h[1])) if h[0] else (0, lean(h[1] + h[5], h[1] + h[4]))
            self.hole((u0, u1, z - t, z + t, 0, 0), material, 0.015)

    def round(self, u, z, r, material, out):
        self.car.disc(self.view, u * self.wide, self.z(z), r, material, out=out, rows=4)

    def finish(self):
        """The number plate comes along when it was on the old bumper."""
        c = self.car
        (u, z), old = c.plate_at[self.view], c.plate_at["out"]
        if z < self.top:
            flat = max(self.lift(u, z + d) for d in (-0.06, -0.03, 0, 0.03, 0.06))
            c.lift = lambda u, z: flat
            c.plates(c.plate_at["front"], c.plate_at["rear"], max(0.018, old + 0.006 - flat), (self.view,))
        c.hang(self.node)
        c.lift, c.into = None, "details"


def colour(name):
    return mat("trim_" + name, COLOURS[name], 0.5)


def front(k, s):
    c = k.car
    b = Bumper(k, "front", "fbumper", getattr(c, s.get("material", "paint")), s.get("swell", 0.018))
    for h in s["holes"]:
        if s.get("frame"):
            b.hole(h, colour(s["frame"]), 0.006, 0.014)
        b.hole(h, c.dark)
        b.bars(h, s.get("slats", 0), b.material if s.get("slats", 0) > 2 else c.plastic)
    for u, z0, z1 in s.get("posts", []):
        b.car.both("front", *[[((u - 0.012) * b.wide, b.z(z)), ((u + 0.012) * b.wide, b.z(z))] for z in (z1, z0)], b.material, out=0.015)
    for u, z, r in s.get("fogs", []):
        b.round(u, z, r * 1.3, c.dark, 0.014)
        b.round(u, z, r, b.material if s.get("covers") else c.lens, 0.018)
    for u0, u1, z0, z1 in s.get("boxes", []):  # fog lamps from a tractor
        b.hole((u0, u1, z0, z1, 0, 0), c.dark, 0.010, 0.010)
        b.hole((u0, u1, z0, z1, 0, 0), c.lens, 0.015)
    if s.get("line"):
        b.hole((0, 0.94, 0.015, 0.055, 0, 0), colour(s["line"]), 0.008)
    batch = Batch()
    p = lambda u, z, out: c.spot("front", u * b.wide, b.z(z), out)
    n_lamps = s.get("lamps", 0)
    for u in {2: (-0.26, 0.26), 4: (-0.56, -0.20, 0.20, 0.56)}.get(n_lamps, ()):  # for the special stage at night
        r = 0.072 if n_lamps == 4 else 0.066
        a, n = p(u, 0.93, 0.010)
        n = Vector((0, -1, 0)) * 0.75 + Vector((n.x, n.y, 0)) * 0.25
        a = a + UP * r * 0.55
        batch.cyl(tuple(a), tuple(a + n * 0.065), r * 0.7, r, c.dark, 12)
        batch.cyl(tuple(a + n * 0.060), tuple(a + n * 0.070), r * 0.86, r * 0.80, c.lens, 12)
    for i in range(s.get("canards", 0)):
        for side in (-1, 1):
            z = 0.52 + i * 0.22
            (a, na), (d, nd) = p(side * 0.80, z, -0.004), p(side * 1.02, z + 0.12, -0.004)
            a1, d1 = a + na * 0.055 - UP * 0.010, d + nd * 0.045 + UP * 0.016
            loft("canard", [[tuple(a), tuple(a1), tuple(a1 + UP * 0.009), tuple(a + UP * 0.009)], [tuple(d), tuple(d1), tuple(d1 + UP * 0.009), tuple(d + UP * 0.009)]], c.plastic, b.node)
    if s.get("rivets"):
        for u in line(-0.92, 0.92, 9):
            if abs(u) > 0.3:
                a, n = p(u, 0.90, 0.0)
                batch.cyl(tuple(a), tuple(a + n * 0.006), 0.012, 0.010, c.steel, 6)
    if s.get("hook"):
        a, n = p(-0.50 if c.plate_at["front"][0] > 0.1 else 0.50, 0.70, -0.01)
        batch.box(tuple(a + n * 0.035), (0.024, 0.075, 0.045), colour(s["hook"]))
    if batch.v:
        batch.build("extras", b.node)
    b.finish()


def rear(k, s):
    c = k.car
    b = Bumper(k, "rear", "rbumper", getattr(c, s.get("material", "paint")), s.get("swell", 0.018) * 0.8)
    wide, high, fins, vents, stripe = s["rear"]
    wide = min(wide, b.gap / b.wide)  # beside it are the pipes
    if stripe:
        b.hole((0, wide + 0.02, 0, high, 0, 0), colour(stripe), 0.006, 0.014)
    b.hole((0, wide, 0, high, -0.03, 0), c.dark)
    if vents:
        b.hole((0.80, 0.88, 0.22, 0.66, 0.03, 0), c.dark)
    b.hole((0.62, 0.78, 0.30, 0.37, 0, 0), c.tail)  # reflectors
    batch = Batch()
    for i in range(fins):
        x = -wide * 0.84 + 2 * wide * 0.84 * i / (fins - 1)
        a, _ = c.spot("rear", x * b.wide, b.z(high * 0.5), 0.0)
        batch.box((a.x, a.y - 0.005, a.z - 0.012), (0.014, 0.060, (b.top - b.low) * high * 0.96), c.plastic)
    if batch.v:
        batch.build("fins", b.node)
    b.finish()
    if s.get("badge"):  # on the boot, over the new bumper
        c.into = "badge"
        z = b.top + 0.095
        for i, name in enumerate(s["badge"]):
            x = 0.36 - i * 0.044
            c.patch("rear", [(x - 0.004, z + 0.030), (x + 0.032, z + 0.030)], [(x - 0.018, z - 0.030), (x + 0.018, z - 0.030)], colour(name), out=0.026, rows=1, cols=2)
        c.hang(b.node)
        c.into = "details"


def sides(k, s, out, material, fin):
    c, low = k.car, k.was["skirts"]["low"]
    k.skirts(lambda f: out + 0.012 * ends(f), lambda f: low, getattr(c, material), fin)
    if s.get("vent"):
        c.lift, c.into = lambda u, z: 0.030 + out, "vent"
        y = c.axles[1] - c.arch_r - 0.10
        c.both("side", [(y - 0.24, 0.272), (y, 0.272)], [(y - 0.20, low + 0.045), (y, low + 0.045)], c.dark, out=0.006, rows=1)
        c.hang(k.pieces["skirts"])
        c.lift, c.into = None, "details"
    if s.get("flares"):
        flares(k, *s["flares"], c.paint if s.get("rear") and not s.get("rivets") else c.plastic)
    if s.get("flaps"):  # behind every wheel
        b = Batch()
        for y in c.axles:
            for side in (-1, 1):
                b.box((side * c.track, y + c.arch_r + 0.045, low + 0.075), (0.17, 0.010, 0.15), colour("red"))
        b.build("flaps", k.pieces["skirts"])


def flares(k, width, out, material):
    """Wider arches, over the ones it has."""
    c = k.car
    for y in c.axles:
        for view, side in (("left", 1), ("right", -1)):
            rings = []
            for a in line(0, math.pi, 17):
                def spot(r, o):
                    hit, _ = c._cast(*c._ray(view, y - math.cos(a) * r, max(c.radius + math.sin(a) * r, 0.280)))
                    return (side * max(side * hit.x + o, c.track + 0.098), y - math.cos(a) * r, c.radius + math.sin(a) * r)
                r = c.arch_r + 0.002
                rings.append([spot(r, 0.0), spot(r, out), spot(r + width * 0.55, out * 0.85), spot(r + width, 0.002)])
            loft("flare", rings, material, k.pieces["skirts"])


def tail(k, s):
    """Spoiler or wing, where this car carries one."""
    c, was = k.car, k.was
    if "roof" in was:
        y, _, w = was["roof"]
        hatch = at(c.cabin_rows, y)[0] > at(c.body_rows, y)[1] + 0.25 if y < c.cabin_rows[-1][0] else False
        lip, wing = (y, w), (y - 0.01, w + 0.02, w * 0.62) if hatch else (y + 0.02, w + 0.02, w * 0.70)
    else:
        y, w, post = was["wing"]
        lip, wing = (y - 0.01, w - 0.03), (y, w, post)
    kind, *a = s["wing"]
    if kind != "lip" and c._cast((0, wing[0], 4), (0, 0, -1))[0].z > 1.15:  # up on the roof it stands lower
        a[0] = 0.05 + a[0] * 0.35
    if kind == "lip":
        k.roof_spoiler(lip[0], min(a[0], c.body_rows[-1][0] - lip[0] + 0.02), a[1], lip[1], c.paint, sweep=0.04)
    elif kind == "hoop":
        k.wing(wing[0], wing[1], a[0], a[1], wing[1] - 0.02, c.paint, plates=0.03, bow=0.05)
    else:
        blade = getattr(c, s["blade"]) if s.get("blade") else c.plastic if s.get("rivets") or s.get("hook") else c.paint
        k.wing(wing[0], wing[1], a[0], a[1], wing[2], blade, plates=0.06 + 0.25 * a[0], decks=a[2])


def dress(k):
    street, race = MADE_BY[k.car.name]
    c = k.car
    for name, s in (("sport", SPORT[c.name]), ("street", STREET[street]), ("race", RACE[race])):
        pieces = ["fbumper", "rbumper", "skirts", "wing"] + [p for p in ("lip", "diffuser") if p in s]
        k.pieces = {p: empty(f"{name}_{p}", (0, 0, 0), k.root) for p in pieces}
        front(k, s)
        rear(k, s)
        sides(k, s, *s.get("skirts", (0.030, s.get("material", "paint"), 0.0)))
        tail(k, s)
        if "lip" in s:
            out, more, material, splitter = s["lip"]
            low = k.was["lip"]["low"]
            k.lip(k.was["lip"]["reach"], lambda f: out + more * ends(f), lambda f: low, getattr(c, material), splitter)
        if "diffuser" in s:
            out, fins = s["diffuser"]
            d = k.was["diffuser"]
            k.diffuser(d["reach"], lambda f: out, lambda f: d["low"], fins, c.plastic, d["width"])
