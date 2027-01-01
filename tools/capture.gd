extends SceneTree
## Takes the store pictures and films the trailer, in the real game with the real sounds. Run it again after the game changes.
## APPDATA has to point at an empty folder, so that it never comes near the real save. tools/capture.py does that.
## Pictures: godot --path game --resolution 1920x1080 --script <this> -- shots <folder>
## Trailer:  godot --path game --write-movie <file.avi> --fixed-fps 60 --script <this> -- trailer <part, 1 to 3>

var game
var out := ""
var react := 0.12
var _cover := CanvasLayer.new()
var _black := ColorRect.new()
var _words := Label.new()

func _initialize() -> void:
	game = root.get_node("Game")
	game.can_save = false
	game.at_title = false
	game.rng.seed = 7
	seed(7)
	physics_frame.connect(_drive)
	_cover.layer = 50
	root.add_child.call_deferred(_cover)
	for c: Control in [_black, _words]:
		_cover.add_child(c)
		c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_black.color = Color("08080c")
	_words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_words.add_theme_font_size_override("font_size", 60)
	_words.add_theme_color_override("font_color", Color("e8e2d0"))
	_words.add_theme_constant_override("line_spacing", 14)
	var args := OS.get_cmdline_user_args()
	if args[0] == "shots":
		out = args[1].replace("\\", "/")
		_cover.hide()
		if out.ends_with("google"):
			_google()
		else:
			_shots()
	else:
		_trailer(int(args[1]))

# --- Setting a scene --------------------------------------------------------

func wait(seconds: float) -> void:
	await create_timer(seconds).timeout

func index_of(id: String) -> int:
	return game.info.rivals.find_custom(func(r: Dictionary) -> bool: return r.id == id)

## A game that is as far as this racer, with the car of `like` in another colour.
func begin(who: String, like: String, color: String, place := "warehouse", weather := "dry") -> void:
	paused = false
	game.new_game()
	var first: Dictionary = game.data.ads.filter(func(a: Dictionary) -> bool: return a.item.car.model == "corsetta")[0].item.car
	game.skip_choice()
	var car: Dictionary = first if like == "first" else game._car_of(game.info.rivals[index_of(like)])
	for k in game.CAR_KEYS:
		game.data[k] = car[k]
	if color:
		game.data.color = color
	game.data.merge({progress = index_of(who), place = place, races = 99, day = 30, hour = 20.0, cash = 2480, weather = [weather, "dry"], turns = [[], []], minute = 0.0, ads = []}, true)
	game.rival = index_of(who)
	for skill in game.data.skills:
		game.data.skills[skill].level = 5
	react = 0.12
	for r in game.info.rivals:
		game.data.heard.append_array(["beaten " + r.id, "lost to " + r.id, "before " + r.id])
	for k in game.district.story:
		game.data.heard.append("story " + k)

## On the start line, or already `skip` seconds into the race. `lights` = seconds until green.
func race(lights := 1.3, skip := 0.0, hud := true) -> Node:
	change_scene_to_file("res://race/race.tscn")
	await process_frame
	await process_frame
	var r = current_scene
	r._failure = {}
	r._stage() # no burnout, straight to the line
	for car in [r._player_view, r._rival_view]:
		car.back = 0.0
	r.clock = -lights
	r._hud.visible = hud
	if skip > 0.0:
		r.clock = -0.02
		while r.clock < skip:
			_drive()
			r._physics_process(1.0 / 120.0)
		r._low = 0.0
		r._lead = lerpf(1.2, 4.6, clampf(r.player.v / 30.0, 0.0, 1.0))
		for c in game.get_children(): # every shift and beep of those seconds would sound at once
			if c is AudioStreamPlayer:
				c.queue_free()
	await process_frame
	return r

## Thumbs of a good driver. The race does the rest, as if somebody was playing.
func _drive() -> void:
	var r = current_scene
	if not r or not "player" in r or not r.player or not r.is_node_ready():
		return
	var s: CarSim = r.player
	if r._me.has("finish"):
		r._hud.thumb = 0.0
		r._hud.nitro = false
	elif s.gear == 0:
		r._hud.thumb = inverse_lerp(s.spec.idle, s.spec.limiter, s.spec.launch_rpm)
		if r.clock >= react:
			r._shift()
	else:
		var grip := clampf(1.0 - (s.slip - 0.12) * 5.0, 0.15, 1.0)
		r._hud.thumb = move_toward(r._hud.thumb, grip, 8.0 / 120.0)
		r._hud.nitro = s.spec.nitro > 0.0 and s.gear >= 2 and grip > 0.95 and s.rpm() > s.nitro_floor() + 200.0
		var best: float = s.spec.shift_rpm(s.gear) - 30.0
		if s.rpm() >= best and s.road_rpm() > best * 0.7 and not s.shifting():
			r._shift()

