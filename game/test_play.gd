extends SceneTree
## A bot that plays the whole game with the real screens: it buys a car, follows the hints, works, races and sleeps.
## Run: godot --headless --path game --script res://test_play.gd -- car=0 seed=1 days=200 until=31
##   car: which of the three first cars, 0 to 2.   until: stop at this many places on the Board, 31 is everybody.   skill: how well it drives.
## In the Harbour it races for money, keeps a second car for Brown, races him for cars, and bids on containers it can read.
## talk=1 also prints every day and every race. It saves and loads for real, but in a file of its own, so your game is safe.

const SLOT := "bot"

var game
var rng := RandomNumberGenerator.new()
var skill := 0.78
var problems := {} ## what went wrong -> how often
var races := 0
var count := {board = 0, board_won = 0, money = 0, money_won = 0, gigs = 0, lessons = 0, ferdi = 0, own_jobs = 0, broke_down = 0, rain_on_the_way = 0, cars = 0, reloads = 0, sold = 0, for_cars = 0, cars_won = 0, cars_lost = 0, containers = 0}
var earned := {board = 0, money = 0, gigs = 0, containers = 0}
var milestones := []
var stuck_hint := {} ## hint -> days in a row
var tried := 0

func _initialize() -> void:
	game = root.get_node("Game")
	var args := {car = "0", seed = "1", days = "200", until = "31", skill = "0.78"}
	for a in OS.get_cmdline_user_args():
		args[a.get_slice("=", 0)] = a.get_slice("=", 1)
	game.slot = SLOT
	rng.seed = int(args.seed)
	skill = float(args.skill)
	Engine.time_scale = 12.0
	Engine.physics_ticks_per_second *= 12 # so that one step of the car physics stays as long as in the real game
	Engine.max_physics_steps_per_frame = 64
	_run(int(args.car), int(args.days), int(args.until), int(args.seed))

func wrong(what: String) -> void:
	if not problems.has(what):
		print("  PROBLEM day %d: %s" % [game.data.day, what])
	problems[what] = problems.get(what, 0) + 1

# --- Hands and eyes ---------------------------------------------------------

func frames(n := 2) -> void:
	for i in n:
		await process_frame

## Waits until nobody talks, no job is playing and no message is open.
func settle() -> void:
	for i in 4000:
		await process_frame
		var s = current_scene
		if not s or not s.is_node_ready():
			continue
		if s._talk.visible:
			for l in s._talk._lines:
				look_at_text(game.fill(l[1]), "dialogue")
			s._talk._end()
		elif "_popup" in s and s._popup.visible and s._popup_shade.visible and button("SHOW ME THE CAR"):
			count.tips = count.get("tips", 0) + 1
			button("SHOW ME THE CAR").pressed.emit()
		elif "_popup" in s and s._popup.visible and s._popup_shade.visible: # a question: whoever asked answers it
			read(s._popup, "question")
			return
		elif "_popup" in s and s._popup.visible:
			read(s._popup, "message")
			s._popup.hide()
		elif "_busy" in s and s._busy:
			pass
		else:
			return
	wrong("the screen never became quiet")

func look_at_text(text: String, where: String) -> void:
	for bad in ["null", "{", "}", "%s", "%d", "%.1", "nan", "inf ", "€-", "-€", "Dictionary", "[]"]:
		if bad in text.to_lower() and not (bad == "nan" and "nan" in text.to_lower().replace("banan", "").replace("nan s", "nan") and not "nan s" in text.to_lower()):
			wrong("%s says \"%s\"" % [where, text.left(120)])

func read(node: Node, where: String) -> void:
	for l in node.find_children("*", "Label", true, false) + node.find_children("*", "Button", true, false):
		if l.is_visible_in_tree() and not l.is_queued_for_deletion() and l.text:
			look_at_text(l.text, where)

func button(start: String, last := false) -> Button:
	var all := current_scene.find_children("*", "Button", true, false).filter(func(b: Button) -> bool:
		return b.is_visible_in_tree() and not b.is_queued_for_deletion() and not b.disabled and b.text.begins_with(start))
	return null if all.is_empty() else all[-1 if last else 0]

func press(start: String, last := false) -> bool:
	var b := button(start, last)
	if not b:
		return false
	b.pressed.emit()
	await settle()
	return true

