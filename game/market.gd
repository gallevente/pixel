class_name Market extends RefCounted
## Buying and selling: Makobook ads, haggling, visits, Tunershop orders and the forum.
## Works on the save game in Game.data. No graphics here.
##
## An item (part you own):   {uid, job, product, name, condition, fault, unknown, fit, effects, look, photo}
##                           tires add {line, size}, wheels {style, inch}, body kit pieces {model} (look: which piece of that kit)
##                           or {uid, car, name, condition, fault, unknown} for a whole car
## An ad (part of a seller): {id, seller, who, item, claim, text, price, floor, patience, days, chat,
##                            seen, asked, visited, found, guess, blocked}

const AD_COUNT := 9
const NEW_PER_DAY := 4
const CAR_SHARE := 0.30 ## how many ads are whole cars
const CAR_FAULTS := ["engine", "belt", "clutch", "gearbox", "shafts"]
const USED_WEIGHT := {"tires": 5, "wheels": 4, "clutch": 2, "shafts": 1, "gearbox": 1, "intake": 2, "exhaust": 2, "coilovers": 2, "fbumper": 1, "rbumper": 1, "wing": 1, "lip": 1, "skirts": 1, "diffuser": 1, "swap": 4, "turbo": 2, "nitrous": 2}
const KIT_NAMES := {"fbumper": "%s front bumper (%s)", "rbumper": "%s rear bumper (%s)", "lip": "%s front lip (%s)", "skirts": "%s side skirts (%s)", "diffuser": "%s diffuser (%s)", "wing": "%s wing (%s)"} ## [kit, car]
## The four kits of every car: its own, the sport trim from the factory, and two from the aftermarket. cost: next to its own kit. Names are in cars.json.
const KITS := {
	"": {cost = 1.0, seen = 3, pieces = ["lip", "skirts", "diffuser", "wing"], text = "Bolts onto the bumpers you have."},
	"sport": {cost = 1.6, seen = 3, pieces = ["fbumper", "rbumper", "skirts", "wing"], text = "What the fast one left the factory with. Subtle, and everybody who knows will know."},
	"street": {cost = 1.1, seen = 2, pieces = ["fbumper", "rbumper", "lip", "skirts", "wing"], text = "Straight from a tuning meet in 2003. Not subtle."},
	"race": {cost = 1.4, seen = 1, pieces = ["fbumper", "rbumper", "lip", "skirts", "diffuser", "wing"], text = "Made for a track, a rally or a poster. Will be driven to the supermarket."},
}

var info: Dictionary
var game

func _init(owner) -> void:
	game = owner
	info = game.read("makobook")

# --- Items ------------------------------------------------------------------

func make_item(job_id: String, product := 0, condition := 100.0, fault := "") -> Dictionary:
	var products: Array = game.job(job_id).products
	var real: Dictionary = products[0] if fault == "fake" else products[product]
	game.data.next_uid += 1
	return {
		uid = game.data.next_uid, job = job_id, product = product, name = products[product].name,
		condition = condition, fault = fault, unknown = false, fit = 100.0,
		effects = real.get("effects", {}), look = real.get("look", ""), photo = real.photo, new_price = products[product].price,
	}

## Makes a part from a short description: {job, line, size}, {job, style, inch}, {job, model}, {job, engine} or {job, product}.
func build(make: Dictionary, condition := 100.0, fault := "") -> Dictionary:
	if make.has("product"):
		return make_item(make.job, int(make.product), condition, fault)
	var item := {}
	match make.job:
		"tires":
			var l := line(make.line)
			item = {name = "%s %s %s" % [l.brand, l.name, make.size], line = make.line, size = make.size, photo = "tire:" + make.size, new_price = tire_price(l, make.size),
				effects = {grip = l.grip, wear = l.wear, slide = l.slide, rolling = l.rolling, wet = l.get("wet", 1.0), loose = l.get("loose", 1.0)}}
		"swap":
			var e: Dictionary = game.engines[make.engine]
			item = {name = e.name, engine = make.engine, photo = e.photo, new_price = int(e.price)}
		"wheels": # fakes are sold under the real name
			var real: String = "replica" if fault == "fake" else make.style
			var rim: Dictionary = game.tires.rims[real]
			item = {name = rim_name(make.style, int(make.inch)), style = real, inch = int(make.inch), photo = "rim:%s:%d" % [real, make.inch], new_price = rim_price(make.style, int(make.inch)),
				effects = {mass = rim.mass, inertia = rim.inertia}}
		_: # body kit
			var kit: String = make.get("kit", "")
			var look: String = kit + "_" + make.job if kit else make.job
			item = {name = tr(KIT_NAMES[make.job]) % [kit_name(make.model, kit), game.variants[make.model].short], model = make.model, look = look,
				photo = "kit:%s:%s" % [make.model, look], new_price = kit_price(make.model, make.job, kit), effects = game.job(make.job).effects}
	game.data.next_uid += 1
	item.merge({uid = game.data.next_uid, job = make.job, condition = condition, fault = fault, unknown = false, fit = 100.0, look = ""})
	return item