func garage(yaw: float, height: float, ui := true) -> Node:
	change_scene_to_file("res://garage/garage.tscn")
	await process_frame
	await process_frame
	var g = current_scene
	while g._talk.visible: # they all have something to say when you come somewhere new
		g._talk._end()
		await process_frame
	g._yaw = yaw
	g._height = height
	g._ui.visible = ui
	await process_frame
	return g

# --- Pictures ---------------------------------------------------------------

func snap(name: String) -> void:
	await RenderingServer.frame_post_draw
	var picture := root.get_texture().get_image()
	picture.convert(Image.FORMAT_RGB8)
	picture.save_png("%s/%s.png" % [out, name])
	print(name, " ", picture.get_size())

## Until the other car is this many metres in front, or behind if it is less than zero.
func ahead(metres: float) -> void:
	var r = current_scene
	while r.state != 2 and (r.rival.x - r.player.x < metres if metres > 0.0 else r.rival.x - r.player.x > metres):
		await process_frame

func swap_engine(g: Node) -> void:
	game.data.cash = 30000
	game.data.tools = game.info.tools.keys()
	var j: Dictionary = game.job("swap")
	game.data.stash.append(game.market.build({job = "swap", engine = game.options(j)[-1].make.engine}, 90.0)) # the strongest that fits, already in the garage
	g._start(j, game.options(j)[0], false)

func _shots() -> void:
	await process_frame
	begin("kevin", "toni", "d8a030")
	await race(1.0)
	await ahead(3.0)
	await snap("01-kevin")

	begin("kasia", "linh", "c8322c")
	react = 0.3
	await race(1.0)
	await ahead(4.0)
	await snap("02-harbour")

	begin("tarek", "toni", "1e3a5a")
	game.data.hour = 9.0
	var g = await garage(34.0, 9.0)
	swap_engine(g)
	await wait(2.3)
	await snap("03-engine-swap")

	begin("diesel", "giulia", "d8d4c8")
	react = 0.2
	await race(1.0)
	await ahead(3.0)
	await snap("04-frau-diesel")

	begin("viktor", "zofia", "d8d4c8", "warehouse", "storm")
	react = 0.35
	await race(1.0)
	await ahead(3.5)
	await snap("05-rain")

	begin("brown", "noor", "2c4c80")
	react = 0.4
	await race(1.0)
	await ahead(4.2)
	await snap("06-brown")

	begin("nadia", "first", "", "driveway")
	game.data.hour = 17.5
	g = await garage(38.0, 15.0)
	await wait(0.6)
	await snap("07-driveway")
	game.market.fill()
	g._phone.go("makobook")
	g.open_tab(5)
	await wait(1.5)
	await snap("08-makobook")

	begin("brown", "noor", "2c4c80")
	g = await garage(24.0, 8.0)
	g.open_tab(4)
	await wait(1.0)
	await snap("09-the-board")
	g._talk.play(game.lines_of(game.foe(), "before"))
	await wait(3.0)
	await snap("10-brown-talks")

	begin("dino", "noor", "2c4c80")
	var r = await race(1.0, 8.0)
	while r.state != 2:
		await process_frame
	await wait(0.4)
	if is_instance_valid(r._board):
		r._board._end()
	await snap("11-time-slip")
	quit()

## What Google Play wants besides the pictures: a banner without buttons on it, and a small icon.
func _google() -> void:
	await process_frame
	var icon := Image.load_from_file("res://icon.png")
	icon.resize(512, 512, Image.INTERPOLATE_LANCZOS)
	icon.save_png(out + "/icon-512.png")
	begin("kasia", "linh", "c8322c")
	react = 0.3
	await race(1.0, 0.0, false)
	await ahead(4.0)
	_black.hide()
	_cover.show()
	_words.text = str(ProjectSettings.get_setting("application/config/name")).to_upper()
	_words.add_theme_font_size_override("font_size", 120)
	_words.add_theme_color_override("font_color", Color("f0a03c"))
	_words.add_theme_constant_override("outline_size", 24)
	_words.add_theme_color_override("font_outline_color", Color("15141c"))
	_words.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_words.offset_top = 20
	await snap("banner-1024x500")
	quit()

