extends SceneTree
## Run: godot --headless --path game --script res://test_harbour.gd
## Chapter three so far: nitrous, reputation and races for cars. First the rules, then the same with the real buttons.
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
	check(Sounds.engine(2, false, true).data != Sounds.engine(2, false, false).data, "and it sounds like one")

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
	check(game.no_bet(here) == "", "Tarek would")
	check(game.no_bet(here + 1) != "", "Zofia only when it is her turn")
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
	check(half > 500 and game.data.cash == cash_before + half and game.data.garage.size() == 1 and game.data.bet.is_empty(), "sold on the quay for €%d" % half)
	check(game.no_bet(here).contains("no other car"), "he has no second one")
	bet(here + 1, true)
	game.take_prize(true)
	check(game.data.garage[-1].model == "bokster" and game.cars_owned() == 3, "the Bokster comes home")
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
	check(game.foe(here).model == "gulf", "for money Tarek still drives his own car")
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
	check(game.no_bet(here).contains("forgotten"), "Tarek remembers it even when the others don't: %s" % game.no_bet(here))
	game.data.rep = 0
	game.data.progress = here + 3
	check(game.info.rivals[here + 3].get("only_cars", false) and game.no_bet(here + 3) == "", "whoever only races for cars never shuts the door, so you can't get stuck")
	bet(here + 3, false)
	game.settle(false)
	check(game.no_bet(here + 3) == "", "not even after refusing")
	game.data.garage = []
	check(game.hint().contains("second car"), "without a second car the hint says so: %s" % game.hint())
	for who in game.districts[2].racers + [game.districts[2].boss]:
		for lines in ["before", "beaten", "wins", "pays", "takes", "cheated"]:
			if not who.has(lines) or who[lines].any(func(l: Array) -> bool: return not game.district.people.has(l[0])):
				check(false, "%s has something to say for \"%s\"" % [who.name, lines])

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
	check("you are known" in texts() and button("RACE TAREK   ") != null, "the Board shows your name, and money races as always")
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
	check("you are a rat" in texts() and button("FOR CARS").disabled and not button("RACE TAREK   ").disabled, "nobody puts a key down any more, but the Board is open")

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

func _run() -> void:
	await frames(2)
	rules()
	await screens()
	print("FAILED: %d" % failed if failed else "ALL OK")
	quit(1 if failed else 0)
