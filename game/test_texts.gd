extends SceneTree
## Run: godot --headless --path game --language de --script res://test_texts.gd
## Opens every screen and looks for text without enough room, and for English that was forgotten. Works in English too.
## With `-- <folder>` and without --headless it also saves a picture of every screen.
## Never touches the real save.

const ENGLISH := "(?i)\\b(the|you|your|yours|and|with|of|not|this|that|for|from|to|is|it|are|have|day|days|tomorrow|tonight|car|wheels|tires|next|new|now|nothing|needs|stock|worth|about)\\b"
const NAMES := ["GTY", "S-Lime Plus"]

var failed := 0
var game
var german := false
var pictures := ""
var _seen := {} ## what was reported already
var _english := RegEx.create_from_string(ENGLISH)
var _screens := 0

func _initialize() -> void:
	game = root.get_node("Game")
	game.can_save = false
	game.rng.seed = 5
	german = game.settings.language == "de"
	if OS.get_cmdline_user_args():
		pictures = OS.get_cmdline_user_args()[0].replace("\\", "/")
	_run()

func check(ok: bool, what: String) -> void:
	print("  ok   " if ok else "  FAIL ", what)
	if not ok:
		failed += 1

func bad(where: String, what: String, text: String) -> void:
	if not _seen.has(what + text):
		_seen[what + text] = true
		check(false, "%s: %s: %s" % [where, what, text.replace("\n", " / ")])

func frames(n: int) -> void:
	for i in n:
		await process_frame

func wide(text: String, size: int) -> float:
	return ThemeDB.fallback_font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x

## On a strip that scrolls sideways it may stick out, like the tools of the vinyl editor.
func sideways(c: Node) -> bool:
	while c and not c is ScrollContainer:
		c = c.get_parent()
	return c != null and c.horizontal_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED

func in_english(where: String, text: String) -> void:
	if german:
		var found := _english.search(text.replace("DROP! THE! BASS!", "").replace("Vierter Stock", ""))
		if found:
			bad(where, "still English (%s)" % found.get_string(), text.left(90))

## Checks everything that is on the screen now. legal: licences stay in English.
func look(where: String, legal := false) -> void:
	await frames(3)
	_screens += 1
	var screen := root.get_visible_rect()
	for c: Control in current_scene.find_children("*", "Control", true, false):
		if not c.is_visible_in_tree() or c.is_queued_for_deletion() or c.get_viewport() != root:
			continue
		var at := c.get_global_rect()
		if c is ProgressBar and at.size.x < 120.0:
			bad(where, "bar squeezed to %d" % at.size.x, str(c.get_parent().get_child(0).text))
		if not (c is Label or c is Button) or c.text == "":
			continue
		var size: int = c.get_theme_font_size("font_size")
		if not legal:
			in_english(where, c.text)
		if (at.position.x < -1.0 or at.end.x > screen.end.x + 1.0) and not sideways(c):
			bad(where, "over the edge by %d" % (at.end.x - screen.end.x), c.text)
		if c is Label and c.clip_text and wide(c.text, size) > c.size.x + 1.0:
			bad(where, "cut off by %d" % (wide(c.text, size) - c.size.x), c.text)
		var row = c.get_parent().get_parent().get_parent() # with a photo, see Phone
		if c is Label and row is Button and (at.position.y < row.global_position.y + 2.0 or at.end.y > row.get_global_rect().end.y - 2.0):
			bad(where, "higher than its row", c.text)
		if c.autowrap_mode != TextServer.AUTOWRAP_OFF and not legal:
			for word in c.text.replace("\n", " ").split(" "):
				if wide(word, size) > c.size.x + 1.0:
					bad(where, "word wider than its place", word)
		if c is Button:
			var need: float = wide(c.text, size) + c.get_theme_stylebox("normal").get_minimum_size().x
			for side in c.get_children():
				if side is Label:
					need += wide(side.text, size) + 24.0
			if need > c.size.x + 1.0 and c.autowrap_mode == TextServer.AUTOWRAP_OFF:
				bad(where, "button too full by %d" % (need - c.size.x), c.text)
	if "_popup" in current_scene and current_scene._popup.visible:
		var popup: Rect2 = current_scene._popup.get_global_rect()
		if popup.position.y < 0.0 or popup.end.y > screen.end.y or popup.size.x > 620.0:
			bad(where, "popup of %d x %d" % [popup.size.x, popup.size.y], current_scene._popup_text.get_child(0).text)
	if "_menu" in current_scene and current_scene._menu.visible and current_scene._menu._list.size.y > screen.size.y:
		bad(where, "menu %d high" % current_scene._menu._list.size.y, "")
	if pictures:
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/%03d %s.png" % [pictures, _screens, where.replace(":", "").replace("/", "-")])

