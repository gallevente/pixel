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
var back := 0.0 ## metres behind the start line, while it rolls up to it
var _was_back := 0.0

const ENGINE_VOLUME := 2.0 ## the loops are recorded quietly
const PARTS := preload("res://models/parts.glb")
const WHEELS := preload("res://models/wheels.glb")
const KIT := {"fbumper": "bumper_f", "rbumper": "bumper_r", "lip": "bumper_f", "skirts": "body", "diffuser": "bumper_r", "wing": "cabin"} ## whose paint a piece shares
static var _screech: AudioStreamWAV ## finished squeal, shared by all cars
static var _outline: StandardMaterial3D ## the dark line around cars, shared too
var _nose := 2.0 ## model centre to front bumper, so sim.x is the nose
var _model := ""
var _radius := 0.3 ## of the tires that are on it
var _soot: CPUParticles3D
var _flame: CPUParticles3D ## blue, from the exhaust
var _purge: CPUParticles3D ## white, at the line: somebody has a bottle
var _dusty := false
var _cloud: CPUParticles3D ## of a burnout
var _pop: CPUParticles3D ## flame out of the exhaust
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
	var vinyl: Dictionary = state.get("livery", {})
	if vinyl.get("on", []):
		cover(Livery.picture(vinyl.on), vinyl.fit / 95.0, vinyl.off)
	if vinyl.get("plate", ""):
		_number_plate(vinyl.plate)
	_show_off(state.get("show", {}), volume)
	add_child(PixelView.spots([[Vector3(0, 0.03, 0), Color(0, 0, 0, 0.7), 3.0, _nose * 2.7]], true))
	if volume <= 0.0:
		return

	var lights := SpotLight3D.new()
	lights.position = Vector3(0, 0.7, _nose)
	lights.rotation = Vector3(-0.12, PI, 0)
	lights.light_color = Color(1.0, 0.92, 0.7)
	lights.light_energy = 6.0
	lights.spot_range = 16.0
	lights.spot_angle = 32.0
	lights.add_to_group("lamps")
	lights.visible = Game.detail() > Game.LOW
	_chassis.add_child(lights)
	add_child(PixelView.spots([[Vector3(0, 0.12, _nose + 4.5), Color(0.34, 0.30, 0.22), 4.5, 9.0]]))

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
			light.add_to_group("lamps")
			light.visible = Game.detail() > Game.LOW
			add_child(light)
		add_child(PixelView.spots([[Vector3(0, 0.05, 0), Color(show.glow).darkened(0.25), 4.0, 6.5]]))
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

## Whose paint this piece wears.
static func _panel(part: Node) -> String:
	var above := String(part.get_parent().name)
	if above in KIT: # kit pieces are small groups of meshes
		return KIT[above]
	return {"body_flap": "body", "details": "body", "mirrors": "body", "fin": "body", "scoop": "hood"}.get(String(part.name), String(part.name))

func _paint(colors: Dictionary, jobs: Dictionary, parked: bool) -> void:
	if not _outline:
		_outline = StandardMaterial3D.new()
		_outline.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_outline.albedo_color = Color(0.05, 0.05, 0.09)
		_outline.cull_mode = BaseMaterial3D.CULL_FRONT
		_outline.grow = true
		_outline.grow_amount = 0.022
	for part: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		var part_name := String(part.name)
		var panel := _panel(part)
		var above := part.get_parent()
		var outlined := part_name in ["body", "cabin", "bumper_f", "bumper_r"] or part_name.begins_with("tire") or String(above.name) in KIT
		for i in part.mesh.get_surface_count():
			var source: StandardMaterial3D = part.mesh.surface_get_material(i)
			var m: Material
			if source.resource_name in ["paint", "door_paint"]:
				# what the factory or the last owner left, until you paint it yourself
				var old: Color = colors.get(source.resource_name, source.albedo_color)
				var job: Dictionary = jobs.get(panel, {color = old, quality = 95.0, seed = 3.0})
				m = ShaderMaterial.new()
				m.shader = preload("res://race/paint_light.gdshader") if Game.detail() == Game.LOW and job.quality >= 90.0 else preload("res://race/paint.gdshader")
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
				m.next_pass = _outline
			part.set_surface_override_material(i, m)
		part.layers = 1 | PixelView.CARS

