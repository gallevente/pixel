extends SceneTree
## Run: godot --headless --path game --script res://test_garage.gd
## In three parts at the same time, half a minute each: add -- basics, -- types or -- later
## Checks jobs, skills, wear, tuning and saving. Never touches the real save.

var failed := 0
var game

func check(ok: bool, what: String) -> void:
	print("  ok   " if ok else "  FAIL ", what)
	if not ok:
		failed += 1

func fresh() -> void:
	game.rng.seed = 5 # before the ads are made as well, so every run is the same
	game.new_game()
	game.skip_choice()
	game.rng.seed = 5

## A fresh part in your hands. option picks the product, or the tire line.
func get_part(id: String, option := 0) -> Dictionary:
	var make := {job = id, product = option}
	if id == "tires": make = {job = id, line = ["dun_season", "han_sport", "toy_semi"][option], size = game.tire_size()}
	elif id == "wheels": make = {job = id, style = ["replica", "original"][option], inch = game.rim_inch()}
	elif game.job(id).get("kit", false): make = {job = id, model = game.data.model}
	var item: Dictionary = game.market.build(make)
	game.data.stash.append(item)
	return item

## Does a job to the end, sleeping when the day runs out.
func finish(id: String, option := 0, ferdi := false) -> Dictionary:
	var j: Dictionary = game.job(id)
	var what: Dictionary = {}
	if j.kind == "part" and (not ferdi or j.has("shop")): # you need to own it first
		what = get_part(id, option)
	else:
		what = game.options(j).filter(func(o: Dictionary) -> bool: return not o.has("uid"))[option]
	if not game.start(j, what, ferdi):
		return {}
	while not ferdi:
		var r: Dictionary = game.work()
		if r: return r
		game.sleep()
	return {}

## Every car a player can own, also the ones that come later.
func cars() -> Array:
	return game.cars.keys().filter(func(id: String) -> bool: return not game.cars[id].get("npc", false))

## Another car with every part in this condition, straight into your hands.
func take(id: String, condition := 90.0) -> void:
	for k in game.CAR_KEYS: game.data[k] = game.make_car(id, "")[k]
	for slot in game.data.parts: game.data.parts[slot].condition = condition

func people_names() -> Dictionary:
	return game.district.people

func time() -> float:
	return game.flawless(game.spec()).finish

func _init() -> void:
	game = load("res://game.gd").new()
	game.can_save = false
	var only := OS.get_cmdline_user_args()
	for part: Callable in [basics, types, later]:
		if only.is_empty() or String(part.get_method()) in only:
			part.call()
	game.free()
	print("FAILED: %d" % failed if failed else "ALL OK")
	quit(1 if failed else 0)

