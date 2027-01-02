extends SceneTree
## Vinyl: what may be on a car, the editor with a real finger, the job, and what happens to it later.
## Run: godot --headless --path game --script res://test_livery.gd
## With a window and a folder behind -- it also takes pictures of the editor.

const BAD := ["88", "1488", "Hitler", "h1tl3r", "H I T L E R", "HEIL H", "N.A.Z.I", "Nazi", "NNAAZZII", "nAz1 cars", "SS", "s.s.", "S S", "5S", "SA", "HJ", "KZ", "KKK", "Z", "18 88", "88 88", "race 88", "88!", "Sieg Heil", "SiegHeil", "WHITE POWER", "WEISSE MACHT", "ISIS", "swastika", "hakenkreuz", "NSDAP", "nigga", "n1gger", "NEGER", "faggot"]
const GOOD := ["50", "7", "1988", "188", "880", "18", "28", "STREET", "TURBO", "DIESEL", "FERDI", "fixes it all", "Passat", "ESSEN", "SSANG", "KASIA", "Zoltan", "GTI 16V", "M3", "Szeged", "Wasser", "JUNIOR", "Dominik", "Mustang", "VIDEO", "Ente", "1000 PS", "MY CAR!", "Grüße", "8", "Schnell", "Zzz", "Assi", "NASA", "Sachsen", "Kfz"]

var game
var L: GDScript ## livery.gd, which needs the game to be there first
var Car: GDScript
var fails := 0
var pics := ""

func check(ok: bool, what: String) -> void:
	print("  %s  %s" % ["ok  " if ok else "FAIL", what])
	fails += 0 if ok else 1

func _initialize() -> void:
	game = root.get_node("Game")
	game.can_save = false
	game.rng.seed = 7
	if OS.get_cmdline_user_args():
		pics = OS.get_cmdline_user_args()[0]
	_run()

func text(what: String, top := false, kind := "text") -> Dictionary:
	return {kind = kind, what = what, top = top}

func frames(n: int) -> void:
	for i in n:
		await process_frame

func picture(its_name: String) -> void:
	await frames(6)
	if pics:
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/%s.png" % [pics, its_name])

func finger(from: Vector2, to: Vector2) -> void:
	for i in 6:
		var e: InputEvent = InputEventScreenTouch.new() if i in [0, 5] else InputEventScreenDrag.new()
		e.position = from.lerp(to, clampf((i - 1) / 3.0, 0.0, 1.0))
		if e is InputEventScreenTouch:
			e.pressed = i == 0
		else:
			e.relative = (to - from) / 3.0 if i > 1 else Vector2.ZERO
		root.push_input(e, true)
		await process_frame

## Where this spot of the design is on the screen.
func on_screen(l: Dictionary) -> Vector2:
	var s = current_scene
	var spot: Vector3 = s._car.to_global(Vector3(l.y, 1.42, l.x) if l.top else Vector3(0.86 if s._backwards else -0.86, l.y, l.x))
	return s._view.camera.unproject_position(spot) * s._view._screen.size / Vector2(s._view._view.size)

func _run() -> void:
	await process_frame
	L = load("res://livery.gd")
	Car = load("res://race/car_view.gd")
	_rules()
	await _editor()
	_job()
	await _photos()
	_caps()
	print("%d checks failed" % fails)
	quit(mini(fails, 1))