func tab(i: int) -> void:
	current_scene.open_tab(i)
	await settle()

## Opens every page there is and reads it, with a few odd things in the parts pile.
func tour() -> void:
	var junk: Array = [game.market.build({job = "lip", model = "audax"}, 10.0), game.market.build({job = "wing", model = game.data.model}, 5.0)]
	game.data.stash.append_array(junk)
	for i in 5:
		await tab(i)
		read(current_scene, ["jobs", "tune", "car", "skills", "race"][i] + " page")
	for j in game.info.jobs:
		if game.unlocked(j) and not game.is_done(j) and game.data.working.is_empty():
			current_scene._tab = 0
			current_scene._open_job(j)
			read(current_scene, "job " + j.id)
	for page in ["home", "makobook", "tunershop", "tires", "rims", "place", "forum", "parts", "work"]:
		current_scene._phone.go(page)
		await frames(1)
		read(current_scene, "phone, " + page)
	for ad in game.data.ads:
		current_scene._phone.ad = ad
		current_scene._phone.open("ad")
		read(current_scene, "ad")
	for i in junk:
		game.data.stash.erase(i)
	await tab(0)

## Saves, forgets everything, loads, and compares.
func reload() -> void:
	game.save_game()
	var before = JSON.parse_string(JSON.stringify(game.data))
	game.new_game()
	game.load_game()
	var differs := difference(before, JSON.parse_string(JSON.stringify(game.data)), "save")
	if differs:
		wrong("loading gives another game than was saved: " + differs)
	count.reloads += 1
	change_scene_to_file("res://garage/garage.tscn")
	await frames(4)
	await settle()

## Where two saves differ first, or "".
func difference(a: Variant, b: Variant, where: String) -> String:
	if a is Dictionary and b is Dictionary:
		for k in a.merged(b):
			var d := difference(a.get(k, "nothing"), b.get(k, "nothing"), where + "." + str(k))
			if d:
				return d
		return ""
	if a is Array and b is Array and a.size() == b.size():
		for i in a.size():
			var d := difference(a[i], b[i], where + "." + str(i))
			if d:
				return d
		return ""
	return "" if typeof(a) == typeof(b) and (is_equal_approx(a, b) if a is float else a == b) else "%s was %s, is %s" % [where, str(a).left(150), str(b).left(150)]

# --- Working ----------------------------------------------------------------

func open(id: String, option := 0) -> void:
	current_scene._tab = 0
	current_scene._open_job(game.job(id))
	current_scene._option = option
	current_scene.refresh()
	await settle()

## Does it with your own hands if you can, otherwise lets Ferdi do it. Returns false when neither works.
func do_job(id: String, option := 0) -> bool:
	if not game.data.working.is_empty():
		return false
	await open(id, option)
	if game.blocked(game.job(id)) == "Watch a video first":
		await press("WATCH A VIDEO")
		await open(id, option)
	if await press("DO IT YOURSELF"):
		count.own_jobs += 1
		return true
	if await press("LET FERDI DO IT") or await press("FERDI ORDERS"):
		count.ferdi += 1
		return true
	return false

func mine(id: String) -> Array:
	return game.data.stash.filter(func(i: Dictionary) -> bool: return i.get("job", "") == id and game.misfit(i) == "")

## Buys and fits the best one that can be paid for.
func get_part(id: String) -> bool:
	if id == "tires":
		return await buy_tires(false)
	var j: Dictionary = game.job(id)
	if j.has("requires") and not game.has(j.requires):
		return await get_part(j.requires)
	if game.missing_tool(j) and game.missing_levels(j) <= game.VIDEO_REACH[j.get("video", "none")] and game.data.cash > 250:
		await open(id)
		if not await press("BUY "):
			await press("RENT ")
	var all: Array = game.options(j)
	for i in range(all.size() - 1, -1, -1): # the last one is the strongest
		var o: Dictionary = all[i]
		if o.has("uid") and (game.misfit(o) or o.condition < 25.0 or id == "swap" and game.engine_power(o.engine, game.data.model) <= game.engine_power(game.data.parts.engine.get("engine", ""), game.data.model)):
			continue # came off this car for a reason
		var total: int = int(o.get("price", 0)) + game.extra_cost(o) + game.labour(j, o)
		if o.has("uid") or game.data.cash >= total + 40:
			if await do_job(id, i):
				return true
	return false

