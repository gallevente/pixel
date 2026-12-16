class_name PixelView extends Node
## A 3D world drawn at about 360 lines and scaled up with hard pixels.
## Add 3D things to `world`.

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

var world := Node3D.new()
var camera := Camera3D.new()
var env := Environment.new()
var sun := DirectionalLight3D.new()
var _view := SubViewport.new()
var _screen := TextureRect.new()
var _sky := ProceduralSkyMaterial.new()
var _hum := AudioStreamPlayer.new()
var _rain: CPUParticles3D

func _ready() -> void:
	_screen.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_screen.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen.material = ShaderMaterial.new()
	_screen.material.shader = preload("res://race/pixel.gdshader")
	_view.msaa_3d = Viewport.MSAA_4X # thin lines and edges fade from pixel to pixel instead of flickering
	add_child(_view)
	add_child(_screen)
	_screen.texture = _view.get_texture()
	_view.add_child(world)

	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = _sky
	env.fog_sky_affect = 0.0
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	_sky.sun_angle_max = 0.0
	var noise := FastNoiseLite.new()
	noise.frequency = 0.012
	noise.fractal_octaves = 3
	var clouds := NoiseTexture2D.new()
	clouds.width = 512
	clouds.height = 256
	clouds.seamless = true
	clouds.noise = noise
	clouds.color_ramp = Gradient.new()
	clouds.color_ramp.offsets = PackedFloat32Array([0.45, 0.62])
	clouds.color_ramp.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 1)])
	_sky.sky_cover = clouds
	add_child(_hum)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.fog_enabled = true
	env.glow_enabled = true # lamps, neon and headlights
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
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 60.0
	world.add_child(sun)
	camera.fov = 32.0
	world.add_child(camera)
	camera.make_current()
	get_tree().root.size_changed.connect(_fit)
	_fit()

## Lays the textures on everything below this node. Materials are shared, so each one is done once.
static func dress(root: Node) -> void:
	for part: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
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

## Turns the ground below this node into wet ground that mirrors its surroundings, or dry again. Call it after mood().
func wet(root: Node, on := true) -> void:
	for part: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		for i in part.mesh.get_surface_count():
			var dry := part.mesh.surface_get_material(i) as StandardMaterial3D
			if not dry or not ["asphalt*", "slab*", "sidewalk", "cobble*", "gravel*"].any(func(pattern: String) -> bool: return dry.resource_name.match(pattern)):
				continue
			if not on:
				part.set_surface_override_material(i, null)
				continue
			var m := ShaderMaterial.new()
			m.shader = preload("res://race/wet.gdshader")
			m.set_shader_parameter("color", dry.albedo_color.darkened(0.35))
			m.set_shader_parameter("grain", dry.albedo_texture)
			m.set_shader_parameter("grain_size", 1.0 / dry.uv1_scale.x)
			m.set_shader_parameter("sky", _sky.sky_horizon_color)
			part.set_surface_override_material(i, m)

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

func _process(_dt: float) -> void:
	if _rain:
		_rain.position = camera.position - camera.basis.z * 11.0 + Vector3(0, 3.0, 0)
		_rain.rotation.y = camera.rotation.y # keeps drops away from the lens

## Every pixel of the picture becomes a block of exactly 2 by 2, 3 by 3 or more. Uneven blocks shimmer when things move.
func _fit() -> void:
	var win := get_tree().root.size
	var block := maxi(roundi(win.y / float(LINES)), 1)
	_view.size = Vector2i(ceili(win.x / float(block)), ceili(win.y / float(block)))
	_screen.size = Vector2(_view.size * block) / get_tree().root.get_final_transform().get_scale()