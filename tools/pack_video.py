"""Joins the filmed parts into one .mp4. capture.py runs it: blender -b --factory-startup -P pack_video.py -- part1.avi part2.avi out.mp4"""
import os
import sys

import bpy

*films, target = sys.argv[sys.argv.index("--") + 1:]
scene = bpy.context.scene
strips = scene.sequence_editor_create().strips
at = 1
for film in films:
    strips.new_sound("sound", film, 1, at)
    strip = strips.new_movie("film", film, 2, at)
    at += strip.frame_final_duration
r = scene.render
r.resolution_x, r.resolution_y, r.resolution_percentage = strip.elements[0].orig_width, strip.elements[0].orig_height, 100
r.fps, r.fps_base = 60, 1.0
scene.frame_start, scene.frame_end = 1, at - 1
scene.view_settings.view_transform = "Standard"  # the colours of the game, untouched
r.image_settings.media_type = "VIDEO"
r.image_settings.file_format = "FFMPEG"
f = r.ffmpeg
f.format, f.codec, f.constant_rate_factor, f.ffmpeg_preset = "MPEG4", "H264", "HIGH", "GOOD"
f.audio_codec, f.audio_bitrate, f.audio_mixrate = "AAC", 192, 48000
r.filepath, r.use_file_extension = os.path.abspath(target), False  # Blender starts a short path at the root of C
bpy.ops.render.render(animation=True)
print("packed", scene.frame_end, "frames")
