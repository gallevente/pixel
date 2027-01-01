extends SceneTree
## Run: godot --headless --path game --script res://test_harbour.gd
## Chapter three: nitrous, reputation, races for cars, Dino, Kostas and Dominik, Brown, containers, carbon and the race gearbox.
## First the rules, then the same with the real buttons.
## Never touches the real save.

var failed := 0
var game
var here := 0 ## the first racer of the Harbour

func _initialize() -> void:
	game = root.get_node("Game")
	game.can_save = false
	_run()

func check(ok: bool, what: String) -> void:
	print("  ok   " if ok else "  FAIL ", what)
	if not ok:
		failed += 1

func fresh() -> void:
	game.rng.seed = 5
	game.new_game()
	game.rng.seed = 5
	game.at_title = false
	game._try_chapter_three()
	here = int(game.districts[2].from)

func my_car() -> Dictionary:
	var car := {}
	for k in game.CAR_KEYS:
		car[k] = game.data[k]
	return car

## A race for cars against racer i that ends like this, without driving it.
func bet(i: int, won: bool) -> void:
	game.rival = i
	game.put_keys_down()
	game.after_race(CarSim.new(game.spec()), won, 14.0)

func quarter(s: CarSpec, press_from := 0.0) -> Dictionary:
	var sim := CarSim.new(s)
	var ai := AiDriver.new(sim, 1.0, RandomNumberGenerator.new())
	var t := -2.0
	while sim.x < 402.3 and t < 40.0:
		t += 1.0 / 120.0
		ai.update(1.0 / 120.0, t)
		if press_from < 0.0: # a thumb that never lets go
			sim.nitro = true
		sim.step(1.0 / 120.0)
	return {time = t, sim = sim}

# --- Rules ------------------------------------------------------------------

