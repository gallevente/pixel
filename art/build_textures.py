"""Surface textures for walls, roads, grass and so on, written to game/textures.

    D:\\blender.exe --background --factory-startup --python D:\\pixel\\art\\build_textures.py

They are grey: the game multiplies them with the color of the material they lie on (see SURFACES in pixel_view.gd).
Every texture continues without a seam in all directions, except the flames for the side of a car.
"""
import os
import struct
import zlib

import numpy as np

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "game", "textures")
N = 512
rng = np.random.default_rng(21)
Y, X = np.mgrid[0:N, 0:N]


def cloud(size, stretch=(1.0, 1.0)):
    """Soft noise between -1 and 1. size: how many pixels a blob measures."""
    fy, fx = np.fft.fftfreq(N)[:, None] * stretch[1], np.fft.rfftfreq(N)[None, :] * stretch[0]
    f = np.hypot(fy, fx) * size
    out = np.fft.irfft2(np.exp(-f ** 2 * 4) * np.fft.rfft2(rng.standard_normal((N, N))), (N, N))
    out -= out.mean()
    return np.clip(out / (out.std() * 2.2), -1, 1)


def wander(count, length, turn=0.35, start=None):
    """Thin lines that wander about, for cracks."""
    out = np.zeros((N, N))
    for _ in range(count):
        x, y, a = rng.uniform(0, N), rng.uniform(0, N), rng.uniform(0, 2 * np.pi) if start is None else start
        for _ in range(int(length * rng.uniform(0.5, 1.2))):
            a += rng.normal(0, turn)
            x, y = x + np.cos(a), y + np.sin(a)
            out[int(y) % N, int(x) % N] = 1
    return out


def spots(count, low, high, shape=(1.0, 1.0)):
    out = np.zeros((N, N))
    for _ in range(count):
        r, cx, cy = rng.uniform(low, high), rng.uniform(0, N), rng.uniform(0, N)
        dx = (X - cx + N / 2) % N - N / 2
        dy = (Y - cy + N / 2) % N - N / 2
        out = np.maximum(out, np.clip(1.4 - np.hypot(dx / shape[0], dy / shape[1]) / r, 0, 1))
    return np.minimum(out, 1)


def asphalt():
    out = 0.78 + 0.09 * cloud(90) + 0.07 * cloud(22) + 0.13 * cloud(2.4)
    crack = wander(7, 260, 0.30)
    out -= 0.42 * np.maximum(crack, np.roll(crack, 1, 0))
    out += 0.10 * (cloud(2.0) > 0.62)
    return out


def concrete():
    out = 0.84 + 0.06 * cloud(110) + 0.05 * cloud(30) + 0.03 * cloud(3)
    out -= 0.12 * np.clip(cloud(26, (1.0, 10.0)), 0, 1)  # rain runs down
    out -= 0.18 * spots(60, 0.8, 1.6)
    out -= 0.16 * wander(3, 160, 0.25)
    return out


def paving():
    out = 0.82 + 0.08 * cloud(80) + 0.07 * cloud(14) + 0.06 * cloud(2.4)
    out -= 0.20 * spots(90, 0.8, 2.2)  # chewing gum
    out -= 0.22 * wander(4, 170, 0.28)
    return out


def plaster():
    out = 0.88 + 0.04 * cloud(120) + 0.04 * cloud(9) + 0.03 * cloud(2.5)
    out -= 0.07 * np.clip(cloud(30, (1.0, 8.0)), 0, 1)
    out -= 0.10 * wander(2, 120, 0.3)
    return out