func to_garage() -> void:
	change_scene_to_file("res://garage/garage.tscn")
	await frames(6)
	for i in 12:
		await process_frame
		if current_scene._talk.visible:
			current_scene._talk._end()

# --- Every line of the story, and everything in a race ----------------------

func lines() -> void:
	print("Lines:")
	var count := 0
	var panel := 1280.0 - 240.0 - 32.0 - 192.0 - 20.0 # see Talk: its sides, its margin and the face
	for file in game.DISTRICTS + ["makobook"]:
		for line in said(game.read(file)):
			count += 1
			var text: String = line[1].replace("{car}", "Corsetta")
			if ThemeDB.fallback_font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, panel, 30).y > 92.0:
				bad("talk", "more than three lines", text)
			in_english("talk", text)
	check(count > 250, "%d lines of dialogue fit next to the face" % count)

## Every [who, text] in a file.
func said(what: Variant) -> Array:
	if what is Dictionary:
		return said(what.values())
	if what is Array:
		if what.size() == 2 and what[0] is String and what[1] is String and what[0] in game.district.people:
			return [what]
		return what.reduce(func(all: Array, w: Variant) -> Array: return all + said(w), [])
	return []

func race_texts() -> void:
	print("Race:")
	var po := FileAccess.get_file_as_string("res://text/de.po").split("\n#: ")
	var advice := 0
	for entry in po:
		if not entry.begins_with("race/race.gd"):
			continue
		var text: String = tr(entry.get_slice("msgid \"", 1).get_slice("\"\nmsgstr", 0).c_unescape())
		var high := ThemeDB.fallback_font.get_multiline_string_size(text.replace("%s", "Kopfsteinpflaster"), HORIZONTAL_ALIGNMENT_LEFT, 504.0, 20).y
		if high > 62.0:
			bad("race", "advice of more than three lines", text)
		advice += 1
	check(advice > 60, "%d texts of the race are short enough for the time slip" % advice)
	for row in [["SHIFT", 30, 160.0], ["READY", 30, 160.0], ["GO", 30, 160.0], ["DOWN", 20, 84.0], ["NITRO", 20, 100.0], ["EMPTY", 20, 100.0], ["COLD", 20, 94.0], ["GOOD", 20, 80.0], ["HOT", 20, 94.0],
			["HOME", 30, 250.0], ["RACE AGAIN", 30, 250.0], ["WHEELSPIN", 20, 240.0],
			["Reaction", 20, 240.0], ["First 20 m", 20, 240.0], ["Shifts", 20, 220.0], ["Your best", 20, 240.0], ["On the crate", 20, 220.0], ["Got to", 20, 240.0]]:
		if wide(tr(row[0]), row[1]) > row[2]:
			bad("race", "%d wide, there is room for %d" % [wide(tr(row[0]), row[1]), row[2]], tr(row[0]))
	for row in [[tr("%.2f behind") % 12.34, 142.0], [tr("%.2f ahead") % 12.34, 142.0], [tr("crowd: €%d") % 1200, 142.0], [tr("YOURS"), 142.0], [tr("gone"), 142.0], [tr("NEW!"), 142.0], [tr("both keys"), 130.0], [tr("still driving"), 130.0], [tr("%s mile, %.0f km/h") % ["1/2", 288.0], 240.0]]:
		if wide(row[0], 20) > row[1]:
			bad("race", "%d wide on the time slip, there is room for %d" % [wide(row[0], 20), row[1]], row[0])
	for slot in game.info.slots: # "Broken" on the left, the part right next to it
		if wide(tr("Broken"), 20) + wide(game.info.slots[slot], 20) > 340.0 or wide(game.info.slots[slot], 20) > 130.0 and wide(game.info.slots[slot], 20) > 352.0 - wide(tr("Broken"), 20):
			bad("race", "no room on the time slip", game.info.slots[slot])
	for title in [tr("RED LIGHT, YOU LOSE"), tr("NUMBER %d IS YOURS!") % 30, tr("YOU BROKE DOWN"), tr("%s WINS") % "FISCHMARKT-FRANZ"]:
		if wide(title, 30) > 540.0:
			bad("race", "title too wide", title)
	for text in [tr("Tires too hot. ") + tr("%s. Easy on the gas") % game.info.roads.cobbles.name, tr("Tires too hot. ") + tr("Revs in the green, GO on green"), tr("Burnout: hold the GAS, let go in the green"), tr("Hold S, or drag up the GAS bar"), tr("MONEY SHIFT! The engine felt that"), tr("%s FAILED!") % game.info.slots.shafts.to_upper()]:
		if wide(text, 30) > 880.0:
			bad("race", "message too wide", text)