## Lays the picture of a livery on the paint. neat: 0 to 1. off: panels that were painted or changed since.
func cover(picture: Texture2D, neat := 1.0, off := []) -> void:
	for part: MeshInstance3D in _chassis.find_children("*", "MeshInstance3D", true, false):
		var panel := _panel(part)
		for i in part.get_surface_override_material_count():
			var m := part.get_surface_override_material(i) as ShaderMaterial
			if m and not panel in off:
				if neat < 0.9: # bubbles need the whole shader
					m.shader = preload("res://race/paint.gdshader")
				m.set_shader_parameter("vinyl", picture)
				m.set_shader_parameter("neat", clampf(neat, 0.0, 1.0))

## The spot of the bodywork a ray hits, as livery.gd counts: {at = metres to the nose and up, or to the left from above, top, normal}. {} next to it.
func touched(from: Vector3, way: Vector3) -> Dictionary:
	var near := INF
	var out := {}
	for part: MeshInstance3D in _chassis.find_children("*", "MeshInstance3D", true, false):
		if not part.is_visible_in_tree():
			continue
		var back := part.global_transform.affine_inverse()
		var hit := part.mesh.generate_triangle_mesh().intersect_ray(back * from, back.basis * way)
		if hit and (back * from).distance_to(hit.position) < near:
			near = (back * from).distance_to(hit.position)
			var top := absf(hit.normal.x) < 0.5
			out = {at = Vector2(hit.position.z, hit.position.x if top else hit.position.y), top = top, normal = hit.normal}
	return out

## Real letters over the plates, which are modelled with a few dark bars.
func _number_plate(text: String) -> void:
	for part: MeshInstance3D in _chassis.find_children("*", "MeshInstance3D", true, false):
		for i in part.mesh.get_surface_count():
			if part.mesh.surface_get_material(i).resource_name != "plate" or not part.visible:
				continue
			var spots: PackedVector3Array = part.mesh.surface_get_arrays(i)[Mesh.ARRAY_VERTEX]
			for front in [1.0, -1.0]:
				var box := AABB()
				for p in spots:
					if p.z * front > 0.0:
						box = box.expand(p) if box.size or box.position else AABB(p, Vector3.ZERO)
				if not box.size:
					continue
				var board := MeshInstance3D.new()
				var flat := QuadMesh.new()
				flat.size = Vector2(0.445, 0.09)
				board.mesh = ArrayMesh.new() # glue() can't read the other kind
				board.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, flat.get_mesh_arrays())
				var white := StandardMaterial3D.new()
				white.albedo_color = Color("e8e6dc")
				board.set_surface_override_material(0, white)
				board.position = Vector3(box.get_center().x + 0.02 * front, box.get_center().y, (box.end.z if front > 0.0 else box.position.z) + 0.006 * front) # the blue band stays free
				board.rotation.y = 0.0 if front > 0.0 else PI
				_chassis.add_child(board)
				var l := Label3D.new()
				l.text = text
				l.font_size = 20
				l.pixel_size = minf(0.0046, 0.42 / ThemeDB.fallback_font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x)
				l.modulate = Color("1c1c22")
				l.outline_size = 0
				l.shaded = true
				l.double_sided = false
				l.transform = board.transform.translated_local(Vector3(0, 0, 0.004))
				_chassis.add_child(l)

## Glues the bodywork into one piece, and every wheel into another. For the road: in the garage panels can still change.
## still: wheels and all in a single piece, for a parked car.
func glue(still := false) -> Mesh:
	_process(0.0) # at its real height
	for root: Node3D in [self] if still else [_chassis] + _wheels:
		var pieces := []
		for part: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
			var where := Transform3D.IDENTITY
			var there := true
			var at: Node3D = part
			while at != root:
				where = at.transform * where
				there = there and at.visible
				at = at.get_parent()
			if there and part.mesh:
				for i in part.mesh.get_surface_count():
					pieces.append([part.mesh, i, part.get_surface_override_material(i), where])
			part.mesh = null
		var one := MeshInstance3D.new()
		one.mesh = PixelView.weld(pieces)
		one.layers = 1 | PixelView.CARS
		root.add_child(one)
		if still:
			return one.mesh
	return null

func _ready() -> void:
	if _squeal.stream:
		_squeal.play()

## On loose ground the tires throw up dust instead of smoke.
func dusty() -> void:
	_dusty = true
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

