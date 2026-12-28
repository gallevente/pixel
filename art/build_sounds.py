"""Makes every short sound and background noise, and writes them to game/sounds.

    D:\\blender.exe --background --factory-startup --python D:\\pixel\\art\\build_sounds.py

These are stand-ins. A real recording can replace any of them: save it as a WAV under the same name and
take its line out of SHORT or LOOPS below. Engines, tire squeal and Kevin's bass are made in race/sounds.gd.
"""
import os
import wave

import numpy as np

RATE = 22050
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "game", "sounds")
rng = np.random.default_rng(7)


def time(seconds):
    return np.arange(int(RATE * seconds)) / RATE


def tones(*notes):
    """Little chip-like notes: (frequency, start, length, loudness)."""
    out = np.zeros(int(RATE * (max(n[1] + n[2] for n in notes) + 0.02)))
    for freq, start, length, loud in notes:
        t = time(length)
        note = np.sin(2 * np.pi * freq * t) + 0.35 * np.sin(6 * np.pi * freq * t) + 0.12 * np.sin(10 * np.pi * freq * t)
        note *= np.minimum(t / 0.003, 1.0) * np.exp(-t * 4.0 / length) * loud
        at = int(start * RATE)
        out[at:at + len(note)] += note
    return out


def noise(seconds, low, high):
    """Noise between two frequencies. Made from whole waves, so the end runs into the beginning."""
    n = int(RATE * seconds)
    freq = np.fft.rfftfreq(n, 1 / RATE)
    shape = 1.0 / (1.0 + (low / np.maximum(freq, 1.0)) ** 4) / (1.0 + (freq / high) ** 4)
    out = np.fft.irfft(shape * np.exp(2j * np.pi * rng.random(len(freq))), n)
    return out / np.abs(out).max()


def hit(seconds, low, high, fade):
    return noise(seconds, low, high) * np.exp(-time(seconds) * fade)


def put(out, at, sound):
    """Adds a sound somewhere in a loop, and lets it run on into the beginning."""
    np.add.at(out, (int(at * RATE) + np.arange(len(sound))) % len(out), sound)


def swell(t, *at, wide=0.8):
    """From nearly nothing to 1 and back, around these seconds. A noise that never lets up sounds like an engine left running."""
    long = t[-1] + 1 / RATE
    return 0.12 + 0.88 * sum(np.exp(-((((t - a + long / 2) % long) - long / 2) / wide) ** 2) for a in at).clip(0, 1)


def ratchet():
    out = np.zeros(int(RATE * 2.4))
    for start, clicks, speed in ((0.05, 7, 0.055), (0.65, 8, 0.05), (1.3, 6, 0.06), (1.85, 7, 0.05)):
        for i in range(clicks):
            put(out, start + i * speed, hit(0.03, 1800, 6000, 160) * 0.5 + tones((2900, 0, 0.02, 0.12))[:int(RATE * 0.03)])
    return out


def cheer():
    """Some two dozen voices that start a little apart, over the rustle of a small crowd."""
    t = time(2.4)
    out = noise(2.4, 500, 2600) * 0.35
    for _ in range(24):
        pitch = rng.uniform(190, 520)
        bend = pitch * (1 + 0.18 * np.sin(np.pi * np.clip(t / rng.uniform(0.8, 1.8), 0, 1)) + 0.012 * np.sin(2 * np.pi * rng.uniform(5, 7) * t))
        phase = 2 * np.pi * np.cumsum(bend) / RATE
        voice = sum(np.sin(phase * k) * (1.0 if k in (2, 3) else 0.4) / k for k in range(1, 6))
        begin = rng.uniform(0, 0.35)
        out += voice * np.clip((t - begin) / 0.12, 0, 1) * rng.uniform(0.03, 0.07)
    return out * np.minimum(t / 0.15, 1.0) * np.clip((2.4 - t) / 1.5, 0, 1)


def lift():
    """Hydraulic pump: a motor that has to work, and a clunk when it stops."""
    t = time(1.5)
    motor = np.sign(np.sin(2 * np.pi * (96 * t + 6 * t * t))) * 0.10 + np.sin(2 * np.pi * (192 * t + 12 * t * t)) * 0.12
    out = (motor + noise(1.5, 400, 2200) * 0.12) * np.clip(t / 0.08, 0, 1) * np.clip((1.2 - t) / 0.06, 0, 1)
    put(out, 1.2, hit(0.28, 80, 900, 22) * 0.7)
    return out