# --- Trailer ----------------------------------------------------------------

## Words on black. The next scene is built behind them.
func card(text: String, seconds: float, scene := Callable()) -> void:
	_cover.show()
	_black.show()
	_words.text = text
	var frames := int(seconds * 60.0)
	await process_frame
	var from := Engine.get_process_frames()
	if scene:
		await scene.call()
	while Engine.get_process_frames() < from + frames:
		await process_frame
	_cover.hide()

## A hard cut: the scene is built behind a few black frames.
func cut(scene: Callable) -> void:
	await card("", 0.1, scene)

func fade(seconds: float) -> void:
	_cover.show()
	_words.text = ""
	_black.color.a = 0.0
	for i in int(seconds * 60.0):
		_black.color.a = i / (seconds * 60.0)
		await process_frame
	_black.color.a = 1.0

## In three parts, so that they can be filmed at the same time.
func _trailer(part: int) -> void:
	await process_frame
	await process_frame
	await [_part_1, _part_2, _part_3][part - 1].call()
	quit()

func _part_1() -> void:
	# one tired car
	await card("FIFTY NAMES ON A WALL.\nYOURS ISN'T ONE OF THEM.", 2.6, func() -> void:
		begin("nadia", "first", "", "driveway")
		game.data.hour = 19.2
		await garage(62.0, 9.0, false))
	await turn(62.0, 30.0, 3.4)
	# wrench
	await card("FIX IT YOURSELF.", 1.3, func() -> void:
		begin("tarek", "toni", "1e3a5a")
		game.data.hour = 9.0
		swap_engine(await garage(52.0, 8.0, false)))
	await turn(52.0, 26.0, 3.6)
	# race
	await card("THEN PROVE IT.", 1.3, func() -> void:
		begin("kevin", "toni", "d8a030")
		await race(1.9))
	await wait(6.2)

func _part_2() -> void:
	await cut(func() -> void:
		begin("viktor", "zofia", "d8d4c8", "warehouse", "storm")
		react = 0.35
		await race(1.0, 4.2, false))
	await wait(2.6)
	await cut(func() -> void:
		begin("diesel", "giulia", "d8d4c8")
		await race(1.0, 2.2, false))
	await wait(3.2)
	# sound
	await card("81 ENGINES.\nEVERY ONE HAS ITS OWN VOICE.", 1.9, func() -> void:
		begin("kasia", "linh", "c8322c")
		react = 0.3
		await race(1.0, 1.2, false))
	await wait(2.6)
	await cut(func() -> void:
		begin("olli", "viktor", "7c2030")
		await race(1.0, 2.4, false))
	await wait(2.6)
	await cut(func() -> void:
		begin("yusuf", "noor", "2c4c80")
		await race(1.0, 2.4, false))
	await wait(2.6)

func _part_3() -> void:
	await card("IN THE HARBOUR\nTHEY RACE FOR CARS.", 2.0, func() -> void:
		begin("brown", "noor", "2c4c80")
		react = 0.3
		await race(2.4))
	await wait(7.0)
	await fade(0.5)
	paused = true
	_words.add_theme_font_size_override("font_size", 110)
	_words.text = "PROJECT PIXEL"
	await wait(1.4)
	var small := _words.duplicate()
	small.add_theme_font_size_override("font_size", 30)
	small.text = "IN DEVELOPMENT FOR ANDROID AND IPHONE"
	small.offset_top = 190
	_cover.add_child(small)
	await wait(2.4)

func turn(from: float, to: float, seconds: float) -> void:
	var g = current_scene
	var centre := func() -> void: g._view.camera.h_offset = 0.0 # there is no panel next to the car
	RenderingServer.frame_pre_draw.connect(centre)
	for i in int(seconds * 60.0):
		g._yaw = lerpf(from, to, i / (seconds * 60.0))
		await process_frame
	RenderingServer.frame_pre_draw.disconnect(centre)