## A lot more smoke than wheelspin makes, and it hangs around.
func _burn() -> void:
	_cloud = _make_smoke()
	_cloud.amount = 70 if Game.detail() == Game.LOW else 130
	_cloud.lifetime = 2.4
	_cloud.scale_amount_min = 3.0
	_cloud.scale_amount_max = 6.5
	_cloud.scale_amount_curve = Curve.new() # every puff grows
	_cloud.scale_amount_curve.add_point(Vector2(0.0, 0.2))
	_cloud.scale_amount_curve.add_point(Vector2(0.5, 0.8))
	_cloud.scale_amount_curve.add_point(Vector2(1.0, 1.0))
	_cloud.color_ramp.add_point(0.55, Color(1, 1, 1, 0.75))
	_cloud.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX # from both wheels, not from the middle of the car
	_cloud.emission_box_extents = Vector3(0.15, 0.05, 0.95)
	_cloud.direction = Vector3(-1, 0.35, 0.2)
	_cloud.spread = 40.0
	_cloud.initial_velocity_max = 2.8
	_cloud.gravity = Vector3(-0.4, 0.7, 0)
	_cloud.color = Color(_smoke[0].color, 0.8) if _dusty else Color(0.9, 0.9, 0.94, 0.8)
	get_parent().add_child(_cloud)

## A lick of flame from the exhaust. A diesel spits soot. size: 0 to 1, what the engine has to burn.
func pop(size: float) -> void:
	if not _pop:
		_pop = _make_smoke()
		_pop.one_shot = true
		_pop.explosiveness = 0.8
		_pop.amount = 16
		_pop.local_coords = true # it stays at the pipe, however fast the car is
		_pop.direction = Vector3(0, 0.08, -1)
		_pop.spread = 9.0
		_pop.gravity = Vector3.ZERO
		_pop.lifetime = 0.26
		_pop.color = Color(0.05, 0.05, 0.06, 0.95) if sim.spec.diesel else Color.WHITE
		if not sim.spec.diesel:
			_pop.color_ramp.set_color(0, Color(1.0, 0.95, 0.7))
			_pop.color_ramp.add_point(0.35, Color(1.0, 0.6, 0.15, 0.95))
			_pop.color_ramp.set_color(2, Color(0.9, 0.2, 0.05, 0.0))
		_chassis.find_child("mount_exhaust", true, false).add_child(_pop)
	_pop.initial_velocity_min = lerpf(1.0, 2.5, size)
	_pop.initial_velocity_max = lerpf(2.5, 7.0, size)
	_pop.scale_amount_min = lerpf(0.25, 0.5, size)
	_pop.scale_amount_max = lerpf(0.5, 1.1, size)
	_pop.restart()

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
	var ahead := Engine.get_physics_interpolation_fraction() / Engine.physics_ticks_per_second * Engine.time_scale
	position.x = sim.x + sim.v * ahead - _nose - back

	# No idle shake: anything smaller than a pixel only makes the edges flicker
	_chassis.rotation.x = lerpf(_chassis.rotation.x, -sim.accel * 0.008, minf(dt * 9.0, 1.0))
	var driven := sim.wheel_speed() * dt
	var rolling := (sim.v * dt + _was_back - back) / sim.spec.wheel_radius
	if sim.gear == 0 and not sim.burning():
		driven = rolling
	_was_back = back
	var drive := sim.spec.drive
	for i in 4:
		var powered := drive == CarSpec.Drive.ALL or (i < 2) == (drive == CarSpec.Drive.FRONT)
		_wheels[i].rotate_x(driven if powered else rolling)

	var spinning := sim.burning() or sim.spinning()
	if sim.line_lock and not _cloud:
		_burn()
	if _cloud:
		_cloud.global_position = Vector3(_wheels[0 if drive == CarSpec.Drive.FRONT else 2].global_position.x, 0.25, position.z)
		_cloud.emitting = sim.burning()
	for i in 2:
		if not _smoke[i].is_inside_tree():
			get_parent().add_child(_smoke[i])
		var wheel := _wheels[i if drive != CarSpec.Drive.REAR else i + 2]
		_smoke[i].global_position = Vector3(wheel.global_position.x, 0.12, wheel.global_position.z)
		_smoke[i].emitting = spinning or _time < 0.15 # a puff at the line. It makes the phone prepare the smoke now and not in the middle of the launch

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
	var target := (0.25 if sim.burning() else clampf(sim.slip * 0.5, 0.0, 0.35)) * gain if spinning else 0.0
	_squeal.volume_db = linear_to_db(maxf(lerpf(db_to_linear(_squeal.volume_db), target, minf(dt * 14.0, 1.0)), 0.0001))