# --- Every screen -----------------------------------------------------------

func menus() -> void:
	print("Title:")
	game.new_game()
	game.at_title = true
	change_scene_to_file("res://garage/garage.tscn")
	await frames(8)
	var menu = current_scene._menu
	await look("title")
	for page in ["_settings", "_ask", "_chapters", "_privacy"]:
		menu.call(page)
		await look("menu" + page)
	game.data.merge({choosing = false, day = 124, progress = 20}, true) # with a game to go on with there are more buttons
	game.can_save = true
	menu._main()
	game.can_save = false
	await look("title with a game")
	game.new_game()
	menu._credits()
	await look("menu_credits", true)
	menu.choices = [[tr("RESTART RACE"), func() -> void: pass], [tr("BACK TO GARAGE"), func() -> void: pass], [tr("TAKE A PHOTO"), func() -> void: pass]]
	menu._main()
	await look("pause")
	menu.choices = [[tr("GIVE UP: THE CAR IS LOST"), func() -> void: pass]]
	menu._main()
	await look("pause for cars")
	game.at_title = false

func first_day() -> void:
	print("First day:")
	game.new_game()
	await to_garage()
	await look("driveway")
	await phone("makobook", "first ads")
	for a in game.data.ads.duplicate():
		current_scene._phone.ad = a
		game.market.ask(a)
		await phone("ad", "first ad " + a.who)
	current_scene.welcome(game.data.ads[0])
	await look("your first car")

func phone(page: String, where: String) -> void:
	current_scene._phone.page = page
	current_scene._tab = current_scene.PHONE_TAB
	current_scene.refresh()
	await look(where)

## The vinyl editor with one of everything, and photo mode.
func looks() -> void:
	print("Vinyl and photos:")
	var s = current_scene
	s._tab = 0
	s._open_job(game.job("livery"))
	await look("vinyl nothing yet")
	s._vinyl.edit()
	for tab in s._vinyl.TABS.slice(0, 3):
		s._vinyl._go(tab)
		await look("vinyl desk, empty, " + tab)
	for kind in ["band", "sticker", "number", "text"]:
		s._vinyl._add(kind)
		await look("vinyl " + kind)
	for note in s._vinyl.desk.find_children("*", "Label", true, false):
		note.show()
	await look("vinyl forbidden")
	for top in 2:
		for tab in s._vinyl.TABS:
			s._vinyl._go(tab)
			await look("vinyl desk, %s %d" % [tab, top])
		s._vinyl._flip()
	s._vinyl.done()
	await look("vinyl below")
	game.data.livery.merge({on = game.data.livery.draft, fit = 50.0}, true)
	s.refresh()
	await look("vinyl peel")
	s.open_tab(2)
	for note in s.list.find_children("*", "Label", true, false):
		note.show()
	await look("number plate")
	game.data.livery.merge({on = [], draft = []}, true)
	s.open_tab(0)
	s._take_photo()
	var photo = s.get_children().filter(func(c: Node) -> bool: return c is CanvasLayer)[-1]
	for i in 4:
		photo._next_light()
		await look("photo light %d" % i)
	for path in ["", OS.get_user_data_dir() + "/x.png", "C:/x.png"]:
		photo._show(null, path)
		await look("photo print")
		photo._throw_away()
		await frames(1)
	photo.close()
	await frames(2)

