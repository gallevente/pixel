class_name CarView extends Node3D
## Shows a CarSim: model, wheels, body movement, smoke and sound.

var sim: CarSim
var _chassis := Node3D.new()
var _wheels: Array[Node3D] = []
var _smoke: Array[CPUParticles3D] = []
var _engine: EngineSound
var _volume := 1.0
var _squeal := AudioStreamPlayer.new()
var _time := 0.0
var _load := 0.0 ## how hard the engine sounds like it works, 0 to 1
var _alive := 1.0 ## 0 once the engine has been switched off
var _ride := 0.0 ## ride height change in metres
var lift := 0.0 ## on jack stands, for the garage

const ENGINE_VOLUME := 2.0 ## the loops are recorded quietly
const PARTS := preload("res://models/parts.glb")
const WHEELS := preload("res://models/wheels.glb")
const KIT := {"fbumper": "bumper_f", "rbumper": "bumper_r", "lip": "bumper_f", "skirts": "body", "diffuser": "bumper_r", "wing": "cabin"} ## whose paint a piece shares
static var _screech: AudioStreamWAV ## finished squeal, shared by all cars
var _nose := 2.0 ## model centre to front bumper, so sim.x is the nose
var _model := ""
var _radius := 0.3 ## of the tires that are on it
var _soot: CPUParticles3D
var _flame: CPUParticles3D ## blue, from the exhaust
var _purge: CPUParticles3D ## white, at the line: somebody has a bottle
var _bass := false ## the whole car jumps to the beat
var _parts := {} ## what is fitted, for carbon panels and plastic windows

## id: the car model. colors: material name -> Color, to repaint it.
## state: the car from the save game: {parts, paint, tune}. Volume 0 = parked, no sound or lights.
func _init(id: String, colors := {}, volume := 1.0, state := {}) -> void:
	var spec: CarSpec = Game.specs[id]
	var other := Game.engine_of(state) # what was swapped in decides how it smokes
	var diesel: bool = other.get("diesel", false) if other else spec.diesel
	rotation.y = PI / 2.0 # the model faces +Z, the road runs along +X
	var scene := Game.model(id).instantiate()
	var root := scene.find_child("body").get_parent()
	add_child(_chassis)
	for part in root.get_children():
		root.remove_child(part)
		part.owner = null
		(self if part.name.begins_with("mount_wheel") else _chassis).add_child(part)
	scene.free()
	for n in ["fl", "fr", "rl", "rr"]:
		_wheels.append(find_child("mount_wheel_" + n, true, false))
	_nose = _chassis.find_child("mount_nose", true, false).position.z
	_model = id
	_fit_wheels(id, state)
	_fit_parts(id, state)
	_parts = state.get("parts", {})
	_paint(colors, state.get("paint", {}), volume <= 0.0)
	_show_off(state.get("show", {}), volume)
	if volume <= 0.0:
		return

	var lights := SpotLight3D.new()
	lights.position = Vector3(0, 0.7, _nose)
	lights.rotation = Vector3(-0.12, PI, 0)
	lights.light_color = Color(1.0, 0.92, 0.7)
	lights.light_energy = 6.0
	lights.spot_range = 16.0
	lights.spot_angle = 32.0
	_chassis.add_child(lights)

	for side in 2:
		_smoke.append(_make_smoke())
	if not _screech:
		_screech = Sounds.squeal()
	if diesel:
		_soot = _make_smoke()
		_soot.color = Color(0.02, 0.02, 0.03, 0.95)
		_soot.amount = 45
		_soot.lifetime = 1.3
		_soot.gravity.y = 1.6
		_soot.scale_amount_max = 2.2
		if spec.mass > 3000.0: # rolling coal is her hobby
			_soot.amount = 110
			_soot.lifetime = 1.8
			_soot.scale_amount_max = 4.5
	_squeal.volume_db = -80.0
	_squeal.stream = _screech
	add_child(_squeal)
	_volume = volume

## One tire out of wheels.glb. The premium brands have their name on it in white, all others are plain black.
static func tire_model(kit: Node, d: Dictionary, line: String) -> Node3D:
	var tire: Node3D = kit.find_child("tire_%d_%d_%d" % [d.w, d.a, d.inch], true, false).duplicate()
	var writing := kit.find_child("writing_" + Game.market.line(line).get("brand", ""), true, false)
	if writing:
		writing = writing.duplicate()
		writing.scale = Vector3(1.0, d.radius, d.radius)
		writing.position.x = d.w / 2000.0 + 0.002
		tire.add_child(writing)
	return tire

