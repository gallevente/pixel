class_name Sounds
## Sounds made in code. Engines have their own file, engine_sound.gd.

const RATE := 22050

static func _loop(samples: PackedFloat32Array) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in samples.size():
		bytes.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32000.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.data = bytes
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_end = samples.size()
	return wav

## Two bars of what Kevin calls music: 126 beats per minute, felt more than heard.
static func bass() -> AudioStreamWAV:
	var beat := int(RATE * 60.0 / 126.0)
	var out := PackedFloat32Array()
	out.resize(beat * 8)
	for i in out.size():
		var b := i / beat
		var t := float(i % beat) / RATE
		var kick := sin(TAU * (48.0 * t + 14.0 * (1.0 - exp(-t * 30.0)) / 30.0 * 10.0)) * exp(-t * 7.0)
		var note: float = [41.2, 41.2, 49.0, 36.7][(b / 2) % 4]
		var wobble := sin(TAU * note * t + 1.5 * sin(TAU * note * 2.0 * t)) * (0.35 if fmod(t * 4.2, 1.0) < 0.55 else 0.08)
		out[i] = clampf(kick * 0.8 + wobble, -1.0, 1.0) * minf((i % beat) / 60.0, 1.0)
	return _loop(out)

static func squeal() -> AudioStreamWAV:
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var out := PackedFloat32Array()
	out.resize(RATE)
	var smooth := 0.0
	for i in RATE: # whole cycles per second, so the loop has no click
		var t := float(i) / RATE
		smooth = lerpf(smooth, rng.randf_range(-1.0, 1.0), 0.35)
		out[i] = (sin(TAU * 830.0 * t + 2.5 * sin(TAU * 7.0 * t)) * 0.25 + sin(TAU * 1240.0 * t) * 0.1 + smooth * 0.45) * 0.6
	return _loop(out)