def birds():
    out = noise(9, 260, 900) * 0.07 * swell(time(9), 2.4, 6.6, wide=1.3)  # wind in the hedge
    for at in (0.8, 1.15, 3.6, 5.2, 5.5, 5.8, 7.9):
        t = time(0.16)
        sweep = rng.uniform(2600, 3600) * (1 + 0.16 * np.sin(2 * np.pi * rng.uniform(5, 9) * t))
        put(out, at, np.sin(2 * np.pi * np.cumsum(sweep) / RATE) * np.sin(np.pi * t / 0.16) ** 2 * 0.11)
    return out


def night():
    t = time(8)
    out = noise(8, 110, 520) * 0.10 * swell(t, 3.1, wide=1.1)  # now and then a car, streets away
    crickets = np.sin(2 * np.pi * 4100 * t) * np.clip(np.sin(2 * np.pi * 14 * t), 0, 1) * (np.sin(2 * np.pi * 0.75 * t) > 0.2)
    return out + crickets * 0.018


def rain():
    out = noise(5, 700, 5200) * 0.20 + noise(5, 120, 500) * 0.06
    for _ in range(90):
        put(out, rng.uniform(0, 5), hit(0.05, 900, 4000, 90) * rng.uniform(0.05, 0.2))
    return out


def tubes():
    """The rented garage: air under a high roof, a starter that ticks, water that drips somewhere."""
    t = time(16)
    out = np.tile(noise(4, 300, 1500), 4) * 0.045 * swell(t, 4.0, 11.5, wide=2.2)
    for at in (2.1, 2.16, 9.4):
        put(out, at, tones((2900, 0, 0.012, 0.035)))
    for at, f in ((6.3, 1250), (13.2, 1080)):
        put(out, at, tones((f, 0, 0.05, 0.03), (f * 1.5, 0.05, 0.09, 0.02)))
    return out


SHORT = {
    "click": lambda: hit(0.03, 1200, 3800, 190) * 0.35,
    "beep": lambda: tones((660, 0, 0.16, 0.45)),
    "go": lambda: tones((1320, 0, 0.45, 0.5)),
    "foul": lambda: tones((196, 0, 0.6, 0.5), (185, 0, 0.6, 0.5)),
    "shift": lambda: hit(0.09, 90, 700, 45) * 0.8,
    "perfect": lambda: tones((1568, 0, 0.1, 0.22), (2093, 0.05, 0.2, 0.2)),
    "cash": lambda: tones((1976, 0, 0.09, 0.28), (2637, 0.08, 0.45, 0.30), (3951, 0.08, 0.35, 0.12)),
    "ping": lambda: tones((988, 0, 0.14, 0.3), (1319, 0.11, 0.35, 0.3)),
    "seen": lambda: tones((523, 0, 0.22, 0.3), (392, 0.2, 0.25, 0.3), (311, 0.42, 0.6, 0.3)),
    "level": lambda: tones((523, 0, 0.14, 0.3), (659, 0.1, 0.14, 0.3), (784, 0.2, 0.14, 0.3), (1047, 0.3, 0.6, 0.34)),
    "bad": lambda: tones((233, 0, 0.2, 0.4), (165, 0.16, 0.45, 0.4)),
    "bang": lambda: hit(0.7, 50, 1500, 7) * 0.9,
    "ratchet": ratchet,
    "cheer": cheer,
    "lift": lift,
}
LOOPS = {"birds": birds, "night": night, "rain": rain, "tubes": tubes}


def flutter():
    """Air that wanted to go into the engine and finds the door closed."""
    t = time(0.42)
    return noise(0.42, 900, 5200) * np.exp(-t * 7) * (0.45 + 0.55 * np.clip(np.sin(2 * np.pi * (30 * t - 14 * t * t)), 0, 1)) * 0.6