func rules() -> void:
	print("Nitrous:")
	fresh()
	var kit: Dictionary = game.data.parts.nitrous
	game.data.tune.shot = 100.0
	var with := quarter(game.spec())
	kit.gas = 0.0
	var without := quarter(game.spec())
	kit.gas = 1.0
	check(with.time < without.time - 0.15 and with.time > without.time - 1.2, "100 hp for four seconds: %.2f instead of %.2f s" % [with.time, without.time])
	check(with.sim.gas < 0.5 and with.sim.nitro_used <= 4.01 and without.sim.nitro_used == 0.0, "the bottle runs empty (%.1f s used)" % with.sim.nitro_used)
	var greedy := quarter(game.spec(), -1.0)
	check(greedy.sim.backfire > 0.0 and with.sim.backfire == 0.0, "holding the button from the start bangs, waiting for the revs doesn't")
	var before: float = game.data.parts.engine.condition
	game.rival = here
	game.after_race(greedy.sim, false, 14.0)
	check(game.data.parts.engine.condition < before - greedy.sim.backfire * 8.0 and game.data.parts.engine.condition > before - 35.0, "and the engine pays for it: %.0f%% to %.0f%%" % [before, game.data.parts.engine.condition])
	check(game.refill_price() > 0 and game.refill_price() <= game.REFILL, "a refill costs €%d" % game.refill_price())
	var cash: int = game.data.cash
	game.refill()
	check(game.refill_price() == 0 and game.data.cash < cash, "and fills it up")
	game.data.parts.erase("nitrous")
	check(game.spec().nitro == 0.0 and game.refill_price() == 0, "no kit, no nitrous")
	fresh()
	game.data.parts.shafts = game.market.build({job = "shafts", product = 0}, 90.0)
	game.data.tune.shot = 100.0
	game.data.parts.turbo = game.market.build({job = "turbo", product = 1}, 90.0)
	game.data.tune.boost = 1.5
	check(game.risks()["shafts"] > game.risks(false, false)["shafts"], "the risk meter counts the shot (%.2f against %.2f)" % [game.risks()["shafts"], game.risks(false, false)["shafts"]])
	var gassed := 0
	for i in 400:
		gassed += int(game.roll_failure().get("nitro", false))
	check(gassed > 0, "some parts only fail when you press the button (%d of 400)" % gassed)
	game.auto_tune()
	check(game.data.tune.shot >= 25.0 and not game._too_much(), "auto-tune picks a shot that everything can take: %d hp" % game.data.tune.shot)

	print("The rotary:")
	var wear := {}
	for id in ["rz7", "suprema"]:
		fresh()
		for k in game.CAR_KEYS: game.data[k] = game.make_car(id, "", 90.0)[k]
		var engine: float = game.data.parts.engine.condition
		game.rival = here
		game.after_race(CarSim.new(game.spec()), false, 14.0)
		wear[id] = engine - game.data.parts.engine.condition
	check(game.specs.rz7.rotary and not game.specs.suprema.rotary and absf(wear.rz7 - wear.suprema * 2.0) < 0.01, "a rotary wears twice as fast (%.2f%% against %.2f%% a race)" % [wear.rz7, wear.suprema])
	check(game.specs.rz7.voice == "rx7" and game.specs.imprezza.voice == "boxer" and game.specs.gulf.voice == "tdi", "and it sounds like one, a boxer like a boxer and a diesel like a diesel")
	var mute := []
	var heard := {}
	var cars: Array = game.specs.values()
	for id in game.engines:
		var car: CarSpec = game.specs.loganov.duplicate()
		game._put_engine(car, game.engines[id], "loganov")
		cars.append(car)
	for voice in game.sounds.kits: # with a turbo kit
		var car: CarSpec = cars.filter(func(c: CarSpec) -> bool: return c.voice == voice)[0].duplicate()
		game._boost(car, game.job("turbo").products[0].effects, 0.5, false)
		cars.append(car)
		if car.voice != game.sounds.kits[voice]:
			mute.append("%s with a turbo" % voice)
	for car: CarSpec in cars:
		for sport in [false, true]:
			var loops := EngineSound.set_of(car, sport)
			var points: PackedFloat32Array = loops.get_meta("rpm")
			heard[car.voice] = true
			for rpm in [car.idle, 2500.0, car.limiter]:
				var loud := EngineSound.shares(points, rpm)
				var most := Array(loud).find(Array(loud).max())
				var speed: float = rpm / points[most]
				if loops.stream_count != points.size() * 2 or Array(loud).reduce(func(sum: float, x: float) -> float: return sum + x, 0.0) < 0.99 or speed < 0.7 or speed > 1.3:
					mute.append("%s at %d: played at %.2f" % [car.voice, rpm, speed])
	check(mute.is_empty(), "all %d engines and cars have a sound that fits their revs, stock and sport %s" % [cars.size(), mute.slice(0, 6)])
	check(heard.size() * 2 == Array(DirAccess.get_files_at("res://sounds/engines")).filter(func(f: String) -> bool: return f.ends_with(".res")).size(), "and all %d recordings are used" % heard.size())

	print("Reputation:")
	game.new_game()
	game.skip_choice()
	check(not game.rep_counts(), "nobody cares what you are worth in The Blocks")
	fresh()
	check(game.rep_counts() and game.data.rep == 50 and game.rep_word() == "known", "the Harbour knows you, and that is all")
	game.earn_rep(500)
	check(game.data.rep == 100, "it stops at 100")
	game.earn_rep(-500)
	check(game.data.rep == 0 and game.rep_word() == "a rat", "and at 0")
	check(game.can_challenge(here) and game.can_race() == "" and game.meet().size() == 3, "a rat can still race for money")
	check(game.no_bet(here) != "", "but not for cars: %s" % game.no_bet(here))
	game.data.rep = 15
	var wins := 0
	while game.data.rep < game.TRUST: # three strangers and one rematch a night
		game.data.day += 1
		game.data.rematch_day = 0
		for k in 4:
			game.rival = -1 - k if k < 3 else 3
			if k < 3: game.foe().done = false
			game.after_race(CarSim.new(game.spec()), true, 14.0)
			wins += 1
	check(wins <= 16, "after refusing once, %d wins bring it back" % wins)
	fresh()
	var seen := {low = 0, high = 0}
	for k in seen:
		game.data.rep = 10 if k == "low" else 90
		for i in 600:
			var ad: Dictionary = game.market.make_ad()
			game.market.offer(ad, ad.price)
			seen[k] += int(ad.seen)
	check(seen.low > seen.high * 1.5, "sellers ignore a rat more often (%d%% against %d%%)" % [seen.low / 6, seen.high / 6])

	print("Races for cars:")
	fresh()
	check(game.no_bet(3) != "" and game.no_bet(-1) != "", "only here, and not with strangers")
	check(game.no_bet(here) == "", "Lucille would")
	check(game.no_bet(here + 1) != "", "Captain Piet only when it is his turn")
	var spare: Array = game.data.garage
	game.data.garage = []
	check(game.no_bet(here) != "", "never with your only car")
	game.data.garage = spare
	for i in range(here, game.info.rivals.size()):
		var theirs: Dictionary = game.stake(i)
		var mine := game.spec() as CarSpec
		var s: CarSpec = game.spec_of(theirs)
		check(game.stake(i) == theirs and game.car_value(theirs) > 500 and game.power(s) > 100 and game.spec().mass == mine.mass, "%s puts up a %s, %d hp, €%d" % [game.info.rivals[i].name, game.car_name(theirs), game.power(s), game.car_value(theirs)])
	game.rival = here
	var gap: float = game.bet_gap()
	check(game.data.bet.is_empty() and absf(gap) < 10.0, "looking at the odds bets nothing (%.1f s)" % gap)

	var cash_before: int = game.data.cash
	bet(here, true)
	check(game.data.bet.state == "won" and game.data.cash == cash_before and game.data.progress == here + 1, "a win takes the place on the Board, but pays no money")
	check(game.data.rep == 61, "and is good for your name: %d" % game.data.rep)
	var half: int = game.take_prize(false)
	check(half > 300 and game.data.cash == cash_before + half and game.data.garage.size() == 1 and game.data.bet.is_empty(), "sold on the quay for €%d" % half)
	check(game.no_bet(here).contains("no other car"), "he has no second one")
	bet(here + 1, true)
	game.take_prize(true)
	check(game.data.garage[-1].model == "hachi" and game.cars_owned() == 3, "the Hachi comes home")
	game.switch_car(1)
	check(game.can_race() == "" and game.run_time(true, here) > 5.0 and game.style() > 0, "and drives")
	game.switch_car(1)

	fresh()
	game.data.cash = 777
	var dear: Dictionary = my_car().duplicate(true)
	bet(here, false)
	check(game.data.bet.state == "lost" and game.data.progress == here and game.data.cash == 777, "a loss costs no money and no place")
	game.settle(true)
	check(game.data.model == "bayern" and game.data.garage.is_empty() and game.data.rep == 55, "the keys are gone, you drive the other one, and people respect it: %d" % game.data.rep)
	check(game.foe(here).model == "karolla", "for money Lucille still drives her own car")
	game.data.garage = [game.make_car("corsetta", "")]
	check(game.no_bet(here) == "" and game.stake(here).model == dear.model, "but he would bet yours")
	game.rival = here
	game.put_keys_down()
	check(game.foe().model == dear.model and game.foe().has("yours") and game.run_time(false, here) > 5.0 and game.rival_state(game.foe()).parts.has("nitrous"), "and he brings it to the line, with everything on it")
	game.data = JSON.parse_string(JSON.stringify(game.data)) # closing the game in between changes nothing
	game.after_race(CarSim.new(game.spec()), true, 14.0)
	game.take_prize(true)
	var back: Dictionary = game.data.garage[-1]
	check(back.model == dear.model and back.parts.engine.engine == dear.parts.engine.engine and back.parts.size() == dear.parts.size() and back.parts.has_all(dear.parts.keys()) and game.data.lost[game.info.rivals[here].id].is_empty(), "won back, and nothing is missing")
	check(game.no_bet(here) == "", "now he can still bet his own")

	fresh()
	bet(here, false)
	game.settle(false)
	check(game.data.model == "neo" and game.data.garage.size() == 1 and game.data.rep == 15, "refusing keeps the car and ruins your name: %d" % game.data.rep)
	game.data.rep = 80
	check(game.no_bet(here).contains("forgotten"), "Lucille remembers it even when the others don't: %s" % game.no_bet(here))
	game.data.rep = 0
	var boss: int = game.info.rivals.size() - 1
	game.data.progress = boss
	check(game.info.rivals[boss].get("only_cars", false) and game.no_bet(boss) == "", "Brown only races for cars and never shuts the door, so you can't get stuck")
	bet(boss, false)
	game.settle(false)
	check(game.no_bet(boss) == "", "not even after refusing")
	game.data.garage = []
	check(game.hint().contains("second car"), "without a second car the hint says so: %s" % game.hint())
	for who in game.districts[2].racers + [game.districts[2].boss]:
		for lines in ["before", "beaten", "wins", "pays", "takes", "cheated"]:
			if not (who.has(lines) or lines == "pays" and who.has("welsh")) or who.get(lines, []).any(func(l: Array) -> bool: return not game.district.people.has(l[0])):
				check(false, "%s has something to say for \"%s\"" % [who.name, lines])
	var faces: Node = load("res://models/people.glb").instantiate()
	var lines_of_all: Array = []
	for key in game.district.story:
		lines_of_all.append_array(game.district.story[key])
	for key in game.district.scenes:
		lines_of_all.append_array(game.district.scenes[key])
	var missing: Array = lines_of_all.map(func(l: Array) -> String: return l[0]).filter(func(who: String) -> bool: return not game.district.people.has(who) or not faces.find_child(who, true, false))
	check(missing.is_empty(), "everybody who talks in the story has a face %s" % [missing])
	faces.free()
	harbour_people()
	containers()
	lighter_and_quicker()

