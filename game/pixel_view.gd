class_name PixelView extends Node
## A 3D world drawn at about 360 lines and scaled up with hard pixels.
## Add 3D things to `world`.

const CARS := 2 ## the layer of things that throw a shadow on MEDIUM too
const TOO_SLOW := 40.0 ## pictures a second. ponytail: a battery saver that holds the phone at 30 counts as slow too, the menu button brings HIGH back
const LINES := 360 ## the real number depends on the screen, so that every pixel gets the same size
## texture: [how many metres it covers, which materials get it]. Names ending in * match everything that starts so.
const SURFACES := {
	asphalt = [7.0, ["asphalt*", "oil_stain"]],
	concrete = [6.0, ["wall_*", "plinth", "seam", "far_wall*"]],
	paving = [5.0, ["sidewalk", "curb", "slab*", "concrete*", "step"]],
	plaster = [5.0, ["plaster*"]],
	brick = [4.0, ["brick*"]],
	roof = [4.5, ["roof*"]],
	grass = [3.4, ["grass*"]],
	wood = [2.6, ["wood*", "bark"]],
	ribs = [2.4, ["gdoor_*"]],
	leaves = [3.2, ["leaf*", "hedge*"]],
	cobbles = [5.2, ["cobble*"]],
	gravel = [5.0, ["gravel*"]],
}
const GROUND := ["asphalt*", "slab*", "sidewalk", "cobble*", "gravel*"] ## gets wet, so it keeps its own material
static var _glue := {} ## materials of glued things, shared by everything

var world := Node3D.new()
var camera := Camera3D.new()
var env := Environment.new()
var sun := DirectionalLight3D.new()
var _view := SubViewport.new()
var roof := false ## we are inside
var _ink := SubViewport.new() ## the finished picture, with few colours, still small
var _rate := Label.new()
var _frames := 0
var _late := 0 ## how many of them took too long
var _since := 0 ## when the last second of counting began
var _slow := 0 ## seconds in a row that were too slow
static var _clouds: NoiseTexture2D ## painted once, a phone needs a while for it
var _screen := TextureRect.new()
var _sky := ProceduralSkyMaterial.new()
var _hum := AudioStreamPlayer.new()
var _rain: CPUParticles3D

func _ready() -> void:
	_screen.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_screen.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var few := TextureRect.new() # the pixel look goes on before the picture is enlarged: a quarter of the work or less
	few.set_anchors_preset(Control.PRESET_FULL_RECT)
	few.material = ShaderMaterial.new()
	few.material.shader = preload("res://race/pixel.gdshader")
	few.texture = _view.get_texture()
	_ink.disable_3d = true
	_ink.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_ink)
	_ink.add_child(_view)
	_ink.add_child(few)
	add_child(_screen)
	_screen.texture = _ink.get_texture()
	_view.add_child(world)

	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = _sky
	env.fog_sky_affect = 0.0
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	_sky.sun_angle_max = 0.0
	if not _clouds:
		var noise := FastNoiseLite.new()
		noise.frequency = 0.012
		noise.fractal_octaves = 3
		_clouds = NoiseTexture2D.new()
		_clouds.width = 512
		_clouds.height = 256
		_clouds.seamless = true
		_clouds.noise = noise
		_clouds.color_ramp = Gradient.new()
		_clouds.color_ramp.offsets = PackedFloat32Array([0.45, 0.62])
		_clouds.color_ramp.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 1)])
	_sky.sky_cover = _clouds
	add_child(_hum)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.fog_enabled = true
	env.glow_intensity = 0.55
	env.glow_bloom = 0.0
	env.glow_hdr_threshold = 1.0
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.07
	env.adjustment_saturation = 1.12
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	world.add_child(world_env)
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL # nothing is far away, so one shadow map will do
	sun.directional_shadow_max_distance = 60.0
	world.add_child(sun)
	camera.fov = 32.0
	world.add_child(camera)
	camera.make_current()
	get_tree().root.size_changed.connect(_fit)
	_fit()
	_rate.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	_rate.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_rate.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_rate.add_theme_font_size_override("font_size", 20)
	_rate.add_theme_constant_override("outline_size", 8)
	_rate.add_theme_color_override("font_outline_color", Color.BLACK)
	_rate.z_index = 100
	add_child(_rate)
	add_to_group("views")
	detail()