func kit_name(model: String, kit: String) -> String:
	return game.cars[model].kit[kit if kit else "name"]

## Bumpers cost twice what goes under them.
func kit_price(model: String, slot: String, kit: String) -> int:
	var prices: Dictionary = game.cars[model].kit
	return round_price({"fbumper": prices.lip * 2.0, "rbumper": prices.diffuser * 2.0}.get(slot, prices.get(slot, 0.0)) * KITS[kit].cost)

## "wing" or "street_wing", as in the kit's model, to what build() needs. "sport" alone is every piece of it.
func kit_makes(model: String, looks: Array) -> Array:
	var out := []
	for look: String in looks:
		var kit := look.get_slice("_", 0) if "_" in look or look in KITS else ""
		for slot in KITS[kit].pieces if look in KITS else [look.trim_prefix(kit + "_")]:
			out.append({job = slot, model = model, kit = kit})
	return out

## Any kit that has this piece. The plain ones are everywhere, the wild ones are rare.
func _any_kit(slot: String) -> String:
	var kinds := {}
	for k in KITS:
		if slot in KITS[k].pieces:
			kinds[k] = KITS[k].seen
	return _weighted(kinds)

func line(id: String) -> Dictionary:
	for l in game.tires.lines:
		if l.id == id:
			return l
	return {}

func rim_name(style: String, inch: int) -> String:
	return tr("%s, %d inch") % [game.tires.rims[style].name, inch]

## Bigger and wider costs more, as everywhere.
func tire_price(l: Dictionary, size: String) -> int:
	var s: Dictionary = game.size_of(size)
	return round_price(l.price * (1.0 + (s.inch - 14) * 0.16 + (s.w - 175) * 0.004))

func rim_price(style: String, inch: int) -> int:
	return round_price(game.tires.rims[style].price * (1.0 + (inch - 14) * 0.18))

## Saves from before tire sizes and fitted body kits: old style parts are swapped for what they would be now.
func modernize() -> void:
	var d: Dictionary = game.data
	var stock: String = game.cars[d.model].tire
	var renew := func(item: Dictionary) -> Dictionary:
		var new := {}
		match item.get("job", ""):
			"tires":
				if not item.has("size"):
					new = {job = "tires", line = ["dun_season", "han_sport", "toy_semi"][clampi(int(item.get("product", 0)), 0, 2)], size = stock}
			"wheels":
				if not item.has("style"):
					new = {job = "wheels", style = "original" if item.get("look", "") == "wheel_original" or int(item.get("product", 0)) == 1 else "replica", inch = game.size_of(stock).inch}
			"lip", "wing":
				if not item.has("model"):
					new = {job = item.job, model = d.model}
		if not new:
			return item
		var made := build(new, item.get("condition", 100.0))
		made.unknown = item.get("unknown", false)
		return made
	d.stash = d.stash.map(renew)
	for o in d.orders:
		if not o.has("item"):
			o.item = renew.call(make_item(o.job, int(o.product)) if game.job(o.job).has("products") else {job = o.job, product = o.product})
	for s in d.selling:
		if not s.item.has("car"):
			s.item = renew.call(s.item)
	var had: int = d.ads.size()
	d.ads = d.ads.filter(func(a: Dictionary) -> bool: return a.item.has("car") or a.item.has("new_price"))
	for offer in d.ads + d.selling: # cars that were for sale before there were types and half miles
		if offer.item.has("car"):
			offer.item.car.merge({variant = "", best_quarter = 0.0, best_half = 0.0, fathers = false, livery = Livery.none()})
	fill(had - d.ads.size()) # only for ads that were too old to read, or restarting would bring new ones every time

## What an honest person would pay for it used.
func value(item: Dictionary, condition := -1.0) -> float:
	var new_price := 0.0
	if item.has("value"): # leftovers such as the back seats
		return item.value
	if item.has("car"):
		var state: float = item.condition if condition < 0.0 else condition
		return game.car_price(item.car) * (0.22 + 0.78 * state / 100.0) * (0.65 if item.fault and state == item.condition else 1.0)
	var products: Array = game.job(item.job).get("products", [])
	if item.has("new_price"):
		new_price = item.new_price
	elif products:
		new_price = products[clampi(int(item.product), 0, products.size() - 1)].price * (0.5 if int(item.product) < 0 else 1.0)
	if condition < 0.0:
		condition = item.condition
	return new_price * (0.10 + 0.60 * condition / 100.0) * (0.4 if item.get("fault", "") and condition == item.condition else 1.0)