def rows(height, width, gap, shift=0.5):
    """Bricks or tiles: which one, and whether this is the joint between them."""
    row = Y // height
    x = (X + (row % 2) * int(width * shift)) % N
    joint = (Y % height < gap) | (x % width < gap)
    tone = rng.uniform(-1, 1, (N // height + 1, N // width + 1))[row, x // width]
    return joint, tone


def brick():
    joint, tone = rows(16, 32, 2)  # 512 pixels are 4 metres: bricks of 25 by 12 cm
    out = 0.80 + 0.10 * tone + 0.04 * cloud(60) + 0.04 * cloud(3)
    return np.where(joint, 0.62 + 0.03 * cloud(4), out)


def roof():
    height, width = 32, 32
    _, tone = rows(height, width, 0)
    row = Y // height
    x = ((X + (row % 2) * 16) % width) / width
    wave = np.sin(np.pi * x) ** 0.6
    out = 0.58 + 0.24 * wave + 0.08 * tone + 0.04 * cloud(50)
    return np.where(Y % height > height - 4, 0.45, out)


def grass():
    out = 0.74 + 0.10 * cloud(90) + 0.08 * cloud(18)
    blades = np.zeros((N, N))
    for _ in range(9000):
        x, y, n, lean = rng.integers(N), rng.integers(N), rng.integers(5, 13), rng.uniform(-0.5, 0.5)
        tone = rng.uniform(-0.34, 0.30)
        for i in range(n):
            blades[(y + i) % N, int(x + lean * i) % N] = tone
    return out + blades


def wood():
    plank = X // 32
    tone = rng.uniform(-1, 1, N // 32 + 1)[plank]
    grain = cloud(5, (1.0, 14.0))
    out = 0.80 + 0.07 * tone + 0.09 * grain + 0.04 * cloud(40)
    out -= 0.15 * spots(14, 2.0, 4.0, (1.0, 1.8))
    return np.where(X % 32 < 2, 0.50, out)


def ribs():
    """Pressed sheet metal, as on garage doors."""
    wave = (X % 32) / 32
    out = 0.84 + 0.12 * np.sign(np.sin(2 * np.pi * wave)) * (np.abs(np.sin(2 * np.pi * wave)) > 0.25)
    out += 0.03 * cloud(60) - 0.12 * np.clip(cloud(24, (1.0, 8.0)), 0, 1)
    return out


def leaves():
    out = np.full((N, N), 0.52) + 0.10 * cloud(60)
    for _ in range(3600):
        x, y, r, tone = rng.integers(N), rng.integers(N), rng.integers(3, 7), rng.uniform(0.50, 1.0)
        yy, xx = np.mgrid[-r:r + 1, -r:r + 1]
        inside = np.hypot(xx, yy * 1.5) <= r
        light = tone + 0.10 * (yy < 0)
        out[(y + yy[inside]) % N, (x + xx[inside]) % N] = light[inside] if inside.shape == light.shape else tone
    return out


def cobbles():
    """Worn setts in rows, each one rounded and a little different."""
    height, width = 32, 32  # 512 pixels are 5 metres: big stones, because small ones blur together
    row = Y // height
    x = (X + (row % 2) * 16) % N
    tone = rng.uniform(-1, 1, (N // height, N // width))[row, x // width]
    dx, dy = (x % width) / width * 2 - 1, (Y % height) / height * 2 - 1
    edge = np.maximum(np.abs(dx), np.abs(dy)) ** 4 + 0.35 * (dx * dy) ** 2
    out = 0.86 + 0.10 * tone + 0.05 * cloud(5) + 0.06 * cloud(90) - 0.10 * dy
    return np.where(edge > 0.50, 0.30 + 0.05 * cloud(4), out - 0.16 * edge)


def gravel():
    """Thousands of small stones, the later ones lying on top."""
    out = np.full((N, N), 0.58) + 0.06 * cloud(50)
    for _ in range(9000):
        x, y, r = rng.integers(N), rng.integers(N), rng.integers(2, 6)
        tone = rng.uniform(0.56, 1.0)
        yy, xx = np.mgrid[-r:r + 1, -r:r + 1]
        inside = np.hypot(xx, yy * rng.uniform(1.0, 1.5)) <= r
        light = tone - 0.16 * (yy > r * 0.3)
        out[(y + yy[inside]) % N, (x + xx[inside]) % N] = light[inside]
    return out


def flames():
    """Kasia's side of the car, freehand: tongues that start round the front wheel and lick back over the door.
    From left to right is from the nose to the rear, 3.2 m. From 0 at the edge to 1 in the hottest middle. The game picks the colours."""
    x, y = X / N * 3.2, (1 - Y / N) * 0.8  # metres
    far = np.full((N, N), 9.0)
    for x0, y0, long, high, wide, wave in (  # where it starts, how long, how much it climbs, how thick, how it bends
            (0.10, 0.60, 1.55, 0.03, 0.085, 0.030), (0.20, 0.44, 2.45, 0.10, 0.095, -0.045), (0.15, 0.27, 1.70, 0.10, 0.090, 0.050),
            (0.10, 0.10, 2.75, 0.13, 0.085, -0.050), (0.30, 0.52, 1.95, -0.07, 0.060, 0.040), (0.30, 0.18, 2.20, -0.04, 0.055, 0.035)):
        tongue = np.full((N, N), 9.0)
        for t in np.linspace(0, 1, 300):
            cx, cy = x0 + long * t, y0 + high * t * t + wave * np.sin(t * 7.5)
            tongue = np.minimum(tongue, np.hypot(x - cx, y - cy) - wide * (1 - t) ** 0.75)
        far = -np.logaddexp(-far / 0.012, -tongue / 0.012) * 0.012  # round where two of them part
    return np.clip(-far / 0.055, 0, 1)


def png(path, grey):
    grey = np.clip(grey * 255, 0, 255).astype(np.uint8)
    raw = b"".join(b"\0" + row.tobytes() for row in grey)
    chunk = lambda tag, data: struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data))
    with open(path, "wb") as f:
        f.write(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", N, N, 8, 0, 0, 0, 0)) + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b""))


os.makedirs(OUT, exist_ok=True)
for make in (asphalt, concrete, paving, plaster, brick, roof, grass, wood, ribs, leaves, cobbles, gravel, flames):
    name = make.__name__
    picture = make()
    seam = np.abs(picture[:, 0] - picture[:, -1]).mean() / (np.abs(np.diff(picture, axis=1)).mean() + 1e-6)
    png(os.path.join(OUT, name + ".png"), picture)
    settings = os.path.join(OUT, name + ".png.import")
    if not os.path.exists(settings):  # smaller copies for far away, or it would flicker
        with open(settings, "w") as f:
            f.write('[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[deps]\n\nsource_file="res://textures/%s.png"\n\n[params]\n\ncompress/mode=0\nmipmaps/generate=true\n' % name)
    print("texture %-9s average %.2f, darkest %.2f, lightest %.2f, seam %.1f" % (name, picture.mean(), picture.min(), picture.max(), seam))