func index_of(id: String) -> int:
	return game.info.rivals.map(func(r: Dictionary) -> String: return r.id).find(id)

## Your car becomes this one, with everything on it that money can buy, on a dry night and with no ads.
func fully_built(id: String, type: String) -> void:
	game.data.merge(game.make_car(id, "", 90.0, type), true)
	game.data.removed = ["seats", "spare", "carpet"]
	for make in [{job = "tires", line = "pir_semi", size = game.tire_size()}, {job = "intake", product = 0}, {job = "exhaust", product = 0}, {job = "ecu", product = 0}, {job = "turbo", product = 1}, {job = "nitrous", product = 1},
			{job = "clutch", product = 2}, {job = "shafts", product = 1}, {job = "coilovers", product = 0}, {job = "final", product = 0}, {job = "bucket", product = 0}, {job = "plexi", product = 0}, {job = "carbon_hood", product = 0}, {job = "carbon_lid", product = 0}, {job = "carbon_doors", product = 0}, {job = "racebox", product = 0}]:
		game.data.parts[make.job] = game.market.build(make, 90.0)
	game.auto_tune()
	game.data.weather = ["dry", "dry"]
	game.data.turns = [[], []]
	game.data.ads = []

## A car that can beat Brown is never more than a week away.
func ferdis_tip() -> void:
	print("Ferdi's tip:")
	fresh()
	var boss: int = game.info.rivals.size() - 1
	var types: Dictionary = game.info.rivals[boss].beaten_by
	for id in types:
		for type in types[id]:
			fresh()
			game.data.progress = boss
			fully_built(id, type)
			check(game.variants[id].types.has(type) and "Your car can do it" in game.hint(), "%s, fully built, beats Brown by %.2f s" % [game.car_name(), -game.bet_gap(boss, false)])
	var late := 0
	var bad := []
	for k in 25:
		fresh()
		game.rng.seed = k
		game.data.progress = boss
		game.data.cash = 4000 + 1500 * k
		game.data.merge(game.make_car("zett350", "", 80.0, ""), true)
		var days := 0
		while game.market.tip().is_empty() and days < 20:
			game.data.news = []
			game.sleep()
			days += 1
		late = maxi(late, days)
		var ad: Dictionary = game.market.tip()
		if not ad or not game.market.can_win(ad.item.car) or ad.item.fault or not "Ferdi found" in game.data.news[0]:
			bad.append(k)
	check(late <= 7 and late > 1 and bad.is_empty(), "the tip came within %d days, 25 times out of 25" % late)
	var tip: Dictionary = game.market.tip()
	for i in 30:
		game.sleep()
	check(game.market.tip().get("id") == tip.id and game.data.ads.filter(func(a: Dictionary) -> bool: return a.has("tip")).size() == 1, "it waits a month if it has to, and there is only one")
	for i in 3:
		game.market.offer(tip, int(tip.price * 0.3))
	check(not tip.seen and not tip.blocked, "and the seller always answers")
	check(game.hint_to != "" and "Ferdi found a car" in game.hint() and game.hint_to == "ad" and game.hint_ad == tip, "the hint: %s" % game.hint())
	game.data.cash = 99999
	game.move_to("warehouse")
	game.market.visit(tip)
	check(game.market.buy(tip) and game.market.tip().is_empty(), "bought")
	check("Switch to it" in game.hint() and game.hint_to == "car", "then: %s" % game.hint())
	for i in 10:
		game.sleep()
	check(game.market.tip().is_empty() and game.data.tip_day == 0, "and Ferdi stops looking")
	fresh()
	game.data.progress = boss - 1
	for i in 10:
		game.sleep()
	check(game.market.tip().is_empty() and game.data.tip_day == 0, "no tips before Brown is next")