func basics() -> void:
	print("Jobs and skills:")
	fresh()
	var stock := time()
	check(absf(stock - game.flawless(game.base).finish) < 0.15, "a new game drives like the approved Corsetta (%.2f)" % stock)
	check(absf(time() - stock) < 0.001, "asking for the specs twice changes nothing")
	check(finish("seats").fit == 100.0 and game.data.hour == 9.0, "back seats take 1 hour and always turn out fine")
	check(finish("seats").is_empty(), "they can't be removed twice")
	check(game.blocked(game.job("coilovers")).begins_with("Needs Mechanics"), "coilovers are out of reach at level 0")
	check(game.blocked(game.job("intake")) == "Watch a video first", "the intake needs a video first")
	game.study(game.job("intake"))
	check(game.blocked(game.job("intake")) == "", "after the video you can try it")
	check(finish("final", 0, true).is_empty() and not game.car_away(), "Ferdi doesn't work without money")
	game.data.cash = 5000
	finish("final", 0, true)
	check(game.car_away() and game.can_race() != "", "the car is away at Ferdi's")
	game.sleep()
	check(game.has("final") and not game.car_away(), "and back the next morning")
	game.data.hour = 19.0
	finish("carpet")
	check(game.data.day == 3 and "carpet" in game.data.removed, "a job carries over to the next day")

	print("Practice makes perfect:")
	fresh()
	game.data.cash = 100000
	var fits := []
	for i in 60:
		game.data.weather[0] = "dry" # rain costs 10 points, and this is about practice
		fits.append(finish("paint_door_r").fit)
		game.sleep()
		finish("practice_body")
		game.sleep()
	print("  job 1: %s, 5: %s, 15: %s, 60: %s (level %d)" % [game.fit_word(fits[0]), game.fit_word(fits[4]), game.fit_word(fits[14]), game.fit_word(fits[59]), game.level("body")])
	var early: float = (fits[0] + fits[1] + fits[2]) / 3.0 # three at a time, because every job has some luck in it
	var later: float = (fits[5] + fits[6] + fits[7]) / 3.0
	check(early < 35.0 and later > early + 10.0, "after five paint jobs you are better at it (%.0f vs %.0f)" % [later, early])
	check(fits[59] >= 90.0, "it ends up perfect (%.0f)" % fits[59])
	check(game.hours_at(game.job("clutch"), 4) == 12.0 and game.hours_at(game.job("clutch"), 10) == 6.5, "clutch hours match GDD section 7")

	print("Tuned car against the same car untuned:")
	fresh()
	var rows := [["stock", stock]]
	for id in ["seats", "spare", "carpet"]: finish(id)
	rows.append(["no seats, spare or carpet", time()])
	var light: float = time()
	game.data.tune.pressure = 1.5
	rows.append(["+ tire pressure 1.5", time()])
	check(light < stock - 0.1, "free weight loss is faster")
	check(time() < light - 0.05, "softer tires are faster")
	game.data.cash = 9999
	for pair in [["tires", 1], ["intake", 0], ["exhaust", 0], ["coilovers", 0], ["ecu", 0], ["final", 0]]:
		finish(pair[0], pair[1], true)
		while game.car_away(): game.sleep()
		rows.append(["+ " + game.job(pair[0]).name, time()])
	var untuned := time()
	game.auto_tune()
	rows.append(["+ auto-tune", time()])
	for row in rows: print("  %-28s %.2f s" % row)
	var auto := time()
	check(auto < untuned - 0.1, "auto-tune helps (%.2f vs %.2f)" % [auto, untuned])
	check(auto < stock - 1.0, "the whole build is more than a second faster")

	var previous := INF
	for i in game.districts[1].from:
		game.rival = i
		var t: float = game.flawless(game.rival_spec()).finish
		print("  %-10s %.2f s at their best" % [game.info.rivals[i].name, t])
		if game.mile(i) == "1/8":
			check(t < previous, "rivals get faster")
			previous = t
		if i < 4: check(auto < t, "a full Corsetta build can beat this one")
		continue
		previous = t
	game.rival = 0

	print("Best setting per slider (should not sit at the end of the range):")
	for s in game.info.sliders:
		if s.id in ["launch", "boost", "shot"]: continue # the last two are limited by what the other parts can take
		var tune: Dictionary = game.data.tune.duplicate()
		var best := [INF, 0.0]
		var line := ""
		for i in 9:
			tune[s.id] = lerpf(s.min, s.max, i / 8.0)
			var t: float = game.flawless(game.spec(tune)).finish
			line += "  %.2f:%.2f" % [tune[s.id], t]
			if t < best[0]: best = [t, tune[s.id]]
		print("  %-16s best %.2f |%s" % [s.name, best[1], line])
		check(best[1] > s.min and best[1] < s.max, "%s has a sweet spot" % s.name)

	print("Wear and risk:")
	fresh()
	check(game.risk().word == "Safe", "the starting car is safe")
	var rng := RandomNumberGenerator.new()
	rng.seed = 2
	var races := 0
	var upkeep := 0
	var income := 0
	game.data.progress = 3 # rematches against Petra
	game.rival = 2
	while races < 100:
		game.data.day += 1 # a rematch pays once a night
		var sim := CarSim.new(game.spec())
		var ai := AiDriver.new(sim, 0.7, rng)
		var t := -2.0
		while sim.x < 201.0 and t < 60.0:
			t += 1.0 / 120.0
			ai.update(1.0 / 120.0, t)
			sim.step(1.0 / 120.0)
		income += game.after_race(sim, races % 2 == 0, t)
		races += 1
		for pair in [["oil", 0], ["tires", 0], ["belt", 0], ["clutch", 0], ["refresh", 0]]: # replace before it gets risky
			var j: Dictionary = game.job(pair[0])
			if game.data.parts[j.slot].condition < 31.0:
				upkeep += 80 if j.id == "tires" else j.products[pair[1]].price if j.has("products") else j.price
				game.data.parts[j.slot].condition = 100.0
	print("  100 races: earned %d, upkeep %d (%.0f%%), engine at %.0f%%" % [income, upkeep, 100.0 * upkeep / income, game.data.parts.engine.condition])
	check(upkeep < income * 0.25, "upkeep stays below a quarter of the income")
	for slot in game.data.parts: game.data.parts[slot].condition = 80.0
	game.data.parts.belt.condition = 5.0
	check(game.risk().weakest == "belt" and game.risk().word != "Safe", "a worn belt shows up as %s" % game.risk().word)
	game.after_race(CarSim.new(game.spec()), false, 0.0, {slot = "belt", at = 0.5})
	check(game.can_race() != "", "a snapped belt stops the car")
	game.data.cash = 0
	game.ferdi_patch()
	check(game.can_race() == "", "Ferdi gets it going again for free")

	game.data.parts.engine.condition = 10.0
	game.data.cash = 999
	finish("refresh", 0, true)
	while game.car_away(): game.sleep()
	check(game.data.parts.engine.condition == 96.0, "an engine refresh brings it back to 96%")

	print("Makobook:")
	var m = game.market
	var saved := []
	var traps := 0
	var ads := 0
	var gold := 0
	for i in 3000:
		var ad: Dictionary = m.make_ad()
		ads += 1
		var real: float = m.value(ad.item)
		saved.append(real - ad.price)
		if ad.item.fault:
			traps += 1
			if not ad.text.ends_with(m.info.faults[ad.item.fault].clue):
				check(false, "a bad ad without a clue")
		if ad.price < real * 0.45: gold += 1
		if ad.price < 1 or ad.floor > ad.price:
			check(false, "price %s floor %s" % [ad.price, ad.floor])
	saved.sort()
	print("  %d ads: %.0f%% have a hidden fault, %.0f%% are a steal, the middle ad is €%d %s what it is worth" % [ads, 100.0 * traps / ads, 100.0 * gold / ads, absf(saved[ads / 2]), "under" if saved[ads / 2] > 0 else "over"])
	check(traps > ads * 0.15 and traps < ads * 0.4, "some ads are traps, most are not")
	check(gold > ads * 0.01 and gold < ads * 0.15, "real bargains are rare")

	for knows in [false, true]: # does reading up pay off?
		fresh()
		if knows: game.data.threads = m.info.threads.keys()
		var caught := 0
		var bad := 0
		for i in 2000:
			var ad: Dictionary = m.make_ad()
			if not ad.item.fault: continue
			bad += 1
			m.visit(ad)
			if ad.found: caught += 1
		print("  %s: spots %.0f%% of the faults on a visit" % ["after reading the forum" if knows else "knows nothing", 100.0 * caught / bad])
		if knows: check(caught == bad or caught > bad * 0.95, "the forum teaches you to see faults")

	var seen := {fair = 0, low = 0}
	var gone := 0
	for kind in seen:
		for i in 1000:
			var ad: Dictionary = m.make_ad()
			m.offer(ad, int(ad.price * (0.9 if kind == "fair" else 0.5)))
			if ad.seen: seen[kind] += 1
	print("  left on seen: %.0f%% after a fair offer, %.0f%% after a lowball" % [seen.fair / 10.0, seen.low / 10.0])
	check(seen.low > seen.fair * 1.5, "lowballing gets you left on seen")

	fresh()
	var day: Dictionary = game.data
	day.ads = []
	m.fill(1)
	var one: Dictionary = day.ads[0]
	check(not m.buy(one), "you have to go and look before you buy")
	day.cash = 5000
	m.visit(one)
	check(m.buy(one) and day.ads.is_empty() and day.stash.size() == 1 and day.cash == 5000 - int(one.price), "buying moves the part to your stash")
	check(m.order({job = "tires", line = "han_sport", size = game.tire_size()}) and day.stash.size() == 1, "Tunershop orders are not there at once")
	game.sleep()
	check(day.stash.size() == 2 and day.news.any(func(n: String) -> bool: return n.begins_with("Tunershop")), "they arrive the next morning")
	var tires: Dictionary = day.stash.filter(func(i: Dictionary) -> bool: return i.job == "tires" and i.get("line", "") == "han_sport" and i.condition == 100.0)[0]
	var old_name: String = day.parts.tires.name
	game.start(game.job("tires"), tires)
	game.work()
	check(day.parts.tires.name.begins_with("Hankoff Ventoux") and day.stash.any(func(i: Dictionary) -> bool: return i.name == old_name), "fitting them puts the old ones in the stash")
	var before: int = day.cash
	for i in day.stash.duplicate(): m.sell(i, "Cheap")
	for i in 25: game.sleep()
	check(day.selling.is_empty() and day.cash > before, "cheap ads sell in the end (+€%d)" % (day.cash - before))
	check(day.ads.size() >= 4 and day.ads.size() <= 9, "the ad list stays alive (%d ads)" % day.ads.size())

	fresh()
	var blind: Dictionary = m.make_item("clutch", 0, 50.0, "clutch")
	blind.unknown = true
	game.data.parts.clutch = blind
	check(game.risk().word == "Safe" and game.risk().mystery.size() == 1 and game.risks().clutch > 0.0, "the risk meter never gives away a fault you haven't found")
	blind.unknown = false
	check(game.risk().word == "Spicy", "once you know, it does")

	print("Several cars:")
	fresh()
	game.data.cash = 9000
	var offered := {}
	var car_ads := 0
	for i in 2000:
		var a: Dictionary = m.make_ad()
		if a.item.has("car"):
			car_ads += 1
			offered[a.item.car.model] = offered.get(a.item.car.model, []) + [a.price]
	for id in offered:
		offered[id].sort()
		print("  %-9s %3d ads, €%d to €%d, usually €%d" % [id, offered[id].size(), offered[id][0], offered[id][-1], offered[id][offered[id].size() / 2]])
	check(offered.size() == 16 and car_ads > 480 and car_ads < 720, "all sixteen cars of The Blocks turn up (%d of 2000 ads)" % car_ads)
	var mine: float = time()
	var car_ad: Dictionary = m.make_ad()
	while not car_ad.item.has("car") or car_ad.item.car.model != "bayern" or car_ad.item.car.variant != "" or car_ad.item.fault != "": car_ad = m.make_ad()
	game.data.ads = [car_ad]
	m.visit(car_ad)
	check(m.buy(car_ad) and game.cars_owned() == 2, "you can buy a second car")
	check(not m.room_for_car(), "then the driveway is full")
	finish("seats")
	game.switch_car(0)
	check(game.base.name.begins_with("Bayern") and game.data.removed.is_empty() and absf(time() - mine) > 0.3, "switching gives you the other car, with its own parts")
	game.start(game.job("tires"), get_part("tires", 1), true)
	check(game.car_away(), "it goes to Ferdi")
	game.switch_car(0)
	check(not game.car_away() and game.can_race() == "" and "seats" in game.data.removed, "while you race the first car")
	game.sleep()
	check(game.base.name.begins_with("Opal") and game.data.garage[0].working.is_empty() and game.data.garage[0].parts.tires.name.begins_with("Hankoff"), "Ferdi finishes a parked car too")
	var rich: int = game.data.cash
	m.sell_car(0, "Cheap")
	check(game.cars_owned() == 1 and not m.room_for_car(), "a car for sale still takes up space")
	for i in 20: game.sleep()
	check(game.data.cash > rich and m.room_for_car(), "until somebody buys it (+€%d)" % (game.data.cash - rich))
	for id in cars():
		for k in game.CAR_KEYS: game.data[k] = game.make_car(id, "")[k]
		var before_tune := time()
		game.data.cash = 9999
		for pair in [["tires", 1], ["ecu", 0], ["coilovers", 0], ["final", 0]]:
			finish(pair[0], pair[1], true)
			while game.car_away(): game.sleep()
		game.auto_tune()
		check(time() < before_tune - 0.3, "%s: %.2f stock, %.2f with good tires and auto-tune" % [id, before_tune, time()])

	print("Tires, wheels and body kits:")
	fresh()
	game.data.cash = 99999
	var wheels: Node = load("res://models/wheels.glb").instantiate()
	var missing := []
	for id in cars():
		for s in game.cars[id].sizes + [game.cars[id].tire]:
			var d: Dictionary = game.size_of(s)
			if not wheels.find_child("tire_%d_%d_%d" % [d.w, d.a, d.inch]): missing.append(s)
		if not wheels.find_child("rim_" + game.cars[id].rim): missing.append(game.cars[id].rim)
		var kit: Node = load("res://models/%s_kit.glb" % id).instantiate()
		for k in Market.KITS:
			for slot in Market.KITS[k].pieces:
				var piece: Node = kit.find_child(m.build({job = slot, model = id, kit = k}).look)
				if not piece or piece.get_child_count() == 0: missing.append("%s %s %s" % [id, k, slot])
		kit.free()
	for s in ["steel_black", "replica", "original", "mesh"]:
		if not wheels.find_child("rim_" + s): missing.append(s)
	wheels.free()
	check(missing.is_empty(), "every size, rim and kit piece has a model %s" % [missing])

	var gulf: Dictionary = game.make_car("gulf", "")
	for k in game.CAR_KEYS: game.data[k] = gulf[k]
	var floored := func(s: CarSpec) -> float:
		var sim := CarSim.new(s)
		var ai := AiDriver.new(sim, 1.0, RandomNumberGenerator.new())
		var t := -2.0
		while sim.x < 201.168 and t < 60.0:
			t += 1.0 / 120.0
			ai.update(1.0 / 120.0, t)
			if t > 0.0: sim.throttle = 1.0
			sim.step(1.0 / 120.0)
		return t
	print("  Gulf on Hankoff Ventoux:      flawless  floored  style")
	var seen_times := {}
	for s in ["195/60 R15", "195/55 R16", "205/55 R16", "205/45 R17", "225/45 R17", "225/40 R18"]:
		game.data.parts.tires = m.build({job = "tires", line = "han_sport", size = s})
		game.data.parts.erase("wheels")
		if game.size_of(s).inch != 15: game.data.parts.wheels = m.build({job = "wheels", style = "original", inch = game.size_of(s).inch})
		var spec: CarSpec = game.spec()
		seen_times[s] = [game.flawless(spec).finish, floored.call(spec), game.style()]
		print("    %-26s %.2f     %.2f    %d" % ([s] + seen_times[s]))
	check(seen_times["225/45 R17"][0] < seen_times["205/45 R17"][0] and seen_times["205/55 R16"][0] < seen_times["195/55 R16"][0], "wider is quicker in good hands")
	var small: Array = seen_times["195/55 R16"]
	var big: Array = seen_times["205/45 R17"]
	check(big[2] > small[2], "205/45 R17 looks better than 195/55 R16")
	check(small[1] < big[1] - 0.05, "195/55 R16 forgives a heavy foot")
	check(absf(small[0] - big[0]) < 0.25, "and neither is simply faster")

	print("  Brands on the Gulf, 195/60 R15: price, flawless, floored, races until 30%")
	game.data.parts.erase("wheels")
	var ranking := {}
	for l in game.tires.lines:
		game.data.parts.tires = m.build({job = "tires", line = l.id, size = "195/60 R15"})
		var spec: CarSpec = game.spec()
		ranking[l.id] = [game.flawless(spec).finish, floored.call(spec)]
		print("    %-28s €%-4d %.2f  %.2f  %d" % [l.brand + " " + l.name, m.tire_price(l, "195/60 R15"), ranking[l.id][0], ranking[l.id][1], 70.0 / (2.0 * 1.5 * l.wear)])
	check(ranking.lang_sport[0] < ranking.lang_season[0] and ranking.moc_season[0] < ranking.lang_sport[0], "sport beats all-season within a brand, but quality beats a cheap sport tire")
	check(ranking.bad_sport[0] < ranking.vke_sport[0], "Badyear is quicker than Vkedesteion in good hands")
	check(ranking.vke_sport[1] < ranking.bad_sport[1], "Vkedesteion forgives more than Badyear")
	check(ranking.pir_semi[0] < ranking.moc_sport[0], "semi-slicks are the fastest")

	fresh()
	game.data.cash = 99999
	var wrong: Dictionary = m.build({job = "tires", line = "han_sport", size = "195/50 R15"})
	game.data.stash.append(wrong)
	check(game.misfit(wrong).begins_with("Needs 15 inch") and not game.start(game.job("tires"), wrong), "15 inch tires don't go on 14 inch wheels")
	var rims: Dictionary = m.build({job = "wheels", style = "mesh", inch = 15})
	var lonely: Dictionary = m.build({job = "wheels", style = "mesh", inch = 16})
	game.data.stash.append_array([rims, lonely])
	check(game.misfit(lonely).begins_with("Get a set"), "new rims need tires in their size")
	check(game.start(game.job("wheels"), rims) and game.work().size() > 0, "with the right tires they go on")
	check(game.rim_inch() == 15 and game.data.parts.tires.size == "195/50 R15", "rims and tires are swapped together")
	check(game.data.stash.any(func(i: Dictionary) -> bool: return i.name.begins_with("Stock wheels")) and game.data.stash.any(func(i: Dictionary) -> bool: return i.name.begins_with("Tired")), "the old set is kept")
	var too_big: Dictionary = m.build({job = "wheels", style = "mesh", inch = 18})
	check(game.misfit(too_big).contains("don't fit"), "18 inch wheels don't fit a Corsetta")
	var foreign: Dictionary = m.build({job = "lip", model = "bayern"})
	check(game.misfit(foreign) == "Made for the Bayern", "a Bayern lip only fits a Bayern")
	var plain: int = game.style()
	for slot in ["lip", "skirts", "diffuser", "wing"]:
		finish(slot, 0, true)
		while game.car_away(): game.sleep()
	check(game.style() > plain + 20, "a full kit turns heads (style %d to %d)" % [plain, game.style()])
	kits()
	var sim_done := CarSim.new(game.spec())
	game.rival = 0
	check(game.after_race(sim_done, true, 0.0) > 60 and game.crowd > 0, "and the crowd tips €%d on a €90 win" % game.crowd)

	print("The Board:")
	fresh()
	check(game.my_rank() == 0 and game.can_challenge(0) and not game.can_challenge(1), "you start unranked and can only challenge Dominik")
	var people: Node = load("res://models/people.glb").instantiate()
	var speakers := []
	for r in game.info.rivals:
		for part in ["before", "beaten", "wins"]:
			if r[part].is_empty(): speakers.append("%s has nothing to say: %s" % [r.name, part])
			for l in r[part]:
				if not game.district.people.has(l[0]) or not people.find_child(l[0]): speakers.append(l[0])
		if r.has("rims") and game.rival_state(r).parts.get("tires", {}).is_empty(): speakers.append("%s: no tires for those rims" % r.name)
	for k in game.district.story:
		for l in game.district.story[k]:
			if not people.find_child(l[0]): speakers.append(l[0])
	people.free()
	check(speakers.is_empty(), "everyone has a face, lines and fitting wheels %s" % [speakers])
	check(game.story().size() > 0 and game.story().is_empty(), "each scene plays once")
	var dummy := CarSim.new(game.spec())
	game.rival = 0
	var first: int = game.after_race(dummy, true, 14.0)
	check(game.climbed and game.my_rank() == 50 and first == 90, "beating Dominik makes you number 50")
	check(game.after_race(dummy, true, 14.0) == 45 and not game.climbed and game.data.progress == 1, "a rematch pays half and moves nobody")
	check(game.after_race(dummy, false, 14.0) > 0 and game.data.progress == 1, "losing costs no place")
	check(game.after_race(dummy, true, 14.0) == 0 and game.after_race(dummy, false, 14.0) == 0, "one rematch and one lost race a night pay, so the Board can't be spammed")
	game.data.day += 1
	check(game.prize() == 45, "tomorrow they pay again")
	game.rival = game.districts[1].from - 1
	game.data.progress = game.rival
	check(game.distance() == game.QUARTER and game.after_race(dummy, true, 17.0) >= 1500, "Kevin races a quarter mile and pays €1500")
	check(game.my_rank() == 40 and game.data.stash.any(func(i: Dictionary) -> bool: return i.name.contains("subwoofer")) and game.data.best_quarter == 17.0, "and you get number 40 and the subwoofer")

	print("Nobody talks about a car you don't have:")
	var wrong_lines := []
	var cases := []
	for d in game.districts:
		var all := [] # [where, lines, the car this person drives]
		for k in d.story: all.append(["story " + k, d.story[k], ""])
		all.append(["intro", d.get("intro", []), ""])
		for case in d.get("special", {}):
			cases.append(case)
			for k in d.special[case]: all.append(["story %s, %s" % [k, case], d.special[case][k], ""])
		for r in d.racers + [d.boss]:
			for what in ["before", "beaten", "wins"]: all.append(["%s %s" % [r.id, what], r[what], r.model])
			for case in r.get("special", {}):
				cases.append(case)
				for what in r.special[case]:
					if not r.has(what): wrong_lines.append("%s has no lines called %s" % [r.id, what])
					all.append(["%s %s, %s" % [r.id, what, case], r.special[case][what], r.model])
		for scene in all:
			for l in scene[1]:
				if not people_names().has(l[0]): wrong_lines.append("%s: nobody is called %s" % [scene[0], l[0]])
				for id in cars(): # say {car} instead. Only your opponent's own car may be named, and Kevin's is talked about
					if game.variants[id].short in l[1] and id != scene[2] and not (id == "gulf" and "his Gulf" in l[1]):
						wrong_lines.append("%s names a %s: %s" % [scene[0], game.variants[id].short, l[1]])
				if "{" in l[1].replace("{car}", ""): wrong_lines.append("%s: unknown word in brackets" % scene[0])
	check(wrong_lines.is_empty(), "no line names a car you may not have %s" % [wrong_lines])
	var known := ["seats in", "gravel tires", "nice paint", "swapped", "more cars", "quick", "welshed", "junior back", "junior kept", "junior home"]
	check(cases.all(func(case: String) -> bool: return Array(case.split("|")).all(func(c: String) -> bool: return c in known or (c.get_slice(" ", 0) in ["bought", "drives"] and game.cars.has(c.get_slice(" ", 1))))), "every condition exists: %s" % [cases])

	fresh()
	var said := func(lines: Array) -> String: return " / ".join(lines.map(func(l: Array) -> String: return game.fill(l[1])))
	for id in cars():
		take(id)
		game.data.progress = 4
		game.data.heard = []
		var talk: String = said.call(game.story())
		if not game.variants[id].short in talk or "{" in talk: check(false, "after four wins in a %s: %s" % [id, talk])
	var dominik: Dictionary = game.info.rivals[0]
	var steve: Dictionary = game.info.rivals[3]
	for f in m.info.first.ads: # as you buy them, and after painting over the joke
		var starter: Dictionary = m.first_ad(f).item.car
		for k in game.CAR_KEYS: game.data[k] = starter[k]
		var funny: String = said.call(game.lines_of(dominik, "before"))
		for panel in ["hood", "door_r", "body"]: game.data.paint[panel] = {color = "3a64a8", quality = 20.0, seed = 1.0}
		var blue: String = said.call(game.lines_of(dominik, "before"))
		if funny == blue or not game.variants[f.model].short in blue: check(false, "Dominik about a repainted %s: %s" % [f.model, blue])
		if ("Same car" in said.call(game.lines_of(steve, "before"))) != (f.model == "corsetta"): check(false, "Steve about a %s" % f.model)
	game.data.progress = 4 # the blue Loganov that this was found with
	game.data.heard = []
	var found_bug: String = said.call(game.story())
	check("Loganov won't be enough" in found_bug and not "Corsetta" in found_bug, "a blue Loganov after Steve: %s" % found_bug)
	take("audax")
	for k in game.CAR_KEYS: game.data[k] = game.make_car("audax", "", 80.0, "audax42")[k]
	game.data.heard = []
	check("carry you a good bit further" in said.call(game.story()), "nobody calls 344 hp too slow")
	take("swallow")
	game.data.heard = []
	game.data.garage = [game.make_car("gulf", "")]
	check("other one" in said.call(game.story()), "with two cars you are not told to buy a second one")
	var zone_at: int = game.districts[1].from
	check("back seats in" in said.call(game.lines_of(game.info.rivals[2], "beaten")), "Petra sees the seats")
	game.data.removed = ["seats"]
	check("took the seats out" in said.call(game.lines_of(game.info.rivals[2], "beaten")), "and sees when they are gone")
	var pavel: Dictionary = game.info.rivals[zone_at + 1]
	check("road tires" in said.call(game.lines_of(pavel, "before")), "Pavel laughs at road tires")
	game.data.parts.tires = m.build({job = "tires", line = "moc_loose", size = game.tire_size()})
	check("Gravel tires" in said.call(game.lines_of(pavel, "before")), "but not at gravel tires")
	check(m.build({job = "wing", model = "bayern"}).name.ends_with("(Bayern)") and m.build({job = "lip", model = "volta"}).name.ends_with("(Volta)"), "parts are named after the car, not after a number")

	print("Weather and places:")
	fresh()
	var dry: float = game.flawless(game.spec(), game.EIGHTH, 1.0).finish
	var wet: float = game.flawless(game.spec(), game.EIGHTH, game.grip_on(game.info.roads.asphalt, {}, game.district.weather.damp.wet, "damp")).finish
	check(wet > dry + 0.1, "rain is slower (%.2f against %.2f)" % [wet, dry])
	var paint: Dictionary = game.job("paint_hood")
	var dry_hours: float = game.my_hours(paint)
	game.data.weather[0] = "damp"
	check(game.my_hours(paint) == dry_hours * 1.5, "rain on the driveway slows you down")
	check(not game.move_to("warehouse"), "no money, no warehouse")
	game.data.cash = 2500
	var clutch: Dictionary = game.job("clutch")
	check(game.move_to("warehouse") and game.data.cash == 500 and game.my_hours(paint) == dry_hours and game.car_limit() == 4, "the warehouse is dry and holds four cars")
	var on_stands: float = game.my_hours(clutch)
	check(game.missing_tool(clutch) == "stands" and not game.buy_tool("lift"), "no stands and no money for a lift")
	game.data.cash = 1000
	check(game.buy_tool("lift") and game.data.cash == 100 and game.missing_tool(clutch) == "", "with a lift you need no stands")
	check(absf(game.my_hours(clutch) - on_stands * 2.0 / 3.0) < 0.3 and game.my_hours(paint) == dry_hours, "it saves a third, but only under the car (%.1f h instead of %.1f)" % [game.my_hours(clutch), on_stands])
	var kinds := {}
	for i in 200:
		game.sleep()
		kinds[game.data.weather[0]] = kinds.get(game.data.weather[0], 0) + 1
	check(kinds.size() == 3 and kinds.dry > kinds.damp, "the weather changes: %s" % [kinds])

