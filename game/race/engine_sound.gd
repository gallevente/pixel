class_name EngineSound extends AudioStreamPlayer
## An engine you can rev. Plays the loops from sounds/engines, which art/engines/build.js records out of our own simulator.
## All loops of an engine turn in step all the time, only their volumes change.

var _loops: AudioStreamPlaybackPolyphonic
var _ids := PackedInt64Array() ## two per rev point: full gas, pedal up
var _points: PackedFloat32Array
var _heard: PackedFloat32Array ## how loud they were last time

func _init(car: CarSpec, sport := false) -> void:
	stream = AudioStreamPolyphonic.new()
	_points = set_of(car, sport).get_meta("rpm")
	stream.polyphony = _points.size() * 2
	ready.connect(_start.bind(set_of(car, sport)))

static func set_of(car: CarSpec, sport: bool) -> AudioStreamSynchronized:
	return load("res://sounds/engines/%s%s.res" % [car.voice, "_sport" if sport else ""])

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
	var revs := maxf(rpm, 200.0)
	var loud := shares(_points, revs)
	for i in _points.size():
		if loud[i] == 0.0 and _heard and _heard[i] == 0.0:
			continue # silent, and stays so
		_loops.set_stream_volume(_ids[i * 2], linear_to_db(maxf(loud[i] * sqrt(work), 0.0001)))
		_loops.set_stream_volume(_ids[i * 2 + 1], linear_to_db(maxf(loud[i] * sqrt(1.0 - work), 0.0001)))
	_heard = loud
	pitch_scale = revs / 10000.0