static func round_price(p: float) -> int:
	return maxi(int(snappedf(p, 5.0 if p >= 40.0 else 1.0)), 1)

static func condition_word(c: float) -> String:
	return TranslationServer.translate("like new") if c >= 80.0 else TranslationServer.translate("in good shape") if c >= 60.0 else TranslationServer.translate("used but fine") if c >= 40.0 else TranslationServer.translate("well used") if c >= 22.0 else TranslationServer.translate("for the brave")

## Parts read better in lower case, cars keep their name.
func _plain(item: Dictionary) -> String:
	return item.name if item.has("car") else game.low(item.name)

func fault_text(fault: String) -> String:
	return info.faults[fault].name

# --- Ads --------------------------------------------------------------------

func _pick(list: Array) -> Variant:
	return list[game.rng.randi() % list.size()]

func _weighted(weights: Dictionary) -> String:
	var total := 0.0
	for k in weights:
		total += weights[k]
	var roll: float = game.rng.randf() * total
	for k in weights:
		roll -= weights[k]
		if roll < 0.0:
			return k
	return weights.keys()[0]

## Wraps a car you own, or one that is for sale, as an item.
func car_item(car: Dictionary) -> Dictionary:
	var sum := 0.0
	for slot in car.parts:
		if game.info.slots.has(slot):
			sum += car.parts[slot].condition
	game.data.next_uid += 1
	return {uid = game.data.next_uid, car = car, name = game.car_name(car), condition = snappedf(sum / game.info.slots.size(), 1.0), fault = "", unknown = false, photo = "car"}

func _make_car_item(condition: float, faulty: bool) -> Dictionary:
	var weights := {}
	for id in game.market_cars():
		weights[id] = game.cars[id].weight * (3.0 if game.cars[id].has("from") else 1.0) # what you unlocked should also turn up
	var id := _weighted(weights)
	var types := {}
	for type in game.variants[id].types:
		types[type] = game.variants[id].types[type].weight
		if types[type] <= 2.0 and game.rep_counts() and game.data.rep >= game.SOLID: # people offer you the good ones first
			types[type] *= 2.0
	var car: Dictionary = game.make_car(id, _pick(game.cars[id].colors), condition, _weighted(types)) # with luck, the one everybody wants
	if game.rng.randf() < 0.3: # one panel came from somewhere else
		car.paint[_pick(["door_r", "hood", "bumper_f"])] = {color = _pick(game.cars[id].colors), quality = 70.0, seed = game.rng.randi() % 1000}
	var fault := ""
	if faulty:
		fault = _pick(CAR_FAULTS)
		var part: Dictionary = car.parts[fault]
		part.merge({fault = fault, unknown = true}, true)
		part.condition = 12.0 if fault == "belt" else maxf(part.condition - 15.0, 8.0)
	var item := car_item(car)
	item.fault = fault
	return item

## A used part somebody might sell. Two out of three are for a car you own.
func _random_part(job_id: String, condition: float, faulty: bool, gold: bool) -> Dictionary:
	var mine: Array = [game.data.model] + game.data.garage.map(func(c: Dictionary) -> String: return c.model)
	var id: String = _pick(mine) if game.rng.randf() < 0.67 else _pick(game.market_cars())
	match job_id:
		"tires":
			var lines: Array = game.tires.lines.filter(game.unlocked).map(func(l: Dictionary) -> String: return l.id)
			return build({job = "tires", line = _pick(["pir_semi", "toy_semi", "moc_sport"]) if gold else _pick(lines), size = _pick(game.cars[id].sizes)}, condition, job_id if faulty else "")
		"wheels": # the size first, then a design that comes in it
			var inch: int = _pick(game.inches(id))
			var kinds := {"steel": 2, "replica": 4, "original": 4, "mesh": 1}
			for k in kinds.keys():
				if inch > game.tires.rims[k].max:
					kinds.erase(k)
			var kind: String = "mesh" if gold else _weighted(kinds)
			return build({job = "wheels", style = kind, inch = inch}, condition, "" if not faulty else "fake" if kind == "original" else job_id)
		"swap":
			return build({job = "swap", engine = _pick(game.cars[id].swaps.keys().filter(func(e: String) -> bool: return game.engine_power(e, id) > game.engine_power("", id) + 5.0))}, condition, job_id if faulty else "")
	if game.job(job_id).get("kit", false):
		return build({job = job_id, model = id, kit = _any_kit(job_id)}, condition, job_id if faulty else "")
	var products: Array = game.job(job_id).products.filter(game.unlocked)
	return make_item(job_id, products.size() - 1 if gold else game.rng.randi() % products.size(), condition, job_id if faulty else "")

