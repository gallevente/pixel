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

## The full text of the button that starts like this.
func button_with(start: String) -> String:
	for b: Button in root.find_children("*", "Button", true, false):
		if b.text.begins_with(start) and b.is_visible_in_tree():
			return b.text
	return start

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

func start_race(on_the_line := true) -> void:
	change_scene_to_file("res://race/race.tscn")
	await frames(30)
	race = current_scene
	if on_the_line:
		race._stage()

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

	print("Graphics:")
	var view: Node = race._view
	for level in [["AUTO", "LOW", 0], ["LOW", "MEDIUM", 1], ["MEDIUM", "HIGH", 2]]:
		await click(button_with("GRAPHICS: " + level[0]))
		check(game.detail() == level[2] and button("GRAPHICS: " + level[1]) != null, "graphics go to %s" % level[1])
		check(view.sun.shadow_enabled == (level[2] > 0) and view.env.glow_enabled == (level[2] > 0) and get_nodes_in_group("painted light")[0].visible == (level[2] == 0), "and the picture follows at once")
	await click("GRAPHICS: HIGH")
	game.settings.auto = 2
	for late in [0, 2]: # three pictures in a whole second, three times: first one long wait, then all of them long
		check(game.settings.auto == 2, "one long wait doesn't bother AUTO")
		view._slow = 0
		for second in 3:
			view._since = Time.get_ticks_msec() - 1000
			view._frames = 2
			view._late = late
			view._count(0.5)
	check(game.settings.auto == (1 if root.has_focus() else 2), "AUTO takes a step down when it stays slow")
	game.settings.auto = 2
	var pieces := 0
	for part: MeshInstance3D in race._player_view.find_children("*", "MeshInstance3D", true, false):
		pieces += part.mesh.get_surface_count() if part.mesh else 0
	check(pieces > 4 and pieces < 30, "the car is glued together, %d pieces left" % pieces)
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
	check(not paused and race.player.x == 0.0 and race.player.gear == 0 and race.state == race.State.BURNOUT and not race.foul, "back to the start")
	race._stage()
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
	var labels := 0
	for i in 60: # a label per drawn frame, so a slow screen takes longer: wait until no more come
		await frames(40)
		var now: int = race._menu.find_children("*", "Label", true, false).size()
		if now == labels:
			break
		labels = now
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

	print("Burnout:")
	await start_race(false)
	var me: CarSim = race.player
	check(race.state == race.State.BURNOUT and race._hud.burnout and me.warmth() == 1.0, "first the tires, then the lights. Cold ones grip as always")
	race._hud.thumb = 1.0
	while me.heat < 0.9:
		await physics_frame
	check(me.x == 0.0 and me.gear == 0 and me.wheel_speed() > 5.0 and race._hud.lights == 0, "the wheels spin, the car stands, no lights yet")
	race._hud.thumb = 0.0
	await frames(60)
	check(race.state == race.State.STAGING and not race._hud.burnout and me.warmth() > 1.03, "gas off: on to the line, with %d%% more grip" % roundi(me.warmth() * 100.0 - 100.0))
	me.heat = 2.0
	check(me.warmth() < 0.97, "cooked tires grip worse")
	race.restart()
	check(race.player.heat == 0.0 and race.state == race.State.BURNOUT, "a restart starts with cold tires")
	race._shift()
	check(race.state == race.State.STAGING and race.player.gear == 0 and not race.foul, "READY skips it, without a red light")

	print("A close finish:")
	race._failure = {}
	race.clock = 0.1
	race._hud.thumb = 1.0
	race._shift()
	await frames(2)
	for sim: CarSim in [race.player, race.rival]:
		sim.gear = 3
		sim.v = 24.0
		sim.x = race.distance - 20.0
	race.rival.x -= 1.0
	while not race._photo and race.state != race.State.DONE:
		await physics_frame
	await frames(40)
	check(Engine.time_scale < 0.5, "slow motion (%.2f)" % Engine.time_scale)
	race._pause()
	check(Engine.time_scale == 1.0 and AudioServer.playback_speed_scale == 1.0, "the pause menu is not in slow motion")
	race._menu.close()
	for i in 1200:
		if race.state == race.State.DONE:
			break
		await physics_frame
	var gap: float = race._him.finish - race._me.finish
	check(race.state == race.State.DONE and gap > 0.0 and gap < 0.15, "won by %.3f s" % gap)
	check(is_instance_valid(race._board) and not race._hud.visible and game.my_rank() == 50, "the Board comes before the time slip")
	await frames(40)
	check(Engine.time_scale == 1.0, "and time runs as always again")
	await touch(Vector2(200, 200))
	check(not is_instance_valid(race._board) and race._hud.visible and race.state == race.State.DONE, "a tap skips it, and starts nothing behind it")
	await touch(Vector2(200, 200), false)
	race._me.reaction = 0.1
	var said := []
	for heat in [0.0, 1.0, 1.6]:
		race.player.heat = heat
		said.append(race._advice(0.0, 0.0, 0.0))
	check("Cold tires" in said[0] and "Clean run" in said[1] and "cooked" in said[2], "the time slip knows how warm the tires were")
	race._speed(0.25)
	race.restart()
	var talked := false
	for i in 150: # what they have to say comes 1.6 seconds after the finish
		await physics_frame
		talked = talked or race._talk.visible
	check(race.state != race.State.DONE and not talked and "beaten " + race._foe.id not in game.data.heard, "RACE AGAIN at once: nobody talks over the new race, they say it another time")
	change_scene_to_file("res://garage/garage.tscn")
	await frames(20)
	check(Engine.time_scale == 1.0, "no slow motion in the garage")

	var brand := RegEx.create_from_string("\\b(AMG|WRX|STI|GT-R|Type R|VVTL?-i|VTEC|D-4D|Nismo|Toyota|Honda|Nissan|Subaru|Mazda|Mitsubishi|Suzuki|BMW|Audi|Volkswagen|Porsche|Mercedes|Renault|Dacia|Opel|Alfa|Romeo|Volvo|Lada|Skoda|Fiat|Ford|Pirelli|Michelin|Goodyear|Dunlop|Continental|Hankook|Facebook|YouTube|eBay)\\b")
	var found := []
	for file in DirAccess.get_files_at("res://data"):
		for m in brand.search_all(FileAccess.get_file_as_string("res://data/" + file)):
			found.append(file + ": " + m.get_string())
	check(found.is_empty(), "no real brand in the texts %s" % [found])

	print("FAILED: %d" % failed if failed else "ALL OK")
	quit(1 if failed else 0)
