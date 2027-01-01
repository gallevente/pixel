"""Unpacks Godot's Android project into game/android, which the store file for Google Play is built from.

python tools/unpack_android.py

Run it again after an update of Godot. The folder isn't in git: it is 200 MB and comes out of the export templates.
"""
import io
import os
import shutil
import zipfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TEMPLATES = os.path.join(ROOT, "tools", "android", "downloads", "templates.tpz")
TARGET = os.path.join(ROOT, "game", "android")

shutil.rmtree(TARGET, ignore_errors=True)
build = os.path.join(TARGET, "build")
with zipfile.ZipFile(TEMPLATES) as templates:
    with zipfile.ZipFile(io.BytesIO(templates.read("templates/android_source.zip"))) as project:
        project.extractall(build)
    with open(os.path.join(TARGET, ".build_version"), "wb") as f:
        f.write(templates.read("templates/version.txt").strip())
open(os.path.join(build, ".gdignore"), "w").close()

# Only the SDK in tools/android/sdk. Without this Gradle fetches more kits by itself
with open(os.path.join(build, "gradle.properties"), "a", newline="\n") as f:
    f.write("\nandroid.builder.sdkDownload=false\n")
# Godot says which build tools to use in one of its parts and forgets this one
lib = os.path.join(build, "dataLib", "build.gradle")
with open(lib, encoding="utf-8", newline="") as f:
    text = f.read()
assert text.count("    compileSdk = versions.compileSdk\n") == 1, "Godot changed dataLib/build.gradle, look at it again"
with open(lib, "w", encoding="utf-8", newline="") as f:
    f.write(text.replace("    compileSdk = versions.compileSdk\n", "    compileSdk = versions.compileSdk\n    buildToolsVersion = versions.buildTools\n"))
print("unpacked into", build)