func make_ad(car := {}) -> Dictionary:
	var whole_car: bool = game.rng.randf() < CAR_SHARE or not car.is_empty()
	var kinds := {}
	for k in info.sellers:
		kinds[k] = info.sellers[k].weight
	var kind := _weighted(kinds)
	var s: Dictionary = info.sellers[kind]
	var parts := USED_WEIGHT.duplicate()
	for id in USED_WEIGHT:
		if not game.unlocked(game.job(id)):
			parts.erase(id)
	var job_id := _weighted(parts)
	var gold: bool = game.rng.randf() < 0.03 # one ad in thirty: the seller has no idea
	var condition: float = clampf(game.rng.randfn(45.0, 17.0), 8.0, 88.0)
	var faulty := false
	if gold:
		kind = "grandpa"
		s = info.sellers[kind]
		condition = game.rng.randf_range(80.0, 96.0)
	elif game.rng.randf() < s.fault:
		faulty = true
		condition = maxf(condition - 10.0, 6.0)
	var item := car_item(car) if car else _make_car_item(condition, faulty) if whole_car else _random_part(job_id, snappedf(condition, 1.0), faulty, gold)
	var fault: String = item.fault
	condition = item.condition
	var claim := clampf(condition + (s.boast * game.rng.randf_range(0.5, 1.0)), 0.0, 97.0)
	var price: float = value(item, claim) * game.rng.randf_range(s.ask[0], s.ask[1]) * (0.35 if gold else 1.0)
	if fault and s.tells: # honest people price the fault in
		price *= 0.65
	if game.rep_counts(): # word gets round, also on makobook
		price *= 0.9 if game.data.rep >= game.SOLID else 1.1 if game.data.rep < game.SHADY else 1.0
	var text: String = _pick(s.car_ads if whole_car else s.ads).format({part = item.name if whole_car else game.low(item.name), PART = item.name.to_upper(), km = "%d.000" % game.rng.randi_range(128, 290)})
	if fault: # every bad ad has an honest clue in it
		text += ("" if text.right(1) in [".", "!", "?", ")", "“"] else ".") + " " + info.faults[fault].clue
	game.data.next_uid += 1
	return {
		id = game.data.next_uid, seller = kind, who = _pick(s.names), item = item, claim = claim, text = text,
		price = round_price(price), floor = round_price(price * s.floor), patience = 3, days = game.rng.randi_range(2, 5),
		chat = [], seen = false, asked = false, visited = false, found = false, guess = [], blocked = false,
	}

## One of the three cars you can start with. The sellers are real, but the dice are not: no faults, and they always answer.
func first_ad(f: Dictionary) -> Dictionary:
	var car: Dictionary = game.make_car(f.model, f.color, 50.0, f.variant)
	for slot in f.parts:
		car.parts[slot].condition = float(f.parts[slot])
	car.parts.engine.name = f.engine
	for panel in f.paint:
		car.paint[panel] = {color = f.paint[panel], quality = 40.0, seed = 3.0}
	game.data.next_uid += 1
	return {
		id = game.data.next_uid, seller = f.seller, who = f.who, item = car_item(car), claim = float(f.claim), text = f.text,
		price = int(f.price), floor = int(f.floor), patience = 3, days = 99, scripted = true, tip = f.tip, remark = f.remark,
		chat = [], seen = false, asked = false, visited = false, found = false, guess = [], blocked = false,
	}

func fill(count := AD_COUNT) -> void:
	for i in count:
		game.data.ads.append(make_ad())

func _say(ad: Dictionary, me: bool, text: String) -> void:
	ad.chat.append({me = me, text = text})

func _line(ad: Dictionary, line: Variant) -> String:
	var text: String = _pick(line) if line is Array else line
	text = text.format({price = "€%d" % ad.price, condition = condition_word(ad.claim), fault = fault_text(ad.item.fault) if ad.item.fault else ""})
	return text if ad.seller in ["student", "mystery"] else text.left(1).to_upper() + text.substr(1) # some people type properly

## True when the seller reads the message and simply never answers.
func _left_on_seen(ad: Dictionary, extra := 0.0) -> bool:
	if game.rep_counts():
		extra += -0.08 if game.data.rep >= game.SOLID else 0.15 if game.data.rep < game.TRUST else 0.0
	if ad.visited or ad.has("tip") or game.rng.randf() >= info.sellers[ad.seller].seen + extra:
		return false
	ad.seen = true
	return true

func can_message(ad: Dictionary) -> bool:
	return not ad.seen and not ad.blocked