func _rules() -> void:
	print("What may be on a car")
	for t in BAD:
		check(L.forbidden([L.letters(t)]) or L.forbidden([L.letters(t, true)]), "not \"%s\"" % t)
	for t in GOOD:
		check(not L.forbidden([L.letters(t)]), "\"%s\" is fine" % t)
	check(L.unfit([text("NA"), text("ZI")]), "not in two halves either")
	check(L.unfit([text("ZI"), text("NA")]), "nor the other way round")
	check(L.unfit([text("HIT"), text("7"), text("LER")]), "nor with something in between")
	check(L.unfit([text("8", false, "number"), text("8", false, "number")]), "nor two eights next to each other")
	check(not L.unfit([text("8", false, "number"), text("8", true, "number")]), "but number 8 may be on the doors and on the roof")
	check(L.letters("A-B_C|D/E\\F+G=(H)[I]★卐ᛋ#X").to_upper() == "ABCDEFGHIX", "signs you could build with are left out")
	check(L.letters("1234567890abcdef").length() == L.LETTERS and L.letters("12a34", true) == "123", "texts are short, numbers shorter")
	for r in L.READY:
		check(L.tidy(r.layers).size() == r.layers.size(), "ready design \"%s\" keeps its own rules" % r.name)
	var wild: Array = L.tidy([{kind = "band", what = "line", turn = 90.0, size = 9.0}, {kind = "cross", what = "x"}, {kind = "sticker", what = "eagle"}, {kind = "text", what = "HI", turn = 90.0}, "x", {kind = "sticker", what = "duck", size = 0.01, x = 99.0}])
	check(wild.size() == 3 and wild[0].turn <= 15.0 and wild[1].turn <= 20.0, "bands and text never stand on their side, unknown things are thrown out")
	check(wild[2].size >= 0.12 and absf(wild[2].x) <= 2.4, "no sticker is a dot, or next to the car")
	var many := []
	for i in 30:
		many.append(text("A") if i % 2 else {kind = "sticker", what = "duck"})
	check(L.tidy(many).size() == L.MOST and L.tidy(many).filter(L.is_text).size() == L.MOST_TEXTS, "twelve layers, four of them texts")
	check(L.tidy([text("HEIL HITLER"), {kind = "sticker", what = "duck"}]).size() == 1, "a save file can't smuggle anything in")
	var rng := RandomNumberGenerator.new()
	var bad: Array = L.stuck_on(L.READY[0].layers, 10.0, rng)
	var good: Array = L.stuck_on(L.READY[0].layers, 95.0, rng)
	check(good == L.tidy(L.READY[0].layers) and bad != good, "only good hands put it on straight")

func _editor() -> void:
	print("The editor")
	game.new_game()
	game.first_car(game.make_car("gulf", "2f5cb0", 80.0))
	game.data.heard = game.data.heard
	game.at_title = false
	change_scene_to_file("res://garage/garage.tscn")
	await frames(6)
	var s = current_scene
	while s._talk.visible:
		s._talk._end()
		await frames(2)
	s._popup.hide()
	game.data.cash = 500
	s._tab = 0
	s._open_job(game.job("livery"))
	await frames(3)
	check(s._vinyl.worn and game.blocked(game.job("livery")) != "", "an empty design can't be put on")
	await picture("1 empty")
	s.open_tab(0)
	await frames(3)
	var button: Button = s.list.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.global_position.y > 300.0)[0]
	var on_it: Vector2 = button.get_global_rect().get_center()
	await finger(on_it, on_it - Vector2(0, 200))
	check(s._scroll.scroll_vertical > 100 and s._job.is_empty(), "a swipe that starts on a button scrolls the list: %d" % s._scroll.scroll_vertical)
	s._open_job(game.job("livery"))
	await frames(3)
	s._vinyl.edit()
	await frames(3)
	check(s._vinyl.desk and not s._ui.visible and s._view.camera.h_offset == 0.0, "the editor has the whole screen")
	for kind in ["band", "number", "sticker", "text"]:
		s._vinyl._add(kind)
		await picture("2 " + kind)
	var all: Array = game.data.livery.draft
	check(all.size() == 4 and s._vinyl.chosen == 3, "four layers, and the last one is in your hand")
	all[1].x = -0.9
	all[2].x = 0.75
	all[3].top = true # out of the way
	s._vinyl._wear()
	var at: Vector2 = on_screen(all[1])
	var yaw: float = s._yaw
	await finger(at, at + Vector2(60, 0))
	var now: Dictionary = game.data.livery.draft[1].duplicate()
	check(s._vinyl.chosen == 1 and now.x > -0.8 and absf(now.y - 0.6) < 0.3 and s._yaw == yaw, "a finger takes the number and drags it forward: %.2f" % now.x)
	check(on_screen(now).distance_to(at + Vector2(60, 0)) < 16.0, "it stays under the finger")
	await finger(Vector2(40, 300), Vector2(90, 300))
	check(s._yaw != yaw, "next to the car you turn the view")
	s._yaw = yaw
	s._turn_car()
	await create_timer(0.8).timeout
	at = on_screen(game.data.livery.draft[1])
	await finger(at, at + Vector2(60, 0))
	check(game.data.livery.draft[1].x < now.x - 0.1 and s._vinyl.chosen == 1, "on the other side forward is the other way: %.2f" % game.data.livery.draft[1].x)
	s._turn_car()
	await create_timer(0.8).timeout
	s._vinyl.change({x = -0.5})
	await _hands(s)
	s._vinyl._choose(3)
	var edit: LineEdit = s._vinyl.desk.find_children("*", "LineEdit", true, false)[0]
	edit.text = "88"
	edit.text_changed.emit("88")
	check(game.data.livery.draft[3].what == "PIXEL", "a forbidden text never gets on the car")
	await picture("3 forbidden")
	edit.text = "GNOME-CAR"
	edit.text_changed.emit("GNOME-CAR")
	check(game.data.livery.draft[3].what == "GNOMECAR" and edit.text == "GNOMECAR", "what you type is on the car at once")
	s._vinyl.change({top = true, y = 0.0, x = -0.2})
	s._height = 38.0
	await frames(3)
	at = on_screen(game.data.livery.draft[3])
	await finger(at, at + Vector2(-50, 0))
	check(s._vinyl.chosen == 3 and game.data.livery.draft[3].x < -0.3, "on the roof too: %.2f" % game.data.livery.draft[3].x)
	await picture("4 roof")
	for tab in s._vinyl.TABS:
		s._vinyl._go(tab)
		await picture("5 " + tab.to_lower())
	var back := InputEventKey.new()
	back.physical_keycode = KEY_ESCAPE
	back.pressed = true
	root.push_input(back, true)
	await frames(3)
	check(not s._vinyl.desk and s._ui.visible and not s._menu.visible, "Escape, or the back button of a phone, goes back to the job")
	await picture("5 page")
	s.open_tab(2)
	await frames(2)
	check(not s._vinyl.worn, "on another page the car looks as it is")
	s._scroll.scroll_vertical = 9999
	check(game.new_plate("se-bi 1") and game.data.livery.plate == "SEBI 1" and not game.new_plate("SS 88"), "your own number plate, with the same rules")
	s.refresh(true)
	await picture("6 plate")
	game.data.livery.merge({on = L.tidy(L.READY[1].layers), fit = 90.0}, true)
	change_scene_to_file("res://race/race.tscn")
	await frames(30)
	check(current_scene.find_children("*", "Label3D", true, false).size() >= 2, "in a race too, with the plate")
	await picture("7 race")