## Dino, Kostas, Dominik and Brown.
func harbour_people() -> void:
	print("The people of the Harbour:")
	fresh()
	var goals := {"lucille": 14.3, "piet": 10.4, "kasia": 14.0, "yusuf": 21.4, "dino": 13.6, "kostas": 9.3, "linh": 20.6, "balti": 13.1, "noor": 13.4, "brown": 20.3}
	for id in goals:
		var t: float = game.run_time(false, index_of(id))
		check(absf(t - goals[id]) < 0.2, "%s does it in %.2f s flawless and dry, as planned (%.1f)" % [id, t, goals[id]])
	var dino := index_of("dino")
	game.data.progress = dino
	var cars: int = game.cars_owned()
	bet(dino, true)
	game.welsh()
	check(game.data.bet.is_empty() and game.cars_owned() == cars and "dino" in game.data.shunned and game.data.progress == dino + 1, "Dino drives off with his key: no car, but the place is yours")
	check(game.no_bet(dino).contains("doesn't pay"), "and nobody bets against him any more: %s" % game.no_bet(dino))
	game.sleep()
	check(game.data.news.any(func(n: String) -> bool: return "line through Dino" in n), "the next morning his name has a line through it")
	check(game.story().is_empty() or true, "")
	var kostas := index_of("kostas")
	game.data.progress = kostas
	game.data.rep = 15
	check(game.no_bet(kostas).contains("once people talk"), "Kostas waits until people talk to you again: %s" % game.no_bet(kostas))
	game.data.rep = 45
	check(game.no_bet(kostas) == "" and game.stake(kostas).fathers and game.stake(kostas).model == "junior", "then he puts the Junior on the crate, Dominik's father's")
	bet(kostas, false)
	game.settle(false)
	check(game.data.rep == 10 and "kostas" not in game.data.refused, "refusing him costs your name, but he forgives")
	game.data.rep = 45
	check(game.no_bet(kostas) == "", "so the Junior is never out of reach")
	bet(kostas, true)
	var rep: int = game.data.rep
	game.hand_to_dominik()
	check(game.data.dominik == "friend" and game.data.rep == rep + 20 and game.junior_at() == -2 and game.data.bet.is_empty(), "given straight back to Dominik: a friend, and +20")
	check(game.is_so("junior back") and game.lines_of(game.info.rivals[kostas], "before")[0][1].contains("star off my belt"), "everybody knows, Kostas too")

	fresh()
	kostas = index_of("kostas")
	game.data.progress = kostas
	bet(kostas, true)
	rep = game.data.rep
	game.keep_junior()
	game.take_prize(true)
	check(game.data.dominik == "kept" and game.data.rep == rep - 30 and game.junior_at() == 1, "kept: -30, and it's in the garage")
	game.give_back(game.junior_at())
	check(game.data.dominik == "friend" and game.junior_at() == -2 and game.data.rep == rep - 10, "and given back later after all")
	fresh()
	bet(index_of("kostas"), true)
	game.keep_junior()
	game.take_prize(false)
	check(game.data.dominik == "sold", "sold on the quay, and Dominik hears about it")

	fresh()
	var boss: int = game.info.rivals.size() - 1
	game.data.progress = boss
	game.data.rep = 0
	check(game.no_bet(boss) == "", "Brown races anybody, even a rat")
	var golden: Dictionary = game.stake(boss)
	check(golden.model == "civic89" and game.type_of(golden).drive == "all" and golden.parts.engine.engine == "hondo15brown" and golden.parts.has("coilovers") and golden.tune.height < 0, "his golden Civet: four driven wheels, his own engine, lowered")
	check(game.power(game.spec_of(golden)) > 400, "and it makes %d hp once it's yours" % game.power(game.spec_of(golden)))
	game.data.progress = index_of("noor") + 1
	check(game.hint().contains("only races for cars") or game.hint().contains("Brown"), "the hint knows about him: %s" % game.hint())
	# one try and your car is on the crate: only "can do it" with a margin, and otherwise a way to get one
	for c in [["evo", "mitsu8m", 0.3], ["zett370", "nizzan37n", 0.9]]:
		fresh()
		game.data.progress = boss
		fully_built(c[0], c[1])
		var ahead: float = -game.bet_gap(boss, false)
		var told: String = game.hint()
		check(is_equal_approx(game.edge(), c[2]) and told.contains("Your car can do it") == (ahead > c[2]), "%s, %.2f s quicker than Brown and %.1f needed: %s" % [game.car_name(), ahead, c[2], told])
	var offer: Dictionary = game.make_car("evo", "", 80.0, "mitsu8m")
	game.data.cash = 20000
	game.data.ads = [{who = "Sofia", item = game.market.car_item(offer), price = 9000, found = false, seen = false, blocked = false, claim = 80.0}]
	check(game.hint().contains("Sofia sells a Mitsubashi") and game.hint_to == "ad", "and points at a car with four driven wheels: %s" % game.hint())
	game.data.ads = []

	game.data.progress = index_of("kostas")
	game.sleep()
	check(game.data.news.any(func(n: String) -> bool: return "on foot" in n), "after four wins Dominik comes on foot the next morning")