func ask(ad: Dictionary) -> void:
	var s: Dictionary = info.sellers[ad.seller]
	ad.asked = true
	_say(ad, true, tr("Hi! Is it still available? What shape is it in?"))
	if _left_on_seen(ad):
		return
	if ad.item.fault and s.tells:
		ad.found = true
		_say(ad, false, _line(ad, s.bad))
	else:
		_say(ad, false, _line(ad, s.bad if ad.item.fault else s.good))

func offer(ad: Dictionary, amount: int) -> void:
	var s: Dictionary = info.sellers[ad.seller]
	var low: bool = amount < ad.price * 0.65
	_say(ad, true, tr("Would you take €%d?") % amount)
	if _left_on_seen(ad, 0.35 if low else 0.0):
		return
	if amount >= ad.floor:
		ad.price = amount
		ad.patience = 0
		_say(ad, false, _line(ad, s.accept))
		return
	ad.patience -= 1
	if low and not ad.has("tip") and (s.touchy or game.rng.randf() < 0.15):
		ad.blocked = true
		_say(ad, false, s.insult)
		return
	ad.price = maxi(round_price(ad.price - (ad.price - ad.floor) * 0.45), int(ad.floor))
	_say(ad, false, _line(ad, s.counter if ad.patience > 0 else s.refuse))

## Three sensible offers below the current price.
func offers(ad: Dictionary) -> Array:
	var out := []
	for cut in [0.9, 0.75, 0.55]:
		var o := round_price(ad.price * cut)
		if o < ad.price and o not in out:
			out.append(o)
	return out

## Knowing the subject: a forum thread or some experience.
func expert(job_id: String) -> bool:
	if job_id == "car":
		return "car" in game.data.threads or (game.level("mechanics") >= 4 and game.level("engines") >= 4)
	job_id = {"skirts": "lip", "diffuser": "lip", "fbumper": "lip", "rbumper": "lip"}.get(job_id, job_id) # one thread covers all the plastic
	return job_id in game.data.threads or game.level(game.job(job_id).skill) >= 3

## What you need to know about to judge this ad.
func subject(ad: Dictionary) -> String:
	return "car" if ad.item.has("car") else ad.item.job

func visit(ad: Dictionary) -> void:
	game.data.hour += 1.0
	ad.visited = true
	var c: float = ad.item.condition
	if expert(subject(ad)):
		ad.guess = [c, c]
		ad.found = ad.item.fault != ""
	else:
		var off: float = game.rng.randf_range(-8.0, 8.0)
		ad.guess = [clampf(snappedf(c + off - 12.0, 5.0), 0.0, 100.0), clampf(snappedf(c + off + 12.0, 5.0), 0.0, 100.0)]
		ad.found = ad.found or (ad.item.fault != "" and game.rng.randf() < 0.35)
	game.save_game()

## Show the seller what is wrong with it.
func point_out(ad: Dictionary) -> void:
	_say(ad, true, tr("I had a look, and %s.") % fault_text(ad.item.fault))
	ad.floor = round_price(ad.floor * 0.55)
	ad.price = maxi(round_price(ad.price * 0.7), int(ad.floor))
	ad.pointed = true
	ad.patience = maxi(int(ad.patience), 1)
	_say(ad, false, "%s" % _line(ad, info.sellers[ad.seller].counter))

## Cars you put up for sale stay on the driveway until somebody collects them.
func room_for_car() -> bool:
	var for_sale: int = game.data.selling.filter(func(s: Dictionary) -> bool: return s.item.has("car")).size()
	return game.cars_owned() + for_sale < game.car_limit()

func buy(ad: Dictionary) -> bool:
	if not ad.visited or game.data.cash < ad.price or (ad.item.has("car") and not room_for_car()):
		return false
	game.data.cash -= int(ad.price)
	var item: Dictionary = ad.item
	if item.has("car"):
		for slot in item.car.parts: # an untrained eye learns the truth on the road
			var part: Dictionary = item.car.parts[slot]
			part.unknown = part.get("fault", "") != "" and not ad.found
		if game.data.choosing:
			game.first_car(item.car)
			game.save_game()
			return true
		game.data.garage.append(item.car)
		game.data.ads.erase(ad)
		game.save_game()
		return true
	if ad.found and item.fault == "fake": # you know what you bought
		item = build({job = "wheels", style = "replica", inch = item.inch}, item.condition)
	else:
		item.unknown = not (ad.found or expert(item.job))
	game.data.stash.append(item)
	game.data.ads.erase(ad)
	game.save_game()
	return true

# --- Tunershop --------------------------------------------------------------

## make: see build().
func order(make: Dictionary) -> bool:
	var item := build(make)
	if game.data.cash < item.new_price:
		return false
	game.data.cash -= item.new_price
	game.data.orders.append({item = item})
	game.save_game()
	return true

# --- Forum ------------------------------------------------------------------

func read_thread(job_id: String) -> void:
	game.data.hour += 1.0
	game.data.threads.append(job_id)
	game.save_game()