## What this device can take. HIGH is the full picture. On MEDIUM only cars throw a shadow. LOW has painted light and shadow on
## the ground instead of real ones, and no glow. Wet ground, water and car paint follow with the next place you go to.
func detail() -> void:
	var level: int = Game.detail()
	_view.msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X][level] # thin lines and edges fade from pixel to pixel instead of flickering
	env.glow_enabled = level > Game.LOW # lamps, neon and headlights
	# the renderer for old phones shows sunlight without shadows a lot darker
	env.adjustment_brightness = 1.3 if level == Game.LOW and _old() and not roof else 1.0
	sun.visible = level > Game.LOW or not roof # without shadows it would shine through
	sun.shadow_enabled = level > Game.LOW
	sun.shadow_caster_mask = 0xFFFFFFFF if level == Game.HIGH else CARS
	for real in get_tree().get_nodes_in_group("lamps"):
		real.visible = level > Game.LOW
	for painted in get_tree().get_nodes_in_group("painted light"):
		painted.visible = level == Game.LOW
	_rate.visible = Game.testing and Game.settings.frame_rate
	RenderingServer.viewport_set_measure_render_time(_view.get_viewport_rid(), _rate.visible)

## Is this the renderer for old phones?
static func _old() -> bool:
	return RenderingServer.get_current_rendering_method() == "gl_compatibility"

## Counts pictures. AUTO goes down a step when most of them are late for three seconds in a row. A single long wait doesn't count,
## every phone has those the first time it shows something. It never goes up again by itself, or it would swing.
func _count(dt: float) -> void:
	_frames += 1
	_late += int(dt > 1.0 / TOO_SLOW)
	var now := Time.get_ticks_msec()
	if now - _since < 1000:
		return
	var rate := _frames * 1000.0 / (now - _since)
	var fresh := _since == 0 # a new place takes a moment to settle
	var slow := _late * 2 > _frames
	_since = now
	_frames = 0
	_late = 0
	if _rate.visible:
		var rid := _view.get_viewport_rid()
		_rate.text = "%d fps  %s  %d jobs  %.0f ms " % [rate, ["low", "medium", "high"][Game.detail()], RenderingServer.viewport_get_render_info(rid, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME), RenderingServer.viewport_get_measured_render_time_cpu(rid)]
	_slow = _slow + 1 if slow and not fresh and get_window().has_focus() else 0
	if _slow >= 3 and Game.settings.graphics == Game.AUTO and Game.settings.auto > Game.LOW:
		_slow = 0
		Game.set_setting("auto", Game.settings.auto - 1)

## Makes one mesh out of many surfaces: [[mesh, surface, material, where], ...]. Every material is a job of its own for
## the processor, and on a weak phone those jobs are what makes the game lag. Plain and textured materials go together.
static func weld(pieces: Array) -> ArrayMesh:
	var groups := {}
	var old := _old() # reckons with colours as they are
	for p in pieces:
		var m: Material = p[2]
		var plain := m as StandardMaterial3D
		if plain and (plain.transparency or plain.metallic_specular != 0.5 or plain.shading_mode != BaseMaterial3D.SHADING_MODE_PER_PIXEL or GROUND.any(func(pattern: String) -> bool: return plain.resource_name.match(pattern))):
			plain = null
		var key: Variant = [plain.albedo_texture, m.next_pass] if plain else m
		if m is ShaderMaterial: # the same paint on two panels
			key = [m.shader, m.next_pass] + m.shader.get_shader_uniform_list().map(func(u: Dictionary) -> Variant: return m.get_shader_parameter(u.name))
		if not groups.has(key):
			var glue := m
			if plain:
				if not _glue.has(key):
					_glue[key] = ShaderMaterial.new()
					_glue[key].shader = preload("res://prop.gdshader")
					_glue[key].next_pass = m.next_pass
					if plain.albedo_texture:
						_glue[key].set_shader_parameter("grain", plain.albedo_texture)
						_glue[key].set_shader_parameter("metres", 1.0 / plain.uv1_scale.x)
				glue = _glue[key]
			groups[key] = {tool = SurfaceTool.new(), material = glue, paint = PackedColorArray(), shine = PackedColorArray(), plain = plain != null}
		var g: Dictionary = groups[key]
		g.tool.append_from(p[0], p[1], p[3])
		if plain:
			var more := PackedColorArray()
			more.resize(p[0].surface_get_array_len(p[1]))
			more.fill(Color(plain.albedo_color if old else plain.albedo_color.srgb_to_linear(), plain.roughness))
			g.paint.append_array(more)
			var light := (plain.emission if old else plain.emission.srgb_to_linear()) * plain.emission_energy_multiplier if plain.emission_enabled else Color.BLACK
			more.fill(Color(light, plain.metallic))
			g.shine.append_array(more)
	var whole := ArrayMesh.new()
	for g: Dictionary in groups.values():
		var data: Array = g.tool.commit_to_arrays()
		var extra := 0
		if g.plain:
			data[Mesh.ARRAY_TEX_UV] = null
			data[Mesh.ARRAY_TANGENT] = null
			data[Mesh.ARRAY_CUSTOM0] = g.paint.to_byte_array().to_float32_array()
			data[Mesh.ARRAY_CUSTOM1] = g.shine.to_byte_array().to_float32_array()
			extra = Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT | Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT
		whole.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, data, [], {}, extra)
		whole.surface_set_material(whole.get_surface_count() - 1, g.material)
	return whole

