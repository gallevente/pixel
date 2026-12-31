extends SceneTree
## Second half of build.js: packs the recorded loops into one file per engine and exhaust, for engine_sound.gd.
## Stream 2n is rev point n on full gas, 2n + 1 the same revs with the pedal up. The mix rates are set so that
## all loops of an engine turn equally fast: at pitch 1 that is 10000 rpm.

func _init() -> void:
	var from := ProjectSettings.globalize_path("res://").path_join("../builds/engines")
	DirAccess.make_dir_recursive_absolute("res://sounds/engines")
	for file in DirAccess.get_files_at(from):
		if file.get_extension() != "json":
			continue
		var name := file.get_basename()
		var points: Array = JSON.parse_string(FileAccess.get_file_as_string(from.path_join(file)))
		var all := AudioStreamSynchronized.new()
		all.stream_count = points.size() * 2
		for i in points.size() * 2:
			var wav := AudioStreamWAV.load_from_file(from.path_join("%s_%d_%s.wav" % [name, i / 2, ["on", "off"][i % 2]]), {"compress/mode": 2})
			var loop: Dictionary = points[i / 2][["on", "off"][i % 2]]
			wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
			wav.loop_begin = int(loop.from)
			wav.loop_end = int(loop.to)
			wav.mix_rate = int(loop.rate)
			all.set_sync_stream(i, wav)
		all.set_meta("rpm", PackedFloat32Array(points.map(func(p: Dictionary) -> float: return p.rpm)))
		var error := ResourceSaver.save(all, "res://sounds/engines/%s.res" % name, ResourceSaver.FLAG_COMPRESS)
		print("%s: %s" % [name, error_string(error)])
	quit()