## Puts the right tires on the right rims at their real size. The outside stays flush with the bodywork,
## so wider tires grow inwards and never stick out of the arches.
func _fit_wheels(id: String, state: Dictionary) -> void:
	var info: Dictionary = Game.cars[id]
	var car := {model = id, parts = state.get("parts", {})}
	var size: String = Game.tire_size(car)
	var d: Dictionary = Game.size_of(size)
	var own: bool = not car.parts.has("wheels") # still on the wheels it came with
	var kit := WHEELS.instantiate()
	for i in 4:
		var mount := _wheels[i]
		var side := signf(mount.position.x)
		var style: String = info.rim if own else car.parts.wheels.style
		if own:
			style = info.get("odd", {}).get(["fl", "fr", "rl", "rr"][i], style)
		var tire := tire_model(kit, d, car.parts.get("tires", {}).get("line", ""))
		var rim: Node3D = kit.find_child("rim_" + {"steel": "steel_black"}.get(style, style) if not own else "rim_" + style, true, false).duplicate()
		rim.scale = Vector3(d.w * 0.00096, d.inch * 0.0127, d.inch * 0.0127)
		for part in [tire, rim]:
			part.position = Vector3(side * (0.085 - d.w / 2000.0), 0, 0)
			part.rotation.y = 0.0 if side > 0.0 else PI
			mount.add_child(part)
	kit.free()
	_radius = d.radius
	_ride = _radius - _wheels[0].position.y # taller tires lift the car
	if car.parts.has("coilovers"):
		_ride += state.tune.height / 1000.0

## Underglow and a sound system: {glow: color, bass: true}.
func _show_off(show: Dictionary, volume: float) -> void:
	if show.has("glow"):
		for z in [-1.3, 0.0, 1.3]:
			var light := OmniLight3D.new()
			light.position = Vector3(0, 0.12, z)
			light.light_color = Color(show.glow)
			light.light_energy = 7.0
			light.omni_range = 2.4
			add_child(light)
	_bass = show.get("bass", false)
	if _bass and volume > 0.0:
		var music := AudioStreamPlayer.new()
		music.stream = Sounds.bass()
		music.volume_db = linear_to_db(volume)
		music.autoplay = true
		add_child(music)

## Body kit and exhaust. Every kit is made for its car and shares the car's origin.
func _fit_parts(id: String, state: Dictionary) -> void:
	var fitted: Dictionary = state.get("parts", {})
	if KIT.keys().any(func(p: String) -> bool: return fitted.has(p)):
		var kit: Node = load("res://models/%s_kit.glb" % id).instantiate()
		for slot in KIT:
			if fitted.has(slot):
				var look: String = fitted[slot].get("look", "")
				var piece: Node3D = kit.find_child(look if look else slot, true, false).duplicate()
				piece.name = slot
				if slot in ["fbumper", "rbumper"]: # it goes over the old one, whose outline would show
					_chassis.find_child(KIT[slot], true, false).hide()
				var off: float = 1.0 - fitted[slot].fit / 100.0 # a bad fit sits a little crooked
				piece.rotation.z = off * 0.045
				piece.position.y = off * -0.012
				_chassis.add_child(piece)
		kit.free()
	if fitted.has("exhaust"):
		var parts := PARTS.instantiate()
		var pipe: Node3D = parts.find_child("exhaust", true, false).duplicate()
		pipe.rotation.y = (1.0 - fitted.exhaust.fit / 100.0) * 0.18
		_chassis.find_child("mount_exhaust", true, false).add_child(pipe)
		_chassis.find_child("pipes", true, false).hide()
		parts.free()

