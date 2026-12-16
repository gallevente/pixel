class_name Street extends RefCounted
## Puts a street together from the models of a district: road, buildings, props, lamps and the crowd.

const BLOCKS := preload("res://models/blocks.glb")
const ZONE := preload("res://models/industrial.glb")

var bulbs: Array[MeshInstance3D] = [] ## of the start light: red, three ambers, green
var fans: Array[Node3D] = []

var _world: Node3D
var _kits: Array[Node] = []
var _rng := RandomNumberGenerator.new()
var _length: float

## district: "blocks" or "industrial". road: asphalt, concrete, cobbles or gravel.
func _init(world: Node3D, district: String, road: String, length: float) -> void:
	_world = world
	_length = length
	_rng.seed = 4
	for scene in [BLOCKS, ZONE]:
		_kits.append(scene.instantiate())
		PixelView.dress(_kits[-1])
	if district == "blocks":
		_blocks()
	else:
		_rng.seed = 4 + road.hash() % 50 # every road has its own row of buildings
		_zone(road)
	_race_things()
	for kit in _kits:
		kit.free()

func _put(part: String, pos: Vector3, turn := 0.0) -> Node3D:
	var found: Node3D
	for kit in _kits:
		if not found:
			found = kit.find_child(part, true, false)
	var n: Node3D = found.duplicate()
	n.position = pos
	n.rotation.y = turn
	_world.add_child(n)
	return n

## The same piece again and again, from behind the start to well past the finish.
func _row(part: String, from: float, step: float, beyond: float, z := 0.0) -> void:
	var x := from
	while x < _length + beyond:
		_put(part, Vector3(x, 0, z))
		x += step

func _glow(pos: Vector3, color: Color, energy: float, reach: float, parent: Node = _world) -> void:
	var glow := OmniLight3D.new()
	glow.position = pos
	glow.light_color = color
	glow.light_energy = energy
	glow.omni_range = reach
	glow.distance_fade_enabled = true
	glow.distance_fade_begin = 45.0
	parent.add_child(glow)

func _park(x: float, z: float, turn: float) -> void:
	var kind: String = Game.market_cars()[_rng.randi() % Game.market_cars().size()]
	var paints: Array = Game.cars[kind].colors
	var parked := CarView.new(kind, Game.colors(paints[_rng.randi() % paints.size()]), 0.0)
	parked.position = Vector3(x, 0.05, z)
	parked.rotation.y = turn
	_world.add_child(parked)

# --- The Blocks -------------------------------------------------------------

func _blocks() -> void:
	_row("street", -80.0, 40.0, 160.0)
	_row("skyline", -60.0, 120.0, 160.0, -58.0)
	var x := -60.0
	while x < _length + 130.0: # far side: buildings, garages, a kiosk
		var pick := _rng.randi_range(0, 4)
		var part: String = ["block_a", "block_b", "block_c", "garages", "kiosk"][pick]
		var width: float = [33.0, 27.0, 18.0, 18.5, 9.0][pick]
		var building := _put(part, Vector3(x + width / 2.0, 0.05, [-16.5, -15.8, -17.5, -14.0, -14.2][pick]))
		if part == "kiosk":
			_glow(Vector3(-0.6, 1.9, 2.0), Color(1.0, 0.82, 0.5), 3.0, 8.0, building)
		if pick >= 3:
			_put("block_c", Vector3(x + width / 2.0, 0, -30.0))
		var gap := _rng.randf_range(4.0, 8.0)
		_put(["bush", "cabinet", "billboard_tuner", "bush", "billboard_tires"][_rng.randi() % 5], Vector3(x + width + gap / 2.0, 0.05, -14.6))
		x += width + gap
	x = -50.0
	while x < _length + 130.0: # lamps every 20 m give the sense of speed
		_put("lamp", Vector3(x, 0, -5.4))
		_glow(Vector3(x, 5.6, -2.6), Color(1.0, 0.66, 0.32), 9.0, 11.0)
		if _rng.randf() < 0.6:
			_put("tree" if _rng.randf() < 0.6 else "tree_autumn", Vector3(x + _rng.randf_range(5.0, 15.0), 0.05, -_rng.randf_range(10.6, 11.3)), _rng.randf() * TAU)
		var extra: String = ["", "bins", "bench", "couch", "moped", "cabinet", "road_sign", "bus_stop", ""][_rng.randi() % 9]
		if extra and (x < -12.0 or x > 8.0): # the start belongs to the crowd
			_put(extra, Vector3(x + _rng.randf_range(6.0, 14.0), 0.05 if extra == "bins" else 0.11, {"bins": -10.9, "road_sign": -6.3, "bench": -6.1, "bus_stop": -6.4}.get(extra, -5.9)))
		if _rng.randf() < 0.6:
			_park(x + _rng.randf_range(6.0, 14.0), -8.6, PI / 2.0 if _rng.randf() < 0.75 else -PI / 2.0)
		x += 20.0

