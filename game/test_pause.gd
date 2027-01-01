extends SceneTree
## Run: godot --headless --path game --script res://test_pause.gd
## Checks the pause menu in a race and the credits with real keys, touches and clicks. Never touches the real save.

var failed := 0
var game
var race
var pictures := "" ## give a folder after -- to get screenshots (not headless)

func _initialize() -> void:
	game = root.get_node("Game")
	game.can_save = false
	game.at_title = false
	if OS.get_cmdline_user_args():
		pictures = OS.get_cmdline_user_args()[0].replace("\\", "/")
	_run()

func check(ok: bool, what: String) -> void:
	print("  ok   " if ok else "  FAIL ", what)
	if not ok:
		failed += 1

func frames(n: int) -> void:
	for i in n:
		await physics_frame
	await process_frame

func send(event: InputEvent) -> void:
	Input.parse_input_event(event)
	await frames(3)

func key(code: Key, down := true) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = code
	e.pressed = down
	await send(e)

func touch(at: Vector2, down := true) -> void:
	var e := InputEventScreenTouch.new()
	e.position = root.get_final_transform() * at
	e.pressed = down
	await send(e)

func button(text: String) -> Button:
	for b: Button in race._menu.find_children("*", "Button", true, false):
		if b.is_visible_in_tree() and b.text == text:
			return b
	return null

func click(text: String) -> void:
	var b := button(text)
	if not b:
		return check(false, "there is a button %s" % text)
	for down in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.position = root.get_final_transform() * b.get_global_rect().get_center()
		e.pressed = down
		await send(e)

func picture(name: String) -> void:
	if pictures:
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/%s.png" % [pictures, name])

func start_race() -> void:
	change_scene_to_file("res://race/race.tscn")
	await frames(30)
	race = current_scene

