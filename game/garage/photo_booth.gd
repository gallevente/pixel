class_name PhotoBooth extends Node
## Takes photos of parts, cars and people with a camera of its own. Things to buy are as sharp as the screen, faces keep their big dots.

const PARTS := preload("res://models/parts.glb")
const WHEELS := preload("res://models/wheels.glb")
const PEOPLE := preload("res://models/people.glb")
const BACKDROPS := {"lawn": "5c7a48", "stock": "8fa3b0", "carpet": "7a5c68", "bench": "a07c54", "dark": "1c1c24"}
## Which way round each part looks best, in degrees
const TURN := {"tire": -60, "rim": -66, "kit": -38, "pile_spare": 0, "clutch": -58, "exhaust": 125, "shaft": 18, "gearbox": 28, "intake": 22, "gearset": -55, "ecu": 20, "oil": 25, "belt": 12, "coilover": 0, "pile_seats": 200, "pile_carpet": 30, "engine_3": 24, "engine_5": 24, "engine_v8": 24, "engine_4": 24, "engine_4t": 24, "engine_6": 24, "engine_v6": 24, "turbo": 40, "horn": 25}

const SMALL := Vector2(128, 96) ## in lists
const BIG := Vector2(288, 216) ## on the page of one thing
const FACE := Vector2i(96, 72) ## dots
const ALBUM := 150 ## photos that are kept. ponytail: then all of them go and are taken again, throw out the oldest if that is ever seen

var _booth := SubViewport.new()
var _stage := Node3D.new()
var _lens := Camera3D.new()
var _flash := DirectionalLight3D.new()
var _backdrop := StandardMaterial3D.new()
var _sky := Environment.new() ## same color as the backdrop, so photos have no horizon
static var _film := {} ## finished photos, kept between screens
var _queue: Array = []
var _developing := false
var _parts: Node ## models to photograph, loaded when needed

func _ready() -> void:
	_booth.msaa_3d = Viewport.MSAA_4X
	_booth.own_world_3d = true
	_booth.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_booth)
	_booth.add_child(_stage)
	_booth.add_child(_lens)
	_booth.add_child(_flash)
	_lens.fov = 30.0
	_flash.rotation_degrees = Vector3(-50, 30, 0)
	var env := _sky
	env.background_mode = Environment.BG_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color.WHITE
	env.ambient_light_energy = 0.5
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	_booth.add_child(world_env)
	_backdrop.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var floor_mesh := PlaneMesh.new()
	floor_mesh.size = Vector2(30, 30)
	floor_mesh.material = _backdrop
	var ground := MeshInstance3D.new()
	ground.mesh = floor_mesh
	ground.name = "ground"
	_booth.add_child(ground)

# --- Photos -----------------------------------------------------------------

## A picture frame that fills itself in once the photo is taken.
func photo(what: Dictionary, style: String, size: Vector2) -> TextureRect:
	var frame := TextureRect.new()
	frame.custom_minimum_size = size
	frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	var face: bool = what.photo.begins_with("face:")
	frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST if face else CanvasItem.TEXTURE_FILTER_LINEAR
	var dots := FACE if face else Vector2i((size * clampf(get_tree().root.get_final_transform().get_scale().x, 1.0, 2.5)).ceil()) # one dot of the screen is one dot
	frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	frame.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var key := "%s %s %s %s %s %d %d" % [dots, what.photo, what.get("line", ""), what.get("uid", 0), style, what.condition, what.get("car", {}).hash()] # uids start again in a new game
	if _film.has(key):
		frame.texture = _film[key]
	else:
		_queue.append([frame, what, style, key, dots])
		_develop()
	return frame

func _develop() -> void:
	if _developing:
		return
	_developing = true
	if not _parts:
		_parts = PARTS.instantiate()
	while _queue and is_inside_tree():
		var shot: Array = _queue.pop_front()
		var what: Dictionary = shot[1]
		var style: String = shot[2]
		if not _film.has(shot[3]):
			_booth.size = shot[4]
			for c in _stage.get_children():
				c.hide()
				c.queue_free()
			if what.has("car"):
				await _shoot_car(what.car, style, shot[3])
				if is_instance_valid(shot[0]):
					shot[0].texture = _film.get(shot[3])
				continue
			if what.photo.begins_with("face:"):
				await _shoot_face(what.photo.get_slice(":", 1), shot[3])
				if is_instance_valid(shot[0]):
					shot[0].texture = _film.get(shot[3])
				continue
			var model := _model_for(what.photo, _parts, what.get("line", ""))
			_stage.add_child(model)
			for mesh: MeshInstance3D in [model] + model.find_children("*", "MeshInstance3D", true, false) if model is MeshInstance3D else model.find_children("*", "MeshInstance3D", true, false):
				_dress(mesh, 1.0 if style == "stock" else clampf(what.condition / 100.0 - (0.25 if what.get("fault", "") else 0.0), 0.0, 1.0), int(what.get("uid", 0)))
			model.rotation_degrees = Vector3(0, TURN.get(what.photo.get_slice(":", 0), 0) + (180 if what.photo.ends_with("rbumper") or what.photo.ends_with("diffuser") else 0) + int(what.get("uid", 0)) * 37 % 30 - 15, 0)
			_booth.get_node("ground").position.y = _bounds(model).position.y - 0.01
			_backdrop.albedo_color = Color(BACKDROPS[style])
			_sky.background_color = Color(BACKDROPS[style])
			_flash.light_energy = 0.25 if style == "dark" else 0.9
			_frame(model, Vector3(0, 1.2, 2.9))
			await _snap(shot[3])
		if is_instance_valid(shot[0]):
			shot[0].texture = _film.get(shot[3])
	_developing = false