## The factory types of every car.
func types() -> void:
	var m = game.market
	print("Factory types:")
	fresh()
	var count := 0
	for id in cars():
		var rare := 0.0
		var all := 0.0
		var quickest := ["", 99.0]
		for type in game.variants[id].types:
			count += 1
			var t: Dictionary = game.variants[id].types[type]
			var car: Dictionary = game.make_car(id, "", 70.0, type)
			for k in game.CAR_KEYS: game.data[k] = car[k]
			var s: CarSpec = game.spec()
			var e: Dictionary = game.engine_of()
			if e.has("hp") and absf(game.power(s) - e.hp[0]) > e.hp[0] * 0.03 + 4.0 * 0.5: check(false, "%s should have %d hp, has %d" % [game.car_name(), e.hp[0], game.power(s)])
			if game.misfit({job = "swap", engine = game.engine_id(id, type), model = id}) != "": check(false, "%s: its own engine does not fit" % game.car_name())
			if not game.can_race() == "" or game.risk().word != "Safe": check(false, "%s breaks down by itself" % game.car_name())
			game.data.parts.tires = m.build({job = "tires", line = "bad_sport", size = game.cars[id].tire}, 90.0)
			var quarter: float = game.flawless(game.spec(), game.QUARTER).finish
			if quarter < quickest[1]: quickest = [game.car_name(), quarter]
			all += t.weight
			if game.power(s) > game.power(game.specs[id]) * 1.5: rare += t.weight
		print("  %2d types of %-16s the quickest: %s, %.2f s on sport tires" % [game.variants[id].types.size(), game.variants[id].title, quickest[0], quickest[1]])
		check(all > 48.0 and all < 52.0 and rare <= all * 0.21, "%s: strong ones are rare (%.0f%%)" % [id, rare / all * 100.0])
	check(count > 90, "%d types to find" % count)
	fresh()
	var plain_alba: Dictionary = game.make_car("alba", "", 60.0)
	var gtx: Dictionary = game.make_car("alba", "", 60.0, "alba32")
	check(game.car_name(gtx) == "Alba Romera 174 GTX 3.2 V6" and game.car_price(gtx) > game.car_price(plain_alba) * 3.0, "a GTX is worth €%d, the 1.6 €%d" % [game.car_price(gtx), game.car_price(plain_alba)])
	gtx.parts.engine = plain_alba.parts.engine
	check(game.car_price(gtx) == game.car_price(plain_alba), "but not without its V6")
	plain_alba.parts.engine = m.build({job = "swap", engine = "alba32"})
	check(game.car_price(plain_alba) < 1600.0, "and a swap does not turn a 1.6 into a collector's car")
	check(game.factory(game.make_car("gulf", "", 60.0, "volk32")).drive == CarSpec.Drive.ALL and game.factory(game.make_car("audax", "", 60.0, "audax16")).drive == CarSpec.Drive.FRONT, "the R drives all four wheels, a plain Audax only two")
	var lucky := []
	var games := 400
	var found := 0
	var afford := 0
	for round in games: # about thirty days of looking at makobook
		var here := false
		var cheap := false
		for i in 130:
			var ad: Dictionary = m.make_ad()
			if ad.item.has("car") and game.power(game.factory(ad.item.car)) >= 200:
				here = true
				cheap = cheap or (ad.floor < 2500 and ad.item.fault == "")
				if ad.floor < 2500 and ad.item.fault == "": lucky.append("%s for €%d" % [ad.item.name, ad.floor])
		found += int(here)
		afford += int(cheap)
	print("  in 30 days: a chance of %d%% to see a car with 200 hp or more, %d%% that a healthy one can be had for under €2500" % [found * 100 / games, afford * 100 / games])
	print("  luckiest finds: %s" % ", ".join(lucky.slice(0, 5)))
	check(found > games * 0.3 and afford > games * 0.05 and afford < games * 0.5, "luck exists, but you can't count on it")