func _paint(colors: Dictionary, jobs: Dictionary, parked: bool) -> void:
	var outline := StandardMaterial3D.new()
	outline.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	outline.albedo_color = Color(0.05, 0.05, 0.09)
	outline.cull_mode = BaseMaterial3D.CULL_FRONT
	outline.grow = true
	outline.grow_amount = 0.022
	for part: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		var part_name := String(part.name)
		var panel := part_name
		var above := part.get_parent()
		if String(above.name) in KIT: # kit pieces are small groups of meshes
			panel = KIT[String(above.name)]
		var outlined := part_name in ["body", "cabin", "bumper_f", "bumper_r"] or part_name.begins_with("tire") or String(above.name) in KIT
		for i in part.mesh.get_surface_count():
			var source: StandardMaterial3D = part.mesh.surface_get_material(i)
			var m: Material
			if source.resource_name in ["paint", "door_paint"]:
				# what the factory or the last owner left, until you paint it yourself
				var old: Color = colors.get(source.resource_name, source.albedo_color)
				var job: Dictionary = jobs.get(panel, {color = old, quality = 95.0, seed = 3.0})
				m = ShaderMaterial.new()
				m.shader = preload("res://race/paint.gdshader")
				m.set_shader_parameter("color", Color(job.color))
				m.set_shader_parameter("quality", clampf(job.quality / 95.0, 0.0, 1.0))
				m.set_shader_parameter("seed", fmod(job.seed, 50.0))
				m.set_shader_parameter("dirt", 0.25 if jobs.has(panel) else 0.6)
				if not jobs.has(panel) and ((panel == "hood" and _parts.has("carbon_hood")) or (panel in ["door_l", "door_r"] and _parts.has("carbon_doors"))):
					m.set_shader_parameter("carbon", 1.0)
				if part_name in ["body", "cabin"] and _parts.has("carbon_lid") and not jobs.has("lid"): # not a panel of its own, so the paint knows where it is
					var lid: Dictionary = Game.lids[_model]
					m.set_shader_parameter("lid", Vector4(lid.low[0], lid.low[1], lid.high[0], lid.high[1]))
					m.set_shader_parameter("deck", Vector3(lid.wide, lid.from, 1.0 if lid.hatch else 0.0))
				if job.get("flames", false):
					m.set_shader_parameter("nose", _nose)
					m.set_shader_parameter("flames", preload("res://textures/flames.png"))
			else:
				m = source.duplicate()
				if m.resource_name == "glass":
					m.roughness = 0.45 if _parts.has("plexi") else 0.05 # plastic windows go milky
					m.metallic_specular = 0.9
					if _parts.has("plexi"):
						m.albedo_color = m.albedo_color.lightened(0.25)
				if colors.has(m.resource_name):
					m.albedo_color = colors[m.resource_name]
				if parked: # the lights are off
					m.emission_enabled = false
			if outlined:
				m.next_pass = outline
			part.set_surface_override_material(i, m)
func _ready() -> void:
	if _squeal.stream:
		_squeal.play()

## On loose ground the tires throw up dust instead of smoke.
func dusty() -> void:
	for s in _smoke:
		s.color = Color(0.62, 0.55, 0.44, 0.6)
		s.amount = 40
		s.lifetime = 1.3

## Blue flames while the nitrous burns, and the white hiss at the line that gives it away.
func _gas_up() -> void:
	_flame = _make_smoke()
	_flame.color = Color(0.45, 0.72, 1.0, 0.95)
	_flame.amount = 30
	_flame.lifetime = 0.16
	_flame.gravity = Vector3.ZERO
	_flame.initial_velocity_min = 3.0
	_flame.initial_velocity_max = 6.0
	_flame.scale_amount_min = 0.25
	_flame.scale_amount_max = 0.55
	_flame.spread = 8.0
	_flame.direction = Vector3(-1, 0.05, 0)
	_purge = _make_smoke()
	_purge.color = Color(0.92, 0.96, 1.0, 0.75)
	_purge.direction = Vector3(-0.25, 1, 0)
	_purge.spread = 10.0
	_purge.lifetime = 0.5
	_purge.amount = 30
	_purge.initial_velocity_min = 3.5
	_purge.initial_velocity_max = 5.5
	for p in [_flame, _purge]:
		get_parent().add_child(p)