## The set that grips best on this road, from everything you own.
func tires_for(i: int) -> void:
	if game.hours_left() < 1.0 or not game.data.working.is_empty():
		return
	var grip := func(item: Dictionary) -> float:
		var e: Dictionary = item.get("effects", {})
		return e.get("grip", 0.75) * game.grip_on(game.road(i), e, game.wetness(0.0), game.sky(0.0)) * (1.0 - game.worn(item.condition))
	var best: Dictionary = game.data.parts.tires
	var all: Array = game.options(game.job("tires"))
	var at := -1
	for k in all.size():
		if game.misfit(all[k]) == "" and grip.call(all[k]) > grip.call(best) + 0.03:
			best = all[k]
			at = k
	if at >= 0:
		await do_job("tires", at)

func buy_tires(loose: bool, least := 0.85) -> bool:
	var have: Array = mine("tires").filter(func(i: Dictionary) -> bool: return i.condition > 60.0 and (i.effects.get("loose", 1.0) > 1.3) == loose and i.effects.grip >= (0.7 if loose else least))
	if have:
		if least >= 1.0: # the hint asked for these
			return await do_job("tires", game.options(game.job("tires")).find(have[0]))
		await tires_for(game.next_rival())
		return true
	var size: String = game.tire_size()
	for s in game.cars[game.data.model].sizes: # wider, on the rims that are on it
		if game.size_of(s).inch == game.rim_inch() and game.size_of(s).w > game.size_of(size).w:
			size = s
	var best := {}
	for l in game.tires.lines:
		if not game.unlocked(l) or (l.type == "loose") != loose or l.type == "rain":
			continue
		if game.market.tire_price(l, size) <= game.data.cash * 0.7 and (best.is_empty() or l.grip * (l.get("loose", 1.0) if loose else 1.0) > best.grip * (best.get("loose", 1.0) if loose else 1.0)):
			best = l
	if best.is_empty() or (not loose and best.grip < least) or game.data.orders.any(func(o: Dictionary) -> bool: return o.item.job == "tires"):
		return false
	current_scene._phone._size = size
	current_scene._phone._type = best.type
	current_scene._phone._chosen = {job = "tires", line = best.id, size = size}
	current_scene._phone.go("tires")
	return await press("ORDER THIS SET")

## Looks for something clearly faster that can be paid for.
func shop_for_car(this := {}) -> bool:
	var now: float = game.power(game.factory()) / game.factory().mass
	var best: Dictionary = this
	var gain := 1.25
	for ad in game.data.ads if this.is_empty() else []:
		if not ad.item.has("car") or ad.seen or ad.blocked or ad.price > game.data.cash - 30:
			continue
		var s = game.factory(ad.item.car)
		var better: float = game.power(s) * (1.0 - game.worn(ad.claim)) / s.mass / now
		if better > gain:
			gain = better
			best = ad
	if best.is_empty() or game.hours_left() < 1.0:
		return false
	if not game.market.room_for_car():
		if game.data.garage: # sell the one that only stands there
			await tab(2)
			await press("FAIR")
		return false
	current_scene._phone.ad = best
	current_scene._phone.go("ad")
	await settle()
	await press("ASK ABOUT")
	if not await press("GO AND LOOK"):
		return false
	if best.found:
		await press("SHOW THEM")
	await press("OFFER €%d" % game.market.offers(best)[0]) if game.market.offers(best) and best.patience > 0 else null
	if best.seen or best.blocked or not await press("BUY IT"):
		return false
	count.cars += 1
	await tab(2)
	await press("SWITCH TO THIS CAR", true) # the one that came in last
	milestones.append("day %d: bought a %s for €%d%s" % [game.data.day, game.car_name(), best.price, ", with a fault" if best.item.fault else ""])
	print("  " + milestones[-1])
	await tab(2)
	await press("FAIR", true) # and the old one goes, not the spare
	return true