# --- Selling ----------------------------------------------------------------

const ASKS := {"Cheap": 0.75, "Fair": 1.0, "Greedy": 1.4}
const SALE_CHANCE := {"Cheap": 0.75, "Fair": 0.45, "Greedy": 0.15}

func sell(item: Dictionary, how: String) -> void:
	game.data.stash.erase(item)
	game.data.selling.append({item = item, how = how, price = round_price(value(item) * ASKS[how])})
	game.save_game()

## Puts data.garage[i] up for sale. The car you are using can't be sold, so you always keep one.
func sell_car(i: int, how: String) -> void:
	var item := car_item(game.data.garage.pop_at(i))
	game.data.selling.append({item = item, how = how, price = round_price(value(item) * ASKS[how])})
	game.save_game()

func take_back(sale: Dictionary) -> void:
	game.data.selling.erase(sale)
	if sale.item.has("car"):
		game.data.garage.append(sale.item.car)
	else:
		game.data.stash.append(sale.item)
	game.save_game()

# --- Sealed containers --------------------------------------------------------

const RIVALS := ["scrap", "collector", "flipper"]

## Three containers on the quay every third day, once the Harbour knows you. [] on other days.
func lots() -> Array:
	var c: Dictionary = info.containers
	if not game.unlocked(c) or int(game.data.day) % 3 != 0:
		return []
	if game.data.lots.get("day", 0) != game.data.day:
		game.data.lots = {day = game.data.day, went = false, list = [make_lot(), make_lot(), make_lot()]}
	return game.data.lots.list

## Days until the next auction, 0 when it is today.
func next_lots() -> int:
	return (3 - int(game.data.day) % 3) % 3

## What is inside decides the form, never the other way round: weight, country and port are always true.
## The sentence is honest about rubbish, and a valuable load may hide behind a dull one.
func make_lot() -> Dictionary:
	var c: Dictionary = info.containers
	var lot := {kind = _weighted({junk = 8, parts = 8, engine = 3, car = 1}), items = [], state = "open", price = 0, holder = "", log = []}
	match lot.kind:
		"junk":
			var j: Dictionary = _pick(c.junk)
			game.data.next_uid += 1
			lot.items = [{uid = game.data.next_uid, name = j.name, value = j.value, note = tr("Out of a container"), photo = "crate", condition = 100.0, fault = "", unknown = false}]
			lot.merge({kg = int(j.kg * game.rng.randf_range(0.92, 1.08)), country = j.country, form = j.form})
		"parts":
			var n: int = game.rng.randi_range(1, 3)
			for i in n:
				lot.items.append(_container_part())
			lot.merge({kg = 90 + n * game.rng.randi_range(45, 130), country = _weighted({Japan = 35, Germany = 40, Italy = 25}), form = _pick(c.parts_forms)})
		"engine":
			var id: String = _pick(c.engines)
			var faulty: bool = game.rng.randf() < 0.25
			var e := build({job = "swap", engine = id}, snappedf(game.rng.randf_range(35.0, 90.0), 1.0), "swap" if faulty else "")
			e.unknown = faulty
			lot.items = [e]
			lot.merge({kg = int(game.engines[id].get("kg", 150.0)) + game.rng.randi_range(60, 130), country = "Germany" if id.begins_with("merk") else "Japan", form = _pick(c.engine_forms + c.covers)})
		"car":
			var id: String = _pick(c.cars)
			var types := {}
			for t in game.variants[id].types:
				types[t] = game.variants[id].types[t].weight
			var car: Dictionary = game.make_car(id, _pick(game.cars[id].colors), game.rng.randf_range(30.0, 70.0), _weighted(types))
			var item := car_item(car)
			if game.rng.randf() < 0.3: # sat in a container for a year: something gave up
				var fault: String = _pick(CAR_FAULTS)
				car.parts[fault].merge({fault = fault, unknown = true}, true)
				item.fault = fault
			lot.items = [item]
			lot.merge({kg = int(game.specs[id].mass) - 75 + game.rng.randi_range(30, 90), country = "Germany" if id == "junior" else "Japan", form = _pick(c.car_forms) if game.rng.randf() < 0.4 else _pick(c.covers)})
	lot.port = _pick(c.ports[lot.country])
	lot.value = lot.items.reduce(func(sum: float, i: Dictionary) -> float: return sum + value(i), 0.0)
	# what each regular would pay at most
	var collects: bool = game.rng.randf() < (0.75 if lot.kind in ["car", "engine"] else 0.3 if lot.value > 2500.0 else 0.0)
	var flips: float = maxf(lot.value * game.rng.randf_range(0.5, 1.0), 200.0) if lot.kind == "parts" else game.rng.randf_range(200.0, 600.0) if lot.kind == "junk" else game.rng.randf_range(300.0, 800.0) # parts he can price
	lot.most = {scrap = round_price(lot.kg * 0.3), collector = round_price(lot.value * game.rng.randf_range(0.55, 0.85)) if collects else 0, flipper = round_price(flips)}
	_rivals_bid(lot, 100)
	return lot