## Everything from chapter two on, money, hints and saving.
func later() -> void:
	var m = game.market
	print("Chapter two, engines:")
	fresh()
	for id in game.engines:
		var e: Dictionary = game.engines[id]
		var hp := 0.0
		for p in e.curve: hp = maxf(hp, p[0] * p[1] / 7023.0)
		var users: Array = cars().filter(func(c: String) -> bool: return id in game.cars[c].swaps)
		if (users.is_empty() and not e.get("unique", false)) or e.curve[-1][0] < e.limiter or e.strength < 1.2 * e.curve.reduce(func(b: float, p: Array) -> float: return maxf(b, p[1]), 0.0):
			check(false, "%s: nobody uses it, the curve stops early or it is too weak" % id)
	for id in cars():
		take(id)
		var stock_hp: int = game.power(game.spec())
		var stock_time: float = game.flawless(game.spec(), game.QUARTER).finish
		var line := "  %-9s %3d hp %.2f" % [id, stock_hp, stock_time]
		for engine in game.cars[id].swaps:
			if game.engines[engine].power < stock_hp * 1.3: continue
			take(id)
			game.data.parts.engine = m.build({job = "swap", engine = engine}, 90.0)
			var t: float = game.flawless(game.spec(), game.QUARTER).finish
			line += "   %s %d hp %.2f" % [engine, game.power(game.spec()), t]
			if t > stock_time - 0.4: check(false, "%s in a %s is hardly faster" % [engine, id])
		print(line)
	check(true, "every engine fits somewhere and makes its car clearly faster")

	fresh()
	check(not game.unlocked(game.job("swap")) and not game.unlocked(game.job("turbo")) and game.market_cars().size() == 16, "none of it shows up in The Blocks")
	var zone: int = game.districts[1].from
	game.data.progress = zone
	game.data.cash = 20000
	check(game.market_cars().size() == 21 and "volta" in game.market_cars() and "truck" not in game.market_cars(), "afterwards the Volta and the big sedans are for sale, and the truck is not")
	var steps := []
	for p in range(zone, 21):
		game.data.progress = p
		steps.append(game.market_cars().size())
	game.data.progress = zone
	check(steps == [21, 21, 22, 22, 23, 24, 24, 25, 25, 25], "and there is always something new to save for: %s" % [steps])
	var keep: Dictionary = game.data.duplicate(true)
	trims()
	game.data.merge(game.make_car("evo", "", 80.0), true)
	check(game.has("wing") and game.data.parts.wing.condition > 0.0 and game.rival_state({model = "evo"}).parts.has("wing"), "an Evo comes with its wing")
	game.data = keep
	var types := {}
	for i in 3000:
		var ad: Dictionary = m.make_ad()
		types[ad.item.get("job", "car")] = types.get(ad.item.get("job", "car"), 0) + 1
	check(types.get("swap", 0) > 150 and types.get("turbo", 0) > 60, "engines and turbos turn up on makobook (%d and %d of 3000 ads)" % [types.get("swap", 0), types.get("turbo", 0)])
	var swap: Dictionary = game.job("swap")
	var v6: Dictionary = m.build({job = "swap", engine = "alba32"})
	check(game.misfit(v6).begins_with("Nobody"), "an Alba V6 does not go in a Corsetta: %s" % game.misfit(v6))
	game.data.stash.append(v6)
	check(game.options(swap).all(func(o: Dictionary) -> bool: return o.get("engine", o.get("make", {}).get("engine", "")) in game.cars.corsetta.swaps), "and is not offered either")
	check(game.blocked(swap).begins_with("Needs Engines"), "a beginner can't swap an engine")
	game.data.skills.engines.level = 5
	check(game.blocked(swap) == "Needs: Engine hoist", "without a hoist it doesn't happen")
	var money: int = game.data.cash
	game.rent_tool("hoist")
	check(game.blocked(swap) == "" and game.data.cash == money - 25, "you can rent one for a day")
	var bolt: Dictionary = m.build({job = "swap", engine = "opal18"}, 70.0)
	var mounts: Dictionary = m.build({job = "swap", engine = "opal20t"}, 70.0)
	check(game.extra_cost(bolt) == 0 and game.extra_cost(mounts) == 240 and game.my_hours(swap, mounts) == game.my_hours(swap, bolt) * 1.5, "an engine that needs mounts costs more and takes longer")
	game.data.stash = [bolt]
	var slow: float = time()
	var old_engine: String = game.data.parts.engine.name
	var paid: int = game.data.cash
	check(game.start(swap, bolt), "the swap starts")
	var rest := {}
	while not rest:
		rest = game.work()
		if not rest: game.sleep()
	check(game.data.cash < paid, "a job of two days pays the rent twice (€%d)" % (paid - game.data.cash))
	check(game.engine_of().name == "Opal 1.8 16V" and time() < slow - 1.0, "with another engine it is a different car (%.2f to %.2f)" % [slow, time()])
	check(game.data.parts.gearbox.name.contains("Opal 1.8") and game.spec().gears.size() == 5 and absf(game.data.tune.final - 3.74) < 0.001, "the gearbox came along")
	var back: Dictionary = game.data.stash.filter(func(i: Dictionary) -> bool: return i.name == old_engine)[0]
	check(game.misfit(back) == "" and m.value(back) > 0.0 and back.has("photo"), "the old engine is yours, worth about €%d" % m.value(back))
	take("gulf")
	check(game.misfit(back).begins_with("Came out of"), "and only fits the car it came from")
	take("corsetta", 60.0)
	game.data.stash = [back]
	game.data.rented.hoist = game.data.day
	game.start(swap, back)
	while not game.work(): game.sleep()
	check(game.engine_of().is_empty() and absf(time() - slow) < 0.6, "you can put it back")
	game.data.tools.append("hoist") # bought, after renting it twice
	var rented: int = game.data.rented.hoist
	bolt = m.build({job = "swap", engine = "opal18"}, 70.0)
	game.data.stash = [bolt]
	check(game.start(swap, bolt), "once more, with a hoist of your own")
	while not game.work(): game.sleep()
	check(game.data.day > rented and game.data.rented.hoist == rented, "and nobody asks rent for that")

	fresh()
	game.data.progress = zone
	var v6_car: Dictionary = game.make_car("alba", "", 80.0, "alba32")
	for k in game.CAR_KEYS: game.data[k] = v6_car[k]
	game.data.cash = 9999
	check(game.options(swap).is_empty(), "nobody rebuilds an engine weaker than the V6 you have")
	var swapped: Dictionary = game.make_car("alba", "", 60.0)
	swapped.parts.engine = m.build({job = "swap", engine = "alba32"})
	for k in game.CAR_KEYS: game.data[k] = swapped[k]
	game.data.parts.engine = {name = "Stock engine", condition = 70.0, fit = 100.0}
	var choice: Array = game.options(swap)
	check(choice.size() > 5 and choice[0].price < choice[-1].price, "for a 1.6 there are %d, from €%d to €%d" % [choice.size(), choice[0].price, choice[-1].price])

	print("Chapter two, turbos:")
	take("civet")
	game.data.cash = 20000
	game.data.skills.engines.level = 6
	var turbo: Dictionary = game.job("turbo")
	check(game.blocked(turbo).begins_with("Needs this first"), "first the ECU, then the turbo")
	game.data.parts.ecu = m.build({job = "ecu", product = 0})
	game.auto_tune()
	var blown := {}
	var plain_time: float = time()
	var plain_hp: int = game.power(game.spec())
	for kit in 2:
		game.data.parts.turbo = m.build({job = "turbo", product = kit})
		game.data.tune.boost = game.data.parts.turbo.effects.boost
		blown[kit] = [game.power(game.spec()), game.risk()]
	check(blown[0][0] > plain_hp * 1.2 and blown[1][0] > blown[0][0], "a turbo gives power: %d, small kit %d, big kit %d hp" % [plain_hp, blown[0][0], blown[1][0]])
	check(blown[1][1].word == "Stupid" and blown[1][1].weakest == "engine", "full boost on a stock engine is stupid")
	game.auto_tune()
	check(game.data.tune.boost > 0.2 and game.risk().word == "Safe" and time() < plain_time - 0.2, "auto-tune finds a safe %.1f bar (%.2f to %.2f)" % [game.data.tune.boost, plain_time, time()])
	var wear := []
	for boost in [0.3, 1.5]:
		game.data.parts.engine.condition = 90.0
		game.data.tune.boost = boost
		game.rival = 0
		game.after_race(CarSim.new(game.spec()), false, 0.0)
		wear.append(90.0 - game.data.parts.engine.condition)
	check(wear[1] > wear[0] * 2.0, "too much boost eats the engine (%.1f%% instead of %.1f%% per race)" % [wear[1], wear[0]])
	take("corsetta")
	game.data.parts.engine = m.build({job = "swap", engine = "opal20t"}, 90.0)
	check(game.risk().weakest == "shafts" and game.risk().word != "Safe", "the 2.0 Turbo is too much for Corsetta driveshafts")
	game.data.parts.shafts = m.build({job = "shafts", product = 1})
	check(game.risk().word == "Safe", "forged ones hold it")

	print("Chapter two, roads and weather:")
	fresh()
	game.data.progress = zone
	var dry_grip := {}
	for r in game.info.roads:
		var road: Dictionary = game.info.roads[r]
		var row := []
		for l in ["bad_sport", "pir_semi", "bad_rain", "moc_loose"]:
			var tire: Dictionary = m.build({job = "tires", line = l, size = "165/65 R14"}).effects
			row.append([tire.grip * game.grip_on(road, tire, 0.0, "dry"), tire.grip * game.grip_on(road, tire, 1.0, "storm")])
		dry_grip[r] = row
		print("  %-9s sport %.2f / %.2f   semi %.2f / %.2f   rain %.2f / %.2f   gravel %.2f / %.2f   (dry / soaked)" % [r, row[0][0], row[0][1], row[1][0], row[1][1], row[2][0], row[2][1], row[3][0], row[3][1]])
	check(dry_grip.asphalt[1][0] > dry_grip.asphalt[0][0] and dry_grip.asphalt[0][0] > dry_grip.asphalt[2][0], "dry road: semi-slicks, then sport, then rain tires")
	check(dry_grip.asphalt[2][1] > dry_grip.asphalt[0][1] * 1.15 and dry_grip.asphalt[1][1] < dry_grip.asphalt[0][1], "soaked road: the other way round")
	check(dry_grip.gravel[3][0] > dry_grip.gravel[0][0] * 1.2, "gravel tires for gravel")
	game.data.weather = ["dry", "dry"]
	game.data.turns = [[{at = 50.0, to = "storm"}, {at = 110.0, to = "dry"}], []]
	check(game.sky(40.0) == "dry" and game.sky(50.0) == "storm" and game.sky(200.0) == "dry", "the sky turns when the forecast says so")
	check(game.wetness(50.0) == 0.0 and game.wetness(60.0) == 1.0 and game.wetness(110.0) == 1.0 and absf(game.wetness(140.0) - 0.5) < 0.01 and game.wetness(175.0) == 0.0, "it gets wet fast and dries slowly")
	check(game.forecast() == "Dry. Then heavy rain from 20:50, dry from 21:50", "the Board says: %s" % game.forecast())
	game.wait()
	check(game.data.minute == 20.0 and game.data.hour == 20.0 and game.night_time() == "20:20", "waiting takes 20 minutes")
	var turned := 0
	for i in 200:
		game.sleep()
		for turn in game.data.turns[0]:
			if fmod(turn.at, 20.0) != 10.0: check(false, "a change between two races: %s" % turn.at)
		turned += int(not game.data.turns[0].is_empty())
	check(turned > 100 and turned < 190, "on %d of 200 nights the weather turns" % turned)
	var calm: Dictionary = game.flawless(game.spec(), game.QUARTER)
	var caught: Dictionary = game.flawless(game.spec(), game.QUARTER, 1.0, {at = 100.0, grip = 0.3})
	check(caught.finish >= calm.finish, "rain on the way never makes you faster")

	print("Chapter two, the Board:")
	fresh()
	game.data.progress = zone - 1
	game.rival = zone - 1
	game.after_race(CarSim.new(game.spec()), true, 17.0)
	check(game.next_rival() == zone - 1 and not game.can_challenge(zone) and game.hint().contains("tomorrow"), "after Kevin: %s" % game.hint())
	check(game.story().size() > 0 and game.story().is_empty(), "his last scene plays, and the next one waits")
	game.sleep()
	check(game.can_challenge(zone) and game.rival == zone and game.rank_of(zone) == 39, "the next morning you can race Jana, number 39")
	check(game.story()[0][0] == "mia", "and Mia shows you round")
	check(game.can_challenge(3), "The Blocks stays open")
	var total := 0
	var last := 0
	for i in range(zone, game.districts[2].from):
		game.rival = i
		if game.info.rivals[i].prize <= last: check(false, "prizes go up")
		last = game.info.rivals[i].prize
		total += last
		game.data.progress = i
		game.after_race(CarSim.new(game.spec()), true, 20.0)
	check(game.my_rank() == 30 and game.data.stash.any(func(i: Dictionary) -> bool: return i.name.contains("air horn")), "number 30, and the horn. First wins pay €%d together" % total)
	check(game.hint().begins_with("Industrial zone is yours"), "then: %s" % game.hint())
	check(game.data.best > 0.0 and game.data.best_quarter > 0.0 and game.data.best_half > 0.0, "every distance has its own record")
	for k in game.districts[1].story:
		if int(k) <= zone or int(k) > game.info.rivals.size(): check(false, "story %s never plays" % k)

	print("Chapter two, who can win:")
	for build in [["bayern", ""], ["swallow", "suzumi13"], ["bayern", "bayern28"], ["corsetta", "opal20t"]]:
		var gaps := []
		for i in range(zone, game.districts[2].from):
			take(build[0])
			game.data.removed = ["seats", "spare", "carpet"]
			if build[1]: game.data.parts.engine = m.build({job = "swap", engine = build[1]}, 80.0)
			for pair in [["clutch", 2], ["shafts", 1], ["intake", 0], ["exhaust", 0], ["ecu", 0], ["coilovers", 0]]:
				game.data.parts[pair[0]] = m.build({job = pair[0], product = pair[1]}, 90.0)
			game.data.parts.tires = m.build({job = "tires", line = "moc_loose" if game.road(i).get("loose", false) else "bad_sport", size = game.cars[build[0]].tire}, 80.0)
			game.auto_tune()
			gaps.append(game.run_time(true, i) - game.run_time(false, i))
		print("  %-9s %-9s %s" % [build[0], build[1], " ".join(gaps.map(func(g: float) -> String: return "%+.2f" % g))])
		if not build[1]:
			check(gaps[0] < 0.35 and gaps[-1] > 2.0, "bolt-on parts get you in, but not far")
		elif build[1] == "opal20t":
			check(gaps.all(func(g: float) -> bool: return g < 0.9), "a Corsetta with the big engine can beat nearly everybody")

	print("Old wheels go back on:")
	fresh()
	game.data.parts.wheels = m.build({job = "wheels", style = "replica", inch = game.rim_inch()}, 80.0)
	game.data.parts.erase("wheels")
	game._take_off(game.job("wheels"))
	var born: Dictionary = game.data.stash.pop_back()
	game.data.parts.wheels = born
	check(game.style() >= 0 and game.rim(born.style).name != "" and game.run_time(true, 0) > 0.0, "the wheels it was born with: %s" % born.name)

	print("The hint never runs out of ideas:")
	fresh()
	game.data.merge(game.make_car("gulf", "", 90.0), true)
	game.data.merge({progress = 19, boss_day = 0, cash = 20000, removed = ["seats", "spare", "carpet"], ads = []}, true)
	game.data.weather[0] = "dry"
	for make in [{job = "intake", product = 0}, {job = "exhaust", product = 0}, {job = "ecu", product = 0}, {job = "coilovers", product = 0}, {job = "final", product = 0}, {job = "turbo", product = 1}, {job = "tires", line = "toy_semi", size = game.tire_size()}, {job = "swap", engine = "volk18t"}]:
		game.data.parts[game.job(make.job).slot] = m.build(make, 90.0).merged({fit = 90.0})
	game.auto_tune()
	var idea: String = game._idea()
	check(game.hint_to == "swap", "everything fitted: %s" % idea)
	game.data.parts.engine = m.build(game.options(game.job("swap"))[-1].make, 90.0).merged({fit = 90.0})
	idea = game._idea()
	check(game.hint_to == "makobook" and game.options(game.job("swap")).is_empty(), "the strongest engine too: %s" % idea)
	game.data.parts.tires.condition = 45.0
	idea = game._idea()
	check(game.hint_to == "tires" and "45%" in idea, "worn parts first: %s" % idea)
	game.data.parts.tires.condition = 90.0
	var dear: Dictionary = {}
	while not dear.get("item", {}).has("car"):
		dear = m.make_ad()
	dear.item = m.car_item(game.make_car("avantgard", "", 70.0, "merk63v"))
	dear.merge({price = 15000, seen = false, found = false}, true)
	game.data.ads = [dear]
	idea = game._idea()
	check(game.hint_to == "ad" and "Avantgard" in idea, "and it sees the one that is better: %s" % idea)
	game.data.ads = []

	fresh()
	game.data.parts.belt.condition = 8.0
	check("timing belt" in game.hint() and game.hint_to == "belt", "it warns before something breaks: %s" % game.hint())
	game.data.parts.belt.condition = 80.0
	game.data.progress = 11
	for slot in ["shafts", "engine"]: # what came off is not what you want back
		var taken: Dictionary = game.data.parts[slot].merged({uid = 900, job = "swap" if slot == "engine" else slot, engine = "", model = game.data.model, condition = 5.0}, true)
		game.data.stash.append(taken)
	check(game.options(game.job("shafts"))[0].has("order") and game.options(game.job("shafts"))[-1].has("uid") and game.options(game.job("swap"))[0].has("order"), "broken parts are never picked for you")
	game.data.stash.clear()
	for slot in game.info.slots:
		game.hint_to = {engine = "refresh"}.get(slot, slot)
		if not game.job(game.hint_to): check(false, "no job to repair the %s" % slot)

	fresh()
	game.data.merge({progress = 14, cash = 9000, place = "warehouse"}, true)
	game.data.parts.ecu = m.build({job = "ecu", product = 0}, 90.0).merged({fit = 90.0}) # a turbo needs one
	game.data.tune.boost = 0.0
	game.auto_tune() # before there is a turbo
	var without: int = game.power(game.spec())
	finish("turbo", 0, true)
	while game.car_away(): game.sleep()
	check(game.data.tune.boost > 0.05 and game.power(game.spec()) > without + 5, "a new turbo works right away: %.1f bar, %d hp instead of %d" % [game.data.tune.boost, game.power(game.spec()), without])
	game.data.merge(game.make_car("civet", "", 90.0), true) # on gravel, with gravel tires, it must not send you back to road tires
	game.data.removed = ["seats", "spare", "carpet"]
	game.data.progress = 18
	game.data.parts.tires = m.build({job = "tires", line = "dun_loose", size = game.tire_size()}, 90.0).merged({fit = 100.0})
	idea = game._idea()
	check(game.road(18).get("loose", false) and game.hint_to not in ["tires", "ad"], "gravel tires on gravel are fine: %s" % idea)

	print("Is flipping parts a money machine?")
	var profit := 0
	for round in 5:
		fresh()
		game.rng.seed = round
		game.data.threads = m.info.threads.keys()
		for d in 20: # an expert who visits the best looking ads all day and resells at a fair price
			for ad in game.data.ads.duplicate():
				if game.hours_left() >= 1.0 and not ad.seen and m.value(ad.item, ad.claim) > ad.price:
					m.visit(ad)
					if m.value(ad.item) > ad.price * 1.1 and m.buy(ad): pass
			for i in game.data.stash.duplicate(): m.sell(i, "Fair")
			game.sleep()
		for i in 15: game.sleep()
		profit += game.data.cash - 300
	print("  a full-time expert flipper earns €%d a day" % (profit / 5 / 20))
	check(profit / 100 < 90, "racing stays worth it")

	print("Money:")
	fresh()
	game.data.progress = 5
	var purse: int = game.data.cash
	game.shift_at_ferdis("engines")
	check(game.data.cash == purse and game.data.skills.engines.level == 1 and game.data.hour == 14.0, "Ferdi teaches, and doesn't pay")
	game.sleep()
	var work: Array = game.gigs()
	check(work.size() == 2 and work[0].id != work[1].id and game.gigs() == work, "two regular jobs a day")
	var w: Dictionary = game.gig(work[0].id)
	check(game.do_gig(work[0]) and game.data.cash == purse + w.pay and game.data.hour == 8.0 + w.hours, "%s: €%d for %d hours" % [w.name, w.pay, w.hours])
	check(not game.do_gig(work[0]) and game.data.cash == purse + w.pay, "every job can be done once, so there is nothing to spam")
	game.data.hour = 19.5
	check(not game.do_gig(work[1]), "and not late in the evening")
	var all_pay := 0.0
	for d in 200:
		game.data.day += 1
		for x in game.gigs(): all_pay += game.gig(x.id).pay
	check(all_pay / 200.0 > 50.0 and all_pay / 200.0 < 80.0, "taking every job brings in €%d a day" % (all_pay / 200.0))
	for x in game.info.work:
		if x.pay / x.hours < 7.0 or x.pay / x.hours > 10.0: check(false, "%s pays €%.1f an hour" % [x.name, x.pay / x.hours])

	var seen_before := []
	var slowest := 0.0
	var off := 0
	for at in [0, 3, 8, 11, 14, 20]:
		game.data.progress = at
		game.data.boss_day = 0
		for night in 3:
			game.data.day += 1
			var t0 := Time.get_ticks_usec()
			var three: Array = game.meet()
			slowest = maxf(slowest, (Time.get_ticks_usec() - t0) / 1000.0)
			if three.size() != 3 or three[0].name == three[1].name or three[1].name == three[2].name: check(false, "three different strangers")
			if three[0].prize >= three[2].prize: check(false, "the hard one should pay more")
			for k in 3:
				var who: Dictionary = three[k]
				if who.model == "truck" or not game.unlocked(game.cars[who.model]): check(false, "%s comes in a %s" % [who.name, who.model])
				if at < zone and (who.road != "asphalt" or who.mile == "1/2"): check(false, "no gravel or half miles in The Blocks")
				if "{" in who.line or who.line == "": check(false, "%s says %s" % [who.name, who.line])
				var model: Dictionary = game.info.rivals.filter(func(r: Dictionary) -> bool: return r.name == who.like)[0]
				var apart: float = game.flawless(game.rival_spec(who), game.MILES[who.mile]).finish - game.flawless(game.rival_spec(model), game.MILES[who.mile]).finish
				off += int(absf(apart) > 0.35)
			seen_before.append_array(three.map(func(x: Dictionary) -> String: return x.name))
	check(off <= 8, "strangers are about as quick as the racer they are compared with (%d of 54 are not)" % off)
	check(slowest < 1500.0, "and turn up in %d ms at most" % slowest)

	fresh()
	game.data.progress = 5
	game.rival = -1
	var before_car: String = JSON.stringify(game.meet())
	take("audax")
	check(JSON.stringify(game.meet()) == before_car, "they don't care what you drive")
	purse = game.data.cash
	var stranger: Dictionary = game.foe()
	var run := CarSim.new(game.spec())
	game.rival = -1
	check(game.after_race(run, false, 14.0) == 0 and not game.foe().done and game.data.cash == purse, "losing pays nothing, and you can try again")
	var won: int = game.after_race(run, true, 14.0)
	check(won >= stranger.prize and game.foe().done and game.data.progress == 5 and not game.climbed, "winning pays €%d, and moves nobody on the Board" % won)
	check(game.data.minute == 40.0, "every race takes 20 minutes of the night")
	var copy_meet = JSON.parse_string(JSON.stringify(game.data.meet))
	game.data.meet = copy_meet
	game.rival = -3
	check(game.rival_spec().mass > 500.0 and game.rival_state(game.foe()).has("model") and game.distance() > 100.0 and game.run_time(false) > 5.0, "they survive saving")
	game.sleep()
	check(game.rival == 5 and JSON.stringify(game.meet()) != before_car, "tomorrow somebody else comes")
	game.data.cash = 20
	take("corsetta", 60.0)
	game.data.removed = ["seats", "spare", "carpet"]
	game.data.ads = []
	check("short on money" in game.hint() and game.hint_to == "money", "without money the hint says where to get some: %s" % game.hint())

	print("Hints:")
	fresh()
	game.hint()
	check(game.hint_to == "race", "on day one the hint leads to the Board")
	game.data.progress = 3 # Big Steve, far too fast for a stock car
	game.hint()
	check(game.hint_to == "seats", "free weight comes first")
	game.data.removed = ["seats", "spare", "carpet"]
	game.data.ads = []
	game.hint()
	check(game.hint_to == "tires", "no ads, so the hint opens the tire job")
	var offer: Dictionary = game.market.make_ad()
	offer.merge({item = game.market.build({job = "tires", line = "han_sport", size = game.tire_size()}, 80.0), price = 60, claim = 80.0, found = false}, true)
	game.data.ads = [offer]
	var told: String = game.hint()
	check(game.hint_to == "ad" and game.hint_ad == offer and "€60" in told, "a good set on makobook is pointed out")
	offer.seen = true
	game.hint()
	check(game.hint_to == "tires", "but not from somebody who left you on seen")
	offer.seen = false
	game.data.cash = 50
	game.hint()
	check(game.hint_to == "money", "and when you cannot pay for it, the hint is about money")

	print("The money shift:")
	fresh()
	var healthy: float = game.data.parts.engine.condition
	game.after_race(CarSim.new(game.spec()), false, 14.0)
	var usual: float = healthy - game.data.parts.engine.condition
	fresh()
	var hurt := CarSim.new(game.spec())
	hurt.over_rev = 0.5
	game.after_race(hurt, false, 14.0)
	check(absf(healthy - game.data.parts.engine.condition - usual - 25.0) < 0.5, "revs half past the limit cost the engine 25%% (%.0f%% to %.0f%%)" % [healthy, game.data.parts.engine.condition])
	var turbos: Array = game.engines.values().filter(func(e: Dictionary) -> bool: return e.turbo)
	check(turbos.all(func(e: Dictionary) -> bool: return e.boost >= 0.3 and e.boost <= 2.5) and game.engines.values().all(func(e: Dictionary) -> bool: return e.turbo or e.boost == 0.0), "all %d turbo engines show boost, the others none" % turbos.size())

	print("Saving:")
	var text := JSON.stringify(game.data)
	var copy = JSON.parse_string(text)
	game.data = copy
	check(absf(time() - game.flawless(game.spec()).finish) < 0.001 and game.level("body") == 0, "a saved game loads and drives the same")
	var on_offer: Array = game.data.ads.map(func(a: Dictionary) -> float: return float(a.id))
	on_offer.pop_back()
	game.data.ads.pop_back() # you bought it
	var saved_game: String = JSON.stringify(game.data)
	game.data = JSON.parse_string(saved_game)
	m.modernize()
	check(game.data.ads.map(func(a: Dictionary) -> float: return float(a.id)) == on_offer, "starting the game again brings no new ads")
	var dir := DirAccess.open("user://") # a file of its own, next to the real one
	var mine_before := FileAccess.get_file_as_string("user://save.json")
	game.slot = "selftest"
	game.can_save = true
	game.data.cash = 4321
	game.save_game()
	game.data.cash = 1234
	game.save_game()
	game.new_game()
	game.load_game()
	check(game.data.cash == 1234 and not game.data.choosing and dir.file_exists("selftest.bak"), "another slot saves and goes on where you left it")
	dir.remove("selftest.json")
	game.new_game()
	game.load_game()
	check(game.data.cash == 4321, "and has its own backup")
	var mine: Dictionary = game.data.duplicate(true)
	var old_car := func() -> Dictionary: # as beta 0.5 saved them
		var c: Dictionary = game.make_car("trabent", "")
		c.erase("livery")
		return c
	game.data.garage = [old_car.call()]
	game.data.stakes = {kevin = old_car.call()}
	game.data.lost = {kevin = [old_car.call()]}
	game.data.selling = [{item = m.car_item(old_car.call()), how = m.ASKS.keys()[0], price = 100}]
	game.data.ads[0].item = m.car_item(old_car.call())
	game.data.lots = {day = 1, went = false, list = [{items = [m.car_item(old_car.call())]}]}
	game.save_game()
	game.load_game()
	var all_cars: Array = game._every_car()
	check(all_cars.size() >= 7 and all_cars.all(func(c: Dictionary) -> bool: return c.has_all(game.CAR_KEYS)), "all %d cars of an older save get what was added since, wherever they stand" % all_cars.size())
	check(game.spec_of(game.data.lost.kevin[0]).mass > 500.0, "so racing for a car you lost back then works")
	game.data = mine
	print("Chapters:")
	game.own_slot = "selftest"
	game.save_game()
	for n in [1, 2, 3]:
		check(game.chapter_day(n) == 0, "chapter %d has no test game yet" % n)
		game.play_chapter(n, true)
		check(game.in_chapter() and game.district_of(game.rival).id == game.DISTRICTS[n - 1] and game.data.choosing == (n == 1) and game.data.cash != 4321, "a clean start in %s, day %d, €%d" % [game.DISTRICTS[n - 1], game.data.day, game.data.cash])
		check(n == 1 or not game.story().is_empty(), "which begins with its opening scene")
	game.data.day = 77
	game.play_chapter(2, true) # leaving saves
	game.play_chapter(3, false)
	check(game.data.day == 77 and game.chapter_day(3) == 77 and game.data.progress == game.districts[2].from, "chapter three goes on where you left it")
	game.play_chapter(3, true)
	check(game.data.day == 60, "or starts clean again")
	game.back_to_own_game()
	check(not game.in_chapter() and game.data.cash == 4321, "and your own game is as you left it")
	game.can_save = false
	for n in [1, 2, 3]:
		for ending in [".json", ".bak"]:
			dir.remove("selftest_chapter%d%s" % [n, ending])
	dir.remove("selftest.json")
	dir.remove("selftest.bak")
	check(FileAccess.get_file_as_string("user://save.json") == mine_before and not dir.file_exists("selftest.json"), "the real save is not touched by it")

