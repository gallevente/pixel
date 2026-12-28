class_name EngineSound extends AudioStreamPlayer
## An engine you can rev. Plays the loops from sounds/engines, which art/engines/build.js records out of our own simulator.
## All loops of an engine turn in step all the time, only their volumes change.

const FIRES := {"v8": 4.0, "m3": 3.0, "rb26": 3.0} ## bangs per turn of the crank in the recording, all others have 2

var _loops: AudioStreamPlaybackPolyphonic
var _ids := PackedInt64Array() ## two per rev point: full gas, pedal up
var _points: PackedFloat32Array
var _ratio := 1.0

func _init(car: CarSpec, sport := false) -> void:
	stream = AudioStreamPolyphonic.new()
	_points = set_of(car, sport).get_meta("rpm")
	_ratio = ratio(car)
	stream.polyphony = _points.size() * 2
	ready.connect(_start.bind(set_of(car, sport)))

## Which of the recorded engines comes closest to this one.
static func voice(car: CarSpec) -> String:
	if car.voice:
		return car.voice
	if car.rotary:
		return "rx7"
	if car.diesel:
		return "tdi"
	if car.cylinders >= 8:
		return "v8"
	if car.cylinders > 4:
		return "rb26" if car.boost > 0.0 else "m3"
	return "civic" if car.limiter >= 6750.0 else "logan"

static func set_of(car: CarSpec, sport: bool) -> AudioStreamSynchronized:
	return load("res://sounds/engines/%s%s.res" % [voice(car), "_sport" if sport else ""])

## The beat has to be right: with more cylinders than the recording, the recording has to turn faster.
static func ratio(car: CarSpec) -> float:
	var fires := 2.0 if car.cylinders < 3 else car.cylinders / 2.0 # two rotors or two strokes: twice a turn
	return fires / FIRES.get(voice(car), 2.0)

## How loud every rev point is at these revs: one, or two next to each other.
static func shares(points: PackedFloat32Array, revs: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(points.size())
	var next := clampi(points.bsearch(revs), 1, points.size() - 1)
	var up := clampf(inverse_lerp(points[next - 1], points[next], revs), 0.0, 1.0)
	out[next - 1] = pow(1.0 - up, 0.75) # neighbours are half alike: between a straight fade and one for strangers
	out[next] = pow(up, 0.75)
	return out

func _start(from: AudioStreamSynchronized) -> void:
	play()
	_loops = get_stream_playback()
	AudioServer.lock() # or some would start a moment after the others
	for i in from.stream_count:
		_ids.append(_loops.play_stream(from.get_sync_stream(i), 0.0, -80.0))
	AudioServer.unlock()

## work: how hard the engine pulls, from 0 with the pedal up to 1 on full gas.
func rev(rpm: float, work: float) -> void:
	var revs := maxf(rpm * _ratio, 200.0)
	var loud := shares(_points, revs)
	for i in _points.size():
		_loops.set_stream_volume(_ids[i * 2], linear_to_db(maxf(loud[i] * sqrt(work), 0.0001)))
		_loops.set_stream_volume(_ids[i * 2 + 1], linear_to_db(maxf(loud[i] * sqrt(1.0 - work), 0.0001)))
	pitch_scale = revs / 10000.0