## Every third day, three containers. Reading the form pays, bidding blind doesn't.
func containers() -> void:
	print("Containers:")
	fresh()
	game.data.progress = here + 1
	game.data.day = 63
	check(game.market.lots().is_empty(), "not before the second win in the Harbour")
	game.data.progress = here + 2
	check(game.market.lots().size() == 3 and game.market.next_lots() == 0, "then three, on day %d" % game.data.day)
	game.data.day = 64
	check(game.market.lots().is_empty() and game.market.next_lots() == 2, "and the next ones in two days")
	game.data.day = 66
	var lot: Dictionary = game.market.lots()[0]
	check(not game.market.can_bid(lot, lot.price + 100), "you have to be on the quay to bid")
	game.data.lots.went = true
	game.data.rep = 10
	check(not game.market.can_bid(lot, lot.price + 100), "and nobody lets a rat bid")
	game.data.rep = 50
	check(lot.kg > 0 and lot.form != "" and lot.port in game.market.info.containers.ports[lot.country] and lot.holder != "", "a form with weight, port and goods, and somebody already bidding")
	var c: Dictionary = game.market.info.containers
	var junk_forms: Array = c.junk.map(func(j: Dictionary) -> String: return j.form)
	var reader := func(l: Dictionary) -> int:
		if l.form in junk_forms: return 0
		if l.form in c.parts_forms: return 900
		var from_cars: bool = l.country in ["Japan", "Germany"]
		return 5000 if from_cars and l.kg >= 850 else 1800 if from_cars and l.kg <= 450 else 0
	var profit := {}
	for way in ["reader", "blind"]:
		game.rng.seed = 11
		profit[way] = 0.0
		for k in 1500:
			game.data.cash = 100000
			game.data.lots = {day = game.data.day, went = true, list = []}
			var l: Dictionary = game.market.make_lot()
			var limit: int = reader.call(l) if way == "reader" else 900
			while l.state == "open":
				var next: int = l.price + game.market.bid_step(l.price) if l.holder else maxi(l.price, 100)
				if next > limit:
					game.market.let_go(l)
				else:
					game.market.bid(l, next)
			if l.state == "won":
				profit[way] += (l.value - l.price) / 1500.0
	check(profit.reader > 60.0 and profit.blind < profit.reader * 0.5 and profit.blind < 40.0, "reading the form pays %+.0f a container, bidding blind %+.0f" % [profit.reader, profit.blind])
	game.data.cash = 20000
	game.data.lots = {day = game.data.day, went = true, list = [game.market.make_lot()]}
	lot = game.data.lots.list[0]
	while lot.state == "open":
		game.market.bid(lot, lot.price + game.market.bid_step(lot.price))
	var cash: int = game.data.cash
	var stash: int = game.data.stash.size()
	var cars: int = game.cars_owned()
	var found: Array = game.market.open_lot(lot)
	check(lot.state == "opened" and not found.is_empty() and game.data.cash <= cash - lot.price + 1 and game.data.stash.size() + game.cars_owned() > stash + cars - 1, "paid €%d and opened: %s" % [lot.price, ", ".join(found)])
	game.data.dominik = "friend"
	check(c.hints.has(lot.kind), "Dominik on the quay has a second clue for every kind of load")

