"""Takes the store pictures and films the trailer. Never touches the real save.

python tools/capture.py shots     -> builds/press/android, iphone and google (banner and icon)
python tools/capture.py trailer   -> builds/press/trailer.mp4 (needs Blender, which packs the video)
"""
import os
import shutil
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GODOT = os.path.join(ROOT, "tools", "godot", "Godot_v4.8-stable_win64_console.exe")
BLENDER = r"D:\blender.exe"
PRESS = os.path.join(ROOT, "builds", "press")
SIZES = {"android": "1920x1080", "iphone": "2796x1290", "google": "1024x500"}  # Google allows 2:1 at most, Apple wants the size of its biggest phone


OVERRIDE = os.path.join(ROOT, "game", "override.cfg")  # Windows makes a window with a title bar smaller than the screen


def godot(name, size, before, after):
    """Starts the game in an empty profile. Returns the running process."""
    home = os.path.join(ROOT, "tools", "_empty", name)
    os.makedirs(home, exist_ok=True)
    log = open(os.path.join(home, "log.txt"), "w", encoding="utf-8")
    return subprocess.Popen([GODOT, "--path", os.path.join(ROOT, "game"), "--resolution", size, "--position", "0,0", *before,
                             "--script", os.path.join(ROOT, "tools", "capture.gd"), "--", *after], env=dict(os.environ, APPDATA=home), stdout=log, stderr=log), log.name


def finish(jobs):
    bad = False
    for job, log in jobs:
        job.wait()
        said = open(log, encoding="utf-8", errors="replace").read()
        print("\n".join(l for l in said.splitlines() if l[:2].isdigit() or "ERROR" in l or "at:" in l)[-2500:])
        bad = bad or job.returncode or "SCRIPT ERROR" in said
    if bad:
        sys.exit("something went wrong")


with open(OVERRIDE, "w", newline="\n") as f:
    f.write("[display]\nwindow/size/borderless=true\nwindow/size/window_width_override=1920\nwindow/size/window_height_override=1080\n")
try:
    if sys.argv[1] == "shots":
        for phone in SIZES:
            os.makedirs(os.path.join(PRESS, phone), exist_ok=True)
        finish([godot(phone, size, [], ["shots", os.path.join(PRESS, phone)]) for phone, size in SIZES.items()])
    else:
        os.makedirs(PRESS, exist_ok=True)
        parts = [os.path.join(PRESS, "part%d.avi" % n) for n in (1, 2, 3)]
        finish([godot("trailer%d" % n, "1920x1080", ["--write-movie", film, "--fixed-fps", "60"], ["trailer", str(n)]) for n, film in enumerate(parts, 1)])
        subprocess.run([BLENDER, "-b", "--factory-startup", "--python-exit-code", "1", "-P", os.path.join(ROOT, "tools", "pack_video.py"), "--", *parts, os.path.join(PRESS, "trailer.mp4")],
                       check=True, stdout=subprocess.DEVNULL)
        for film in parts:
            os.remove(film)
finally:
    os.remove(OVERRIDE)
    shutil.rmtree(os.path.join(ROOT, "tools", "_empty"), ignore_errors=True)
