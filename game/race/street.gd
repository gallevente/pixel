class_name Street extends RefCounted
## Puts a street together from the models of a district: road, buildings, props, lamps and the crowd.

const BLOCKS := preload("res://models/blocks.glb")
const ZONE := preload("res://models/industrial.glb")

var bulbs: Array[MeshInstance3D] = [] ## of the start light: red, three ambers, green
var fans: Array[Node3D] = []

const WATER := -1.5 ## how far below the quay the river is
var river: MeshInstance3D ## only in the Harbour
var _far := [] ## [node, where, share]: what is kilometres away comes along for a part of the way
var _traffic := [] ## [node, metres per second, from, to]: cars on road 6, the train and a ship

var _pools := [] ## where lamps shine on the ground, painted for weak phones
var _parked := [] ## finished meshes of parked cars. A few are enough for a whole street

var _world: Node3D
var _kits: Array[Node] = []
var _rng := RandomNumberGenerator.new()
var _length: float
var _end: float ## where the last car has stopped

## district: "blocks", "industrial" or "harbour". road: asphalt, concrete, cobbles or gravel.
func _init(world: Node3D, district: String, road: String, length: float) -> void:
	_world = world
	_length = length
	_end = length + run_off(length)
	_rng.seed = 4
	for scene in [BLOCKS, ZONE] + ([load("res://models/harbour.glb")] if district == "harbour" else []):
		_kits.append(scene.instantiate())
		PixelView.dress(_kits[-1])
	if district == "blocks":
		_blocks()
	else:
		_rng.seed = 4 + road.hash() % 50 # every road has its own row of buildings
		if district == "harbour":
			_harbour(road)
		else:
			_zone(road)
	_race_things()
	_world.add_child(PixelView.spots(_pools))
	for kit in _kits:
		kit.free()

## Metres to brake in after the finish. The street goes on a little longer than that.
static func run_off(length: float) -> float:
	return 60.0 + length * 0.4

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

## The same piece again and again, from behind the start to well past the last place a car can be.
func _row(part: String, from: float, step: float, beyond: float, z := 0.0) -> void:
	var x := from
	while x < _end + beyond:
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
	glow.add_to_group("lamps")
	glow.visible = Game.detail() > Game.LOW
	parent.add_child(glow)
	var at: Vector3 = pos if parent == _world else parent.position + pos
	_pools.append([Vector3(at.x, 0.19, at.z), color * clampf(energy / 18.0, 0.08, 0.5), reach * 1.25, reach * 1.1])

func _park(x: float, z: float, turn: float) -> void:
	if _parked.size() < 6:
		var kind: String = Game.market_cars()[_rng.randi() % Game.market_cars().size()]
		var paints: Array = Game.cars[kind].colors
		var model := CarView.new(kind, Game.colors(paints[_rng.randi() % paints.size()]), 0.0)
		_parked.push_front(model.glue(true))
		model.free()
	else:
		_parked.shuffle()
	var parked := MeshInstance3D.new()
	parked.mesh = _parked[0]
	parked.position = Vector3(x, 0.05, z)
	parked.rotation.y = turn
	_world.add_child(parked)

# --- The Blocks -------------------------------------------------------------

func _blocks() -> void:
	_row("street", -80.0, 40.0, 90.0)
	_row("skyline", -60.0, 120.0, 100.0, -58.0)
	var x := -60.0
	while x < _end + 60.0: # far side: buildings, garages, a kiosk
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
	while x < _end + 60.0: # lamps every 20 m give the sense of speed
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
	_row("road_" + road, -80.0, 40.0, 90.0)
	_row("yard", -80.0, 40.0, 90.0)
	_row("skyline_zone", -60.0, 120.0, 100.0, -62.0)
	# the canteen is always near the start, because that is where everybody comes from
	var canteen := _put("canteen", Vector3(1.5, 0.04, -13.2))
	for x in [-2.6, 2.6]:
		_glow(Vector3(x, 1.9, 2.0), Color(1.0, 0.82, 0.5), 3.5, 8.0, canteen)
	var last := ""
	for side in [[-5.0, -1.0, -70.0], [9.0, 1.0, _end + 60.0]]: # from the canteen outwards, both ways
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
	while x < _end + 60.0:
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
	while x < _end + 40.0:
		for i in _rng.randi_range(2, 4):
			_put("wagon", Vector3(x, 0.28, -8.5))
			x += 13.2
		x += _rng.randf_range(50.0, 110.0)

# --- The Harbour ------------------------------------------------------------