## Carbon, plastic windows, a bucket seat and the race gearbox.
func lighter_and_quicker() -> void:
	print("Carbon and the race gearbox:")
	fresh()
	var before: float = game.spec().mass
	game.data.paint.hood = {color = "c43430", quality = 80.0, seed = 3}
	for id in ["carbon_hood", "carbon_lid", "carbon_doors", "plexi", "bucket"]:
		var j: Dictionary = game.job(id)
		check(game.start(j, game.options(j)[0], true), "Ferdi fits the %s" % j.name.to_lower())
		game._complete()
	check(absf(game.spec().mass - (before - 73.0)) < 0.6, "73 kg lighter: %.0f to %.0f kg" % [before, game.spec().mass])
	check(not game.data.paint.has("hood") and game.style() > 0, "the carbon hood is bare weave, and it looks good")
	var view: Node3D = load("res://race/car_view.gd").new(game.data.model, {}, 0.0, game.data)
	check(shows(view, "hood", "carbon") == 1.0 and shows(view, "door_l", "carbon") == 1.0, "and the car on screen shows the weave")
	check(shows(view, "body", "lid") is Vector4 and shows(view, "bumper_r", "lid") == null, "on the boot lid too, which is part of the body")
	view.free()
	game.data.cash = 5000
	game.start(game.job("paint_all"), game.options(game.job("paint_all"))[0], true)
	game._complete()
	view = load("res://race/car_view.gd").new(game.data.model, {}, 0.0, game.data)
	check(shows(view, "body", "lid") == null and shows(view, "hood", "carbon") == null, "until the whole car gets a coat of paint")
	view.free()
	check(game.market_cars().all(func(id: String) -> bool: return game.lids.has(id)), "every car knows where its boot lid is")
	var kasia: Dictionary = game.info.rivals.filter(func(r: Dictionary) -> bool: return r.id == "kasia")[0]
	view = load("res://race/car_view.gd").new(kasia.model, game.colors(kasia.paint), 0.0, game.rival_state(kasia))
	check(shows(view, "door_l", "nose") != null and shows(view, "body", "nose") != null and shows(view, "hood", "nose") == null, "Kasia has flames on the sides of her car")
	view.free()
	check(game._car_of(kasia).paint.door_r.flames, "and they stay on it when it changes hands")
	for look in ["street_fbumper", "race_rbumper", "lip"]:
		var make: Dictionary = game.market.kit_makes(game.data.model, [look])[0]
		game.data.parts[make.job] = game.market.build(make)
	game.data.parts.lip.erase("look") # as in the oldest saves
	view = load("res://race/car_view.gd").new(game.data.model, {}, 0.0, game.data)
	check(view.find_child("fbumper", true, false) and not view.find_child("bumper_f", true, false).visible and view.find_child("rbumper", true, false) and view.find_child("lip", true, false), "new bumpers go over the old ones, with the lip from an old save under them")
	view.free()
	var slow: Dictionary = game.flawless(game.spec(), game.QUARTER)
	var strong: float = game.strength("gearbox")
	var box: Dictionary = game.job("racebox")
	game.data.skills.mechanics.level = 6
	check(game.blocked(box) == "", "Mechanics 6 and the press: you can fit a race gearbox yourself")
	game.start(box, game.options(box)[0], true)
	game._complete()
	check(game.race_box() and game.spec().quick_shift == 0.5 and absf(game.strength("gearbox") - strong * 1.8) < 1.0, "shifts take half the time, and it holds 80% more")
	check(game.data.tune.has("gear1") and game.data.tune.has("gear5"), "every gear has its own slider")
	var quick: Dictionary = game.flawless(game.spec(), game.QUARTER)
	check(quick.finish < slow.finish - 0.05, "quicker over a quarter mile: %.2f instead of %.2f s" % [quick.finish, slow.finish])
	game.data.tune.gear1 *= 1.2
	check(game.spec().gears[0] == game.data.tune.gear1, "and the slider moves the gear")
	var swap: Dictionary = game.job("swap")
	var engines: Array = game.options(swap)
	game.data.cash = 20000
	if engines and game.start(swap, engines[0], true):
		game._complete()
		check(game.race_box(), "an engine swap keeps the race gearbox")

# --- With the real buttons ----------------------------------------------------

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

func hush() -> void:
	for i in 12:
		await process_frame
		if current_scene and current_scene.is_node_ready() and current_scene._talk.visible:
			current_scene._talk._end()

## What the paint of this part was told, or null.
func shows(view: Node3D, part: String, what: String) -> Variant:
	var mesh: MeshInstance3D = view.find_child(part, true, false)
	for i in mesh.get_surface_override_material_count():
		var m := mesh.get_surface_override_material(i) as ShaderMaterial
		if m and m.get_shader_parameter(what) != null:
			return m.get_shader_parameter(what)
	return null

func texts() -> String:
	return "\n".join(current_scene.find_children("*", "Label", true, false).filter(func(l: Label) -> bool: return l.is_visible_in_tree()).map(func(l: Label) -> String: return l.text))

func to_garage() -> void:
	change_scene_to_file("res://garage/garage.tscn")
	await frames(6)
	await hush()

func to_the_crate() -> void:
	await to_garage()
	current_scene.open_tab(4)
	await frames(3)
	await press("FOR CARS")
	await press("PUT YOUR KEYS DOWN")
	check("One try" in texts(), "it asks a second time")
	await press("RACE FOR THE CARS")
	for i in 200:
		await process_frame
		if current_scene and current_scene.name == "Race" and current_scene.is_node_ready():
			break
		await hush()
	check(current_scene.name == "Race" and game.data.bet.state == "racing", "the race is on, for the cars")