## Lays the textures on everything below this node, and glues every thing into one piece. Done once per model.
static func dress(root: Node) -> void:
	for part: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		if part.mesh.has_meta("glued"):
			part.mesh = part.mesh.get_meta("glued")
			continue
		for i in part.mesh.get_surface_count():
			var m := part.mesh.surface_get_material(i) as StandardMaterial3D
			if not m or m.has_meta("dressed"):
				continue
			m.set_meta("dressed", true)
			if m.resource_name == "light_shaft":
				var dust := ShaderMaterial.new()
				dust.shader = preload("res://race/shaft.gdshader")
				part.mesh.surface_set_material(i, dust)
				part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				continue
			for surface in SURFACES:
				if SURFACES[surface][1].any(func(pattern: String) -> bool: return m.resource_name.match(pattern)):
					m.albedo_texture = load("res://textures/%s.png" % surface)
					m.albedo_color = Color(m.albedo_color.r * 1.2, m.albedo_color.g * 1.2, m.albedo_color.b * 1.2) # they darken a little
					m.uv1_triplanar = true
					m.uv1_world_triplanar = true
					m.uv1_triplanar_sharpness = 8.0
					m.uv1_scale = Vector3.ONE / SURFACES[surface][0]
		var loose := part.mesh
		part.mesh = weld(range(loose.get_surface_count()).map(func(i: int) -> Array: return [loose, i, loose.surface_get_material(i), Transform3D.IDENTITY]))
		loose.set_meta("glued", part.mesh)

## Turns the ground below this node into wet ground that mirrors its surroundings, or dry again. Call it after mood().
func wet(root: Node, on := true) -> void:
	for part: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		for i in part.mesh.get_surface_count() if part.mesh else 0: # a glued car leaves empty shells behind
			var dry := part.mesh.surface_get_material(i) as StandardMaterial3D
			if not dry or not GROUND.any(func(pattern: String) -> bool: return dry.resource_name.match(pattern)):
				continue
			if not on:
				part.set_surface_override_material(i, null)
				continue
			if Game.detail() == Game.LOW: # dark and shiny, without the mirror
				var simple: StandardMaterial3D = dry.duplicate()
				simple.albedo_color = dry.albedo_color.darkened(0.35)
				simple.roughness = 0.25
				part.set_surface_override_material(i, simple)
				continue
			var m := ShaderMaterial.new()
			m.shader = preload("res://race/wet.gdshader")
			m.set_shader_parameter("color", dry.albedo_color.darkened(0.35))
			m.set_shader_parameter("grain", dry.albedo_texture)
			m.set_shader_parameter("grain_size", 1.0 / dry.uv1_scale.x)
			m.set_shader_parameter("sky", _sky.sky_horizon_color)
			part.set_surface_override_material(i, m)

