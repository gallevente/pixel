"""Cuts the short sounds that are real recordings out of art/recordings, and writes them to game/sounds.

    D:\\blender.exe --background --factory-startup --python D:\\pixel\\art\\build_recordings.py

Blender is only here because it can read mp3 and opus. Who made the recordings: LICENSE.md and the credits page.
"""
import os
import sys
import wave

import aud
import numpy as np

RATE = 44100
HERE = os.path.dirname(os.path.abspath(__file__))
OUT = sys.argv[sys.argv.index("--") + 1] if "--" in sys.argv else os.path.join(HERE, "..", "game", "sounds")

# name: (loudness of its loudest tenth of a second in dB, close to the sound it replaced, [(recording, start, length, where it goes, cut everything below this many Hz)])
SOUNDS = {
    "lift": (-17.5, [("car-lift.mp3", 0.05, 1.3, 0, 0), ("car-lift.mp3", 2.45, 1.0, 1.2, 0)]),
    "lift_down": (-17.5, [("car-lift.mp3", 14.95, 1.75, 0, 0)]),
    "container": (-17.5, [("container-door.mp3", 0, 3, 0, 0)]),
    "bang": (-12, [("metal-dumpster.mp3", 0, 1.4, 0, 0)]),
    "horn": (-10, [("train-horn.mp3", 0.05, 2.9, 0, 0)]),
    "flutter": (-23, [("peugeot-406-turbo.opus", 9.68, 0.8, 0, 1500)]),  # without the engine under it
    "swap": (-20, [("workshop.mp3", 10, 5, 0, 0)]),
    "nitro": (-17, [("co2-jet.mp3", 0.4, 3.2, 0, 0)]),
    "cheer": (-13, [("stadium.mp3", 1.6, 4.5, 0, 0)]),
}
LAST = {"nitro": 8}  # seconds: longer than the biggest bottle, which holds 7


def read(name):
    sound = aud.Sound(os.path.join(HERE, "recordings", name))
    if sound.specs[0] != RATE:
        sound = sound.resample(RATE, 3)
    x = np.array(sound.data(), dtype=float)
    return x[:, [0, -1]]


def louder(x, db):
    """How much louder it has to be for its loudest tenth of a second to get there."""
    w = RATE // 10
    return 10 ** (db / 20) / max(np.sqrt((x[i:i + w, 0] ** 2).mean()) for i in range(0, max(1, len(x) - w // 2), w // 2))


def highpass(x, hz):
    """The filter of a web browser, twice: that is how these sounds were picked by ear."""
    n = len(x) * 2
    z = np.exp(-2j * np.pi * np.fft.rfftfreq(n))
    c, a = np.cos(2 * np.pi * hz / RATE), np.sin(2 * np.pi * hz / RATE) / 2 / 10 ** (1 / 20)
    shape = (1 + c) / 2 * (1 - z) ** 2 / (1 + a - 2 * c * z + (1 - a) * z * z)
    return np.fft.irfft(np.fft.rfft(x, n, axis=0) * (shape ** 2)[:, None], n, axis=0)[:len(x)]


def hold(x, seconds):
    """Lets a steady noise go on: what comes after the first half second again and again, each time faded into the next."""
    f = RATE // 4
    rise = np.sqrt(np.linspace(0, 1, f))[:, None]
    again = x[RATE // 2:].copy()
    again[:f] *= rise
    while len(x) < seconds * RATE:
        x = np.concatenate([x[:-f], x[-f:] * rise[::-1] + again[:f], again[f:]])
    return x[:int(seconds * RATE)]


for name, (db, parts) in SOUNDS.items():
    out = np.zeros((int(max(p[3] + LAST.get(name, p[2]) for p in parts) * RATE), 2))
    for file, start, length, at, low in parts:
        x = read(file)
        part = x[int(start * RATE):int((start + length) * RATE)] * louder(x[int(start * RATE):int((start + length) * RATE)], -14)
        if low:
            part = highpass(part, low)
        if name in LAST:
            part = hold(part, LAST[name])
        n, fade = len(part), int(min(0.25, length * 0.3) * RATE)
        part[:176] *= np.linspace(0, 1, 176)[:, None]
        part[-fade:] *= np.linspace(1, 0, fade)[:, None]
        i = int(at * RATE)
        out[i:i + n] += part[:len(out) - i]
    out = np.tanh(out * louder(out, db))
    assert 0.1 < np.abs(out).max() < 0.99, name
    with wave.open(os.path.join(OUT, name + ".wav"), "wb") as f:
        f.setnchannels(2)
        f.setsampwidth(2)
        f.setframerate(RATE)
        f.writeframes((out * 32000).astype("<i2").tobytes())
    print("sound %-10s %.2f s  peak %.2f" % (name, len(out) / RATE, np.abs(out).max()))