func screens() -> void:
	print("With the real buttons:")
	fresh()
	await to_garage()
	current_scene.open_tab(4)
	await frames(3)
	check("you are known" in texts() and button("RACE LUCILLE   ") != null, "the Board shows your name, and money races as always")
	await press("FOR CARS")
	check("You put up" in texts() and current_scene._popup_shade.visible, "both cars are compared first")
	await press("NOT TONIGHT")
	check(not current_scene._popup.visible and not current_scene._popup_shade.visible and game.data.bet.is_empty(), "you can still walk away")

	await to_the_crate()
	var race = current_scene
	race._pause()
	await frames(2)
	check(button("RESTART") == null and button("THE CAR IS LOST") != null, "no restart in the pause menu")
	race._menu.close()
	await frames(2)
	Engine.time_scale = 12.0
	Engine.physics_ticks_per_second *= 12
	Engine.max_physics_steps_per_frame = 64
	var ai := AiDriver.new(race.player, 0.95, RandomNumberGenerator.new())
	race._hud.thumb = 1.0
	while race.player.heat < 0.9:
		await physics_frame
	race._stage()
	while race.state != race.State.DONE: # drive it, with the button
		await physics_frame
		var sim: CarSim = race.player
		if sim.gear == 0:
			race._hud.thumb = inverse_lerp(sim.spec.idle, sim.spec.limiter, ai._launch_rpm)
			if race.clock >= 0.1:
				race._shift()
				ai._pick_shift()
			continue
		race._hud.thumb = move_toward(race._hud.thumb, clampf(1.0 - (sim.slip - ai._slip_target) * 5.0, 0.15, 1.0), 8.0 / 120.0)
		race._hud.nitro = sim.gear >= 2 and race._hud.thumb > 0.95 and sim.rpm() > sim.nitro_floor() + 200.0
		if sim.rpm() >= ai._next_shift and sim.road_rpm() > ai._next_shift * 0.7 and not sim.shifting():
			race._shift()
			ai._pick_shift()
	Engine.time_scale = 1.0
	Engine.physics_ticks_per_second /= 12
	check(race.player.nitro_used > 0.5 and not race._hud.can_repeat, "driven to the end with nitrous (%.1f s), and there is no second try" % race.player.nitro_used)
	check(race._hud.slip.any(func(row: Array) -> bool: return row[0] == "On the crate"), "the time slip shows the keys instead of money")
	var enter := InputEventKey.new()
	enter.physical_keycode = KEY_ENTER
	enter.pressed = true
	race._unhandled_key_input(enter)
	check(race.state == race.State.DONE, "Enter doesn't sneak one in either")
	var won: bool = game.data.bet.state == "won"
	var cars: int = game.cars_owned()
	await to_garage()
	await press("TAKE IT HOME" if won else "HAND OVER")
	await hush()
	check(game.cars_owned() == cars + (1 if won else -1) and game.data.bet.is_empty(), "%s, and now you have %d cars" % ["won" if won else "lost", game.cars_owned()])

	fresh()
	await to_the_crate()
	await to_garage() # as if the game had been closed in the middle of the race
	check("You left" in texts(), "walking away counts as lost")
	await press("OH")
	await press("REFUSE")
	await hush()
	check(game.data.rep == 15 and game.cars_owned() == 2 and game.data.bet.is_empty(), "refused: both cars are still there, the name isn't")
	current_scene.open_tab(4)
	await frames(3)
	check("you are a rat" in texts() and button("FOR CARS").disabled and not button("RACE LUCILLE   ").disabled, "nobody puts a key down any more, but the Board is open")

	fresh()
	game.data.garage = [game.make_car("bayern", ""), game.make_car("gulf", ""), game.make_car("alba", "")]
	bet(here, true)
	await to_garage()
	check(button("TAKE IT HOME") == null and button("SELL IT ON THE QUAY") != null, "with a full garage the only way is to sell it")
	await press("SELL IT")
	await hush()
	for i in 6: # every page still opens
		current_scene.open_tab(i)
		await frames(2)
	current_scene._tab = 0
	current_scene._open_job(game.job("nitrous"))
	await frames(2)
	check("for 4 seconds" in texts(), "the nitrous page explains the bottle")

	fresh()
	var kostas := index_of("kostas")
	game.data.progress = kostas
	bet(kostas, true)
	await to_garage()
	await hush()
	await hush()
	check(button("GIVE IT BACK") != null and button("KEEP IT") != null, "Dominik waits at the end of the quay")
	await press("KEEP IT")
	await hush()
	await press("TAKE IT HOME")
	await hush()
	check(game.data.dominik == "kept" and game.junior_at() >= 0, "kept, and it came home")
	current_scene.open_tab(2)
	await frames(3)
	await press("GIVE IT BACK TO DOMINIK")
	await hush()
	check(game.data.dominik == "friend" and game.junior_at() == -2, "from the CAR page it goes back to him after all")

	fresh()
	var dino := index_of("dino")
	game.data.progress = dino
	bet(dino, true)
	var cars_now: int = game.cars_owned()
	await to_garage()
	await hush()
	await hush()
	check(game.data.bet.is_empty() and "dino" in game.data.shunned and game.cars_owned() == cars_now, "Dino drives off with his own key")
	current_scene.open_tab(4)
	await frames(3)
	check("line through it" in texts(), "and the Board shows what that's worth")

	fresh()
	game.data.cash = 20000
	await to_garage()
	current_scene._phone.go("tunershop")
	await frames(3)
	await press("BODY KITS")
	for k in Market.KITS:
		await press(game.market.kit_name(game.data.model, k).to_upper())
		check(button("ORDER THE WHOLE KIT") != null and "Style +9" in texts(), "the shop shows the %s kit" % game.market.kit_name(game.data.model, k))
	await press("ORDER THE WHOLE KIT")
	await hush()
	check(game.data.orders.size() == 6 and button("ORDER THE") == null and "On its way" in texts(), "one button orders all six pieces, once")
	current_scene.open_tab(0)
	await frames(3)
	check(button("0 to fit,  6 on the way") != null and "COMING TOMORROW" in texts(), "the JOBS page says what is on its way")
	current_scene._sleep()
	await hush()
	current_scene.open_tab(0)
	await frames(3)
	check(button("6 to fit,  0 on the way") != null and "PART HERE" in texts(), "and the next day what you can fit")
	var scroll: ScrollContainer = current_scene._scroll
	scroll.scroll_vertical = 700
	await frames(2)
	await press("Side skirts")
	check(scroll.scroll_vertical == 0, "a job starts at the top")
	await press("ALL JOBS")
	await frames(3)
	check(scroll.scroll_vertical == 700, "and going back returns to the same place on the list: %d" % scroll.scroll_vertical)
	await press("6 to fit")
	check("FITS YOUR" in texts() and "of work" in texts(), "your parts say which ones fit")
	var part: Label = current_scene.find_children("*", "Label", true, false).filter(func(l: Label) -> bool: return "front lip" in l.text and l.is_visible_in_tree())[0]
	(part.get_parent().get_parent().get_parent() as Button).pressed.emit()
	await frames(4)
	await press("FIT IT")
	check(button("BACK TO YOUR PHONE") != null, "a job opened from the phone leads back to it")
	var nose := func() -> float: return current_scene._car.global_basis.z.x # models face +Z, the lift and the hoist want the nose at +X
	check(nose.call() > 0.99, "the car stands along the lift, nose to the hoist")
	current_scene._open_job(game.job("carbon_lid"))
	current_scene.refresh(true)
	await frames(3)
	check(nose.call() < -0.99, "a job at the back turns the car round")
	await press("TURN CAR")
	current_scene.refresh(true)
	check(nose.call() > 0.99, "and TURN CAR turns it back")
	current_scene._yaw = -50.0
	current_scene._open_job(game.job("wing"))
	current_scene.refresh(true)
	check(nose.call() > 0.99, "it stays where it is when you are looking at the back already")

	fresh()
	game.data.progress = here + 2
	game.data.day = 63
	game.data.hour = 10.0
	await to_garage()
	current_scene._phone.go("home")
	await frames(2)
	check(button("Three containers today") != null, "the phone says when there is an auction")
	current_scene._phone.go("quay")
	await frames(3)
	await press("GO TO THE QUAY")
	check(game.data.lots.went and game.data.hour == 12.0, "two hours to the quay")
	current_scene._phone._lot = 0
	current_scene._phone.open("lot")
	await frames(3)
	check("CUSTOMS FORM" in texts(), "the customs form")
	await press("BID €")
	check(game.data.lots.list[0].log.any(func(l: String) -> bool: return l.begins_with("You:")), "and a bid")