func chapter(n: int) -> void:
	print("Chapter %d:" % n)
	game.new_game()
	match n:
		1: game.skip_choice()
		2: game._try_chapter_two()
		3: game._try_chapter_three()
	for d in game.district.story:
		game.data.heard.append("story " + d)
	if n == 2: # things you only see now and then
		game.data.garage = [game.make_car("trabent", "")]
		game.data.parts.clutch.condition = 9.0
	game.market.fill()
	await to_garage()
	for i in 5:
		current_scene.open_tab(i)
		await look("%d tab %s" % [n, current_scene.TABS[i]])
	for j in game.info.jobs:
		if game.unlocked(j):
			current_scene._tab = 0
			current_scene._open_job(j)
			await look("%d job %s" % [n, j.id])
	current_scene._open_job({})
	if n == 1:
		await looks()
	for page in ["home", "tunershop", "tires", "rims", "kits", "work", "place", "forum", "parts"]:
		await phone(page, "%d phone %s" % [n, page])
	for shelf in current_scene._phone.SHELVES:
		current_scene._phone._shelf = shelf
		await phone("makobook", "%d shelf %s" % [n, shelf])
	current_scene._phone._shelf = "ALL"
	for a in game.data.ads.duplicate():
		var k: int = game.data.ads.find(a)
		game.market.ask(a)
		if k % 3 == 0:
			game.market.offer(a, game.market.offers(a)[0])
		if k % 2 == 0:
			a.visited = true
			a.guess = [40.0, 65.0]
			a.found = a.item.fault != ""
		current_scene._phone.ad = a
		await phone("ad", "%d ad %d" % [n, k])
	await phone("makobook", "%d ads answered" % n)
	if n == 3:
		while not game.unlocked(game.market.info.containers):
			game.data.progress += 1
		await phone("quay", "quay")
		for i in 3:
			current_scene._phone._lot = i
			await phone("lot", "lot %d" % i)
		current_scene.open_tab(4)
		current_scene._offer_keys()
		await look("two keys")
		current_scene._really()
		await look("really")
		current_scene._lost_keys(game.info.rivals[int(game.districts[2].from)])
		await look("lost your car")
		current_scene._take_or_sell(game.make_car("gulf", ""))
		await look("won a car")
		current_scene._fathers_car(game.make_car("junior", "", 80.0, "merk25e16"))
		await look("the junior")
	for day in 3:
		game.sleep()
		await to_garage()
		await look("%d morning %d" % [n, day])
	for item in game.data.stash.slice(0, 3):
		current_scene._phone.item = item
		await phone("item", "%d item %s" % [n, item.name.left(12)])
	current_scene._tab = 4
	current_scene.refresh()
	for i in game.info.rivals.size(): # everybody on the Board
		game.data.progress = i
		game.rival = i
		current_scene.refresh()
		if i % 4 == n:
			await look("%d against %s" % [n, game.info.rivals[i].name])

# --- Changing the language with a game going on ------------------------------

func switching() -> void:
	print("Changing the language:")
	game.set_language("en")
	game.at_title = true
	change_scene_to_file("res://garage/garage.tscn")
	for now in ["LANGUAGE: ENGLISH", "SPRACHE: DEUTSCH", "LANGUAGE: ENGLISH"]: # with the real button, there and back
		await frames(8)
		var found := current_scene.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.is_visible_in_tree() and b.text == now)
		check(found.size() == 1, "the title screen says %s" % now)
		if found:
			found[0].pressed.emit()
	await frames(8)
	game.at_title = false
	game.set_language("en")
	game.new_game()
	game._try_chapter_three()
	game.data.stash = [game.market.build({job = "wheels", style = "mesh", inch = 15}), game.market.build({job = "fbumper", model = "gulf", kit = "street"}), game.market.build({job = "clutch", product = 1}),
		{name = "Stock clutch", job = "clutch", product = -1, condition = 50.0}, {name = "Gearbox of the Opal 1.8 16V", job = "gearbox", product = -1, condition = 50.0}, {name = "Worn Dunloop Allround", job = "tires", condition = 50.0}]
	var english: String = JSON.stringify(game.data)
	var names := func() -> String: return ", ".join(game.data.stash.map(func(i: Dictionary) -> String: return i.name))
	var before: String = names.call()
	game.set_language("de")
	check(names.call() == "Kreuzspeichen BBQ, 15 Zoll, Riegel Frontstoßstange (Gulf), Sportkupplung, Serienkupplung, Getriebe zum Opal 1.8 16V, Runter: Dunloop Allround", "your parts get German names: %s" % names.call())
	check(game.info.skills.body == "Karosserie" and game.market.info.containers.ports.has("Germany") and game.data.parts.keys().size() > 8, "the files are German, and the keys in them aren't")
	game.set_language("en")
	check(names.call() == before, "and back again: %s" % names.call())
	var after: String = JSON.stringify(game.data)
	var i := 0
	while i < english.length() and i < after.length() and english[i] == after[i]:
		i += 1
	check(after == english, "nothing else in the save has changed%s" % ("" if after == english else ": ...%s... became ...%s..." % [english.substr(i - 60, 120), after.substr(i - 60, 120)]))

func _run() -> void:
	await process_frame
	var start := Time.get_ticks_msec()
	lines()
	race_texts()
	await menus()
	await first_day()
	for n in [1, 2, 3]:
		await chapter(n)
	check(_screens > 150, "%d screens opened in %s" % [_screens, "German" if german else "English"])
	await switching()
	print("ALL OK" if failed == 0 else "%d FAILED" % failed, " (%d s)" % ((Time.get_ticks_msec() - start) / 1000))
	quit(failed)