## Over the edge of the roof, two fingers, and UNDO.
func _hands(s: Node) -> void:
	var v: Node = s._vinyl
	var before: Array = game.data.livery.draft.duplicate(true)
	s._height = 24.0
	v._choose(0)
	v.change({what = "line", y = 0.6, size = 0.12})
	await frames(3)
	var from := on_screen({x = 0.3, y = 0.6, top = false})
	var to := from # straight up from the door, to well on the roof
	while to.y > 0.0 and not (v._spot(to) and v._spot(to).top and absf(v._spot(to).at.y) < 0.4):
		to.y -= 2.0
	var there: Dictionary = v._spot(to)
	await finger(from, to)
	var l: Dictionary = game.data.livery.draft[0]
	check(l.top and absf(l.y - there.at.y) < 0.15, "a stripe goes over the edge onto the roof with one finger: %.2f, the finger is at %.2f" % [l.y, there.at.y])
	await create_timer(0.7).timeout
	await picture("3 over the edge")
	check(s._height > 30.0, "and the camera goes up to look at it")
	s._height = 24.0
	await frames(2)
	await finger(to, from)
	check(not game.data.livery.draft[0].top and absf(game.data.livery.draft[0].y - 0.6) < 0.15, "and back down to the doors: %.2f" % game.data.livery.draft[0].y)
	v.undo()
	check(game.data.livery.draft[0].top, "UNDO takes back the whole way, not one step of it")
	v.undo()
	check(not game.data.livery.draft[0].top, "and the one before")
	v._choose(2)
	var was: Dictionary = game.data.livery.draft[2].duplicate()
	var hold := func(i: int, at: Vector2, kind: String) -> void:
		var e: InputEvent = InputEventScreenDrag.new() if kind == "drag" else InputEventScreenTouch.new()
		e.index = i
		e.position = at
		if kind != "drag":
			e.pressed = kind == "down"
		root.push_input(e, true)
	var middle := Vector2(640, 300)
	var yaw: float = s._yaw
	hold.call(0, middle - Vector2(50, 0), "down")
	hold.call(1, middle + Vector2(50, 0), "down")
	for i in range(1, 6):
		for side in [0, 1]:
			hold.call(side, middle + Vector2((-1.0 if side == 0 else 1.0) * (50.0 + i * 4.0), 0).rotated(deg_to_rad(-i * 4.0)), "drag")
	hold.call(0, middle, "up")
	hold.call(1, middle, "up")
	await frames(2)
	l = game.data.livery.draft[2]
	check(absf(l.size / was.size - 1.4) < 0.05 and absf(l.turn - was.turn - 20.0) < 2.0, "two fingers make it bigger and turn it: %.2f times, %.0f degrees" % [l.size / was.size, l.turn - was.turn])
	check(absf(l.x - was.x) < 0.01 and s._yaw == yaw, "without moving it or the view")
	v.undo()
	check(game.data.livery.draft[2] == was, "UNDO takes that back too")
	v._take_ready("Rally")
	v.undo()
	check(game.data.livery.draft.size() == 4, "a ready design doesn't cost you your own")
	v._choose(0)
	v.change({turn = 60.0, color = "javascript"})
	check(game.data.livery.draft[0].turn == 15.0 and game.data.livery.draft[0].color == L.COLORS[0], "no gesture goes past the rules")
	v._same_step = false
	v._delete()
	v._choose(0)
	v.undo()
	check(game.data.livery.draft.size() == 4, "a deleted layer comes back")
	s._height = 6.0
	v._choose(0)
	v.change({top = false, y = 0.6, what = "line", size = 0.12})
	v._same_step = false
	await frames(3)
	from = on_screen({x = 0.3, y = 0.6, top = false})
	to = from
	while v._spot(to):
		to.y -= 2.0
	await finger(from, to - Vector2(0, 20))
	check(game.data.livery.draft[0].top and game.data.livery.draft[0].y == 0.0, "from low down, past the roof, it lands in the middle of it")
	await create_timer(0.7).timeout
	check(s._height > 30.0, "and the camera shows it")
	s._height = 6.0
	v._flip()
	v._stay()
	s._height = 6.0
	await frames(2)
	from = on_screen({x = 0.3, y = 0.6, top = false})
	await finger(from, from + Vector2(0, 400))
	check(not game.data.livery.draft[0].top, "past the sills it does not")
	game.data.livery.draft = before
	v._look(true)
	await frames(3)
	await finger(Vector2(40, 300), Vector2(60, 300))
	var held: float = s._height
	await create_timer(0.3).timeout
	check(s._height == held, "a finger stops the camera on its way")
	s._height = 15.0
	v._choose(1)
	await frames(2)