## Two bumpers and three more kits for every car.
func kits() -> void:
	var m: Market = game.market
	var keep: Dictionary = game.data.duplicate(true)
	var names := {}
	var odd := []
	for id in cars():
		for k in Market.KITS:
			for slot in Market.KITS[k].pieces:
				var item: Dictionary = m.build({job = slot, model = id, kit = k})
				if names.has(item.name) or item.new_price < 40 or item.new_price > 1600: odd.append("%s €%d" % [item.name, item.new_price])
				names[item.name] = true
	check(odd.is_empty() and names.size() == cars().size() * 19, "%d kit pieces, each with its own name and a sane price %s" % [names.size(), odd])
	check(game.options(game.job("wing")).filter(func(o: Dictionary) -> bool: return o.has("order")).size() == 4 and game.options(game.job("diffuser")).filter(func(o: Dictionary) -> bool: return o.has("order")).size() == 2, "four wings and two diffusers to choose from")
	var before: int = game.style()
	for slot in ["fbumper", "rbumper", "wing"]:
		game.data.stash.append(m.build({job = slot, model = game.data.model, kit = "street"}))
		check(game.start(game.job(slot), game.data.stash[-1], true), "Ferdi fits a %s" % Market.KIT_NAMES[slot])
		game._complete()
	check(game.data.parts.wing.look == "street_wing" and game.data.stash.any(func(i: Dictionary) -> bool: return i.get("look", "") == "wing"), "a new wing replaces the old one, which goes to your parts")
	check(game.style() >= before + 6, "and two new bumpers turn more heads (style %d to %d)" % [before, game.style()])
	var seen := {}
	for i in 400:
		var kit := m._any_kit("wing")
		seen[kit] = seen.get(kit, 0) + 1
	check(seen.size() == 4 and seen[""] > seen["race"], "used wings come from all four kits %s" % [seen])
	game.data = keep