## A used part worth taking home: good tires, wheels, a kit, carbon or a race gearbox.
func _container_part() -> Dictionary:
	var condition := snappedf(game.rng.randf_range(40.0, 90.0), 1.0)
	var id: String = _pick(info.containers.cars)
	match _weighted({tires = 4, wheels = 3, turbo = 2, nitrous = 2, carbon = 3, bucket = 2, kit = 2, racebox = 1, shafts = 1, clutch = 1}):
		"tires":
			return build({job = "tires", line = _pick(["moc_sport", "bad_sport", "toy_semi", "pir_semi"]), size = _pick(game.cars[id].sizes)}, condition)
		"wheels":
			var inch: int = _pick(game.inches(id))
			return build({job = "wheels", style = _pick(["original", "mesh", "deep5"].filter(func(r: String) -> bool: return inch <= game.tires.rims[r].max)), inch = inch}, condition)
		"carbon":
			return make_item(_pick(["carbon_hood", "carbon_lid", "carbon_doors", "plexi"]), 0, condition)
		"kit":
			var slot: String = _pick(KIT_NAMES.keys())
			return build({job = slot, model = id, kit = _any_kit(slot)}, condition)
		"turbo", "nitrous":
			return make_item(_pick(["turbo", "nitrous"]), game.rng.randi() % 2, condition)
		"bucket": return make_item("bucket", 0, condition)
		"racebox": return make_item("racebox", 0, condition)
		"shafts": return make_item("shafts", 1, condition)
	return make_item("clutch", 2, condition)

func bid_step(price: int) -> int:
	return maxi(50, round_price(price * 0.1))

## The regulars bid against each other from this price on. Whoever wants it most holds it, at one step over the second.
func _rivals_bid(lot: Dictionary, from: int) -> void:
	var keen: Array = RIVALS.filter(func(r: String) -> bool: return lot.most[r] >= from).map(func(r: String) -> Array: return [lot.most[r], r])
	keen.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	if keen.is_empty():
		return
	var name := func(r: String) -> String: return info.containers.bidders[r]
	if keen.size() > 1:
		lot.price = mini(int(keen[0][0]), round_price(keen[1][0]) + bid_step(int(keen[1][0])))
		lot.log.append(tr("%s drops out at €%d.") % [name.call(keen[1][1]), keen[1][0]])
	else:
		lot.price = from
	lot.holder = keen[0][1]
	lot.log.append("%s: €%d." % [name.call(lot.holder), lot.price])

func can_bid(lot: Dictionary, amount: int) -> bool:
	return lot.state == "open" and game.data.lots.get("went", false) and amount <= game.data.cash and not (game.rep_counts() and game.data.rep < game.SHADY)

## You bid. The regulars answer, or it is yours.
func bid(lot: Dictionary, amount: int) -> void:
	if not can_bid(lot, amount):
		return
	lot.price = amount
	lot.holder = "you"
	lot.log.append(tr("You: €%d.") % amount)
	_rivals_bid(lot, amount + bid_step(amount))
	if lot.holder == "you":
		lot.state = "won"
		lot.log.append(tr("Going once, going twice... yours, for €%d.") % amount)
	game.save_game()

func let_go(lot: Dictionary) -> void:
	if lot.state == "open" and lot.holder not in ["", "you"]:
		lot.state = "lost"
		lot.log.append(tr("Sold to %s for €%d.") % [game.low(info.containers.bidders[lot.holder]), lot.price])
	elif lot.state == "open":
		lot.state = "passed"
	game.save_game()

## Pay, open the doors, and take what is inside. A car with no room at home goes to the scrap dealer for half. Returns what happened.
func open_lot(lot: Dictionary) -> Array:
	if lot.state != "won" or game.data.cash < lot.price:
		return []
	game.data.cash -= int(lot.price)
	lot.state = "opened"
	var out := []
	for item in lot.items:
		if item.has("car"):
			if room_for_car():
				game.data.garage.append(item.car)
				out.append(tr("A whole %s, under a centimetre of dust. It's at home now.") % item.name)
			else:
				var cash := round_price(value(item) * 0.5)
				game.data.cash += cash
				out.append(tr("A whole %s. No room at home, so the scrap dealer takes it for €%d.") % [item.name, cash])
		else:
			game.data.stash.append(item)
			out.append(item.name + ("" if item.has("value") else ", %d%%" % item.condition))
	game.save_game()
	return out