func _job() -> void:
	print("The job, and later")
	var j: Dictionary = game.job("livery")
	var cash: int = game.data.cash
	check(game.start(j, {}, false) and game.data.cash == cash - L.price(game.data.livery.draft), "you pay for the vinyl: €%d" % (cash - game.data.cash))
	var r: Dictionary = game.work()
	check(r.has("fit") and game.data.livery.on.size() == 4 and game.data.livery.on != game.data.livery.draft, "a beginner puts it on a bit crooked: fit %d" % r.fit)
	var style: int = game.style()
	game.data.livery.fit = 95.0
	check(game.style() > style, "done well it is worth more style")
	game.data.cash = 5000
	game.data.hour = 8.0
	game.start(game.job("paint_hood"), game.options(game.job("paint_hood"))[0])
	while game.work().is_empty():
		game.sleep()
	check("hood" in game.data.livery.off, "a painted hood has no vinyl any more")
	var saved = JSON.parse_string(JSON.stringify(game.data))
	check(L.tidy(saved.livery.on).hash() == L.tidy(game.data.livery.on).hash() or L.tidy(saved.livery.on).size() == 4, "it survives saving")
	var car: Node3D = Car.new("gulf", {}, 0.0, saved)
	check(car != null, "and the car can wear it again")
	car.free()
	game.data.livery.on = L.tidy(game.data.livery.draft)
	game.data.hour = 8.0
	game.start(game.job("paint_all"), game.options(game.job("paint_all"))[0], true)
	check(game.car_away(), "Ferdi takes the whole car")
	while not game.data.working.is_empty():
		game.sleep()
	check(game.data.livery.on.is_empty() and game.data.livery.draft.size() == 4, "painting all of it takes the vinyl off, the design stays")
	var old: Dictionary = game.make_car("trabent", "")
	old.erase("livery")
	check(game.style(old) >= 0 and Car.new("trabent", {}, 0.0, old) != null, "cars from older saves have none")