## Painted light or shadow for LOW: soft round spots, all drawn at once. Every spot is [where, colour, how wide, how long].
static func spots(all: Array, shadow := false) -> MultiMeshInstance3D:
	var soft := GradientTexture2D.new()
	soft.fill = GradientTexture2D.FILL_RADIAL
	soft.fill_from = Vector2(0.5, 0.5)
	soft.fill_to = Vector2(1.0, 0.5)
	soft.gradient = Gradient.new()
	soft.gradient.set_color(0, Color.WHITE)
	soft.gradient.set_color(1, Color(1, 1, 1, 0) if shadow else Color.BLACK)
	if shadow:
		soft.gradient.set_offset(0, 0.55)
	var look := StandardMaterial3D.new()
	look.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	look.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	look.blend_mode = BaseMaterial3D.BLEND_MODE_MIX if shadow else BaseMaterial3D.BLEND_MODE_ADD
	look.vertex_color_use_as_albedo = true
	look.vertex_color_is_srgb = true
	if not shadow and not _old():
		look.albedo_color = Color(1.8, 1.8, 1.8) # light adds up differently there
	look.disable_fog = true
	look.albedo_texture = soft
	var flat := PlaneMesh.new()
	flat.size = Vector2.ONE
	flat.material = look
	var out := MultiMeshInstance3D.new()
	out.multimesh = MultiMesh.new()
	out.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	out.multimesh.use_colors = true
	out.multimesh.mesh = flat
	out.multimesh.instance_count = all.size()
	for i in all.size():
		out.multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(all[i][2], 1.0, all[i][3])), all[i][0]))
		out.multimesh.set_instance_color(i, all[i][1])
	out.add_to_group("painted light")
	out.visible = Game.detail() == Game.LOW
	return out

## `sky` is the color near the horizon. Fog takes the same color, so far away things fade into it.
func mood(sky: Color, ambient: Color, ambient_energy: float, light: Color, light_energy: float, fog := 0.006, clouds := 0.12) -> void:
	_sky.sky_horizon_color = sky
	_sky.sky_top_color = Color.from_hsv(0.6, minf(sky.s + 0.3, 1.0), sky.v * 0.82)
	_sky.ground_horizon_color = sky
	_sky.ground_bottom_color = sky.darkened(0.8) # only seen in the paint of cars
	_sky.ground_curve = 0.25
	_sky.sky_cover_modulate = Color(light, clouds)
	env.fog_light_color = sky
	env.fog_density = fog
	env.ambient_light_color = ambient
	env.ambient_light_energy = ambient_energy
	sun.light_color = light
	sun.light_energy = light_energy

## Background noise of this place: one of the loops in game/sounds.
func hum(sound: String) -> void:
	if _hum.has_meta("sound") and _hum.get_meta("sound") == sound:
		return
	_hum.set_meta("sound", sound)
	var loop: AudioStreamWAV = load("res://sounds/%s.wav" % sound)
	loop.loop_mode = AudioStreamWAV.LOOP_FORWARD
	loop.loop_end = int(loop.get_length() * loop.mix_rate)
	_hum.stream = loop
	_hum.play()

## Rain in front of the camera, wherever it goes.
func rain(on: bool, heavy := false) -> void:
	if _rain:
		_rain.visible = on
		if _rain.amount != (900 if heavy else 420):
			_rain.amount = 900 if heavy else 420
	if _rain or not on:
		return
	_rain = CPUParticles3D.new()
	var drop := QuadMesh.new()
	drop.size = Vector2(0.018, 0.42)
	var look := StandardMaterial3D.new()
	look.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	look.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	look.albedo_color = Color(0.75, 0.82, 0.95, 0.45)
	drop.material = look
	_rain.mesh = drop
	_rain.amount = 900 if heavy else 420
	_rain.lifetime = 0.55
	_rain.preprocess = 1.0
	_rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_rain.emission_box_extents = Vector3(13, 3.5, 5)
	_rain.direction = Vector3(-0.12, -1, 0)
	_rain.spread = 2.0
	_rain.gravity = Vector3.ZERO
	_rain.initial_velocity_min = 13.0
	_rain.initial_velocity_max = 17.0
	world.add_child(_rain)

func _process(dt: float) -> void:
	_count(dt)
	if _rain:
		_rain.position = camera.position - camera.basis.z * 11.0 + Vector3(0, 3.0, 0)
		_rain.rotation.y = camera.rotation.y # keeps drops away from the lens

## Every pixel of the picture becomes a block of exactly 2 by 2, 3 by 3 or more. Uneven blocks shimmer when things move.
## What lies under a point of the screen: [where the camera looks from, in which direction].
func ray(at: Vector2) -> Array:
	at *= Vector2(_view.size) / _screen.size
	return [camera.project_ray_origin(at), camera.project_ray_normal(at)]

func _fit() -> void:
	var win := get_tree().root.size
	var block := maxi(roundi(win.y / float(LINES)), 1)
	_view.size = Vector2i(ceili(win.x / float(block)), ceili(win.y / float(block)))
	_ink.size = _view.size
	_screen.size = Vector2(_view.size * block) / get_tree().root.get_final_transform().get_scale()