def factory():
    """The night shift: a press that never stops, steam, and something being dropped far away."""
    t = time(16)
    out = np.tile(noise(8, 300, 1600), 2) * 0.05 * swell(t, 5.0, 12.6, wide=1.0)
    for i in range(8):
        put(out, i * 2.0 + 0.1, hit(0.35, 60, 420, 14) * 0.13)
        put(out, i * 2.0 + 0.95, hit(0.30, 500, 1800, 26) * 0.045)
    for at, f in ((2.3, 740), (10.7, 610)):
        put(out, at, tones((f, 0, 0.9, 0.035), (f * 2.76, 0, 0.5, 0.02)))
    return out


def horn():
    """Two trumpets, not quite in tune."""
    t = time(1.5)
    tone = sum(np.sign(np.sin(2 * np.pi * f * t)) * 0.16 + np.sin(2 * np.pi * f * 2 * t) * 0.10 for f in (233.0, 277.6, 349.0))
    return tone * np.clip(t / 0.04, 0, 1) * np.clip((1.5 - t) / 0.25, 0, 1)


def nitro():
    """Gas that comes out of a bottle much too fast."""
    t = time(1.4)
    return (noise(1.4, 1400, 7000) * 0.5 + noise(1.4, 90, 400) * 0.35) * np.clip(t / 0.03, 0, 1) * (0.8 + 0.2 * np.sin(2 * np.pi * 23 * t))


def harbour():
    """Water against stone, road 6 on the other side, a hoist, and now and then a gull that can't sleep."""
    t = time(10)
    out = noise(10, 110, 480) * 0.09 * swell(t, 7.0, wide=1.2)
    lap = noise(10, 250, 1100)
    out += lap * 0.10 * np.clip(np.sin(2 * np.pi * 0.4 * t), 0, 1) ** 2 + lap * 0.05 * np.clip(np.sin(2 * np.pi * 0.7 * t + 1), 0, 1) ** 3
    for at in (1.2, 1.55, 1.9, 7.4):  # chains
        put(out, at, hit(0.25, 700, 2600, 20) * 0.05)
    put(out, 4.6, hit(0.9, 60, 300, 5) * 0.22)  # something heavy, set down carefully
    for at in (3.0, 3.42, 8.6):
        g = time(0.30)
        put(out, at, np.sin(2 * np.pi * (1250 * g - 900 * g * g)) * np.sin(np.pi * g / 0.30) ** 2 * 0.030)
    h = time(1.8)  # a ship, far down the river
    put(out, 5.8, sum(np.sin(2 * np.pi * f * h) for f in (110, 165, 221)) * np.sin(np.pi * h / 1.8) ** 2 * 0.022)
    return out


SHORT.update(flutter=flutter, horn=horn)  # added later: at the end, so the older sounds come out the same as before
LOOPS.update(factory=factory)
NEWEST = dict(nitro=nitro, harbour=harbour)
SHORT["nitro"], LOOPS["harbour"] = nitro, harbour

os.makedirs(OUT, exist_ok=True)
OLD = [n for n in {**SHORT, **LOOPS} if n not in ("flutter", "horn", "factory", *NEWEST)]
for name, make in sorted({**SHORT, **LOOPS}.items(), key=lambda s: (s[0] not in OLD) + (s[0] in NEWEST)):
    sound = make()
    peak = np.abs(sound).max()
    if name in ("cheer", "bang"):
        sound *= 0.85 / peak
    elif peak > 0.95:
        sound *= 0.95 / peak
    if name in SHORT:  # no click at the end
        tail = min(200, len(sound))
        sound[-tail:] *= np.linspace(1, 0, tail)
    else:
        step = abs(sound[0] - sound[-1])
        assert step <= np.abs(np.diff(sound)).max() * 1.05, "%s clicks where it loops" % name
        low = np.fft.rfft(sound)
        low[np.fft.rfftfreq(len(sound), 1 / RATE) > 400] = 0
        still = min(w.std() for w in np.array_split(np.fft.irfft(low, len(sound)), len(sound) // (RATE // 4)))
        assert still < 0.006 or name == "rain", "%s never gets quiet: %.3f, it sounds like an engine left running" % (name, still)
    with wave.open(os.path.join(OUT, name + ".wav"), "wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(RATE)
        f.writeframes((sound * 32000).astype("<i2").tobytes())
    print("sound %-8s %.2f s  peak %.2f  average %.3f" % (name, len(sound) / RATE, np.abs(sound).max(), np.sqrt((sound ** 2).mean())))