## What keeps the car alive.
func service() -> void:
	if game.can_race() and game.data.working.is_empty():
		await tab(2)
		await press("FERDI PATCHES")
	if not game.data.working.is_empty():
		return
	var p: Dictionary = game.data.parts
	if p.oil.condition < 32.0 and game.data.cash >= 15:
		await do_job("oil", game.options(game.job("oil")).size() - 1)
	if p.tires.condition < 32.0:
		if not await buy_tires(false):
			await tires_for(game.next_rival())
	for pair in [["belt", 30.0], ["engine", 30.0], ["clutch", 30.0], ["gearbox", 25.0], ["shafts", 25.0]]:
		if game.data.working.is_empty() and game.data.parts[pair[0]].condition < pair[1]:
			var id: String = {engine = "refresh"}.get(pair[0], pair[0])
			var j: Dictionary = game.job(id)
			var price: int = int(j.price) if j.has("price") else int(j.products[0].price)
			if game.data.cash > price + game.labour(j) + 30:
				var all: Array = game.options(j)
				var pick := 0
				while pick < all.size() - 1 and all[pick].get("condition", 100.0) < 50.0: # not another worn one
					pick += 1
				await open(id, pick)
				if await press("FERDI ORDERS") or await press("LET FERDI DO IT"):
					count.ferdi += 1

## Puts the old stuff on makobook.
func clear_out() -> void:
	for i in game.data.stash.duplicate():
		if i.get("job", "") == "tires" and i.condition > 50.0 and game.misfit(i) == "" or game.data.selling.size() >= 6:
			continue
		if i.has("job") and not game.has(game.job(i.job).get("slot", "")) and game.misfit(i) == "":
			continue # still to be fitted
		current_scene._phone.item = i
		current_scene._phone.open("item")
		await settle()
		read(current_scene, "item page")
		if await press("FAIR"):
			count.sold += 1

## Goes where the orange line points. Returns false when there is nothing left to do with it today.
func follow_hint() -> bool:
	var hint: String = game.hint()
	look_at_text(hint, "hint")
	match game.hint_to:
		"race", "sleep", "jobs", "car": return false
		"seats", "spare", "carpet": return game.hours_left() > 0.0 and await do_job(game.hint_to)
		"tune":
			if game.data.tune.pressure <= 1.9 and "can't take" not in hint:
				return false
			await tab(1)
			if not await press("AUTO-TUNE"):
				wrong("there is no AUTO-TUNE button")
			return true
		"ad":
			var ad: Dictionary = game.hint_ad
			if ad.item.has("car"):
				return await shop_for_car(ad)
			current_scene._follow_hint()
			await settle()
			if game.hours_left() < 1.0 or not await press("GO AND LOOK") or ad.found:
				ad.seen = true # not this one
				return true
			if not await press("BUY IT"):
				return false
			return await get_part(ad.item.job)
		"money": return false
		"makobook": return await shop_for_car()
		"tires":
			return await buy_tires(game.road(game.next_rival()).get("loose", false), 1.0 if "Semi" in hint or "only" in hint else 0.85)
		_: return await get_part(game.hint_to)

# --- Racing -----------------------------------------------------------------