# --- Overnight --------------------------------------------------------------

## Moves everything on by a day. Returns the news for the morning.
func new_day() -> Array:
	var news := []
	var d: Dictionary = game.data
	for o in d.orders:
		d.stash.append(o.item)
		news.append(tr("Tunershop delivered: %s.") % o.item.name)
	d.orders = []

	for ad in d.ads.duplicate():
		var name := _plain(ad.item)
		ad.days -= 1
		if ad.blocked:
			d.ads.erase(ad)
		elif ad.seen: # they read it. Now what?
			var roll: float = game.rng.randf()
			if roll < 0.4:
				d.ads.erase(ad)
				news.append(tr("%s never answered. The %s: sold.") % [ad.who, name])
			elif roll < 0.7:
				ad.seen = false
				ad.days = maxi(int(ad.days), 1)
				_say(ad, false, tr("hi sorry only saw this now. yes still available"))
				news.append(tr("%s answered as if nothing happened.") % ad.who)
			else:
				ad.seen = false
				ad.days = maxi(int(ad.days), 1)
				ad.price = round_price(ad.price * game.rng.randf_range(0.7, 0.85))
				ad.floor = mini(int(ad.floor), int(ad.price))
				_say(ad, false, tr("Still there? €%d if you come today.") % ad.price)
				news.append(tr("%s dropped the price of the %s to €%d.") % [ad.who, name, ad.price])
		elif ad.days <= 0:
			d.ads.erase(ad)
			if ad.chat or ad.visited:
				news.append(tr("The %s from %s: sold to someone faster.") % [name, ad.who])
	fill(mini(NEW_PER_DAY, AD_COUNT - d.ads.size()))

	for sale in d.selling.duplicate():
		var buyer: String = _pick(info.buyers)
		var what := _plain(sale.item)
		if game.rng.randf() < SALE_CHANCE[sale.how]:
			d.cash += int(sale.price)
			d.selling.erase(sale)
			news.append(tr("Sold: %s to %s for €%d.") % [what, buyer, sale.price])
			if sale.item.get("car", {}).get("fathers", false):
				d.dominik = "sold"
				news.append(tr("Dominik saw his father's car on makobook. He didn't write anything. He didn't have to."))
		elif game.rng.randf() < 0.6:
			news.append(tr("%s: \"Is this still available?\" You said yes. Seen ✓✓") % buyer)
	return _look_around() + news

# --- Ferdi's tip ------------------------------------------------------------

## The ad Ferdi found for you, or {}.
func tip() -> Dictionary:
	for ad in game.data.ads:
		if ad.has("tip") and not ad.has("scripted"):
			return ad
	return {}

## Can this car, fully built, beat the next one who only races for cars? The list was measured, test_harbour.gd checks it.
func can_win(car: Dictionary) -> bool:
	return car.get("variant", "") in game.info.rivals[game.next_rival()].get("beaten_by", {}).get(car.model, [])

## Next is somebody who only races for cars, and nothing you own will ever be quick enough.
func _stuck() -> bool:
	var i: int = game.next_rival()
	return i == int(game.data.progress) and game.info.rivals[i].has("beaten_by") and not can_win(game.data) \
		and not game.data.garage.any(can_win) and -game.bet_gap(i, false) <= game.edge()

## Without luck a car like that took up to 99 days to turn up. So Ferdi asks around, and within a week there is one.
## He looked under it: nothing is wrong with it, and it waits for you. Returns the news.
func _look_around() -> Array:
	var d: Dictionary = game.data
	var ad := tip()
	if not _stuck():
		d.tip_day = 0
		if ad: # you have something better now
			ad.erase("tip")
			ad.days = 2
		return []
	if ad:
		return []
	if d.tip_day == 0:
		d.tip_day = d.day + game.rng.randi_range(2, 5)
	for a in d.ads:
		if a.item.has("car") and can_win(a.item.car) and can_message(a) and not a.item.fault and a.price <= d.cash:
			ad = a
	if ad.is_empty():
		if d.day < d.tip_day:
			return []
		var types: Dictionary = game.info.rivals[game.next_rival()].beaten_by
		for i in 12: # leave some money for building it up, or else the cheapest
			var id: String = _pick(types.keys())
			var other := make_ad(game.make_car(id, _pick(game.cars[id].colors), game.rng.randf_range(60.0, 85.0), _pick(types[id])))
			if ad.is_empty() or other.price < ad.price:
				ad = other
			if ad.price < d.cash * 0.6:
				break
		d.ads.append(ad)
	ad.tip = game.info.rivals[game.next_rival()].tip
	ad.days = 99
	d.tip_day = 0
	return [tr("Ferdi found you a car on makobook: %s, €%d.") % [ad.item.name, ad.price]]