## Sport models come with their trim, and it changes none of their figures.
func trims() -> void:
	var wrong := []
	var count := 0
	for id in cars():
		for t in game.variants[id].types:
			var car: Dictionary = game.make_car(id, "", 80.0, t)
			for make in game.market.kit_makes(id, game.trim_of(id, t)):
				var piece: Dictionary = car.parts.get(make.job, {})
				if piece.get("model", "") != id: wrong.append("%s %s %s" % [id, t, make.job])
				if piece.get("effects", {}) and make.job not in game.cars[id].get("comes_with", []): wrong.append("%s %s changes with its %s" % [id, t, make.job])
			count += 1 if game.trim_of(id, t) else 0
	check(wrong.is_empty() and count > 25, "%d sport models leave the factory with their trim %s" % [count, wrong])
	var m3: Dictionary = game.make_car("bayern", "", 80.0, "bayernm30")
	check(m3.parts.fbumper.look == "sport_fbumper" and m3.parts.fbumper.name == "M front bumper (Bayern)" and not game.make_car("bayern", "", 80.0, "bayern16").parts.has("fbumper"), "an M has the M bumper, a 316 does not")
	check(game.rival_state({model = "fiver", engine = "bayernm50", kit = ["lip"]}).parts.fbumper.look == "sport_fbumper", "so does the one Viktor drives")
	# an M from before there were bumpers gets them once, and only once
	game.data.merge(m3, true)
	for slot in ["fbumper", "rbumper", "skirts"]: game.data.parts.erase(slot)
	game.data.parts.wing = game.market.build({job = "wing", model = "bayern"})
	game._add_trim()
	check(game.data.parts.rbumper.look == "sport_rbumper" and game.data.parts.wing.look == "wing", "an M from an old save gets its trim, and keeps the wing you chose")