func race(i: int) -> bool:
	game.rival = i
	await tab(4)
	read(current_scene, "race page")
	var who: Dictionary = game.foe(i)
	var cash: int = game.data.cash
	var progress := int(game.data.progress)
	var keys: bool = who.get("only_cars", false)
	var b := button("RACE %s%s" % [who.name.to_upper(), " FOR CARS" if keys else "   "])
	if not b:
		wrong("no button to race %s (%s)" % [who.name, game.can_race() if game.can_race() else game.no_bet(i)])
		return false
	b.pressed.emit()
	if keys:
		count.for_cars += 1
		await settle()
		if not await press("PUT YOUR KEYS DOWN") or not await press("RACE FOR THE CARS"):
			wrong("the keys never go on the crate")
			return false
	for k in 600:
		await process_frame
		if current_scene and current_scene.name == "Race" and current_scene.is_node_ready():
			break
		if current_scene and current_scene._talk.visible:
			for l in current_scene._talk._lines: look_at_text(game.fill(l[1]), who.name)
			current_scene._talk._end()
	var r = current_scene
	if not r or r.name != "Race":
		wrong("the race against %s never starts" % who.name)
		return false
	var ai := AiDriver.new(r.player, skill, rng)
	if r._coach:
		ai._launch_rpm = r.player.spec.launch_rpm
	var turned: bool = not r._turn.is_empty()
	var steps := 0
	while r.state != r.State.DONE:
		await physics_frame
		steps += 1
		if steps > 120 * 120:
			wrong("a race against %s takes more than two minutes" % who.name)
			r._give_up()
			break
		var sim = r.player
		if r.state == r.State.BURNOUT:
			r._hud.thumb = 1.0 if sim.heat < 0.85 else 0.0
			continue
		if sim.gear == 0:
			r._hud.thumb = inverse_lerp(sim.spec.idle, sim.spec.limiter, ai._launch_rpm)
			if r.clock >= ai.reaction:
				r._shift()
				ai._pick_shift()
			continue
		r._hud.thumb = move_toward(r._hud.thumb, clampf(1.0 - (sim.slip - ai._slip_target) * 5.0, 0.15, 1.0), 8.0 / 120.0)
		if sim.rpm() >= ai._next_shift and sim.road_rpm() > ai._next_shift * 0.7 and not sim.shifting():
			r._shift()
			ai._pick_shift()
	races += 1
	tried += 1
	for row in r._hud.slip:
		look_at_text("%s %s %s" % [row[0], row[1], row[2]], "time slip")
	look_at_text(r._hud.slip_title + r._hud.advice, "time slip")
	count.rain_on_the_way += int(turned)
	count.broke_down += int(r._broken)
	var won: bool = game.foe(i).get("done", false) if i < 0 else game.data.progress > progress or r._hud.slip_title == "YOU WIN"
	var kind := "money" if i < 0 else "board"
	count[kind] += 1
	count[kind + "_won"] += int(won)
	earned[kind] += int(game.data.cash) - cash
	if OS.get_cmdline_user_args().has("talk=1"):
		print("      %s %-14s %s: me %.2f + %.2f (could be %.2f), they %.2f + %.2f. %s" % ["WON " if won else "lost", who.name, game.mile(i), r._me.get("reaction", 0.0), r._me.get("finish", INF) - r._me.get("reaction", 0.0), r._ideal.finish, r._ai.reaction, r._him.get("finish", INF) - r._ai.reaction, "broke: " + r._failure.slot if r._broken else ""])
	if game.data.cash < cash:
		wrong("a race costs money")
	if i < 0 and won and r._hud.can_repeat:
		wrong("you can win the same money twice")
	if game.data.progress > progress:
		milestones.append("day %2d, race %3d: beat %-14s  %s %s  in a %s, €%d" % [game.data.day, races, who.name, game.mile(i), game.road(i).name.to_lower(), game.car_name() + ("" if game.data.parts.engine.get("engine", "") == game.engine_id(game.data.model, game.data.variant) else " with " + game.data.parts.engine.name) + (" and turbo" if game.has("turbo") else ""), game.data.cash])
		print("  " + milestones[-1])
	for k in 400: # after the race somebody may have something to say
		await process_frame
		if r._talk.visible:
			for l in r._talk._lines: look_at_text(game.fill(l[1]), who.name)
			r._talk._end()
		elif k > 30:
			break
	if is_instance_valid(r) and current_scene == r:
		r._go_home()
	for k in 600:
		await process_frame
		if current_scene and current_scene.name == "Garage" and current_scene.is_node_ready():
			break
	await settle()
	await answer_keys()
	return won

## After a race for cars: take the car home, give Dominik his back, or hand over the keys. The bot always pays.
func answer_keys() -> void:
	for k in 6:
		if not current_scene._popup_shade.visible:
			return
		var answered := false
		for choice in ["GIVE IT BACK", "TAKE IT HOME", "SELL IT ON THE QUAY", "HAND OVER THE KEYS", "OH"]:
			if button(choice):
				count.cars_won += int(choice in ["TAKE IT HOME", "SELL IT ON THE QUAY"])
				count.cars_lost += int(choice == "HAND OVER THE KEYS")
				milestones.append("day %d: %s" % [game.data.day, {"GIVE IT BACK": "gave Dominik his car back", "TAKE IT HOME": "won a car and took it home", "SELL IT ON THE QUAY": "won a car and sold it on the quay", "HAND OVER THE KEYS": "lost a race for cars and handed over the %s" % game.car_name(), "OH": "left a race for cars"}[choice]])
				print("  " + milestones[-1])
				await press(choice)
				answered = true
				break
		if not answered:
			wrong("a question nobody can answer")
			current_scene._popup.hide()
			current_scene._popup_shade.hide()
			return

