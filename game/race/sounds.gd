class_name Sounds
## Placeholder sounds made in code. Real recordings can replace them in roadmap step 4.

const RATE := 22050
const ENGINE_RPM := 1500.0 ## rpm the engine loop is made at; pitch_scale does the rest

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

## Slightly uneven cylinders, as tired engines sound. More cylinders run smoother, diesels clatter.
## A rotary fires three times as often for its size and has no valves: a smooth, high buzz instead of a beat.
static func engine(cylinders := 4, diesel := false, rotary := false) -> AudioStreamWAV:
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	var fire := int(RATE * 60.0 / ENGINE_RPM / (cylinders / 2.0) / (3.0 if rotary else 1.0)) # samples between two ignitions
	var bangs := cylinders * (24 if rotary else 8)
	var uneven := 0.04 if rotary else 0.10 if cylinders > 4 else 0.30
	var tone := 62.0 if diesel else 190.0 if rotary else 110.0 if cylinders > 4 else 85.0
	var fade := 80.0 if diesel else 120.0 if rotary else 55.0
	var out := PackedFloat32Array()
	out.resize(fire * bangs)
	for n in bangs:
		var strength: float = (1.0 - uneven * [0.0, 0.6, 0.2, 1.0, 0.4, 0.8, 0.1, 0.7][n % cylinders]) * rng.randf_range(0.93, 1.07)
		for i in fire * 2: # let each bang ring into the next one
			var t := float(i) / RATE
			var s := sin(TAU * tone * t) + 0.6 * sin(TAU * tone * 2.0 * t + 0.5) + 0.3 * sin(TAU * tone * 4.6 * t) + 0.12 * rng.randf_range(-1.0, 1.0)
			if diesel: # the knock right after each ignition
				s += (0.9 * sin(TAU * 1900.0 * t) + 0.7 * rng.randf_range(-1.0, 1.0)) * exp(-t * 420.0)
			out[(n * fire + i) % out.size()] += s * exp(-t * fade) * minf(i / 20.0, 1.0) * strength * 0.45
	return _loop(out)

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