## Waits until the little camera has drawn one picture. Gives up when the screen is being left.
func _snap(key: String) -> void:
	_booth.render_target_update_mode = SubViewport.UPDATE_ONCE
	for i in 2:
		await RenderingServer.frame_post_draw
		if not is_inside_tree():
			return
	if _film.size() >= ALBUM: # whoever is on screen keeps theirs
		_film.clear()
	_film[key] = ImageTexture.create_from_image(_booth.get_texture().get_image())

## Goes as close as it can from this direction, so that the thing fills the picture.
func _frame(model: Node3D, way: Vector3) -> void:
	var middle := _bounds(model).get_center()
	_lens.look_at_from_position(middle + way, middle)
	var wide := tan(deg_to_rad(_lens.fov / 2.0)) * 0.92 # a little air round it
	var shape := float(_booth.size.y) / _booth.size.x
	var corners := []
	for mesh in _meshes(model):
		for i in 8:
			corners.append((mesh.global_transform * mesh.get_aabb().get_endpoint(i) - middle) * _lens.basis)
	var at := Vector3.ZERO # of the lens, seen from the lens
	for again in 3: # what is nearer looks bigger, so the middle of the picture takes a few tries
		at.z = corners.reduce(func(far: float, p: Vector3) -> float: return maxf(far, p.z + maxf(absf(p.x - at.x) * shape, absf(p.y - at.y)) / wide), 0.0)
		var box := Rect2()
		for i in corners.size():
			var spot: Vector2 = Vector2(corners[i].x - at.x, corners[i].y - at.y) / (at.z - corners[i].z)
			box = box.expand(spot) if i else Rect2(spot, Vector2.ZERO)
		at += Vector3(box.get_center().x, box.get_center().y, 0.0) * at.z
	_lens.position = middle + _lens.basis * at

func _exit_tree() -> void:
	_queue.clear()
	if _parts:
		_parts.queue_free()
		_parts = null

## "tire:195/55 R16", "rim:mesh:17", "kit:gulf:street_lip" or the name of something in parts.glb.
func _model_for(name: String, parts: Node, line := "") -> Node3D:
	var bits := name.split(":")
	var source := parts
	var part := name
	var stretch := Vector3.ONE
	if bits[0] == "tire":
		source = WHEELS.instantiate()
		var tire := CarView.tire_model(source, Game.size_of(bits[1]), line)
		source.free()
		return tire
	elif bits[0] == "rim":
		source = WHEELS.instantiate()
		part = "rim_" + {"steel": "steel_black"}.get(bits[1], bits[1])
		stretch = Vector3(0.2, bits[2].to_int() * 0.0127, bits[2].to_int() * 0.0127)
	elif bits[0] == "kit":
		source = load("res://models/%s_kit.glb" % bits[1]).instantiate()
		part = bits[2]
	var found: Node3D = source.find_child(part, true, false).duplicate()
	if source != parts:
		source.free()
	if stretch == Vector3.ONE:
		return found
	found.scale = stretch
	var holder := Node3D.new() # keeps the stretch apart from the turning
	holder.add_child(found)
	return holder

func _meshes(model: Node3D) -> Array:
	return (([model] if model is MeshInstance3D else []) + model.find_children("*", "MeshInstance3D", true, false)).filter(func(m: MeshInstance3D) -> bool: return m.is_visible_in_tree())

func _bounds(model: Node3D) -> AABB:
	var box := AABB()
	for mesh: MeshInstance3D in _meshes(model):
		var b := mesh.global_transform * mesh.get_aabb()
		box = b if box.size == Vector3.ZERO else box.merge(b)
	return box

## A portrait against a backdrop in the color of their shirt.
func _shoot_face(who: String, key: String) -> void:
	var people := PEOPLE.instantiate()
	var person: Node3D = people.find_child(who, true, false).duplicate()
	people.free()
	_stage.add_child(person)
	person.rotation_degrees.y = 14.0
	var back := Color(Game.district.people[who].top).lerp(Color("8fa3b0"), 0.55).darkened(0.25)
	_booth.get_node("ground").position.y = -5.0
	_backdrop.albedo_color = back
	_sky.background_color = back
	_flash.light_energy = 0.9
	_lens.position = Vector3(0, 0.12, 0.98)
	_lens.look_at(Vector3(0, 0.075, 0))
	await _snap(key)

func _shoot_car(car: Dictionary, style: String, key: String) -> void:
	var view := CarView.new(car.model, Game.colors(car.color), 0.0, car)
	_stage.add_child(view)
	view.rotation_degrees.y = 142.0 if car.get("behind", false) else -38.0 # front and the side with the story
	_booth.get_node("ground").position.y = 0.0
	_backdrop.albedo_color = Color(BACKDROPS[style])
	_sky.background_color = Color(BACKDROPS[style])
	_flash.light_energy = 0.3 if style == "dark" else 1.0
	_frame(view, Vector3(0, 1.48, 6.9))
	await _snap(key)

## Worn parts look worn, unless the seller used a picture from the catalogue.
func _dress(model: MeshInstance3D, quality: float, seed_value: int) -> void:
	for i in model.mesh.get_surface_count():
		var m: StandardMaterial3D = model.mesh.surface_get_material(i)
		var worn := ShaderMaterial.new()
		worn.shader = preload("res://race/paint.gdshader")
		worn.set_shader_parameter("color", m.albedo_color)
		worn.set_shader_parameter("quality", quality)
		worn.set_shader_parameter("seed", float(seed_value % 50))
		model.set_surface_override_material(i, worn)