## Somebody who only races for cars needs a second car at home. The cheapest one will do.
func buy_spare() -> void:
	if not game.data.garage.is_empty() or game.hours_left() < 1.0 or not game.market.room_for_car():
		return
	var cheap: Array = game.data.ads.filter(func(a: Dictionary) -> bool: return a.item.has("car") and game.market.can_message(a) and a.price <= game.data.cash - 300)
	if cheap.is_empty():
		return
	cheap.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.price < b.price)
	current_scene._phone.ad = cheap[0]
	current_scene._phone.go("ad")
	await settle()
	if await press("GO AND LOOK") and await press("BUY IT"):
		count.cars += 1
		milestones.append("day %d: bought a spare %s to put on the crate one day, €%d" % [game.data.day, cheap[0].item.name, cheap[0].price])
		print("  " + milestones[-1])

## On auction days, with money to spare: read the forms and bid on what looks like a car, an engine or parts.
func containers() -> void:
	if game.market.lots().is_empty() or game.data.cash < 4000 or game.hours_left() < 2.0 or game.data.lots.went:
		return
	current_scene._phone.go("quay")
	await settle()
	if not await press("GO TO THE QUAY"):
		return
	var c: Dictionary = game.market.info.containers
	var junk: Array = c.junk.map(func(j: Dictionary) -> String: return j.form)
	for k in game.market.lots().size():
		var lot: Dictionary = game.market.lots()[k]
		var from_cars: bool = lot.country in ["Japan", "Germany"]
		var limit: int = 0 if lot.form in junk else 800 if lot.form in c.parts_forms else 4000 if from_cars and lot.kg >= 850 else 1500 if from_cars and lot.kg <= 450 else 0
		limit = mini(limit, int(game.data.cash) - 2500)
		current_scene._phone._lot = k
		current_scene._phone.open("lot")
		await settle()
		read(current_scene, "container")
		while lot.state == "open":
			var next: int = lot.price + game.market.bid_step(lot.price) if lot.holder else maxi(lot.price, 100)
			if next > limit:
				await press("LET IT GO")
			elif not await press("BID €%d" % next):
				break
		if lot.state == "won":
			var cash: int = game.data.cash
			if await press("PAY €"):
				count.containers += 1
				earned.containers += int(lot.value) - (cash - int(game.data.cash))

func gap(i: int) -> float:
	return game.run_time(true, i, true) - game.run_time(false, i, true)

func night() -> void:
	var start: int = races
	if game.can_race() or game.risk().chance > 0.35:
		return
	for k in 3: # the Board first
		var i: int = game.next_rival()
		if game.can_race() or i != int(game.data.progress) or gap(i) > (0.9 if game.mile(i) == "1/2" else 0.45):
			break
		if game.info.rivals[i].get("only_cars", false) and (game.no_bet(i) or game.bet_gap(i) > -game.edge()): # with the cars that would really be on the crate, and clearly quicker
			break
		if not await race(i) and races - start >= 3:
			break
	if game.data.cash < 8000:
		for k in 3:
			for again in 2:
				if game.can_race() or game.foe(-1 - k).done or gap(-1 - k) > 0.3 or races - start >= 7:
					break
				await race(-1 - k)
	if races == start and game.data.progress > 0 and game.data.cash < 400 and not game.can_race(): # or a rematch, when nothing else goes
		await race(int(game.data.progress) - 1)

# --- The whole game ---------------------------------------------------------