## The Szabadkikoto in Csepel: quay, basin, the mole with the granary, the Danube, and road 6 on the other side.
func _harbour(road: String) -> void:
	_row("road_" + road, -80.0, 40.0, 90.0)
	_row("quay", -80.0, 40.0, 90.0)
	_put("gate_sign", Vector3(-7.6, 0.04, 0)) # left of the lights, where you can read it while you wait
	_glow(Vector3(-7.6, 3.9, -5.4), Color(1.0, 0.78, 0.46), 1.2, 5.0)
	_put("langos", Vector3(6.4, 0.04, 0))
	_glow(Vector3(6.0, 2.2, -6.2), Color(1.0, 0.82, 0.5), 1.8, 6.0)
	_put("key_crate", Vector3(1.9, 0.10, -4.85), 0.2)
	var last := ""
	for side in [[-12.0, -1.0, -70.0], [12.0, 1.0, _end + 60.0]]: # outwards, both ways, with the river in between
		var x: float = side[0]
		while (x - side[2]) * side[1] < 0.0:
			var all := {"stack_0": 20.0, "stack_1": 20.0, "stack_2": 13.0, "scrap_0": 19.0, "scrap_1": 13.0, "portal_crane": 10.0, "shed": 27.0, "stacker": 9.0}
			all.erase(last)
			var part: String = all.keys()[_rng.randi() % all.size()]
			last = part
			var gap := _rng.randf_range(10.0, 26.0)
			_put(part, Vector3(x + side[1] * (gap + all[part] / 2.0), 0.04, 0))
			if part == "portal_crane": # floodlights are cold, street lamps are warm
				_glow(Vector3(x + side[1] * (gap + all[part] / 2.0), 5.0, -6.8), Color(0.72, 0.88, 1.0), 4.0, 12.0)
			if gap > 20.0:
				_put(["billboard_papers", "billboard_ferry"][_rng.randi() % 2], Vector3(x + side[1] * 8.0, 0.04, -9.6))
			x += side[1] * (gap + all[part])
	var x := -50.0
	while x < _end + 60.0:
		_put("mast", Vector3(x, 0.1, -6.35))
		_glow(Vector3(x, 5.8, -2.8), Color(1.0, 0.68, 0.36), 9.0, 11.5)
		var extra: String = ["", "pallets", "barrels", "drum", "barriers", "forklift", ""][_rng.randi() % 7]
		if extra and (x < -12.0 or x > 12.0):
			_put(extra, Vector3(x + _rng.randf_range(5.0, 15.0), 0.1 if extra in ["barriers", "barrels"] else 0.04, -5.9 if extra in ["barriers", "barrels"] else -7.0), _rng.randf_range(-0.3, 0.3))
		x += 20.0
	_river()

## What lies behind the quay. Everything there also stands upside down below the water, and the water blurs it.
func _river() -> void:
	river = MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(_end + 900.0, 200.0)
	river.mesh = plane
	river.position = Vector3(_end / 2.0, WATER, -114.0)
	var m := ShaderMaterial.new()
	m.shader = preload("res://race/water.gdshader")
	if Game.detail() == Game.LOW: # thin enough to see what stands upside down below it
		var thin := StandardMaterial3D.new()
		thin.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		thin.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		thin.albedo_color = Color(0.08, 0.13, 0.16, 0.72)
		river.material_override = thin
	else:
		river.material_override = m
	river.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_world.add_child(river)
	var x := -42.0
	while x < _end + 50.0: # moored at the quay
		_mirrored(["barge_scrap", "barge_grain"][_rng.randi() % 2], Vector3(x, WATER, -18.4))
		x += _rng.randf_range(48.0, 84.0)
	var ship := _mirrored("pusher", Vector3(60.0, WATER, -44.0))
	_traffic.append([ship, 2.2, -90.0, _end + 90.0])
	# one granary, and the mole in pieces, so there is always some Buda to see
	_far_away("granary", Vector3(34.0, 0, -98.0), 0.45)
	var row := ["mole_scrap", "mole_boxes", "mole_hall"]
	for i in int(_end * 0.75 / 105.0) + 3:
		_far_away(row[i % 3], Vector3(-58.0 + i * 108.0 + (22.0 if i else 0.0), 0, -62.0 - 3.0 * (i % 2)), 0.25)
	var buda := Node3D.new()
	_world.add_child(buda)
	_far.append([buda, 0.0, 0.75])
	for i in 3:
		for part in _pair(["buda_a", "buda_b"][i % 2], Vector3(-168.0 + i * 260.0, 0, -200.0)):
			part.reparent(buda)
	for i in 26: # road 6: towards the city on the near side, towards Pecs on the far side
		var near := i % 2 == 0
		var car := _put(["car6_white", "car6_dark"][_rng.randi() % 2], Vector3(_rng.randf_range(-168.0, 350.0), 1.22, -201.8 if near else -205.4), 0.0 if near else PI)
		car.reparent(buda)
		_traffic.append([car, _rng.randf_range(8.0, 11.5) * (1.0 if near else -1.0), -168.0, 350.0])
	var train := _put("train", Vector3(-120.0, 1.4, -208.4))
	train.reparent(buda)
	_traffic.append([train, 13.0, -168.0, 620.0])
	update(0.0, 0.0)

func _pair(part: String, pos: Vector3) -> Array[Node3D]:
	var up := _put(part, pos)
	var down := _put(part, Vector3(pos.x, 2.0 * WATER - pos.y, pos.z))
	down.scale.y = -1.0
	return [up, down]

func _mirrored(part: String, pos: Vector3) -> Node3D:
	var pair := _pair(part, Vector3(0, pos.y, 0))
	var both := Node3D.new()
	both.position = Vector3(pos.x, 0, pos.z)
	_world.add_child(both)
	for n in pair:
		n.reparent(both, false)
	return both

func _far_away(part: String, pos: Vector3, share: float) -> void:
	var both := _mirrored(part, pos)
	_far.append([both, pos.x, share])

## Called every frame. Far away things stay behind less than they should, which makes them look further away than they are.
func update(camera_x: float, dt: float) -> void:
	for f in _far:
		f[0].position.x = f[1] + camera_x * f[2]
	for t in _traffic:
		t[0].position.x += t[1] * dt
		if t[0].position.x > t[3] or t[0].position.x < t[2]:
			t[0].position.x = t[2] if t[1] > 0.0 else t[3]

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
