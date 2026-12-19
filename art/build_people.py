"""Portraits of everyone in the story, built from the descriptions in game/data/blocks.json, industrial.json and harbour.json.
Run: blender --background --factory-startup --python art/build_people.py
Faces look towards -Y. The chin is at z = 0."""
import json
import math
import os
import sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy
import kit
from kit import Batch, empty, loft, mat

PEOPLE = {}
for district in ("blocks", "industrial", "harbour"):
    PEOPLE.update(json.load(open(os.path.join(kit.ROOT, "game", "data", district + ".json"), encoding="utf-8"))["people"])
N = 12


def rgb(h, k=1.0):
    return tuple(max(0, min(255, int(int(h[i:i + 2], 16) * k))) for i in (0, 2, 4))


def oval(z, rx, ry, dy=0.0):
    return [(math.cos(math.tau * k / N) * rx, dy + math.sin(math.tau * k / N) * ry, z) for k in range(N)]


def person(name, p):
    root = empty(name, (0, 0, 0))
    skin = mat(f"{name}_skin", rgb(p["skin"]), 0.9)
    shade = mat(f"{name}_shade", rgb(p["skin"], 0.82), 0.9)
    hair = mat(f"{name}_hair", rgb(p["hair"]), 1.0)
    top = mat(f"{name}_top", rgb(p["top"]), 1.0)
    trim = mat(f"{name}_trim", rgb(p["top"], 0.7), 1.0)
    white = mat("eye_white", (236, 234, 226), 0.8)
    dark = mat("eye_dark", (30, 26, 30), 0.8)
    lips = mat(f"{name}_lips", rgb(p["skin"], 0.66), 0.9)
    gold = mat("gold", (222, 184, 84), 0.5)
    black = mat("black", (34, 34, 40), 0.9)
    extra, cut = p["extra"], p["cut"]
    w = 1.14 if "big" in extra else 1.0

    head = [(0.000, 0.040, 0.044, -0.026), (0.020, 0.062, 0.070, -0.016), (0.060, 0.080, 0.090, -0.004), (0.115, 0.089, 0.100, 0.002),
            (0.165, 0.090, 0.102, 0.004), (0.210, 0.078, 0.090, 0.006), (0.240, 0.052, 0.062, 0.006), (0.254, 0.018, 0.022, 0.006)]
    loft("head", [oval(z, x * w, y * w, d) for z, x, y, d in head], skin, root)
    loft("neck", [oval(-0.07, 0.056 * w, 0.056 * w, 0.014), oval(0.03, 0.050 * w, 0.050 * w, 0.012)], shade, root)
    loft("body", [oval(-0.34, 0.235 * w, 0.130, 0.01), oval(-0.16, 0.225 * w, 0.120, 0.01), oval(-0.095, 0.180 * w, 0.100, 0.012), oval(-0.055, 0.085 * w, 0.072, 0.014)], top, root)
    b = Batch()
    b.cyl((0, 0.014, -0.066), (0, 0.014, -0.040), 0.074 * w, 0.064 * w, trim, 12)          # collar
    face = -0.096 * w
    for s in (-1, 1):
        b.box((s * 0.036 * w, face + 0.002, 0.128), (0.034, 0.012, 0.020), white)
        b.box((s * 0.035 * w, face - 0.004, 0.127), (0.015, 0.008, 0.017), dark)
        b.box((s * 0.037 * w, face - 0.001, 0.150), (0.040, 0.012, 0.008), hair if cut != "bald" else shade)
        b.box((s * 0.091 * w, 0.006, 0.118), (0.014, 0.030, 0.040), shade)                  # ears
    b.box((0, face - 0.010, 0.094), (0.020, 0.030, 0.040), shade, 0.55)                      # nose
    b.box((0, face + 0.008, 0.050), (0.046, 0.016, 0.010), lips)

    shell = lambda grow, z0, up=0.0, back=0.010: [oval(z + up, x * w * grow, y * w * grow, d + back) for z, x, y, d in head if z >= z0]
    if cut in ("short", "spikes", "curly", "long", "bun"):
        loft("hair", shell(1.09, 0.165, 0.008), hair, root)
        loft("hair_back", [oval(0.075 if cut in ("short", "spikes") else 0.03, 0.074 * w, 0.050, 0.060), oval(0.20, 0.090 * w, 0.070, 0.045)], hair, root)
    if cut == "spikes":
        for i in range(9):
            t = math.tau * i / 9
            x, y = math.cos(t) * 0.050, math.sin(t) * 0.055
            b.cyl((x, y, 0.235), (x * 1.5, y * 1.4 - 0.012, 0.300), 0.022, 0.002, hair, 5)
        b.cyl((0, -0.02, 0.245), (0, -0.035, 0.318), 0.026, 0.002, hair, 5)
    elif cut == "curly":
        for i in range(13):
            t, r = i * 2.4, 0.030 + 0.0058 * i
            x, y, z = math.cos(t) * r, math.sin(t) * r + 0.012, 0.268 - 0.0052 * i
            b.cyl((x, y, z - 0.024), (x, y, z + 0.024), 0.032, 0.026, hair, 6)
    elif cut == "long":
        for s in (-1, 1):
            b.cyl((s * 0.084 * w, 0.030, 0.19), (s * 0.104 * w, 0.030, -0.09), 0.036, 0.030, hair, 6)
        b.box((0, 0.076, 0.03), (0.170 * w, 0.050, 0.26), hair)
        b.box((0.026, face + 0.012, 0.200), (0.110, 0.028, 0.030), hair)
    elif cut == "bun":
        b.cyl((0, 0.050, 0.235), (0, 0.075, 0.315), 0.046, 0.034, hair, 8)
        b.box((-0.020, face + 0.014, 0.198), (0.100, 0.026, 0.026), hair)
    elif cut in ("cap", "capback"):
        loft("cap", shell(1.13, 0.165, 0.006, 0.006), trim if cut == "cap" else top, root)
        s = -1 if cut == "cap" else 1
        b.box((0, s * 0.150, 0.176), (0.130 * w, 0.110, 0.012), top if cut == "cap" else trim)
        loft("hair_back", [oval(0.09, 0.080 * w, 0.050, 0.052), oval(0.17, 0.090 * w, 0.070, 0.036)], hair, root)
    elif cut == "beanie":
        loft("beanie", shell(1.13, 0.165, 0.020, 0.006), top, root)
        b.cyl((0, 0.008, 0.160), (0, 0.008, 0.196), 0.108 * w, 0.108 * w, trim, 12)
        loft("hair_back", [oval(0.05, 0.078 * w, 0.050, 0.052), oval(0.16, 0.090 * w, 0.070, 0.036)], hair, root)
    elif cut == "helmet":  # hard hat, in the colour of nobody's shirt
        hat = mat("hard_hat", (236, 186, 52), 0.6)
        loft("cap", shell(1.20, 0.165, 0.012, 0.004), hat, root)
        b.cyl((0, -0.004, 0.170), (0, -0.004, 0.180), 0.122 * w, 0.122 * w, hat, 12)
        b.box((0, -0.118, 0.172), (0.120 * w, 0.070, 0.010), hat)
        b.box((0, 0.004, 0.262), (0.022, 0.150, 0.022), hat)
        loft("hair_back", [oval(0.05, 0.080 * w, 0.050, 0.052), oval(0.17, 0.092 * w, 0.070, 0.036)], hair, root)
    elif cut == "captain":  # white peaked cap with a black visor and a gold band
        white = mat("cap_white", (236, 234, 226), 0.8)
        loft("cap", shell(1.14, 0.165, 0.030, 0.006), white, root)
        b.cyl((0, 0.004, 0.258), (0, 0.004, 0.282), 0.112 * w, 0.120 * w, white, 12)
        b.cyl((0, 0.004, 0.178), (0, 0.004, 0.196), 0.106 * w, 0.106 * w, gold, 12)
        b.box((0, -0.122, 0.176), (0.130 * w, 0.075, 0.010), black)
        loft("hair_back", [oval(0.05, 0.080 * w, 0.050, 0.052), oval(0.17, 0.092 * w, 0.070, 0.036)], hair, root)
    elif cut == "hat":  # a felt hat with a brim, the kind you take off for somebody
        felt = mat(f"{name}_hat", (70, 52, 38), 1.0)
        b.cyl((0, 0.004, 0.196), (0, 0.004, 0.206), 0.170 * w, 0.170 * w, felt, 14)
        b.cyl((0, 0.004, 0.200), (0, 0.004, 0.300), 0.100 * w, 0.090 * w, felt, 12)
        b.cyl((0, 0.004, 0.205), (0, 0.004, 0.228), 0.103 * w, 0.101 * w, black, 12)
        loft("hair_back", [oval(0.05, 0.080 * w, 0.050, 0.052), oval(0.17, 0.092 * w, 0.070, 0.036)], hair, root)
    elif cut == "toque":  # a cook's hat, tall and white
        white = mat("cap_white", (236, 234, 226), 0.8)
        b.cyl((0, 0.004, 0.170), (0, 0.004, 0.215), 0.102 * w, 0.102 * w, white, 12)
        b.cyl((0, 0.004, 0.215), (0, 0.004, 0.292), 0.104 * w, 0.126 * w, white, 12)
        b.cyl((0, 0.004, 0.292), (0, 0.004, 0.308), 0.126 * w, 0.090 * w, white, 12)
        loft("hair_back", [oval(0.05, 0.080 * w, 0.050, 0.052), oval(0.16, 0.090 * w, 0.070, 0.036)], hair, root)
    elif cut == "bald":
        loft("hair_back", [oval(0.075, 0.094 * w, 0.070, 0.030), oval(0.140, 0.096 * w, 0.074, 0.028)], hair, root)

    if "beard" in extra:
        ring = lambda z, g: oval(z, 0.082 * w * g, 0.092 * w * g, -0.010)
        loft("beard", [ring(-0.022, 0.55), ring(0.000, 0.82), ring(0.034, 0.98), ring(0.058, 0.95)], hair, root)
        b.box((0, face - 0.004, 0.064), (0.062, 0.018, 0.012), hair)
        b.box((0, face - 0.002, 0.046), (0.036, 0.014, 0.007), lips)
    if "moustache" in extra:
        b.box((0, face - 0.006, 0.066), (0.070, 0.020, 0.016), hair if cut != "bald" else mat(f"{name}_grey", (150, 148, 146), 1.0))
    if "glasses" in extra:
        for s in (-1, 1):
            for dz in (-0.017, 0.017):
                b.box((s * 0.037 * w, face - 0.012, 0.127 + dz), (0.048, 0.006, 0.005), black)
            for dx in (-0.023, 0.023):
                b.box((s * 0.037 * w + dx, face - 0.012, 0.127), (0.005, 0.006, 0.036), black)
            b.box((s * 0.086 * w, -0.045, 0.130), (0.006, 0.100, 0.006), black)
        b.box((0, face - 0.012, 0.130), (0.024, 0.006, 0.005), black)
    if "chain" in extra:
        for i in range(9):
            t = math.pi * (i + 0.5) / 9
            b.box((math.cos(t) * 0.085, -0.088 - 0.022 * math.sin(t), -0.080 - 0.055 * math.sin(t)), (0.016, 0.014, 0.014), gold)
    if "headphones" in extra:
        z = -0.035  # worn round the neck
        for i in range(8):
            t = math.pi * i / 7
            b.box((math.cos(t) * 0.098 * w, 0.030 + math.sin(t) * 0.055, z), (0.026, 0.026, 0.018), black)
        for s in (-1, 1):
            b.cyl((s * 0.084 * w, -0.040, z - 0.004), (s * 0.116 * w, -0.050, z - 0.004), 0.034, 0.034, black, 10)
    b.build("details", root)
    for ob in root.children:
        ob.data.shade_smooth()
        ob.data.set_sharp_from_angle(angle=math.radians(42))


if __name__ == "__main__":
    kit.reset()
    for name, p in PEOPLE.items():
        person(name, p)
    kit.save("people")