func _run() -> void:
	await process_frame
	game.new_game()
	game.skip_choice()
	game.data.heard = ["story 0"]
	game.data.races = 5 # no coaching
	game.data.weather = ["dry", "dry"]
	var before := JSON.stringify(game.data)
	await start_race()

	print("Pausing:")
	await key(KEY_ESCAPE)
	await key(KEY_ESCAPE, false)
	check(paused and race._menu.visible, "Escape opens the menu")
	var clock: float = race.clock
	await frames(60)
	check(race.clock == clock, "the race stands still")
	await picture("z_pause")
	await click("SETTINGS")
	check(race._menu.find_children("*", "HSlider", true, false).size() == 1 and button("BACK") != null, "settings open inside the menu")
	await picture("z_settings")
	await click("BACK")
	await click("RESUME")
	check(not paused and not race._menu.visible and race._hud.visible and race.clock > clock, "resume lets it run again")
	await key(KEY_ESCAPE)
	await key(KEY_ESCAPE, false)
	await key(KEY_ESCAPE)
	await key(KEY_ESCAPE, false)
	check(not paused and not race._menu.visible, "a second Escape closes it, and it stays closed")

	print("Touch:")
	var pad: Vector2 = race._hud._pad().get_center()
	await touch(pad)
	check(race._hud.thumb > 0.0, "a thumb on the gas")
	await touch(race._hud._pause_button().get_center())
	check(paused and race.player.gear == 0 and not race.foul, "the pause button pauses, and does not launch the car")
	check(race._hud.thumb == 0.0, "the gas is let go")
	await touch(pad, false)

	print("Restarting:")
	await click("RESUME")
	race._shift()
	race._hud.thumb = 1.0
	await frames(240)
	check(race.player.x > 2.0, "the car is on its way")
	await picture("z_driving")
	race._pause()
	await frames(2)
	await click("RESTART RACE")
	check(not paused and race.player.x == 0.0 and race.player.gear == 0 and race.state == race.State.STAGING and not race.foul, "back on the start line")
	check(JSON.stringify(game.data) == before, "a restart costs nothing and wears nothing")

	print("Going down a gear:")
	race._shift()
	race.player.throttle = 1.0
	race.player.gear = 3
	race.player.v = 9.0
	await touch(race._hud._down_button())
	await touch(race._hud._down_button(), false)
	check(race.player.gear == 2 and race.player.over_rev == 0.0, "the small button goes from third to second")
	await frames(60)
	race.player.gear = 3
	await key(KEY_LEFT)
	await key(KEY_LEFT, false)
	check(race.player.gear == 2, "so does the left arrow")
	await frames(60)
	race.player.gear = 1
	await touch(race._hud._down_button())
	await touch(race._hud._down_button(), false)
	check(race.player.gear == 2, "in first gear there is no such button, and that spot shifts up like the rest")
	await frames(60)
	race.player.gear = 3
	race.player.v = 40.0
	await key(KEY_A)
	await key(KEY_A, false)
	check(race.player.over_rev > 0.0 and "MONEY SHIFT" in race._hud.message, "far too fast: %s" % race._hud.message)
	await picture("z_money_shift")
	race._pause()
	await frames(2)
	check(button("RESTART RACE") == null, "no restart to dodge the damage")
	race.player.over_rev = 0.0 # forget it, the rest is about a race without damage
	race._menu.close()
	await frames(2)

	print("Going home:")
	race._pause()
	await frames(2)
	await click("BACK TO GARAGE")
	await frames(20)
	check(not paused and current_scene.name.to_lower().begins_with("garage"), "you are in the garage, and it runs")
	check(game.data.races == 5 and game.data.cash == 300, "the race does not count")

	print("Credits:")
	race = current_scene # the title screen is the same menu
	race._menu.open()
	await frames(3)
	await click("CREDITS")
	await click("BACK")
	check(button("CREDITS") != null, "BACK works while the list is still being built")
	await click("CREDITS")
	await picture("z_credits")
	for i in 30: # a label per drawn frame, so a slow screen takes longer
		await frames(40)
		if race._menu.find_children("*", "Label", true, false).size() > Engine.get_copyright_info().size() + 2 * Engine.get_license_info().size():
			break
	var page := "".join(race._menu.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text))
	check("Juan Linietsky" in page and "The above copyright notice and this permission notice shall be included in all copies" in page, "Godot's licence is in the game")
	var missing := Engine.get_copyright_info().map(func(c: Dictionary) -> String: return c.name).filter(func(n: String) -> bool: return n not in page)
	missing += Engine.get_license_info().keys().filter(func(id: String) -> bool: return id + Engine.get_license_info()[id].strip_edges().left(8) not in page)
	check(missing.is_empty() and "FreeType" in page, "and so are all %d parts it is built with, with their licences %s" % [Engine.get_copyright_info().size(), missing])
	await click("BACK")
	race._menu.close()

	print("With a broken part:")
	await start_race()
	race._failure = {slot = "clutch", at = 0.0}
	race._shift()
	race._hud.thumb = 1.0
	await frames(120)
	check(race._broken, "the clutch gives up")
	race._pause()
	await frames(2)
	check(button("RESTART RACE") == null, "no restart to dodge the damage")
	await click("GIVE UP AND GO HOME")
	await frames(20)
	check(game.data.races == 6 and game.data.parts.clutch.condition == 0.0, "it counts as lost, and the clutch is broken")

	print("What the stores ask for:")
	for i in 2: # Android 16 says it twice for one press
		game.propagate_notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await frames(3)
	race = current_scene
	check(race._menu.visible, "a phone's back button opens the menu instead of closing the game")
	await click("PRIVACY POLICY")
	await picture("z_privacy")
	check("collect anything about you" in "".join(race._menu.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text)), "the privacy policy is in the game")
	await click("BACK")
	await picture("z_title")
	check(FileAccess.get_file_as_string("res://../PRIVACY.md").strip_edges().ends_with(race._menu.PRIVACY), "and the one for the web says the same")
	check(button("CHAPTERS") == null and game.testing, "a game that can't save has no CHAPTERS, a test build knows it is one")
	race._menu.close()
	game.data.parts.clutch.condition = 100.0
	await start_race()
	game.propagate_notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	check(paused and race._menu.visible, "a phone call pauses the race")
	race._menu.close()
	var brand := RegEx.create_from_string("\\b(AMG|WRX|STI|GT-R|Type R|VVTL?-i|VTEC|D-4D|Nismo|Toyota|Honda|Nissan|Subaru|Mazda|Mitsubishi|Suzuki|BMW|Audi|Volkswagen|Porsche|Mercedes|Renault|Dacia|Opel|Alfa|Romeo|Volvo|Lada|Skoda|Fiat|Ford|Pirelli|Michelin|Goodyear|Dunlop|Continental|Hankook|Facebook|YouTube|eBay)\\b")
	var found := []
	for file in DirAccess.get_files_at("res://data"):
		for m in brand.search_all(FileAccess.get_file_as_string("res://data/" + file)):
			found.append(file + ": " + m.get_string())
	check(found.is_empty(), "no real brand in the texts %s" % [found])

	print("FAILED: %d" % failed if failed else "ALL OK")
	quit(1 if failed else 0)