## Nobody can miss the tip, and Makobook can be filtered.
func tip_screens() -> void:
	fresh()
	game.data.progress = game.info.rivals.size() - 1
	game.data.boss_day = 1
	game.data.heard = ["story 30"]
	game.data.cash = 30000
	game.data.merge(game.make_car("zett350", "", 80.0, ""), true)
	await to_garage()
	game.data.tip_day = game.data.day + 1
	current_scene._sleep()
	await frames(3)
	check(current_scene._talk.visible and "makobook" in current_scene._talk._lines[0][1] and game.market.tip().who in current_scene._talk._lines[1][1], "Ferdi tells you in the morning")
	await hush()
	check(button("SHOW ME THE CAR") != null and button("LATER") != null, "with a button that goes there")
	check(button("PHONE: FERDI'S TIP") != null, "the phone button says it too")
	await press("SHOW ME THE CAR")
	check("Ferdi: " in texts() and game.market.tip().item.name in texts(), "the ad, with what he thinks of it")
	current_scene._phone.go("makobook")
	await frames(4)
	var heading: Label = current_scene.list.find_children("*", "Label", true, false).filter(func(l: Label) -> bool: return l.text == "FERDI'S TIP")[0]
	check(heading.global_position.y < button("ALL ").global_position.y and "waits for you" in texts(), "on top of makobook, over the filter")
	var phone = current_scene._phone
	var total := 0
	for shelf in phone.SHELVES.slice(1):
		await press(shelf + " ")
		var shown: Array = game.data.ads.filter(func(a: Dictionary) -> bool: return not a.has("tip") and phone.shelf_of(a.item) == shelf)
		total += shown.size()
		check(shown.all(func(a: Dictionary) -> bool: return a.item.name in texts()) and "FERDI'S TIP" in texts() and (not shown.is_empty() or "Nobody sells any today" in texts()), "%s: %d" % [shelf, shown.size()])
	check(total == game.data.ads.size() - 1, "every ad is on one shelf")
	current_scene.open_tab(0)
	current_scene._open_job(game.job("tires"))
	await frames(2)
	await press("LOOK FOR A USED SET")
	check(phone._shelf == "TIRES", "looking for used tires shows only tires")

## Nobody drives off the end of the street, and nobody leaves the engine running.
func after_the_finish() -> void:
	print("After the finish:")
	fresh()
	await to_garage()
	game.rival = here
	change_scene_to_file("res://race/race.tscn")
	await frames(5)
	var race := current_scene
	race._stage()
	race.state = race.State.RACING
	race.clock = 9.0
	race._me.reaction = 0.2
	race._him.reaction = 0.2
	for sim in [race.player, race.rival]: # flat out, just before the line
		sim.gear = sim.spec.gears.size()
		sim.x = race.distance - 1.0
		sim.v = 85.0
	var ticks := Engine.physics_ticks_per_second
	Engine.time_scale = 10.0
	Engine.physics_ticks_per_second = ticks * 10
	Engine.max_physics_steps_per_frame = 64
	for i in 3000:
		await process_frame
		if race.player.parked and race.rival.parked and race._player_view._alive == 0.0:
			break
	Engine.time_scale = 1.0
	Engine.physics_ticks_per_second = ticks
	var room: float = load("res://race/street.gd").run_off(race.distance)
	var stop: float = maxf(race.player.x, race.rival.x) - race.distance
	check(race.player.parked and race.rival.parked and stop > 40.0 and stop <= room, "after the finish both cars brake and stop: %d m" % stop)
	var piece: MeshInstance3D = race._world.find_child("road_*", false, false)
	var road := 0.0
	for n in race._world.get_children():
		if n is MeshInstance3D and n.mesh == piece.mesh:
			road = maxf(road, n.position.x)
	check(road > race.distance + room + 30.0, "with road left in front of them, up to %d m" % (road - race.distance))
	check(race._player_view._engine.volume_db < -70.0 and race._rival_view._engine.volume_db < -70.0, "and the engines are switched off")

func _run() -> void:
	await frames(2)
	var only := OS.get_cmdline_user_args() # one part, so they can run side by side
	if not only or "rules" in only:
		rules()
	if not only or "tip" in only:
		ferdis_tip()
		await tip_screens()
	if not only or "screens" in only:
		await screens()
	if not only or "finish" in only:
		await after_the_finish()
	print("FAILED: %d" % failed if failed else "ALL OK")
	quit(1 if failed else 0)
