extends SceneTree
## Run: godot --headless --path game --script res://test_garage.gd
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

func time() -> float:
	return game.flawless(game.spec()).finish

func _init() -> void:
	game = load("res://game.gd").new()
	game.can_save = false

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
	check(fits[0] < 35.0 and fits[4] > fits[0] + 10.0, "the fifth paint job beats the first (%.0f vs %.0f)" % [fits[4], fits[0]])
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
	for i in game.info.rivals.size():
		game.rival = i
		var t: float = game.flawless(game.rival_spec()).finish
		print("  %-10s %.2f s at their best" % [game.info.rivals[i].name, t])
		if not game.info.rivals[i].get("quarter", false):
			check(t < previous, "rivals get faster")
			previous = t
		if i < 4: check(auto < t, "a full Corsetta build can beat this one")
		continue
		previous = t
	game.rival = 0

	print("Best setting per slider (should not sit at the end of the range):")
	for s in game.info.sliders:
		if s.id == "launch": continue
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
	check(offered.size() == 7 and car_ads > 300 and car_ads < 600, "all seven cars turn up (%d of 2000 ads)" % car_ads)
	var mine: float = time()
	var car_ad: Dictionary = m.make_ad()
	while not car_ad.item.has("car") or car_ad.item.car.model != "bayern": car_ad = m.make_ad()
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
	for id in game.cars:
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
	for id in game.cars:
		for s in game.cars[id].sizes + [game.cars[id].tire]:
			var d: Dictionary = game.size_of(s)
			if not wheels.find_child("tire_%d_%d_%d" % [d.w, d.a, d.inch]): missing.append(s)
		if not wheels.find_child("rim_" + game.cars[id].rim): missing.append(game.cars[id].rim)
		var kit: Node = load("res://models/%s_kit.glb" % id).instantiate()
		for slot in ["lip", "skirts", "diffuser", "wing"]:
			if not kit.find_child(slot) or kit.find_child(slot).get_child_count() == 0: missing.append("%s %s" % [id, slot])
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
	check(game.misfit(foreign) == "Made for the Bayern 320 Coupe", "a Bayern lip only fits a Bayern")
	var plain: int = game.style()
	for slot in ["lip", "skirts", "diffuser", "wing"]:
		finish(slot, 0, true)
		while game.car_away(): game.sleep()
	check(game.style() > plain + 20, "a full kit turns heads (style %d to %d)" % [plain, game.style()])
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
	game.rival = game.info.rivals.size() - 1
	game.data.progress = game.rival
	check(game.distance() == game.QUARTER and game.after_race(dummy, true, 17.0) >= 1500, "Kevin races a quarter mile and pays €1500")
	check(game.my_rank() == 40 and game.data.stash.any(func(i: Dictionary) -> bool: return i.name.contains("subwoofer")) and game.data.best_quarter == 17.0, "and you get number 40 and the subwoofer")

	print("Weather and places:")
	fresh()
	var dry: float = game.flawless(game.spec(), game.EIGHTH, 1.0).finish
	var wet: float = game.flawless(game.spec(), game.EIGHTH, game.district.weather.damp.grip).finish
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
	print("  a full-time expert flipper earns €%d a day, a shift at Ferdi's pays €40" % (profit / 5 / 20))
	check(profit / 100 < 90, "racing stays worth it")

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
	check(game.hint_to == "tires", "and not when you cannot pay for it")

	print("Saving:")
	var text := JSON.stringify(game.data)
	var copy = JSON.parse_string(text)
	game.data = copy
	check(absf(time() - game.flawless(game.spec()).finish) < 0.001 and game.level("body") == 0, "a saved game loads and drives the same")
	game.free()
	print("FAILED: %d" % failed if failed else "ALL OK")
	quit(1 if failed else 0)