func _make_smoke() -> CPUParticles3D:
	var p := CPUParticles3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(0.7, 0.7)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.vertex_color_use_as_albedo = true
	var puff := GradientTexture2D.new()
	puff.fill = GradientTexture2D.FILL_RADIAL
	puff.fill_from = Vector2(0.5, 0.5)
	puff.fill_to = Vector2(1.0, 0.5)
	puff.gradient = Gradient.new()
	puff.gradient.set_color(0, Color.WHITE)
	puff.gradient.set_color(1, Color(1, 1, 1, 0))
	m.albedo_texture = puff
	quad.material = m
	p.mesh = quad
	p.amount = 24
	p.lifetime = 0.9
	p.emitting = false
	p.local_coords = false
	p.direction = Vector3(-1, 0.5, 0)
	p.spread = 25.0
	p.gravity = Vector3(0, 0.8, 0)
	p.initial_velocity_min = 0.8
	p.initial_velocity_max = 2.2
	p.scale_amount_min = 0.7
	p.scale_amount_max = 1.5
	p.color = Color(0.8, 0.8, 0.84, 0.5)
	var fade := Gradient.new()
	fade.set_color(0, Color.WHITE)
	fade.set_color(1, Color(1, 1, 1, 0))
	p.color_ramp = fade
	return p

func _process(dt: float) -> void:
	_chassis.position.y = _ride + lift
	for w in _wheels:
		w.position.y = _radius + lift
	if not sim:
		return
	_time += dt
	if _bass:
		_chassis.position.y += pow(absf(cos(_time * PI * 126.0 / 60.0)), 10.0) * 0.035
	# Physics runs at 120 Hz; fill in the last bit of movement for smooth scrolling
	var ahead := Engine.get_physics_interpolation_fraction() / Engine.physics_ticks_per_second
	position.x = sim.x + sim.v * ahead - _nose

	# No idle shake: anything smaller than a pixel only makes the edges flicker
	_chassis.rotation.x = lerpf(_chassis.rotation.x, -sim.accel * 0.008, minf(dt * 9.0, 1.0))
	var driven := sim.wheel_speed() * dt
	var rolling := sim.v / sim.spec.wheel_radius * dt
	var drive := sim.spec.drive
	for i in 4:
		var powered := drive == CarSpec.Drive.ALL or (i < 2) == (drive == CarSpec.Drive.FRONT)
		_wheels[i].rotate_x(driven if powered else rolling)

	var spinning := sim.gear > 0 and sim.slip > 0.25
	for i in 2:
		if not _smoke[i].is_inside_tree():
			get_parent().add_child(_smoke[i])
		var wheel := _wheels[i if drive != CarSpec.Drive.REAR else i + 2]
		_smoke[i].global_position = Vector3(wheel.global_position.x, 0.12, wheel.global_position.z)
		_smoke[i].emitting = spinning

	if _soot:
		if not _soot.is_inside_tree():
			get_parent().add_child(_soot)
		_soot.global_position = _chassis.find_child("mount_exhaust", true, false).global_position
		_soot.emitting = (sim.throttle > 0.55 and not sim.shifting()) or (sim.spec.mass > 3000.0 and sim.v > 0.5)

	if sim.spec.nitro > 0.0:
		if not _flame:
			_gas_up()
		_flame.global_position = _chassis.find_child("mount_exhaust", true, false).global_position
		_flame.emitting = sim.spraying()
		_purge.global_position = Vector3(position.x + _nose - 1.1, 0.95, position.z)
		_purge.emitting = sim.gear == 0 and sim.gas > 0.0 and fmod(_time, 1.9) > 1.45 and _time < 6.0

	_alive = move_toward(_alive, 0.0 if sim.parked else 1.0, dt * 2.5)
	var gain := _volume * _alive
	if not _engine: # the car on the road knows what is under the hood
		_engine = EngineSound.new(sim.spec, _parts.has("exhaust"))
		add_child(_engine)
	_load = move_toward(_load, maxf(sim.pull, 0.25 if sim.gear == 0 and sim.throttle > 0.05 else 0.0), dt * 14.0)
	_engine.rev(sim.rpm(), _load)
	var dip := lerpf(0.5, 1.0, _load) if sim.gear > 0 else 1.0 # between two gears it goes quiet for a moment
	_engine.volume_db = linear_to_db(maxf(ENGINE_VOLUME * dip * gain, 0.0001))
	var target := clampf(sim.slip * 0.5, 0.0, 0.35) * gain if spinning else 0.0
	_squeal.volume_db = linear_to_db(maxf(lerpf(db_to_linear(_squeal.volume_db), target, minf(dt * 14.0, 1.0)), 0.0001))