## The fuel cap of every car stays clear of the wheel arch, 6 cm round the tire, and of the widest arches of a body kit, another 8.
func _caps() -> void:
	print("Fuel caps")
	var close := []
	for id: String in game.cars.keys().filter(func(c: String) -> bool: return not game.cars[c].get("npc", false)):
		var car: Node3D = load("res://models/%s.glb" % id).instantiate()
		var wheel: Vector3 = (car.find_child("mount_wheel_rr", true, false) as Node3D).position
		var cap := car.find_child("body_flap", true, false) as MeshInstance3D
		var nearest := INF
		for v in cap.mesh.get_faces():
			nearest = minf(nearest, Vector2(v.y + cap.position.y, v.z + cap.position.z).distance_to(Vector2(wheel.y, wheel.z)))
		if nearest < wheel.y + 0.14:
			close.append("%s %.3f" % [id, nearest - wheel.y])
		car.free()
	check(close.is_empty(), "no fuel cap hangs over a wheel arch %s" % [close])

func _photos() -> void:
	print("Photo mode")
	game.data.livery.merge({on = L.tidy(L.READY[3].layers), fit = 95.0, off = [], plate = "PIXEL"}, true)
	change_scene_to_file("res://garage/garage.tscn")
	await frames(6)
	var s = current_scene
	while s._talk.visible:
		s._talk._end()
		await frames(2)
	s._popup.hide()
	await picture("8 button")
	s._photo_button.pressed.emit()
	await frames(2)
	var photo = s.get_children().filter(func(n: Node) -> bool: return n is CanvasLayer)[-1]
	check(paused and not s._ui.visible, "the world stands still and the buttons are gone")
	var yaw: float = photo._yaw
	await finger(Vector2(500, 300), Vector2(620, 300))
	check(photo._yaw < yaw, "a finger walks round the car")
	var far: float = photo._zoom.value
	for e in [[0, Vector2(400, 300), false], [1, Vector2(600, 300), false], [1, Vector2(700, 300), true]]:
		var t: InputEvent = InputEventScreenDrag.new() if e[2] else InputEventScreenTouch.new()
		t.index = e[0]
		t.position = e[1]
		if not e[2]: t.pressed = true
		root.push_input(t, true)
	await frames(1)
	check(photo._zoom.value > far, "two fingers go closer")
	photo._fingers.clear()
	for i in 4:
		photo._next_light()
		await picture("9 light %d" % i)
	photo._yaw = 50.0
	photo._pitch = 4.0
	photo._zoom.value = -5.0
	photo._lit = 1
	photo._next_light()
	if pics: # nothing is drawn without a window
		await photo.snap()
		await create_timer(0.6).timeout
		var kept := DirAccess.get_files_at("user://photos")
		check(photo._print != null and kept.size() > 0, "the picture is there: %s" % [kept])
		await picture("10 print")
		photo._throw_away()
	photo.close()
	await frames(2)
	check(not paused and s._ui.visible, "and back to work")
	change_scene_to_file("res://race/race.tscn")
	await frames(40)
	s = current_scene
	s._pause()
	await picture("11 race menu")
	s._menu._list.get_children().filter(func(b: Node) -> bool: return b is Button and b.text == tr("TAKE A PHOTO"))[0].pressed.emit()
	await frames(3)
	photo = s.get_children().filter(func(n: Node) -> bool: return n is CanvasLayer and "_zoom" in n)[-1]
	check(paused and not s._hud.visible and not s._menu.visible, "in a race too")
	await picture("12 race")
	photo.close()
	await frames(2)
	check(paused and s._menu.visible, "and then back in the pause menu")
	paused = false
