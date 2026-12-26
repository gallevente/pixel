extends SceneTree
## Run: godot --headless --path game --script res://test_start.gd
## Plays the first day by pressing the real buttons: no car, three ads, haggling, the first race. Never touches the real save.

var failed := 0
var game
var pictures := "" ## give a folder after -- to get screenshots (not headless)

func _initialize() -> void:
	game = root.get_node("Game")
	game.can_save = false
	if OS.get_cmdline_user_args():
		pictures = OS.get_cmdline_user_args()[0].replace("\\", "/")
	_run()

func check(ok: bool, what: String) -> void:
	print("  ok   " if ok else "  FAIL ", what)
	if not ok:
		failed += 1

func frames(n: int) -> void:
	for i in n:
		await process_frame

func button(text: String) -> Button:
	for b: Button in current_scene.find_children("*", "Button", true, false):
		if b.is_visible_in_tree() and not b.is_queued_for_deletion() and text in b.text:
			return b
	return null

func press(text: String) -> void:
	var b := button(text)
	if not b or b.disabled:
		return check(false, "there is a button %s" % text)
	b.pressed.emit()
	await frames(4)

## Every line on the screen that is being said, until nobody talks any more.
func listen() -> Array:
	var said := []
	while current_scene._talk.visible:
		said.append(current_scene._talk._lines[current_scene._talk._at][1])
		current_scene._talk._next()
		await frames(2)
	return said

func texts() -> String:
	return "\n".join(current_scene.find_children("*", "Label", true, false).filter(func(l: Label) -> bool: return l.is_visible_in_tree()).map(func(l: Label) -> String: return l.text))

func picture(name: String) -> void:
	if pictures:
		await create_timer(0.8).timeout
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/%s.png" % [pictures, name])

func start() -> void:
	game.new_game()
	game.rival = 0
	game.at_title = true
	change_scene_to_file("res://garage/garage.tscn")
	await frames(20)

func _run() -> void:
	await process_frame
	print("An empty driveway:")
	await start()
	await picture("n_title")
	await press("START")
	check(current_scene._talk.visible and game.data.choosing and not current_scene._car.visible, "no car, and Ferdi has something to say")
	await picture("n_ferdi")
	var said := await listen()
	check(said.size() == 4 and "thousand" in said[1], "he sends you to makobook: \"%s\"" % said[2])
	check(["JOBS", "TUNE", "CAR", "SKILLS", "RACE", "GO TO SLEEP"].all(func(t: String) -> bool: return button(t).disabled), "you can't race, wrench or sleep without a car")
	check(game.data.ads.size() == 3 and button("Your driveway is empty") != null, "three ads, and the hint says what to do")
	await picture("n_ads")
	await press("◀")
	check(button("TUNERSHOP").disabled and not button("makobook").disabled, "only makobook works on the phone")
	await press("makobook")

	for pick in 3:
		if pick: # the same again for the other two
			await start()
			await press("START")
			await listen()
		var ad: Dictionary = game.data.ads[pick]
		var model: String = ad.item.car.model
		print("%s from %s:" % [ad.item.name, ad.who])
		current_scene._phone.ad = ad
		current_scene._phone.open("ad")
		await frames(4)
		check(button("BUY IT") == null and "Ferdi: " in texts(), "you have to look at it first. Ferdi says: %s" % ad.tip)
		await press("ASK ABOUT THE CONDITION")
		check(ad.chat.size() == 2 and not ad.seen, "the seller answers: %s" % ad.chat[1].text)
		await press("GO AND LOOK AT IT")
		await press("OFFER €%d" % game.market.offers(ad)[2]) # an insult anywhere else
		check(not ad.blocked and not ad.seen, "a cheeky offer gets a counter offer: €%d" % ad.price)
		if pick == 0:
			await picture("n_ad")
		var tries := 0
		while ad.patience > 0 and tries < 3:
			await press("OFFER €%d" % game.market.offers(ad)[0])
			tries += 1
		check(ad.price >= ad.floor and ad.price <= 800, "you agree on €%d" % ad.price)
		await press("BUY IT")
		check(not game.data.choosing and game.data.model == model and current_scene._car.visible, "it stands on the driveway")
		check(game.data.cash == 1000 - ad.price and game.data.garage.is_empty() and game.data.ads.size() == 9, "€%d left, and makobook is full of ordinary ads" % game.data.cash)
		said = await listen()
		check(said.size() == 8 and said[1] == ad.remark and "Dominik" in said[5] and "same school" in said[6].to_lower(), "the story begins: \"%s\"" % said[1])
		await picture("n_home_%s" % model)
		check("Your car can do it" in game.hint() and not button("RACE").disabled, "and the first race is open")
		await press("RACE")
		await press("RACE DOMINIK")
		var first: String = current_scene._talk._lines[0][1]
		check(first == game.lines_of(game.info.rivals[0], "before")[0][1], "Dominik: \"%s\"" % first)
		await picture("n_dominik_%s" % model)

	print("Quitting halfway:")
	game.new_game()
	var saved = JSON.parse_string(JSON.stringify(game.data))
	game.data = saved
	game.market.modernize()
	check(game.data.ads.size() == 3 and game.data.choosing, "the three ads are still there the next time")
	var bought: Dictionary = game.data.ads[2]
	game.market.visit(bought)
	check(game.market.buy(bought) and game.data.model == "loganov", "and can still be bought")

	print("Tires on the car:")
	var white := []
	for line in [""] + game.tires.lines.map(func(l: Dictionary) -> String: return l.id): # "" is what it stood on when you bought it
		var car: Dictionary = game.make_car("neo", "", 90.0)
		if line:
			car.parts.tires = game.market.build({job = "tires", line = line, size = game.tire_size(car)}, 90.0)
		var view: Node3D = load("res://race/car_view.gd").new("neo", game.colors(car.color), 0.0, car)
		var written: int = view.find_children("writing_*", "", true, false).size()
		view.free()
		if written == 4:
			white.append(line)
		elif written:
			check(false, "%s has writing on %d wheels" % [line, written])
	check(white == ["moc_season", "bad_sport", "moc_sport", "toy_semi", "pir_semi", "bad_rain", "moc_loose"], "white writing on all four of the premium brands, everything else is plain black: %s" % ", ".join(white))

	print("FAILED: %d" % failed if failed else "ALL OK")
	quit(1 if failed else 0)