func day() -> void:
	if not game.data.working.is_empty() and not game.data.working.ferdi:
		await tab(0)
		await press("KEEP WORKING")
	await service()
	await clear_out()
	for k in 8:
		if game.car_away() or not game.data.working.is_empty() or not await follow_hint():
			break
	if game.data.progress >= 3 and game.data.working.is_empty() and game.data.cash > 600 and game.data.progress < 11:
		await shop_for_car()
	if game.data.place != "warehouse" and game.data.cash > 3000 or game.data.place == "warehouse" and not game.has_lift() and game.data.cash > 3000:
		current_scene._phone.go("place")
		await settle()
		if not await press("TAKE IT") and not await press("BUY IT"):
			wrong("can't rent the warehouse or buy the lift")
		milestones.append("day %d: %s" % [game.data.day, "bought the lift" if game.has_lift() else "moved to the warehouse"])
		print("  " + milestones[-1])
	if game.info.rivals[game.next_rival()].get("only_cars", false) and game.data.garage.is_empty():
		await buy_spare()
	await containers()
	if game.data.working.is_empty():
		await tires_for(game.next_rival())
	while game.hours_left() >= 1.0: # what is left of the day: money when short, otherwise school
		var poor: bool = game.data.cash < 150 or game.risk().chance > 0.3
		if poor:
			current_scene._phone.go("work")
			await settle()
			var cash: int = game.data.cash
			if await press("DO IT"):
				count.gigs += 1
				earned.gigs += int(game.data.cash) - cash
				continue
		if game.hours_left() < 6.0:
			break
		var lowest: String = "engines" if game.level("engines") <= game.level("mechanics") else "mechanics"
		await tab(3)
		var buttons: Array = current_scene.list.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.text.begins_with("LEARN") and not b.disabled)
		if buttons.is_empty():
			wrong("no lesson although there are %.0f hours left" % game.hours_left())
			break
		var cash_before: int = game.data.cash
		buttons[game.info.trainable.find(lowest)].pressed.emit()
		await settle()
		if game.data.cash != cash_before:
			wrong("Ferdi pays")
		count.lessons += 1
	await night()

func _run(pick: int, days: int, until: int, seed_value: int) -> void:
	await process_frame
	game.new_game()
	game.rng.seed = seed_value
	change_scene_to_file("res://garage/garage.tscn")
	await frames(6)
	await press("START")
	await settle()
	var ad: Dictionary = game.data.ads[pick]
	current_scene._phone.ad = ad
	current_scene._phone.open("ad")
	await settle()
	await press("GO AND LOOK")
	await press("OFFER")
	if not await press("BUY IT") or game.data.choosing:
		wrong("the first car can't be bought")
	print("%s for €%d, €%d left" % [game.car_name(), ad.price, game.data.cash])
	var last := ""
	while game.data.day <= days and game.data.progress < until:
		if int(game.data.day) % 5 == 1:
			await tour()
		if int(game.data.day) % 4 == 0:
			await reload()
		await day()
		if game.data.cash < 0:
			wrong("less than no money: %d" % game.data.cash)
		for slot in game.data.parts:
			if is_nan(game.data.parts[slot].condition) or game.data.parts[slot].condition > 100.0 or game.data.parts[slot].condition < 0.0:
				wrong("%s has a condition of %s" % [slot, game.data.parts[slot].condition])
		var now := "%d %s" % [game.data.progress, game.hint_to]
		stuck_hint[now] = stuck_hint.get(now, 0) + 1
		if OS.get_cmdline_user_args().has("talk=1"):
			print("    day %d €%d %s | %s" % [game.data.day, game.data.cash, game.sky(), game.hint()])
		var was: int = game.data.day
		if not await press("GO TO SLEEP") or game.data.day != was + 1:
			wrong("can't go to sleep")
			game.sleep()
	print("\n%s after %d days, %d races, €%d. Number %d, in a %s" % ["FINISHED" if game.data.progress >= until else "STOPPED", game.data.day, races, game.data.cash, game.my_rank(), game.car_name()])
	print("counted: %s" % JSON.stringify(count))
	print("earned: %s" % JSON.stringify(earned))
	var longest: Array = stuck_hint.keys()
	longest.sort_custom(func(a: String, b: String) -> bool: return stuck_hint[a] > stuck_hint[b])
	print("longest waits: %s" % ", ".join(longest.slice(0, 4).map(func(k: String) -> String: return "%d days at \"%s\"" % [stuck_hint[k], k])))
	for p in problems:
		print("PROBLEM x%d  %s" % [problems[p], p])
	print("NO PROBLEMS" if problems.is_empty() else "%d KINDS OF PROBLEMS" % problems.size())
	for f in [".json", ".bak"]:
		DirAccess.remove_absolute("user://" + SLOT + f)
	quit(0 if problems.is_empty() and game.data.progress >= until else 1)