# --- The Industrial zone ----------------------------------------------------

func _zone(road: String) -> void:
	_row("road_" + road, -80.0, 40.0, 160.0)
	_row("yard", -80.0, 40.0, 160.0)
	_row("skyline_zone", -60.0, 120.0, 160.0, -62.0)
	# the canteen is always near the start, because that is where everybody comes from
	var canteen := _put("canteen", Vector3(1.5, 0.04, -13.2))
	for x in [-2.6, 2.6]:
		_glow(Vector3(x, 1.9, 2.0), Color(1.0, 0.82, 0.5), 3.5, 8.0, canteen)
	var last := ""
	for side in [[-5.0, -1.0, -70.0], [9.0, 1.0, _length + 130.0]]: # from the canteen outwards, both ways
		var x: float = side[0]
		while (x - side[2]) * side[1] < 0.0:
			var all := {"foundry": 37.0, "depot": 32.0, "containers": 26.0, "silos": 19.0, "boilers": 14.0, "crane": 28.0, "scrapyard": 20.0}
			all.erase(last)
			var part: String = all.keys()[_rng.randi() % all.size()]
			last = part
			var gap := _rng.randf_range(2.0, 6.0)
			var middle: float = x + side[1] * (gap + all[part] / 2.0)
			var building := _put(part, Vector3(middle, 0.04, {"foundry": -16.5, "depot": -20.0, "containers": -14.5, "silos": -14.0, "boilers": -16.0, "crane": -13.5, "scrapyard": -13.8}[part]))
			if part == "depot":
				_glow(Vector3(-6.0, 3.0, 2.6), Color(0.8, 1.0, 0.9), 4.0, 10.0, building)
			if gap > 3.5:
				_put(["scrub", "billboard_jobs", "billboard_rain", "scrub"][_rng.randi() % 4], Vector3(x + side[1] * gap / 2.0, 0.04, -15.5))
			x += side[1] * (gap + all[part])
	var x := -50.0
	while x < _length + 130.0:
		_put("mast", Vector3(x, 0.1, -6.35))
		_glow(Vector3(x, 5.8, -2.8), Color(1.0, 0.74, 0.44), 9.0, 11.5)
		if _rng.randf() < 0.45 and absf(x) > 15.0:
			_put("fence", Vector3(x + 10.0, 0.04, -11.0))
		var extra: String = ["", "pallets", "barrels", "drum", "barriers", "speed_sign", "forklift", ""][_rng.randi() % 8]
		if extra and (x < -12.0 or x > 12.0):
			var near := extra in ["barriers", "speed_sign", "barrels"]
			_put(extra, Vector3(x + _rng.randf_range(5.0, 15.0), 0.1 if near else 0.04, -5.9 if near else -12.2), _rng.randf_range(-0.3, 0.3) if extra != "speed_sign" else 0.0)
		if _rng.randf() < 0.25 and absf(x) > 25.0:
			_park(x + _rng.randf_range(6.0, 14.0), -12.4, PI / 2.0)
		x += 20.0
	x = _rng.randf_range(25.0, 60.0) # a goods train that has been waiting for a while
	while x < _length + 100.0:
		for i in _rng.randi_range(2, 4):
			_put("wagon", Vector3(x, 0.28, -8.5))
			x += 13.2
		x += _rng.randf_range(50.0, 110.0)

# --- The same everywhere ----------------------------------------------------

func _race_things() -> void:
	for i in 13: # the crowd at the start
		fans.append(_put("fan_%d" % (i * 7 % 10), Vector3(-8.6 + i * 1.15 + _rng.randf() * 0.5, 0.11, -_rng.randf_range(4.8, 6.2)), _rng.randf_range(-0.5, 0.5)))
	for i in 5: # and a few at the finish
		fans.append(_put("fan_%d" % (i * 3 % 10), Vector3(_length + 1.5 + i * 1.4 + _rng.randf() * 0.5, 0.11, -_rng.randf_range(4.8, 6.0)), _rng.randf_range(-0.8, 0.2)))
	_put("start_line", Vector3.ZERO)
	_put("finish_line", Vector3(_length, 0, 0))
	for side in [-5.0, 5.0]:
		_put("finish_flag", Vector3(_length, 0.1, side))
	var tree := _put("start_light", Vector3(4.2, 0.1, -4.9), -0.35)
	for i in 5:
		var bulb: MeshInstance3D = tree.find_child("bulb_%d" % i, true, false)
		var m := StandardMaterial3D.new()
		m.albedo_color = [Color("5a1c1c"), Color("5a421e"), Color("5a421e"), Color("5a421e"), Color("1c4a28")][i]
		m.emission = [Color("ff3020"), Color("ffa020"), Color("ffa020"), Color("ffa020"), Color("30ff60")][i]
		m.emission_energy_multiplier = 3.0
		bulb.set_surface_override_material(0, m)
		bulbs.append(bulb)
