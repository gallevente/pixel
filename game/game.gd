extends Node
## Everything that happens outside a race: money, clock, skills, jobs, wear and saving.
## Loaded once as the global "Game". No graphics here, so it can be tested on its own.

const VERSION := 1
const SETTINGS := "user://settings.cfg"
enum { AUTO = -1, LOW, MEDIUM, HIGH }
const DAY_START := 8.0
const DAY_END := 20.0
const FERDI_RATE := 20 ## euro per hour
const PLATES := 25 ## euros for your own number plate
const EIGHTH := 201.168
const QUARTER := 402.336
const HALF := 804.672
const MILES := {"1/8": EIGHTH, "1/4": QUARTER, "1/2": HALF}
const RECORDS := {"1/8": "best", "1/4": "best_quarter", "1/2": "best_half"}
const DISTRICTS := ["blocks", "industrial", "harbour"] ## files in data/, in the order you climb through them
const RACE_MINUTES := 20.0 ## how much of the night one race takes
const NIGHT := 360.0 ## minutes from 20:00 until the sky stops changing
const MOUNT_KIT := 240 ## euro, for engines that don't bolt straight in
const PLACES := {
	"driveway": {"name": "Driveway", "cars": 2, "price": 0},
	"warehouse": {"name": "Warehouse", "cars": 4, "price": 2000},
}
const VIDEO_REACH := {"none": 0, "partly": 1, "yes": 2} ## levels you can be short after watching
## Wear per race in percent, from GDD section 8
const WEAR := {"tires": 2.0, "oil": 3.0, "clutch": 1.0, "belt": 0.5, "shafts": 0.5, "gearbox": 0.4, "engine": 0.4, "turbo": 0.5, "nitrous": 0.3}
const MONEY_SHIFT := 50.0 ## percent of engine condition for a downshift to twice the revs it can take
const REFILL := 35 ## euro for a full bottle of nitrous
const TRUST := 40 ## below this reputation nobody races you for cars
const SHADY := 25 ## and below this you are a rat
const SOLID := 70
const WELSHED := 35 ## reputation it costs when you lose and don't pay
const KEPT_JUNIOR := 30 ## and when you keep the car of Dominik's father
const QUICK := 1.0 / 35.0 ## steps for flawless() when many runs have to be worked out
const INCH_KG := 2.5 ## every inch of rim over the factory size makes the car this much heavier...
const INCH_STYLE := 6.0 ## ...and turns this many more heads
const EDGE := 0.3 ## seconds you should be quicker on paper before you bet your car, see edge()

var testing := not OS.has_feature("store") ## CHAPTERS in the title menu. The builds for the stores don't have it
var info: Dictionary ## data/garage.json
var data: Dictionary ## the save game
var rival := 0 ## chosen opponent for tonight: a place on the Board, or -1, -2 and -3 for the strangers who race for money
var rng := RandomNumberGenerator.new()
var cars: Dictionary ## data/cars.json
var tires: Dictionary ## data/tires.json
var engines: Dictionary ## data/engines.json: from the factory or to swap in
var sounds: Dictionary ## data/voices.json: what every engine sounds like, and with a turbo kit
var variants: Dictionary ## data/variants.json: the types every car was sold as, and how rare they are
var lids: Dictionary ## data/lids.json: where the boot lid of every car is, measured by art/build_cars.py
var districts := [] ## data/blocks.json and so on: racers, boss, people, story and weather
var district := {people = {}, weather = {}, story = {}, scenes = {}, morning = {}} ## the same for all districts together
var crowd := 0 ## what the crowd added to the last prize
var climbed := false ## the last race took somebody's place on the Board
var _pace := [] ## [power per kilo, model, type] of every car there is
var _runs := {} ## what flawless() has worked out already
var _run_keys: Array = CarSpec.new().get_property_list().filter(func(p: Dictionary) -> bool: return p.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and p.usage & PROPERTY_USAGE_STORAGE).map(func(p: Dictionary) -> String: return p.name) ## all that makes a car quick or slow
var specs := {} ## model -> CarSpec
var base: CarSpec: ## the current car as it left the factory
	get: return specs[data.model]
var can_save := true ## tests switch this off
var slot := "save" ## name of the save file. The newgame try-out has its own, so it never touches your real game
var own_slot := "save" ## the game you come back to after trying out a chapter
var at_title := true ## the title screen shows once per start
## graphics: LOW, MEDIUM, HIGH or AUTO. auto: what AUTO has come down to on this device, see PixelView
var settings := {volume = 80.0, full_screen = false, graphics = AUTO, auto = LOW if OS.has_feature("armeabi-v7a") else HIGH, frame_rate = OS.has_feature("mobile"),
	language = "de" if TranslationServer.get_locale().begins_with("de") else "en"} ## the phone's own language until you choose one
var hint_to := "" ## where tapping the hint goes: race, tune, car, makobook, ad or the id of a job
var hint_ad := {} ## the ad it talks about
var market: Market

## A car with nothing on it yet. The car you are working on lives directly in `data`, the others wait in data.garage with the same keys.
## Something new that belongs to a car goes in here, and nowhere else: older saves get it from here too.
static func blank_car() -> Dictionary:
	return {model = "", variant = "", color = "", parts = {}, paint = {}, removed = [], tune = {}, working = {}, best = 0.0, best_quarter = 0.0, best_half = 0.0, fathers = false, livery = Livery.none()}

static var CAR_KEYS: Array = blank_car().keys()

func _init() -> void:
	rng.randomize()
	var file := ConfigFile.new()
	if file.load(SETTINGS) == OK:
		for key in settings:
			settings[key] = file.get_value("settings", key, settings[key])
	_read_data()
	new_game()

## Everything in data/, in the language of the game.
func _read_data() -> void:
	TranslationServer.set_locale(settings.language)
	info = read("garage")
	cars = read("cars")
	tires = read("tires")
	engines = read("engines")
	sounds = read("voices")
	for id in engines:
		_complete_engine(engines[id])
		engines[id].voice = sounds.voices[id]
	variants = read("variants")
	lids = read("lids")
	for id in variants: # what the factory fitted always bolts in
		for type in variants[id].types:
			if type and not cars[id].swaps.has(engine_id(id, type)):
				cars[id].swaps[engine_id(id, type)] = "bolt"
	info.rivals = []
	districts = []
	for id in DISTRICTS:
		_add_district(id)
	for id in cars:
		specs[id] = load("res://data/%s.tres" % id)
		specs[id].voice = sounds.voices[id]
	market = Market.new(self)

func read(file: String) -> Variant:
	return _in_our_language(JSON.parse_string(FileAccess.get_file_as_string("res://data/%s.json" % file)))

## The data files are in English, and text/de.po knows the German for every line in them.
## Ids are single words in small letters, so they stay as they are, and a country is the key to its ports.
func _in_our_language(what: Variant, key := "") -> Variant:
	if what is Dictionary:
		for k in what:
			what[k] = _in_our_language(what[k], k)
	elif what is Array:
		for i in what.size():
			what[i] = _in_our_language(what[i])
	elif what is String and key != "country" and (" " in what or what != what.to_lower()):
		return tr(what)
	return what

func set_language(to: String) -> void:
	set_setting("language", to)
	_read_data()
	_rename_things()
	save_game()

## What you own got its name in the language you had at the time. Messages and most ads stay as they are, they are gone in a few days.
func _rename_things() -> void:
	var german: Translation = TranslationServer.get_translation_object("de")
	var words := {} # the other language -> ours
	var shapes := [] # [how a name looks in the other language, the same in ours, small letters inside]
	for text in german.get_message_list():
		words[german.get_message(text) if settings.language == "en" else text] = tr(text)
	for shape: String in ["Stock wheels, %d inch", "Stock %s", "Worn %s", "Gearbox of the %s", "%s, %d inch"] + Market.KIT_NAMES.values():
		var theirs: String = german.get_message(shape) if settings.language == "en" else shape
		for sign in ["(", ")"]:
			theirs = theirs.replace(sign, "\\" + sign)
		shapes.append([RegEx.create_from_string("^" + theirs.replace("%s", "(.+)").replace("%d", "(\\d+)") + "$"), tr(shape).replace("%d", "%s"), shape == "Stock %s"])
	_rename(data, words, shapes)

func _rename(what: Variant, words: Dictionary, shapes: Array, key := "") -> Variant:
	if what is Dictionary:
		for k in what:
			what[k] = _rename(what[k], words, shapes, str(k))
	elif what is Array:
		for i in what.size():
			what[i] = _rename(what[i], words, shapes, key)
	elif what is String and key in ["name", "note", "form", "line", "text", "tip", "remark"]:
		var big: String = what.left(1).to_upper() + what.substr(1)
		if what in words or big in words:
			return words.get(what, words.get(big))
		for shape in shapes if key == "name" else []:
			var found: RegExMatch = shape[0].search(what)
			if found:
				return shape[1] % Array(found.strings.slice(1)).map(func(part: String) -> String:
					part = _rename(part, words, shapes, "name")
					return low(part) if shape[2] else part)
	return what

## Small letters, for the middle of a sentence. German nouns keep their capital, and these are the only words that aren't nouns.
func low(text: String) -> String:
	return text.to_lower() if settings.language == "en" or text in tr("SMALL WORDS").split(", ") else text

## One long Board: the next district goes on where the last one stopped.
func _add_district(id: String) -> void:
	var d: Dictionary = read(id)
	d.merge({id = id, from = info.rivals.size()})
	d.boss.boss = true
	districts.append(d)
	info.rivals.append_array(d.racers + [d.boss])
	for key in district:
		district[key].merge(d.get(key, {}))

var _deaf_until := 0
## A phone's back button does what Escape does, and a call in the middle of a race pauses it.
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and Time.get_ticks_msec() >= _deaf_until:
		_deaf_until = Time.get_ticks_msec() + 200 # Godot 4.8 reports one press twice on Android 16
		for down: bool in [true, false]:
			var e := InputEventKey.new()
			e.physical_keycode = KEY_ESCAPE
			e.pressed = down
			Input.parse_input_event(e)
	elif what == NOTIFICATION_APPLICATION_PAUSED and is_inside_tree() and not get_tree().paused:
		var scene := get_tree().current_scene
		if scene and scene.has_method("_pause"):
			scene._pause()

func _ready() -> void:
	if "chapter2" in OS.get_cmdline_user_args() or "chapter3" in OS.get_cmdline_user_args():
		can_save = false
		at_title = false
		if "chapter2" in OS.get_cmdline_user_args():
			_try_chapter_two()
		else:
			_try_chapter_three()
	else:
		if "newgame" in OS.get_cmdline_user_args(): # a second game next to your own. It goes on where you left it
			slot = "newgame"
			own_slot = slot
		load_game()
	_apply_settings()
	get_tree().node_added.connect(func(n: Node) -> void:
		if n is BaseButton:
			n.pressed.connect(play.bind("click")))

# --- Sound and settings -----------------------------------------------------

## Plays one of the sounds in game/sounds.
func play(sound: String, volume := 1.0) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = load("res://sounds/%s.wav" % sound)
	p.volume_linear = volume
	p.process_mode = PROCESS_MODE_ALWAYS # buttons click while the game is paused too
	p.finished.connect(p.queue_free)
	add_child(p)
	p.play()
	return p

func set_setting(key: String, value: Variant) -> void:
	settings[key] = value
	_apply_settings()
	if can_save:
		var file := ConfigFile.new()
		for k in settings:
			file.set_value("settings", k, settings[k])
		file.save(SETTINGS)

func detail() -> int:
	return settings.auto if settings.graphics == AUTO else settings.graphics

func _apply_settings() -> void:
	get_tree().call_group("views", "detail")
	AudioServer.set_bus_volume_linear(0, settings.volume / 100.0)
	var full := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	if not OS.has_feature("mobile") and full != settings.full_screen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if settings.full_screen else DisplayServer.WINDOW_MODE_WINDOWED)

func new_game() -> void:
	data = {
		version = VERSION, day = 1, hour = DAY_START, cash = int(market.info.first.cash), races = 0, wins = 0,
		skills = {}, tools = [], studied = [], learned_today = [],
		choosing = true, # no car yet: the driveway is empty and makobook has three ads
		garage = [], place = "driveway",
		ads_day = 0, # last day you looked at makobook
		tip_day = 0, # the day Ferdi finds you a car at the latest, 0 while he isn't looking
		progress = 0, heard = [], weather = ["dry", "dry"], # beaten so far, scenes seen, today and tomorrow
		boss_day = 0, minute = 0.0, turns = [[], []], # last boss beaten, minutes since 20:00, when the weather changes
		rented = {}, # tool -> the day you have it
		meet_day = 0, meet = [], gig_day = 0, gigs = [], # who races for money tonight, and who pays for a pair of hands today
		rematch_day = 0, lost_day = 0, # the last time a rematch paid, and a lost race
		rep = 50, bet = {}, # street reputation, and the race for cars that is going on: {i, foe, state = racing, won or lost}
		stakes = {}, lost = {}, bet_done = [], refused = [], # racer -> the car they put up, the cars of yours they drive, who has lost theirs, whom you didn't pay
		shunned = [], dominik = "", lots = {}, # who didn't pay you, what you did with Dominik's car (friend, kept or sold), today's containers
		stash = [], ads = [], orders = [], selling = [], threads = [], news = [], next_uid = 0, trims = true,
	}
	var car := make_car("corsetta", "") # nobody sees this one. The rules always need a car, until you buy yours
	car.parts = {
		tires = {name = tr("Tired Dunloop Allround"), size = cars.corsetta.tire, condition = 45.0, fit = 100.0, effects = {grip = 0.758}},
		engine = {name = tr("1.2 with 214,000 km"), condition = 62.0, fit = 100.0},
		oil = {name = tr("Something black"), condition = 35.0, fit = 100.0},
		belt = {name = tr("Original belt, probably"), condition = 42.0, fit = 100.0},
		clutch = {name = tr("Stock clutch"), condition = 55.0, fit = 100.0},
		gearbox = {name = tr("Stock gearbox"), condition = 66.0, fit = 100.0},
		shafts = {name = tr("Stock driveshafts"), condition = 68.0, fit = 100.0},
	}
	data.merge(car)
	for s in info.skills:
		data.skills[s] = {level = 0, xp = 0.0}
	data.ads = market.info.first.ads.map(market.first_ad)

## The car you picked becomes yours, and makobook opens for real.
func first_car(car: Dictionary) -> void:
	for k in CAR_KEYS:
		data[k] = car[k]
	data.choosing = false
	data.ads = []
	market.fill()

## For tests and for trying things out: the tired Corsetta that everything was tuned with, and €300.
func skip_choice() -> void:
	data.choosing = false
	data.cash = 300
	data.ads = []
	market.fill()

## Leaves this game as it is and goes to the test game of a chapter, 1 to 3: a clean start, or where you left it.
## Each chapter has a file of its own, so your own game is never touched.
func play_chapter(n: int, clean: bool) -> void:
	save_game()
	slot = _chapter_slot(n)
	at_title = false
	climbed = false
	new_game()
	rival = 0
	if not clean:
		return load_game()
	if n == 2:
		_try_chapter_two()
	elif n == 3:
		_try_chapter_three()
	save_game()

func _chapter_slot(n: int) -> String:
	return "%s_chapter%d" % [own_slot, n]

## The day a chapter's test game is on, 0 if there is none.
func chapter_day(n: int) -> int:
	var file := "user://%s.json" % _chapter_slot(n)
	var saved = JSON.parse_string(FileAccess.get_file_as_string(file)) if FileAccess.file_exists(file) else null
	return int(saved.get("day", 0)) if saved is Dictionary else 0

func in_chapter() -> bool:
	return slot != own_slot

func back_to_own_game() -> void:
	save_game()
	slot = own_slot
	at_title = false
	climbed = false
	new_game()
	rival = 0
	load_game()

## The morning after Kevin, with a decent car. Goes on top of a new game.
func _try_chapter_two() -> void:
	data.choosing = false
	data.merge(make_car("bayern", "1e3a30", 75.0), true)
	for make in [{job = "intake", product = 0}, {job = "exhaust", product = 0}, {job = "ecu", product = 0}, {job = "coilovers", product = 0}, {job = "tires", line = "han_sport", size = tire_size()}]:
		data.parts[make.job] = market.build(make, 80.0)
	for skill in data.skills:
		data.skills[skill].level = 4
	data.merge({day = 16, cash = 3500, place = "warehouse", races = 60, wins = 30, progress = int(districts[1].from), boss_day = 15, removed = ["seats", "spare", "carpet"], ads = []}, true)
	data.heard = ["story 11"]
	data.turns = [_turns("dry"), _turns("dry")]
	market.fill()
	auto_tune()
	rival = next_rival()

## The same for the Harbour: the morning after Frau Diesel, with a good car and a second one to bet.
func _try_chapter_three() -> void:
	data.choosing = false
	data.merge(make_car("neo", "3c4c6c", 80.0, "xwheels"), true)
	for make in [{job = "intake", product = 0}, {job = "exhaust", product = 0}, {job = "ecu", product = 0}, {job = "coilovers", product = 0}, {job = "tires", line = "toy_semi", size = tire_size()},
			{job = "clutch", product = 2}, {job = "shafts", product = 1}, {job = "nitrous", product = 0}]:
		data.parts[make.job] = market.build(make, 85.0)
	data.garage = [make_car("bayern", "a82430", 70.0, "bayern28")]
	for skill in data.skills:
		data.skills[skill].level = 6
	data.merge({day = 60, cash = 9000, place = "warehouse", races = 140, wins = 70, progress = int(districts[2].from), boss_day = 59, removed = ["seats", "spare", "carpet"], ads = []}, true)
	data.tools = info.tools.keys()
	data.heard = ["story 21"]
	data.turns = [_turns("dry"), _turns("dry")]
	market.fill()
	auto_tune()
	rival = next_rival()

## Nothing has happened in this game yet.
func is_fresh() -> bool:
	return data.heard.is_empty() and data.day == 1 and data.races == 0

## A new game. The old one is kept as a copy, under a name that is never used twice.
func start_over() -> void:
	if can_save and FileAccess.file_exists(_path()):
		save_game()
		DirAccess.copy_absolute(_path(), "user://%s_day%d_%d.json" % [slot, data.day, Time.get_unix_time_from_system()])
	new_game()
	rival = 0
	climbed = false
	save_game()

# --- Saving -----------------------------------------------------------------

func _path(ending := ".json") -> String:
	return "user://" + slot + ending

func save_game() -> void:
	if not can_save:
		return
	var file := FileAccess.open(_path(".json.new"), FileAccess.WRITE)
	if not file:
		push_warning("Could not save: %s" % error_string(FileAccess.get_open_error()))
		return
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	# Keep the previous save, and only swap in a file that was written completely
	var dir := DirAccess.open("user://")
	if dir.file_exists(slot + ".json"):
		dir.rename(slot + ".json", slot + ".bak")
	dir.rename(slot + ".json.new", slot + ".json")

func load_game() -> void:
	for path in [_path(), _path(".bak")]:
		if not FileAccess.file_exists(path):
			continue
		var loaded = JSON.parse_string(FileAccess.get_file_as_string(path))
		if loaded is Dictionary and loaded.get("version") == VERSION:
			data.merge(loaded, true) # anything missing keeps its new-game value
			data.choosing = loaded.get("choosing", false) # older games began with a car
			if data.place == "garage": # what the warehouse used to be
				data.place = "warehouse"
			for car in _every_car():
				car.merge(blank_car())
			_for_each_car(_modernize)
			if not loaded.get("trims", false): # from before the sport models had their own bumpers
				_for_each_car(_add_trim)
				data.trims = true
			_rename_things()
			rival = next_rival()
			market.modernize()
			return
		push_warning("%s could not be read, trying the backup" % path)
	var old := ConfigFile.new() # record from before there was a save file
	if slot == "save" and old.load("user://best.cfg") == OK:
		data.best = old.get_value("best", base.name, 0.0)

# --- Cars -------------------------------------------------------------------

## Every car in the save, wherever it stands: yours, in an ad, on the crate, with somebody who won it, or in a container.
func _every_car() -> Array:
	var out: Array = [data] + data.garage + data.stakes.values()
	for cars_of_yours: Array in data.lost.values():
		out.append_array(cars_of_yours)
	var items: Array = (data.ads + data.selling).map(func(offer: Dictionary) -> Dictionary: return offer.item)
	for lot: Dictionary in data.lots.get("list", []):
		items.append_array(lot.items)
	return out + items.filter(func(i: Dictionary) -> bool: return i.has("car")).map(func(i: Dictionary) -> Dictionary: return i.car)

## A used car in about this condition. An empty color means as modelled, an empty variant the type in its .tres file.
func make_car(id: String, color: String, condition := 50.0, variant := "") -> Dictionary:
	var parts := {}
	for slot in info.slots:
		parts[slot] = {name = tr("Stock %s") % low(info.slots[slot]), condition = clampf(snappedf(condition + rng.randf_range(-14.0, 14.0), 1.0), 8.0, 95.0), fit = 100.0}
	parts.tires.merge({name = tr("Worn %s") % market._pick(["Dunloop Allround", "Lang Lang Green Hope", "Contigental EcoKontakt"]), size = cars[id].tire, effects = {grip = 0.758}}, true)
	var tune := {}
	for s in info.sliders:
		tune[s.id] = s.stock
	tune.final = specs[id].final_drive
	var engine := engine_id(id, variant)
	if engine:
		parts.engine.merge({name = engines[engine].name, engine = engine}, true)
		tune.final = engines[engine].final
	for slot in cars[id].get("comes_with", []): # a wing from the factory
		parts[slot] = market.build({job = slot, model = id}, parts.engine.condition)
	for make in market.kit_makes(id, trim_of(id, variant)): # the figures of this type were measured with its trim on, so it changes none of them
		var piece := market.build(make, parts.engine.condition)
		piece.effects = parts.get(make.job, {}).get("effects", {})
		parts[make.job] = piece
	return blank_car().merged({model = id, variant = variant, color = color, parts = parts, tune = tune}, true)

## Saves from before tire sizes and fitted body kits.
func _modernize() -> void:
	var p: Dictionary = data.parts
	for s in info.sliders:
		if not data.tune.has(s.id):
			data.tune[s.id] = s.stock
	if not p.tires.has("size"):
		p.tires.size = cars[data.model].tire
	if p.has("wheels") and not p.wheels.has("style"):
		p.wheels.merge({style = "original" if p.wheels.get("look", "") == "wheel_original" else "replica", inch = size_of(cars[data.model].tire).inch})

func _add_trim() -> void:
	var new: Dictionary = make_car(data.model, "", data.parts.engine.condition, data.variant).parts
	for slot in Market.KIT_NAMES:
		if new.has(slot) and not data.parts.has(slot):
			data.parts[slot] = new[slot]

# --- Types ------------------------------------------------------------------

## The body kit pieces this type left the factory with, see kit_makes() in market.gd.
func trim_of(id: String, variant: String) -> Array:
	return variants[id].types.get(variant, {}).get("comes_with", [])

func type_of(car: Dictionary = data) -> Dictionary:
	return variants[car.model].types.get(car.get("variant", ""), variants[car.model].types[""])

## The engine this type left the factory with. "" is the one in the car's own .tres file.
func engine_id(id: String, variant: String) -> String:
	return variants[id].types.get(variant, {}).get("engine", variant)

## "Alba Romera 174 GTX 3.2 V6". Keeps its name when you swap the engine, as in real life.
func car_name(car: Dictionary = data) -> String:
	return "%s %s" % [variants[car.model].title, type_of(car).label]

## A car of this type as it left the factory.
func factory(car: Dictionary = data) -> CarSpec:
	var s := _stock(specs[car.model])
	_set_drive(s, type_of(car).get("drive", ""))
	_put_engine(s, engines.get(engine_id(car.model, car.get("variant", "")), {}), car.model)
	return s

func car_line(car: Dictionary = data) -> String:
	if not car.get("variant", ""):
		return cars[car.model].line
	return tr("%s-wheel drive. %s") % [[tr("Front"), tr("Rear"), tr("All")][factory(car).drive], engines[engine_id(car.model, car.variant)].text]

func engine_power(id: String, model_id: String) -> float:
	return engines[id].power if id else float(power(specs[model_id]))

## What it costs in good condition. A stronger type is worth more, but only while that engine is still in it.
func car_price(car: Dictionary) -> float:
	var basic: float = cars[car.model].price
	var usual := _engine_price(power(specs[car.model]))
	var worth := func(id: String) -> float:
		return maxf(basic + 1.6 * (engines[id].price - usual), basic * 0.55) if id else basic
	return minf(worth.call(engine_id(car.model, car.get("variant", ""))), worth.call(car.parts.engine.get("engine", ""))) \
		* {"front": 0.9, "all": 1.1}.get(type_of(car).get("drive", ""), 1.0) * type_of(car).get("value", 1.0) # collectors pay for some of them

## Some types came with other driven wheels than the rest.
func _set_drive(s: CarSpec, to: String) -> void:
	if to == "all" and s.drive != CarSpec.Drive.ALL:
		s.drive = CarSpec.Drive.ALL
		s.driven_load = 1.0
		s.efficiency -= 0.07
		s.wheel_inertia *= 2.0
		s.mass += 90.0
	elif to == "front" and s.drive == CarSpec.Drive.ALL:
		s.drive = CarSpec.Drive.FRONT
		s.driven_load = 0.61
		s.efficiency += 0.07
		s.wheel_inertia *= 0.5
		s.mass -= 90.0

static func _engine_price(hp: float) -> float:
	return snappedf(0.0078 * pow(hp, 2.34), 10.0)

## The list holds what you can look up: litres, horsepower and torque with their revs. This works out the rest.
## Engines that were tuned by hand have a curve of their own and keep it.
func _complete_engine(e: Dictionary) -> void:
	if not e.has("curve"):
		var hp: float = e.hp[0]
		var top: float = e.hp[1]
		var nm: float = e.nm[0]
		var turbo: bool = e.get("turbo", false)
		var diesel: bool = e.get("diesel", false)
		e.limiter = e.get("redline", top + (800.0 if diesel else 600.0 if top < 6500.0 else 400.0))
		e.curve = [[700, nm * (0.35 if turbo else 0.52)], [(700.0 + e.nm[1]) / 2.0, nm * (0.72 if turbo else 0.87)], [e.nm[1], nm]]
		if e.nm.size() > 2: # flat until here, as turbo engines like it
			e.curve.append([e.nm[2], nm])
		e.curve.append_array([[top, hp * 7023.0 / top], [e.limiter + 100.0, hp * 7023.0 / top * (0.45 if diesel else 0.6)]])
		e.merge({idle = 750 if e.cylinders > 4 else 850, kg = 60.0 + 32.0 * e.litres + (25.0 if diesel else 0.0) + (12.0 if turbo else 0.0) + 8.0 * (e.cylinders - 4),
			inertia = 0.06 + 0.04 * e.litres + (0.05 if diesel else 0.0), clutch = nm * 1.6 + 20.0, strength = nm * 1.5, price = _engine_price(hp),
			launch = clampf(e.nm[1] + 700.0, 2600.0, 2800.0) if turbo or diesel else clampf(4600.0 - nm * 8.0, 1800.0, 3800.0)})
		e.gears = [3.75, 2.15, 1.48, 1.14, 0.94, 0.80] if e.get("speeds", 5) == 6 else [3.70, 2.05, 1.36, 1.00, 0.78] if diesel else [3.55, 2.05, 1.38, 1.05, 0.85]
		var fast := 0.93 * pow(hp * 1588.0, 1.0 / 3.0) # top speed in m/s, from power against wind. Top gear is made for it.
		e.final = snappedf(top / 9.55 * 0.305 / (fast * e.gears[-1]), 0.01)
	e.power = e.curve.reduce(func(best: float, p: Array) -> float: return maxf(best, p[0] * p[1] / 7023.0), 0.0)
	e.merge({turbo = false, diesel = false, rotary = false})
	# Nobody lists the boost, but torque per litre gives it away: this much is what an engine makes without a turbo
	var breath := 130.0 if e.rotary else 62.0 if e.diesel else 80.0
	var most: float = e.curve.reduce(func(best: float, p: Array) -> float: return maxf(best, p[1]), 0.0)
	e.boost = snappedf(clampf(most / e.litres / breath - 1.0, 0.3, 2.5), 0.1) if e.turbo else 0.0

func model(id: String) -> PackedScene:
	return load("res://models/%s.glb" % id)

## Material colors for CarView. The dark lines round doors follow the paint.
func colors(hex: String) -> Dictionary:
	if not hex:
		return {}
	var c := Color(hex)
	return {paint = c, door_paint = c, gap = c.darkened(0.65)}

## Cars you can own and buy at this point. Frau Diesel's truck is not one of them.
func market_cars() -> Array:
	return cars.keys().filter(func(id: String) -> bool: return not cars[id].get("npc", false) and unlocked(cars[id]))

## Jobs, parts, tires, cars and weather with a "from" wait until you are that far up the Board.
func unlocked(what: Dictionary) -> bool:
	return data.progress >= what.get("from", 0)

func car_limit() -> int:
	return PLACES[data.place].cars

func move_to(place: String) -> bool:
	if data.place == place or data.cash < PLACES[place].price:
		return false
	data.cash -= PLACES[place].price
	data.place = place
	save_game()
	return true

func cars_owned() -> int:
	return 1 + data.garage.size()

## Makes data.garage[i] the current car and parks this one in its place.
func switch_car(i: int) -> void:
	var out := {}
	for k in CAR_KEYS:
		out[k] = data[k]
		data[k] = data.garage[i][k]
	data.garage[i] = out

## Runs something for every car you own, whichever one is current.
func _for_each_car(what: Callable) -> void:
	what.call()
	for i in data.garage.size():
		switch_car(i)
		what.call()
		switch_car(i)

# --- Clock ------------------------------------------------------------------

func clock_text() -> String:
	return "%02d:%02d" % [int(data.hour), int(round(fmod(data.hour, 1.0) * 60.0))]

func hours_left() -> float:
	return maxf(DAY_END - data.hour, 0.0)

func sleep() -> void:
	data.day += 1
	data.hour = DAY_START
	data.learned_today = []
	data.weather = [data.weather[1], _tomorrow()]
	data.turns = [data.turns[1], _turns(data.weather[1])]
	data.minute = 0.0
	if data.boss_day == data.day - 1 or rival < 0: # a new district opened overnight, or the strangers went home
		rival = next_rival()
	_for_each_car(func() -> void:
		var tool := missing_tool(job(data.working.id)) if data.working and not data.working.ferdi else ""
		if tool in data.rented: # the job isn't done, so the hoist stays another day. Not when you have bought one since
			data.rented[tool] = data.day
			data.cash = maxi(data.cash - int(info.tools[tool].rent), 0)
			data.news.append(tr("Another day with the %s: €%d.") % [low(info.tools[tool].name), info.tools[tool].rent])
		if data.working.get("ferdi", false) and data.day >= data.working.ready_day:
			_complete()
			data.news.append(tr("Ferdi is done. The %s is back home.") % car_name()))
	data.news.append_array(market.new_day())
	for key in district.morning: # something happened overnight
		if data.progress >= int(key) and tell("morning " + key, ["x"]):
			data.news.append(district.morning[key])
	for id in data.shunned:
		if tell("shunned " + id, ["x"]):
			data.news.append(tr("Somebody drew a line through %s's name on the wall. Nobody stands next to him any more.") % _racer(id).name)
	save_game()

# --- Weather ----------------------------------------------------------------

func _tomorrow() -> String:
	var all := {}
	for k in district.weather:
		if unlocked(district.weather[k]):
			all[k] = district.weather[k].chance
	return market._weighted(all)

## In The Blocks a night stays as it starts. Later the sky changes its mind: [{at = minute, to = kind}, ...]
func _turns(kind: String) -> Array:
	var out := []
	if not unlocked(districts[1]):
		return out
	var at := rng.randi_range(0, 4) * RACE_MINUTES + 10.0 # in the middle of a race, never between two
	var chance := 0.75
	while at < 260.0 and rng.randf() < chance:
		kind = market._pick({"dry": ["damp", "damp", "storm"], "cold": ["dry", "damp"], "damp": ["dry", "storm"], "storm": ["damp", "dry"]}[kind])
		out.append({at = at, to = kind})
		at += rng.randi_range(2, 6) * RACE_MINUTES
		chance = 0.55
	return out

## What the sky does at this minute of race night.
func sky(minute: float = data.minute) -> String:
	var kind: String = data.weather[0]
	for turn in data.turns[0]:
		if turn.at <= minute:
			kind = turn.to
	return kind

## How wet the road is, from 0 to 1. Rain soaks it in ten minutes, drying takes about an hour.
func wetness(minute: float = data.minute) -> float:
	var wet: float = district.weather[data.weather[0]].wet
	var goal := wet
	var now := 0.0
	for turn in data.turns[0] + [{at = INF, to = "dry"}]:
		var until := minf(turn.at, minute)
		wet = move_toward(wet, goal, (until - now) / (10.0 if goal > wet else 60.0))
		now = until
		if turn.at >= minute:
			break
		goal = district.weather[turn.to].wet
	return wet

func night_time(minute: float = data.minute) -> String:
	return "%02d:%02d" % [(20 + int(minute) / 60) % 24, int(minute) % 60]

## "Dry. Rain from 21:20, dry from 23:00"
func forecast() -> String:
	var out: String = district.weather[sky()].name
	if not raining() and wetness() > 0.1:
		out += tr(", but the road is still wet")
	var later: Array = data.turns[0].filter(func(turn: Dictionary) -> bool: return turn.at > data.minute).map(func(turn: Dictionary) -> String:
		return tr("%s from %s") % [low(district.weather[turn.to].name), night_time(turn.at)])
	return out + (tr(". Then ") + ", ".join(later) if later else "")

func raining(kind: String = sky()) -> bool:
	return district.weather[kind].wet > 0.0

## Lets a race go by. The weather may be better after that.
func wait() -> void:
	data.hour = maxf(data.hour, DAY_END)
	data.minute = minf(data.minute + RACE_MINUTES, NIGHT)
	save_game()

## Rain only bothers you when you work outside.
func wet_work() -> bool:
	return data.place == "driveway" and raining(data.weather[0])

# --- Roads ------------------------------------------------------------------

func road(i := rival) -> Dictionary:
	return info.roads[foe(i).get("road", "asphalt")]

## Share of its best grip a tire has on this road. tire: its effects, with wet and loose.
func grip_on(on: Dictionary, tire: Dictionary, wet: float, kind: String) -> float:
	return lerpf(on.grip, on.soaked, wet) * district.weather[kind].grip * lerpf(1.0, tire.get("wet", 1.0), wet) * (tire.get("loose", 1.0) if on.get("loose", false) else 1.0)

## Grip against rival i at this minute of the night, for you or for them.
func grip_tonight(mine := true, i := rival, minute: float = data.minute) -> float:
	var tire: Dictionary = data.parts.tires.get("effects", {}) if mine else foe(i).get("tire", {})
	return grip_on(road(i), tire, wetness(minute), sky(minute))

## The car as it drives on the road of rival i. Grip comes separately, because the weather changes it.
func on_road(s: CarSpec, i := rival) -> CarSpec:
	s.rolling += road(i).get("rolling", 0.0)
	s.slide_grip = minf(s.slide_grip + road(i).get("slide", 0.0), 0.85)
	return s

## A flawless run of you or of rival i, on the road you race them on. Dry, or as it is now.
func run_time(mine: bool, i := rival, now := false) -> float:
	var old := rival
	rival = i
	var s := on_road(spec() if mine else rival_spec(), i)
	var tire: Dictionary = data.parts.tires.get("effects", {}) if mine else foe(i).get("tire", {})
	var grip := grip_tonight(mine, i) if now else grip_on(road(i), tire, 0.0, "dry")
	rival = old
	return flawless(s, distance(i), grip).finish

# --- The Board --------------------------------------------------------------

## Opponent i, from the Board or one of tonight's strangers. Whoever won your car brings it when you race for cars again.
func foe(i := rival) -> Dictionary:
	if i < 0:
		return meet()[-1 - i]
	var who: Dictionary = info.rivals[i]
	if data.bet.get("foe", "") == who.id and int(data.bet.i) == i and data.lost.get(who.id, []):
		var car: Dictionary = data.lost[who.id][-1]
		return who.merged({model = car.model, variant = car.variant, paint = car.color, car = car_name(car), tire = car.parts.tires.get("effects", {}), yours = car}, true)
	return who

## Where opponent i races. Strangers come to wherever you are on the Board.
func district_of(i: int) -> Dictionary:
	if i < 0:
		i = next_rival()
	var out: Dictionary = districts[0]
	for d in districts:
		if i >= d.from:
			out = d
	return out

## A district opens the morning after you beat the boss before it.
func is_open(d: Dictionary) -> bool:
	return unlocked(d) and (d.from == 0 or data.day > data.boss_day)

## The one to beat now. Once everybody is beaten it stays on the boss.
func next_rival() -> int:
	var i := mini(int(data.progress), info.rivals.size() - 1)
	return i if is_open(district_of(i)) else i - 1

func rank_of(i: int) -> int:
	return int(districts[0].first_rank) - i

## Your own place, or 0 while you are not on the Board yet.
func my_rank() -> int:
	return rank_of(int(data.progress) - 1) if data.progress > 0 else 0

func can_challenge(i: int) -> bool:
	return i <= int(data.progress) and is_open(district_of(i))

## "1/8", "1/4" or "1/2"
func mile(i := rival) -> String:
	return foe(i).get("mile", "1/8")

func distance(i := rival) -> float:
	return MILES[mile(i)]

## Full prize for taking somebody's place. One rematch a night pays half, after that it is only for fun.
func prize(i := rival) -> int:
	return int(foe(i).prize * (1.0 if i < 0 or i >= int(data.progress) else 0.5 if data.rematch_day != data.day else 0.0))

## Lines that were not heard yet. They count as heard from now on.
func tell(key: String, lines: Array) -> Array:
	if key in data.heard or lines.is_empty():
		return []
	data.heard.append(key)
	save_game()
	return lines

## What a racer says. Lines that only make sense with a certain car stand under "special", and the first that is true wins.
func lines_of(who: Dictionary, what: String) -> Array:
	return _special(who, what, who[what])

func _special(from: Dictionary, what: String, usual: Array) -> Array:
	for case in from.get("special", {}):
		if from.special[case].has(what) and Array(case.split("|")).any(is_so):
			return from.special[case][what]
	return usual

## Is this true right now? Used by the dialogue, so nobody talks about a car you don't have.
func is_so(case: String) -> bool:
	var tire: Dictionary = data.parts.tires.get("effects", {})
	match case:
		"seats in": return "seats" not in data.removed
		"gravel tires": return tire.get("loose", 1.0) >= 1.3
		"nice paint": return data.paint.values().all(func(job: Dictionary) -> bool: return job.quality >= 75.0)
		"swapped": return data.parts.engine.get("engine", "") != engine_id(data.model, data.variant)
		"more cars": return not data.garage.is_empty()
		"welshed": return not data.shunned.is_empty()
		"junior back": return data.dominik == "friend"
		"junior kept": return data.dominik in ["kept", "sold"]
		"junior home": return junior_at() > -2 or data.dominik != ""
		"quick": # good enough for the racers after the next one too
			var i := mini(int(data.progress) + 2, info.rivals.size() - 1)
			return run_time(true, i) - run_time(false, i) < 0.3
	if case.begins_with("drives "):
		return data.model == case.get_slice(" ", 1)
	if case.begins_with("bought "): # one of the three first cars, and nobody has painted over what is funny about it
		for f in market.info.first.ads:
			if f.model == case.get_slice(" ", 1):
				return data.model == f.model and data.color == f.color and data.paint.get(f.flaw, {}).get("color", "") == f.paint.get(f.flaw, "")
	return false

## Puts the name of your car into a line of dialogue.
func fill(text: String) -> String:
	return text.replace("{car}", variants[data.model].short)

func story() -> Array:
	if data.choosing:
		return tell("first car", market.info.first.intro)
	var key := str(int(data.progress))
	var usual: Array = district.story.get(key, [])
	for d in districts:
		usual = _special(d, key, usual)
	var lines := tell("story " + key, usual)
	var here := district_of(next_rival())
	return lines if lines else tell("intro " + here.id, here.get("intro", []))

## One sentence on what to do next, so nobody has to guess. Also sets hint_to, the place to do it.
func hint() -> String:
	if data.choosing:
		hint_to = "makobook"
		return tr("Your driveway is empty. Buy your first car on makobook.")
	hint_to = "race"
	if data.progress >= info.rivals.size():
		return tr("%s is yours. Race anyone you like.") % districts[-1].name
	var i := next_rival()
	if i < data.progress:
		hint_to = "sleep"
		return tr("%s is yours. Get some sleep. The %s opens tomorrow.") % [district_of(i).name, districts[districts.find(district_of(i)) + 1].name]
	var target := tr("Next: %s, number %d.") % [info.rivals[i].name, rank_of(i)]
	if info.rivals[i].get("only_cars", false) and data.garage.is_empty():
		hint_to = "makobook"
		return target + tr(" That one only races for cars, and nobody bets their only one. Any second car will do.")
	if can_race():
		hint_to = "car" if data.working.is_empty() else "jobs"
		return "%s %s." % [target, can_race()]
	var danger := risk()
	if danger.word == "Stupid":
		var calm: Dictionary = data.tune.merged({boost = 0.0, shot = 25.0, ignition = mini(int(data.tune.ignition), 6)}, true)
		var too_much: bool = overload(danger.weakest, stress(spec())) > 0.0 or danger.weakest == "engine" and has("ecu") and data.tune.ignition > 6
		if too_much and overload(danger.weakest, stress(spec(calm))) == 0.0:
			hint_to = "tune"
			return tr("%s But your %s can't take this tune. Turn it down first.") % [target, low(info.slots[danger.weakest])]
		if too_much: # turned all the way down it is still too much: the part has to get stronger
			hint_to = {gearbox = "racebox" if unlocked(job("racebox")) else "gearbox", engine = "swap"}.get(danger.weakest, danger.weakest)
			return tr("%s But your %s can't take the power, even turned down. Fit a stronger one.") % [target, low(info.slots[danger.weakest])]
		hint_to = {engine = "refresh"}.get(danger.weakest, danger.weakest)
		return tr("%s But your %s could give up any moment. See to that first.") % [target, low(info.slots[danger.weakest])]
	var for_keys: bool = info.rivals[i].get("only_cars", false)
	var enough := -edge() if for_keys else 0.12
	var gap := bet_gap(i, false) if for_keys else run_time(true, i) - run_time(false, i)
	var tonight := gap
	if wetness() > 0.0 or sky() != "dry":
		tonight = bet_gap(i) if for_keys else run_time(true, i, true) - run_time(false, i, true)
	if gap < enough and tonight > enough + 0.08:
		if data.progress >= districts[1].from:
			hint_to = "tires"
			return target + tr(" Your car can do it, but not on a road this wet. Wait for it to dry, or fit rain tires.")
		return target + tr(" Your car can do it, but not on a road like tonight's. Wait for a better one.")
	if gap < enough:
		return target + tr(" Your car can do it.")
	if for_keys:
		var tip := market.tip()
		if tip:
			hint_to = "ad"
			hint_ad = tip
			return tr("%s Ferdi found a car that can win this: %s, €%d.") % [target, tip.item.name, tip.price]
		for car in [] if market.can_win(data) else data.garage:
			if market.can_win(car):
				hint_to = "car"
				return tr("%s Your %s at home is the one for this. Switch to it.") % [target, variants[car.model].short]
	var idea := _idea()
	if gap < 0.12: # good enough for money, but this is for the keys
		if hint_to == "makobook":
			idea = tr("This car can't do more. From here it's down to your driving, or a %s.") % (tr("stronger car") if spec().drive == CarSpec.Drive.ALL else tr("car with four driven wheels"))
			if data.tip_day > 0:
				idea += tr(" Ferdi is asking around, give him a few days.")
		return tr("%s On paper %s, but you get one try and your car is on the crate. %s") % [target, tr("it's too close to call") if gap > -0.12 else tr("you are %.1f s quicker") % -gap, idea]
	if data.cash < 60 and hint_to not in ["seats", "spare", "carpet", "tune", "ad"]: # good advice costs money
		hint_to = "money"
		return tr("%s You are about %.1f s too slow, and short on money. Race for some tonight, or find work on your phone.") % [target, gap]
	if data.tip_day > 0 and hint_to == "makobook":
		idea = tr("This car can't do more. Ferdi is asking around for a better one, give him a few days.")
	return tr("%s You are about %.1f s too slow. %s") % [target, gap, idea]

## The cheapest thing that still helps. Looks at today's ads first, because used is cheaper.
func _idea() -> String:
	for id in ["seats", "spare", "carpet"]:
		if not is_done(job(id)):
			hint_to = id
			return tr("Take out weight, it's free.")
	var loose: bool = road(next_rival()).get("loose", false)
	if loose and (data.parts.tires.get("effects", {}).get("loose", 1.0) < 1.3 or data.parts.tires.condition < 35.0):
		hint_to = "tires"
		return tr("This one runs on gravel, and a good set of gravel tires would help a lot.")
	var grip: float = 1.1 if loose else data.parts.tires.get("effects", {}).get("grip", 0.8) # gravel tires are the best there is for gravel
	if grip < 0.80 and data.parts.tires.get("effects", {}).has("wet") and data.progress >= districts[1].from: # gravel tires on a proper road
		hint_to = "tires"
		return tr("Sport tires would help on this road.")
	if grip < 0.85 or data.parts.tires.condition < 35.0:
		return _find("tires", tr("Better tires would help a lot."), grip + 0.03)
	if data.tune.pressure > 1.9:
		hint_to = "tune"
		return tr("Try softer tires on the TUNE page.")
	var spin := _spin(next_rival())
	if spin > 0.8 and data.progress >= districts[2].from and spec().drive != CarSpec.Drive.ALL: # power the road can't take
		if grip < 1.0:
			return _find("tires", tr("The wheels spin for %.1f s on this road. Semi-slicks first, more power won't help.") % spin, 1.0)
		hint_ad = _faster_car()
		if hint_ad:
			hint_to = "ad"
			return tr("The wheels spin for %.1f s on this road, and more power won't fix that. %s sells a %s for €%d.") % [spin, hint_ad.who, hint_ad.item.name, hint_ad.price]
	for slot in ["intake", "exhaust"]:
		if not has(slot):
			return _find(slot, tr("Get a sport intake.") if slot == "intake" else tr("Get a sport exhaust."))
	if unlocked(job("swap")):
		if data.parts.engine.get("engine", "") == engine_id(data.model, data.variant) and power(spec()) < 190:
			hint_to = "swap"
			return tr("Bolt-on parts won't do it here. You need another engine.")
		if not has("turbo"):
			if not has("ecu"):
				return _find("ecu", tr("An ECU tune, and after that a turbo."))
			return _find("turbo", tr("Time for a turbo."))
	elif data.garage.is_empty():
		hint_ad = _faster_car()
		if hint_ad:
			hint_to = "ad"
			return tr("This car is nearly at its limit. %s sells a faster one on makobook for €%d.") % [hint_ad.who, hint_ad.price]
	for slot in ["ecu", "coilovers", "final", "nitrous", "bucket", "plexi", "carbon_hood", "carbon_lid", "carbon_doors", "racebox"]:
		if not (race_box() if slot == "racebox" else has(slot)) and unlocked(job(slot)):
			return _find(slot, tr("Next step: %s.") % low(job(slot).name))
	for slot in ["tires", "engine", "turbo"]: # all of this gets slower as it wears
		if has(slot) and data.parts[slot].condition < 50.0:
			hint_to = {engine = "refresh"}.get(slot, slot)
			return tr("Your %s: only %d%% left, and that costs time. %s") % [low(info.slots.get(slot, tr("Turbo"))), data.parts[slot].condition, tr("Refresh it.") if slot == "engine" else tr("Get new ones.") if slot == "tires" else tr("Get another one.")]
	var now := engine_power(data.parts.engine.get("engine", ""), data.model)
	var bigger: Array = cars[data.model].swaps.keys().filter(func(id: String) -> bool: return engine_power(id, data.model) > now * 1.15)
	if unlocked(job("swap")) and bigger:
		var cheapest: int = bigger.map(func(id: String) -> int: return int(engines[id].price)).min()
		hint_to = "swap" if data.cash >= cheapest else "money"
		return tr("What it needs now is a bigger engine, from €%d.") % cheapest
	if grip < 1.0:
		return _find("tires", tr("Semi-slicks would help now."), 1.0)
	hint_ad = _faster_car()
	if hint_ad:
		hint_to = "ad"
		return tr("This car can't do more, but %s sells a %s for €%d.") % [hint_ad.who, hint_ad.item.name, hint_ad.price]
	hint_to = "makobook"
	return tr("This car can't do more. Save up for a stronger one on makobook.")

## Seconds of wheelspin in a flawless run against racer i, dry.
func _spin(i: int) -> float:
	var tire: Dictionary = data.parts.tires.get("effects", {})
	return flawless(on_road(spec(), i), distance(i), grip_on(road(i), tire, 0.0, "dry"), {}, QUICK).spin

## The best car in today's ads that you can pay for and that is clearly better than yours, or {}.
## In The Blocks both count as they left the factory. Later it has to beat what you built, on the road of your next rival.
func _faster_car() -> Dictionary:
	var best := {}
	var later := unlocked(job("swap"))
	var i := next_rival()
	var tire: Dictionary = data.parts.tires.get("effects", {})
	var for_keys: bool = info.rivals[i].get("only_cars", false) # then the car that forgives more counts as quicker
	var mine := run_time(true, i) + (edge() if for_keys else 0.0) if later else 0.0
	var most := 0.3 if later else power(factory()) / factory().mass * 1.25
	for a in data.ads:
		if a.item.has("car") and a.price <= data.cash and market.can_message(a) and not (a.found and a.item.fault):
			var s := factory(a.item.car)
			var score := power(s) / s.mass
			if later: # seconds you would gain, with your tires, the usual bolt-on parts, and a turbo and nitrous like yours
				_apply(s, {torque = 0.25, mass = -70.0, grip = spec().tire_grip})
				if has("turbo"):
					_boost(s, data.parts.turbo.effects, minf(data.tune.get("boost", 0.0), data.parts.turbo.effects.boost), engines.get(engine_id(a.item.car.model, a.item.car.get("variant", "")), {}).get("turbo", specs[a.item.car.model].diesel))
				if has("nitrous"):
					s.nitro = minf(data.tune.get("shot", 50.0), data.parts.nitrous.effects.nitro)
					s.nitro_time = data.parts.nitrous.effects.seconds
				s.clutch_torque = maxf(s.clutch_torque, peak_torque(s) * 1.4)
				score = mine - (edge(s) if for_keys else 0.0) - flawless(on_road(s, i), distance(i), grip_on(road(i), tire, 0.0, "dry"), {}, QUICK).finish
			if score > most:
				most = score
				best = a
	return best

## Points at the best affordable ad for this job, or at the job itself when there is none.
func _find(id: String, advice: String, min_grip := 0.0) -> String:
	hint_to = id
	if data.stash.any(func(i: Dictionary) -> bool: return i.get("job", "") == id and misfit(i) == "" and i.get("effects", {}).get("grip", 1.0) >= min_grip):
		return advice + tr(" You have one lying around.")
	var fits: Array = data.ads.filter(func(a: Dictionary) -> bool:
		return a.item.get("job", "") == id and market.can_message(a) and a.price <= data.cash and misfit(a.item) == "" \
			and not (a.found and a.item.fault) and a.claim >= 40.0 and a.item.get("effects", {}).get("grip", 1.0) >= min_grip)
	if fits.is_empty():
		return advice
	fits.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.price < b.price)
	hint_to = "ad"
	hint_ad = fits[0]
	return tr("%s %s has one on makobook for €%d.") % [advice, hint_ad.who, hint_ad.price]
# --- Skills -----------------------------------------------------------------

func level(skill: String) -> int:
	return int(data.skills[skill].level)

func xp_needed(skill: String) -> float:
	return 50.0 * (level(skill) + 1)

## Returns how many levels were gained.
func learn(skill: String, xp: float) -> int:
	var s: Dictionary = data.skills[skill]
	var gained := 0
	s.xp += xp
	while s.level < 10 and s.xp >= xp_needed(skill):
		s.xp -= xp_needed(skill)
		s.level += 1
		gained += 1
	return gained

## Ferdi doesn't pay. He teaches.
func shift_at_ferdis(skill: String) -> int:
	data.hour += 6.0
	var gained := learn(skill, 60.0)
	save_game()
	return gained

# --- Money ------------------------------------------------------------------

## Two people a day who pay for a pair of hands: [{id, done}]
func gigs() -> Array:
	if data.gig_day != data.day:
		data.gig_day = data.day
		var all: Array = info.work.map(func(w: Dictionary) -> String: return w.id)
		data.gigs = []
		for i in 2:
			data.gigs.append({id = all.pop_at(rng.randi() % all.size()), done = false})
	return data.gigs

func gig(id: String) -> Dictionary:
	return info.work.filter(func(w: Dictionary) -> bool: return w.id == id)[0]

func do_gig(g: Dictionary) -> bool:
	var w := gig(g.id)
	if g.done or hours_left() < w.hours:
		return false
	g.done = true
	data.hour += float(w.hours)
	data.cash += int(w.pay)
	save_game()
	return true

## Three strangers who race for money tonight. They are as quick as the racers round your place on the Board,
## whatever you drive, so a better car makes this easier too.
func meet() -> Array:
	if data.meet_day != data.day:
		data.meet_day = data.day
		var names: Array = district_of(next_rival()).strangers.duplicate()
		data.meet = []
		for k in 3:
			data.meet.append(_stranger(k, names.pop_at(rng.randi() % names.size())))
	return data.meet

## k: 0 easy, 1 even, 2 hard.
func _stranger(k: int, who: Array) -> Dictionary:
	var here := next_rival()
	var level := clampi(here + [-3, -1, 1][k], 0, info.rivals.size() - 2) # nobody brings another truck
	var like: Dictionary = info.rivals[level]
	var worth: int = info.rivals[level - int(like.get("boss", false))].prize # a boss pays more than he is fast
	var zone: bool = here >= districts[1].from
	var out := {
		id = "stranger", name = who[0], line = who[1], like = like.name, done = false, before = [], beaten = [], wins = [],
		skill = clampf(like.skill + rng.randf_range(-0.06, 0.02), 0.4, 0.9), prize = maxi(Market.round_price(worth * [0.25, 0.4, 0.6][k]), 20),
		mile = market._pick(["1/8", "1/4", "1/4", "1/2"] if zone else ["1/8", "1/8", "1/4"]), road = market._pick([["asphalt", "concrete"], ["asphalt", "concrete", "cobbles"], district_of(here).get("roads", info.roads.keys())][k]) if zone else "asphalt",
	}
	if road_is_loose(out.road):
		out.tire = {loose = 1.35}
	# a car that is about right from the factory, and then tuned until it is exactly right
	var goal := rival_spec(like)
	var want := power(goal) / goal.mass
	if _pace.is_empty():
		for id in variants:
			for type in variants[id].types:
				if variants[id].types[type].weight <= 0.0: # one of one, like Brown's
					continue
				var s := factory({model = id, variant = type})
				_pace.append([power(s) / s.mass, id, type])
	var all := _pace.filter(func(c: Array) -> bool: return unlocked(cars[c[1]]))
	all.sort_custom(func(a: Array, b: Array) -> bool: return absf(log(a[0] / want)) < absf(log(b[0] / want)))
	var car: Array = all[rng.randi() % 12]
	out.merge({model = car[1], variant = car[2], engine = engine_id(car[1], car[2]), paint = market._pick(cars[car[1]].colors), car = car_name({model = car[1], variant = car[2]}),
		effects = {grip = like.get("effects", {}).get("grip", 0.72), mass = -40.0, torque = 0.0}})
	if rng.randf() < 0.45:
		var style: String = market._pick(["replica", "original", "mesh"])
		out.rims = {style = style, inch = market._pick(inches(out.model).filter(func(i: int) -> bool: return i <= tires.rims[style].max))}
	var time := _rough(goal, out.mile)
	var best := [INF, 0.0] # how far off, and with how much torque
	for step in 3: # time goes roughly with the cube root of power, so this comes close enough
		var off := _rough(rival_spec(out), out.mile) / time
		if absf(off - 1.0) < best[0]:
			best = [absf(off - 1.0), out.effects.torque]
		if best[0] < 0.01:
			break
		out.effects.torque = clampf((1.0 + out.effects.torque) * pow(off, 3.5) - 1.0, -0.45, 1.0)
	out.effects.torque = best[1]
	return out

func _rough(s: CarSpec, length: String) -> float:
	return flawless(s, MILES[length], 1.0, {}, QUICK).finish

func road_is_loose(id: String) -> bool:
	return info.roads[id].get("loose", false)

# --- Races for cars, and what people think of you ----------------------------

## Reputation only counts once there is somewhere to race for cars.
func rep_counts() -> bool:
	return districts.any(func(d: Dictionary) -> bool: return d.get("for_cars", false) and is_open(d))

func rep_word() -> String:
	return tr("solid") if data.rep >= SOLID else tr("known") if data.rep >= TRUST else tr("careful with that one") if data.rep >= SHADY else tr("a rat")

func earn_rep(points: int) -> void:
	if rep_counts():
		data.rep = clampi(int(data.rep) + points, 0, 100)

## Empty when racer i would race you for cars tonight, otherwise the reason why not.
func no_bet(i := rival) -> String:
	if i < 0 or not district_of(i).get("for_cars", false):
		return tr("Only for money here")
	var who: Dictionary = info.rivals[i]
	if not can_challenge(i):
		return tr("Not your turn yet")
	if data.garage.is_empty():
		return tr("Nobody bets their only car. Get a second one first")
	if who.id in data.shunned:
		return tr("%s doesn't pay. Nobody bets against him any more") % who.name
	if data.rep < TRUST and not who.get("anyone", false):
		return tr("Nobody races you for cars at the moment. They heard that you don't pay") if not who.get("forgives", false) else tr("%s will, once people talk to you again") % who.name
	if who.id in data.refused:
		return tr("%s hasn't forgotten that you didn't pay") % who.name
	if who.id in data.bet_done and not data.lost.get(who.id, []):
		return tr("%s has no other car to bet") % who.name
	return ""

func _racer(id: String) -> Dictionary:
	return info.rivals.filter(func(r: Dictionary) -> bool: return r.id == id)[0]

## You won, and they drive off with their own key. Your car stays yours, theirs stays theirs, and their name is worth nothing now.
func welsh() -> void:
	var id: String = data.bet.foe
	data.bet = {}
	if id not in data.bet_done:
		data.bet_done.append(id)
	if id not in data.shunned:
		data.shunned.append(id)
	save_game()

## Dominik's father's car goes back to him: the one you are in, or garage[i].
func give_back(i := -1) -> void:
	if i < 0:
		switch_car(0)
		i = 0
	data.garage.remove_at(i)
	earn_rep(20)
	data.dominik = "friend"
	save_game()

## Straight from the crate back to Dominik, without ever driving it home.
func hand_to_dominik() -> void:
	var id: String = data.bet.foe
	data.stakes.erase(id)
	if id not in data.bet_done:
		data.bet_done.append(id)
	data.bet = {}
	earn_rep(20)
	data.dominik = "friend"
	save_game()

## People saw you keep it.
func keep_junior() -> void:
	earn_rep(-KEPT_JUNIOR)
	data.dominik = "kept"
	save_game()

## Where Dominik's father's car is: -1 when you are in it, its place in the garage, or -2 when it isn't yours.
func junior_at() -> int:
	if data.fathers:
		return -1
	for i in data.garage.size():
		if data.garage[i].get("fathers", false):
			return i
	return -2

## The car racer i puts up: one they won from you, or their own.
func stake(i := rival) -> Dictionary:
	var who: Dictionary = info.rivals[i]
	if data.lost.get(who.id, []):
		return data.lost[who.id][-1]
	if not data.stakes.has(who.id):
		data.stakes[who.id] = _car_of(who)
	return data.stakes[who.id]

func _type_of_racer(who: Dictionary) -> String:
	var type: String = who.get("variant", "")
	for t in variants[who.model].get("types", {}):
		if not type and who.get("engine", "") and engine_id(who.model, t) == who.engine and not variants[who.model].types[t].has("drive"):
			type = t
	return type

## The car of a racer as a real one, with everything that is on it, ready to change hands.
func _car_of(who: Dictionary) -> Dictionary:
	var engine: String = who.get("engine", "")
	var type := _type_of_racer(who)
	var car := make_car(who.model, who.paint, 78.0, type)
	if engine and engine != engine_id(who.model, type): # it wasn't born with this one
		car.parts.engine.merge({name = engines[engine].name, engine = engine}, true)
		car.tune.final = engines[engine].final
	var makes := market.kit_makes(who.model, who.get("kit", []))
	makes.append_array([{job = "intake", product = 0}, {job = "ecu", product = 0}, {job = "clutch", product = 2}, {job = "shafts", product = 1}]) # a car worth betting is built to last
	if "exhaust" in who.get("looks", []):
		makes.append({job = "exhaust", product = 0})
	if who.has("rims"):
		makes.append({job = "wheels", style = who.rims.style, inch = int(who.rims.inch)})
	if who.has("boost"):
		makes.append({job = "turbo", product = 1 if who.boost > 0.8 else 0})
		car.tune.boost = who.boost
	if who.has("nitro"):
		makes.append({job = "nitrous", product = 1 if who.nitro > 100 else 0})
	if who.has("low"):
		makes.append({job = "coilovers", product = 0})
		car.tune.height = who.low
	car.fathers = who.get("fathers_car", false)
	car.paint = paintwork(who)
	makes.append({job = "tires", line = "han_sport", size = rival_state(who).parts.get("tires", {}).get("size", cars[who.model].tire)})
	for make in makes:
		var part := market.build(make, clampf(78.0 + rng.randf_range(-12.0, 12.0), 8.0, 95.0))
		part.fit = 75.0
		car.parts[job(make.job).slot] = part
	return car

## Everything a car of yours can do, also while you are in another one.
func spec_of(car: Dictionary) -> CarSpec:
	var mine := {}
	for k in CAR_KEYS:
		mine[k] = data[k]
		data[k] = car[k]
	var s := spec()
	for k in CAR_KEYS:
		data[k] = mine[k]
	return s

func car_value(car: Dictionary) -> int:
	return Market.round_price(market.value(market.car_item(car)))

## Here and now, on the quay: everybody knows whose it was.
func quay_price(car: Dictionary) -> int:
	return Market.round_price(car_value(car) * 0.5)

## How many seconds you are behind when both drive well, in the cars that would be on the line. Less than zero is good.
func bet_gap(i := rival, now := true) -> float:
	var before: Dictionary = data.bet
	data.bet = {i = i, foe = info.rivals[i].id, state = "asking"}
	var gap := run_time(true, i, now) - run_time(false, i, now)
	data.bet = before
	return gap

## Being just as quick won't do when you get one try and your car is gone if you lose.
## Measured on Brown's half mile: a good driver loses 1.1 s on a perfect run with rear-wheel drive,
## a very good one 0.4 s, and with four driven wheels hardly anything.
func edge(s := spec()) -> float:
	return EDGE * (1.0 if s.drive == CarSpec.Drive.ALL else 3.0)

## Both keys are on the crate. From here on there is no way back, not even by closing the game.
func put_keys_down(i := rival) -> void:
	stake(i)
	data.bet = {i = i, foe = info.rivals[i].id, state = "racing"}
	save_game()

## You won: the car comes home, or is sold on the quay for half of what it is worth. Returns the money.
func take_prize(home: bool) -> int:
	var id: String = data.bet.foe
	var car: Dictionary
	if data.lost.get(id, []): # your own, back again
		car = data.lost[id].pop_back()
	else:
		car = data.stakes[id]
		data.stakes.erase(id)
		data.bet_done.append(id)
	data.bet = {}
	var cash := 0
	if home:
		data.garage.append(car)
	else:
		cash = quay_price(car)
		data.cash += cash
		if car.get("fathers", false):
			data.dominik = "sold"
	save_game()
	return cash

## You lost: hand over the car you raced in, or keep it and lose your name.
func settle(pay: bool) -> void:
	var id: String = data.bet.foe
	if pay:
		switch_car(0)
		data.lost.get_or_add(id, []).append(data.garage.pop_at(0))
		earn_rep(5)
	else:
		if not info.rivals[int(data.bet.i)].get("forgives", false) and id not in data.refused:
			data.refused.append(id)
		earn_rep(-WELSHED)
	data.bet = {}
	save_game()

# --- Jobs -------------------------------------------------------------------

func job(id: String) -> Dictionary:
	for j in info.jobs:
		if j.id == id:
			return j
	return {}

func options(j: Dictionary) -> Array:
	if j.kind == "paint":
		return info.paints.keys().map(func(c: String) -> Dictionary: return {name = tr(c), price = j.get("price", 12), color = info.paints[c]})
	if j.kind == "livery":
		var layers := Livery.tidy(data.livery.draft).filter(func(l: Dictionary) -> bool: return l.what.strip_edges() != "")
		return [{name = j.name, price = Livery.price(layers), layers = layers}]
	if j.id == "swap": # only what people really fit in this car
		var now := engine_power(data.parts.engine.get("engine", ""), data.model)
		var fits: Array = cars[data.model].swaps.keys().filter(func(id: String) -> bool: return engine_power(id, data.model) > now + 1.0) # nobody rebuilds a weaker one
		fits.sort_custom(func(a: String, b: String) -> bool: return engines[a].price < engines[b].price)
		var mine: Array = data.stash.filter(func(i: Dictionary) -> bool: return i.get("job", "") == "swap" and misfit(i) == "")
		var better := func(i: Dictionary) -> bool: return engine_power(i.engine, data.model) > now + 1.0
		return mine.filter(better) + fits.map(func(id: String) -> Dictionary: return _new({job = "swap", engine = id})) \
			+ mine.filter(func(i: Dictionary) -> bool: return not better.call(i))
	if j.kind == "part": # good ones you own first, then new ones that Ferdi can order, and what is worn out or doesn't fit last
		var mine: Array = data.stash.filter(func(i: Dictionary) -> bool: return i.get("job", "") == j.id)
		var good := func(i: Dictionary) -> bool: return misfit(i) == "" and i.get("condition", 100.0) >= 40.0
		var out: Array = mine.filter(good)
		if j.get("kit", false):
			for kit in Market.KITS:
				if j.id in Market.KITS[kit].pieces:
					out.append(_new({job = j.id, model = data.model, kit = kit}))
		for i in j.get("products", []).size():
			if unlocked(j.products[i]):
				out.append(_new({job = j.id, product = i}))
		return out + mine.filter(func(i: Dictionary) -> bool: return not good.call(i)) # tires and wheels have their own shop pages
	return [{name = j.name, price = j.get("price", 0)}]

## Something from the shop, described by what market.build() needs to make it.
func _new(make: Dictionary) -> Dictionary:
	var item := market.build(make)
	return {name = item.name, price = item.new_price, make = make, order = true}

# --- What fits what ---------------------------------------------------------

## "195/55 R16" -> width in mm, side height in percent, rim in inches and the real outer radius in metres.
static func size_of(size: String) -> Dictionary:
	var w := size.get_slice("/", 0).to_int()
	var a := size.get_slice("/", 1).get_slice(" ", 0).to_int()
	var r := size.get_slice("R", 1).to_int()
	return {w = w, a = a, inch = r, radius = r * 0.0127 + w * a / 100000.0}

func tire_size(car: Dictionary = data) -> String:
	return car.parts.tires.get("size", cars[car.model].tire) if car.get("parts", {}).has("tires") else cars[car.model].tire

func rim_inch(car: Dictionary = data) -> int:
	return int(car.parts.wheels.inch) if car.get("parts", {}).has("wheels") else size_of(tire_size(car)).inch

func inches(id: String) -> Array:
	var out := []
	for s in cars[id].sizes:
		var i: int = size_of(s).inch
		if i not in out:
			out.append(i)
	return out

## Tires lying around that go on rims of this size, best first.
func spare_tires(inch: int) -> Array:
	var out: Array = data.stash.filter(func(i: Dictionary) -> bool:
		return i.get("job", "") == "tires" and i.get("size", "") in cars[data.model].sizes and size_of(i.size).inch == inch)
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.condition > b.condition)
	return out

## Empty when this part goes on the current car, otherwise why it doesn't.
func misfit(item: Dictionary) -> String:
	match item.get("job", ""):
		"swap":
			if item.engine == "" and item.model != data.model:
				return tr("Came out of a %s, and only fits there") % variants[item.model].title
			if item.engine and item.engine not in cars[data.model].swaps:
				return tr("Nobody has ever made this fit in a %s") % variants[data.model].short
		"tires":
			if item.size not in cars[data.model].sizes:
				return tr("%s doesn't fit this car") % item.size
			if size_of(item.size).inch != rim_inch():
				return tr("Needs %d inch wheels, you have %d") % [size_of(item.size).inch, rim_inch()]
		"wheels":
			if int(item.inch) not in inches(data.model):
				return tr("%d inch wheels don't fit this car") % item.inch
			if int(item.inch) != rim_inch() and spare_tires(int(item.inch)).is_empty():
				return tr("Get a set of %d inch tires first") % item.inch
		_:
			if item.has("model") and item.model != data.model:
				return tr("Made for the %s") % variants[item.model].title
	return ""

## A design from the shop, or the wheels a car was born with.
func rim(design: String) -> Dictionary:
	return tires.rims.get(design, {name = tr("Original wheels"), style = 0})

const KIT_STYLE := {"fbumper": 6.0, "rbumper": 6.0, "lip": 9.0, "skirts": 9.0, "diffuser": 9.0, "wing": 9.0}

## How much people turn their heads, from 0 to about 100. The crowd tips for it.
func style(car: Dictionary = data) -> int:
	var p: Dictionary = car.parts
	var points := maxf(rim_inch(car) - size_of(cars[car.model].tire).inch, 0.0) * INCH_STYLE
	if p.has("wheels"):
		points += rim(p.wheels.style).style
	for slot in KIT_STYLE:
		if p.has(slot):
			points += KIT_STYLE[slot] * p[slot].fit / 100.0
	if p.has("exhaust"):
		points += 3.0
	for slot in ["carbon_hood", "carbon_lid", "carbon_doors"]: # carbon is carbon, painted or not
		if p.has(slot):
			points += 4.0 * p[slot].fit / 100.0
	if p.has("turbo"):
		points += 3.0
	if p.has("coilovers"):
		points += clampf(-car.tune.height / 8.0, 0.0, 8.0)
	for panel in car.paint:
		points += (car.paint[panel].quality - 40.0) / 20.0
	if car.get("livery", {}).get("on", []):
		points += 9.0 * car.livery.fit / 100.0
	return maxi(roundi(points), 0)

## What racers painted on their own cars. It goes with the car, until you paint over it.
func paintwork(who: Dictionary) -> Dictionary:
	var out := {}
	if who.get("flames", false):
		for panel in ["body", "door_l", "door_r", "bumper_f"]:
			out[panel] = {color = who.paint, quality = 90.0, seed = 3, flames = true}
	return out

func rival_state(who: Dictionary) -> Dictionary:
	if who.has("yours"):
		return who.yours
	var parts := {engine = {engine = who.get("engine", "")}}
	for look in who.get("looks", []):
		parts[look] = {look = look, fit = 100.0}
	if who.model in variants: # what it came with, and what they put on instead
		for make in market.kit_makes(who.model, cars[who.model].get("comes_with", []) + trim_of(who.model, _type_of_racer(who)) + who.get("kit", [])):
			parts[make.job] = {look = make.kit + "_" + make.job if make.kit else make.job, fit = 100.0}
	if who.has("rims"):
		parts.wheels = who.rims
		for s in cars[who.model].sizes:
			if size_of(s).inch == int(who.rims.inch):
				parts.tires = {size = s}
	if who.has("low"): # lowered on coilovers
		parts.coilovers = {look = "coilovers", fit = 100.0}
	return {model = who.model, parts = parts, paint = paintwork(who), show = who.get("show", {}), tune = {height = who.get("low", 0)}}

## How long it takes you today. Rain on the driveway adds half, a lift takes a third off.
func my_hours(j: Dictionary, option := {}) -> float:
	var hours := hours_at(j, level(j.skill)) * (1.5 if wet_work() else 1.0) * (1.5 if needs_mounts(option) else 1.0)
	return maxf(snappedf(hours * 2.0 / 3.0, 0.5), 0.5) if j.get("lift", false) and has_lift() else hours

func has_lift() -> bool:
	return "lift" in data.tools and data.place == "warehouse"

## This engine only goes in with a kit of mounts: extra money, and half as long again.
func needs_mounts(option: Dictionary) -> bool:
	var id: String = option.get("engine", option.get("make", {}).get("engine", ""))
	return id != "" and cars[data.model].swaps.get(id, "bolt") == "mounts"

## What a job costs on top of the part.
func extra_cost(option: Dictionary) -> int:
	return MOUNT_KIT if needs_mounts(option) else 0

## The tool you still have to buy for this job, or "". A lift does what jack stands do, and a hoist stands in the warehouse.
func missing_tool(j: Dictionary) -> String:
	var id: String = j.get("tool", "")
	if id == "" or id in data.tools or data.rented.get(id, 0) == data.day:
		return ""
	return "" if (id == "stands" and has_lift()) or (id == "hoist" and data.place == "warehouse") else id

func hours_at(j: Dictionary, skill_level: int) -> float:
	return maxf(snappedf(j.hours * (1.0 - 0.06 * skill_level), 0.5), 0.5)

func missing_levels(j: Dictionary) -> int:
	return maxi(int(j.level) - level(j.skill), 0)

func damage_chance(j: Dictionary) -> float:
	return 0.2 * missing_levels(j)

## Expected fit quality without the luck.
func expected_fit(j: Dictionary) -> float:
	var place := 10.0 if data.place == "warehouse" else -10.0 if wet_work() else 0.0
	return clampf(10.0 * level(j.skill) + (10.0 if j.id in data.studied else 0.0) + place - 15.0 * missing_levels(j), 0.0, 100.0)

static func fit_word(fit: float) -> String:
	return "Horrible" if fit < 35.0 else "Decent" if fit < 65.0 else "Clean" if fit < 90.0 else "Perfect"

func is_done(j: Dictionary) -> bool:
	return j.kind == "remove" and j.id in data.removed

## Empty when you can do it yourself, otherwise the reason why not.
func blocked(j: Dictionary) -> String:
	if is_done(j):
		return tr("Already done")
	if not data.working.is_empty():
		return tr("Finish the current job first")
	if j.kind == "livery" and not options(j)[0].layers:
		return tr("Put something on it first")
	var short := missing_levels(j)
	if short > VIDEO_REACH[j.get("video", "none")]:
		return tr("Needs %s %d") % [info.skills[j.skill], j.level]
	if short > 0 and j.id not in data.studied:
		return tr("Watch a video first")
	if j.has("requires") and not has(j.requires):
		return tr("Needs this first: %s") % job(j.requires).name
	if missing_tool(j):
		return tr("Needs: ") + info.tools[j.tool].name
	if hours_left() <= 0.0:
		return tr("Too late today")
	return ""

func study(j: Dictionary) -> void:
	data.hour += 1.0
	data.studied.append(j.id)
	save_game()

func buy_tool(id: String) -> bool:
	if data.cash < info.tools[id].price:
		return false
	data.cash -= info.tools[id].price
	data.tools.append(id)
	save_game()
	return true

## For one day. A job that takes longer pays again every morning.
func rent_tool(id: String) -> bool:
	if data.cash < info.tools[id].rent:
		return false
	data.cash -= int(info.tools[id].rent)
	data.rented[id] = data.day
	save_game()
	return true

func labour(j: Dictionary, option := {}) -> int:
	return int(hours_at(j, 10) * FERDI_RATE * (1.5 if needs_mounts(option) else 1.0))

func start(j: Dictionary, option: Dictionary, ferdi := false) -> bool:
	if j.kind == "livery": # it may have changed since the button was made
		option = options(j)[0]
		if not option.layers:
			return false
	var price: int = int(option.get("price", 0)) + extra_cost(option) + (labour(j, option) if ferdi else 0)
	if data.cash < price or is_done(j) or not data.working.is_empty() or (not ferdi and blocked(j)) or (j.has("requires") and not has(j.requires)):
		return false
	var with_tires := {}
	if option.get("order", false):
		if not ferdi: # you can only fit what you have
			return false
		option = market.build(option.make)
	elif option.has("uid"):
		if misfit(option):
			return false
		data.stash.erase(option)
		if j.id == "wheels" and int(option.inch) != rim_inch(): # new rims come with the tires that fit them
			with_tires = spare_tires(int(option.inch))[0]
			data.stash.erase(with_tires)
	data.cash -= price
	var hours := hours_at(j, 10) * (1.5 if needs_mounts(option) else 1.0) if ferdi else my_hours(j, option)
	data.working = {id = j.id, option = option, hours = hours, left = hours, ferdi = ferdi, tires = with_tires}
	if ferdi:
		data.working.ready_day = data.day + (1 if hours <= 12.0 else 2)
	save_game()
	return true

func car_away() -> bool:
	return data.working.get("ferdi", false)

## Works until the job is done or the day is over. Returns the result when finished.
func work() -> Dictionary:
	var w: Dictionary = data.working
	var now := minf(w.left, hours_left())
	w.left -= now
	data.hour += now
	var result := {} if w.left > 0.0 else _complete()
	save_game()
	return result

func _complete() -> Dictionary:
	var w: Dictionary = data.working
	var j := job(w.id)
	data.working = {}
	var fit := 75.0
	var failed := false
	var gained := 0
	var xp := 0.0
	if not w.ferdi:
		failed = rng.randf() < damage_chance(j)
		fit = clampf(expected_fit(j) + rng.randf_range(-10.0, 10.0), 0.0, 100.0)
		if j.get("simple", false) or j.kind == "remove":
			fit = 100.0
		if j.id not in data.learned_today: # the same job teaches you once a day
			xp = 10.0 * j.hours * (0.25 if failed else 1.0) * (2.0 if j.id in data.studied else 1.0)
			gained = learn(j.skill, xp)
			data.learned_today.append(j.id)
		data.studied.erase(j.id)
	var option: Dictionary = w.option
	match j.kind:
		"remove":
			data.removed.append(j.id)
			data.next_uid += 1
			data.stash.append(j.yields.merged({uid = data.next_uid, condition = 100.0}))
		"part":
			var part: Dictionary = option.duplicate(true)
			part.condition = float(option.get("condition", 50.0)) # jobs from older saves have no condition yet
			if failed:
				part.condition = maxf(part.condition - rng.randf_range(10.0, 30.0), 5.0)
			part.fit = fit
			if not j.get("fresh", false): # the old one is yours to sell or keep
				_take_off(j)
			data.parts[j.slot] = part
			for panel in j.get("bare", []): # carbon stays black until you paint it
				data.paint.erase(panel)
				_peel(panel)
			if j.id in ["fbumper", "rbumper"]:
				_peel("bumper_f" if j.id == "fbumper" else "bumper_r")
			if j.id == "racebox":
				_reset_gears()
			if j.id == "swap": # it comes with its own gearbox, unless you have a race gearbox
				var e := engine_of()
				if race_box():
					_reset_gears()
				else:
					data.parts.gearbox = part.get("gearbox", {name = tr("Gearbox of the %s") % part.name, condition = part.condition, fit = fit})
				part.erase("gearbox")
				data.tune.final = e.get("final", base.final_drive)
			if j.id == "turbo": # it should do something right away
				_safe_boost()
			if j.id == "nitrous":
				_safe_shot()
			if w.get("tires", {}):
				_take_off(job("tires"))
				data.parts.tires = w.tires
		"repair": # every repair restores a little less than the one before
			var part: Dictionary = data.parts[j.slot]
			part.repairs = part.get("repairs", 0) + 1
			part.condition = maxf(104.0 - 8.0 * part.repairs - (rng.randf_range(10.0, 30.0) if failed else 0.0), 40.0)
			part.fit = fit
			part.fault = ""
			part.unknown = false
		"paint":
			for panel in j.panels:
				if panel == "lid" and not has("carbon_lid"): # part of the body, unless it is a carbon one
					continue
				data.paint[panel] = {color = option.color, quality = fit, seed = rng.randi() % 1000}
				_peel(panel)
			if j.id == "paint_all":
				data.livery.on = []
		"livery":
			data.livery.merge({on = Livery.stuck_on(option.layers, fit, rng), fit = fit, off = []}, true)
	return {job = j, fit = fit, failed = failed, xp = xp, gained = gained, ferdi = w.ferdi}

## This panel was painted or changed, so the vinyl on it is gone.
func _peel(panel: String) -> void:
	if panel not in data.livery.off:
		data.livery.off.append(panel)

func peel_off() -> void:
	data.livery.on = []
	save_game()

func can_have_plate(text: String) -> bool:
	return text != data.livery.plate and data.cash >= PLATES and not Livery.forbidden([text])

## Your own text on the number plates. Nothing: the old ones.
func new_plate(text: String) -> bool:
	text = Livery.letters(text).left(Livery.PLATE).to_upper().strip_edges()
	if not can_have_plate(text):
		return false
	data.cash -= PLATES
	data.livery.plate = text
	save_game()
	return true

## Puts what is fitted now with your other parts.
func _take_off(j: Dictionary) -> void:
	var old: Dictionary = data.parts.get(j.slot, {})
	if j.id == "wheels" and not old: # the wheels it came with
		var stock: int = size_of(cars[data.model].tire).inch
		old = {name = tr("Stock wheels, %d inch") % stock, style = cars[data.model].rim, inch = stock, condition = 60.0, fit = 100.0, new_price = 60, photo = "rim:%s:%d" % [cars[data.model].rim, stock]}
	if not old:
		return
	data.next_uid += 1
	old.merge({uid = data.next_uid, job = j.id, product = -1, fault = "", unknown = false})
	if j.id == "swap": # the engine it was built with, or the one you put in before
		var e: Dictionary = engines.get(old.get("engine", ""), {})
		old.merge({engine = "", model = data.model, new_price = int(e.get("price", cars[data.model].price * 0.2)), photo = e.get("photo", "engine_6" if base.cylinders > 4 else "engine_4t" if base.diesel else "engine_4")})
		old.gearbox = data.parts.gearbox if not race_box() else {name = tr("Gearbox of the %s") % old.get("name", tr("old engine")), condition = 60.0, fit = 100.0}
	if j.id == "tires":
		old.merge({new_price = 60, photo = "tire:" + old.size})
	elif j.has("products"):
		old.merge({photo = j.products[0].photo})
		old.erase("gearbox")
	data.stash.append(old)

# --- The car ----------------------------------------------------------------

## Share of performance lost to wear.
static func worn(condition: float) -> float:
	if condition >= 60.0:
		return 0.0
	return remap(condition, 60.0, 30.0, 0.0, 0.10) if condition >= 30.0 else remap(condition, 30.0, 0.0, 0.10, 0.25)

## duplicate() alone would share the torque curve with the original, so copy it too.
func _stock(from: CarSpec = base) -> CarSpec:
	var s: CarSpec = from.duplicate()
	s.torque = from.torque.duplicate()
	return s

func _apply(spec: CarSpec, effects: Dictionary, share := 1.0) -> void:
	spec.mass += effects.get("mass", 0.0)
	spec.drag_area += effects.get("drag", 0.0)
	spec.clutch_torque += effects.get("clutch", 0.0)
	spec.cg_ratio *= 1.0 + effects.get("transfer", 0.0) * share
	if effects.has("grip"):
		spec.tire_grip = effects.grip
	for i in spec.torque.size():
		var p := spec.torque[i]
		p.y *= 1.0 + effects.get("torque", 0.0) * share + effects.get("top", 0.0) * share * clampf((p.x - 3000.0) / 2500.0, 0.0, 1.0)
		spec.torque[i] = p

# --- Engines ----------------------------------------------------------------

## The engine that was swapped in, or {} while it is the one from the factory.
func engine_of(car: Dictionary = data) -> Dictionary:
	return engines.get(car.get("parts", {}).get("engine", {}).get("engine", ""), {})

## Torque curve, gears, clutch and weight of another engine.
func _put_engine(s: CarSpec, e: Dictionary, id: String) -> void:
	if not e:
		return
	s.torque = PackedVector2Array(e.curve.map(func(p: Array) -> Vector2: return Vector2(p[0], p[1])))
	s.idle = e.idle
	s.limiter = e.limiter
	s.launch_rpm = e.launch
	s.engine_inertia = e.inertia
	s.clutch_torque = e.clutch
	s.gears = PackedFloat32Array(e.gears)
	s.final_drive = e.final
	s.cylinders = int(e.cylinders)
	s.diesel = e.get("diesel", false)
	s.rotary = e.get("rotary", false)
	s.voice = e.voice
	s.boost = e.boost
	s.mass += e.kg - cars[id].engine_kg

## kit: the effects of a turbo kit. Small ones wake up early, big ones need revs.
func _boost(s: CarSpec, kit: Dictionary, bar: float, had_turbo: bool) -> void:
	s.boost = maxf(s.boost, bar)
	s.voice = sounds.kits.get(s.voice, s.voice) # like the engine that got its turbo from the factory
	s.wakes = kit.wakes
	s.awake = kit.awake
	for i in s.torque.size():
		var p := s.torque[i]
		p.y *= 1.0 + (0.30 if had_turbo else 0.45) * bar * smoothstep(kit.wakes, kit.awake, p.x / s.limiter)
		s.torque[i] = p

func peak_torque(s: CarSpec) -> float:
	var best := 0.0
	for p in s.torque:
		best = maxf(best, p.y)
	return best

## The hardest pull there is, with the nitrous on top. That one only counts from 3000 rpm.
func stress(s: CarSpec) -> float:
	var best := 0.0
	for p in s.torque:
		best = maxf(best, p.y + (s.nitro * 7023.0 / p.x if p.x >= 3000.0 else 0.0))
	return best

## Filling the bottle up again, in euro.
func refill_price() -> int:
	return ceili(REFILL * (1.0 - data.parts.nitrous.get("gas", 1.0))) if has("nitrous") else 0

func refill() -> void:
	if data.cash >= refill_price():
		data.cash -= refill_price()
		data.parts.nitrous.gas = 1.0
		save_game()

## Newton metres this part can take for a long time.
func strength(slot: String) -> float:
	var stock: float = cars[data.model].get("strength", 1.0)
	if slot == "shafts": # made for the engine it was built with, and they stay in the car
		return maxf(stock, engines.get(engine_id(data.model, data.variant), {}).get("strength", 0.0)) * 1.25 * data.parts.shafts.get("effects", {}).get("hold", 1.0)
	return engine_of().get("strength", stock) * (data.parts.gearbox.get("effects", {}).get("hold", 1.0) if slot == "gearbox" else 1.0)

func race_box(car: Dictionary = data) -> bool:
	return car.parts.gearbox.get("effects", {}).has("shift")

## The ratios the engine's own gearbox has, before anybody touched a slider.
func stock_gears() -> PackedFloat32Array:
	var s := _stock()
	_put_engine(s, engine_of(), data.model)
	return s.gears

func _reset_gears() -> void:
	var gears := stock_gears()
	for i in gears.size():
		data.tune["gear%d" % (i + 1)] = snappedf(gears[i], 0.01)

## How far you are over that, as a share. 0 is fine.
func overload(slot: String, torque: float) -> float:
	return maxf(torque / strength(slot) - 1.0, 0.0) if slot in ["engine", "gearbox", "shafts"] else 0.0 # only these three carry it

## Your car as it is now, ready for the physics. Pass a tune to try one out.
func spec(tune: Dictionary = data.tune) -> CarSpec:
	var s := _stock()
	_set_drive(s, type_of().get("drive", ""))
	_put_engine(s, engine_of(), data.model)
	for id in data.removed:
		_apply(s, job(id).effects)
	for slot in data.parts:
		var part: Dictionary = data.parts[slot]
		# A bad fit costs up to 10% of what the part brings, wear up to 25%
		var share: float = (0.9 + 0.1 * minf(part.fit / 90.0, 1.0)) * (1.0 - worn(part.condition)) * (0.5 if part.get("fault", "") else 1.0)
		_apply(s, part.get("effects", {}), share)
	s.tire_grip *= (1.0 - worn(data.parts.tires.condition)) * (0.9 if data.parts.tires.get("fault", "") else 1.0)
	s.clutch_torque *= (1.0 - worn(data.parts.clutch.condition)) * (0.8 if data.parts.clutch.get("fault", "") else 1.0)
	if has("turbo"):
		var kit: Dictionary = data.parts.turbo.effects
		_boost(s, kit, minf(tune.get("boost", 0.0), kit.boost) * (1.0 - worn(data.parts.turbo.condition)) * (0.5 if data.parts.turbo.get("fault", "") else 1.0), engine_of().get("turbo", base.diesel))
	if has("nitrous"):
		var kit: Dictionary = data.parts.nitrous
		s.nitro = minf(tune.get("shot", 50.0), kit.effects.nitro) * (1.0 - worn(kit.condition)) * (0.5 if kit.get("fault", "") else 1.0)
		s.nitro_time = kit.effects.seconds * kit.get("gas", 1.0)
	var engine := (1.0 - worn(data.parts.engine.condition)) * (0.88 if data.parts.engine.get("fault", "") else 1.0)
	if has("ecu"):
		engine *= 1.0 + 0.006 * minf(tune.ignition, 6.0) - 0.012 * maxf(tune.ignition - 6.0, 0.0)
		s.launch_control = tune.launch
	for i in s.torque.size():
		s.torque[i] *= Vector2(1.0, engine)

	var p: float = tune.pressure
	s.tire_grip *= 1.0 + 0.14 * (1.0 - pow(p - 1.2, 2.0))
	s.rolling = base.rolling * (1.0 + 0.6 * (2.2 - p))
	_on_the_road(s)
	if has("coilovers"):
		s.cg_ratio *= 1.0 + tune.height * 0.004
		s.tire_grip *= 1.0 + minf(tune.height + 50.0, 0.0) * 0.003 # slammed cars hit the bump stops
		s.drag_area *= 1.0 + tune.height * 0.0005
	if has("final"):
		s.final_drive = tune.final
	if race_box():
		s.quick_shift = 0.5
		for i in s.gears.size():
			s.gears[i] = tune.get("gear%d" % (i + 1), s.gears[i])
	return s

## Tire and rim size. Wide grips, narrow rolls. A tall side forgives, a low one snaps loose.
## Big rims look great and are heavy to spin up.
func _on_the_road(s: CarSpec) -> void:
	var stock := size_of(cars[data.model].tire)
	var now := size_of(tire_size())
	var wider: float = now.w - stock.w
	var bigger: int = rim_inch() - stock.inch
	var tire: Dictionary = data.parts.tires.get("effects", {})
	var rim: Dictionary = data.parts.wheels.get("effects", {}) if has("wheels") else {}
	s.tire_grip *= 1.0 + wider * 0.0034
	s.rolling *= tire.get("rolling", 1.0) * (1.0 + wider * 0.003)
	s.drag_area += wider * 0.0003
	s.slide_grip = clampf(0.5 + tire.get("slide", 0.0) + (now.a - stock.a) * 0.0035, 0.3, 0.7)
	s.wheel_radius *= now.radius / stock.radius
	s.mass += bigger * INCH_KG
	s.wheel_inertia *= maxf(1.0 + bigger * 0.07 + rim.get("inertia", 0.0), 0.7)

func rival_spec(who: Dictionary = foe()) -> CarSpec:
	if who.has("yours"):
		return spec_of(who.yours)
	var s := _stock(specs[who.model])
	var e: Dictionary = engines.get(who.get("engine", ""), {})
	if who.has("variant"):
		_set_drive(s, type_of(who).get("drive", ""))
	_put_engine(s, e, who.model)
	_apply(s, who.get("effects", {}))
	if who.has("variant"):
		s.clutch_torque = maxf(s.clutch_torque, peak_torque(s) * 1.6)
	if who.has("boost"): # bars, from a big or a small kit
		_boost(s, job("turbo").products[1 if who.boost > 0.8 else 0].effects, who.boost, e.get("turbo", s.diesel))
		s.clutch_torque = maxf(s.clutch_torque, peak_torque(s) * 1.6) # and a clutch that holds it
	if who.has("nitro"):
		s.nitro = who.nitro
		s.nitro_time = job("nitrous").products[1 if who.nitro > 100 else 0].effects.seconds
		s.clutch_torque = maxf(s.clutch_torque, stress(s) * 1.3)
	return s

func has(slot: String) -> bool:
	return data.parts.has(slot)

func power(s: CarSpec) -> int:
	var best := 0.0
	for p in s.torque:
		best = maxf(best, p.x * p.y / 7023.0)
	return roundi(best)

# --- Wear and risk ----------------------------------------------------------

## Chance that each part lets go in the next race. as_player leaves out faults you haven't found yet, gassed counts the nitrous.
func risks(as_player := false, gassed := true) -> Dictionary:
	var out := {}
	var torque := stress(spec()) if gassed else peak_torque(spec())
	for slot in info.slots:
		if slot == "oil": # old oil hurts the engine instead of failing itself
			continue
		var part: Dictionary = data.parts[slot]
		var p := 0.0
		if part.condition <= 0.0:
			p = 1.0
		elif part.condition < 30.0:
			p = 0.4 * (30.0 - part.condition) / 30.0
		if slot == "engine" and has("ecu"):
			p += maxf(data.tune.ignition - 6.0, 0.0) * 0.04
		p += overload(slot, torque) * 0.4
		if part.get("fault", "") and not (as_player and part.get("unknown", false)):
			p += 0.04
		out[slot] = minf(p, 1.0)
	return out

func risk() -> Dictionary:
	var all := risks(true)
	var fine := 1.0
	var weakest := "tires"
	for slot in all:
		fine *= 1.0 - all[slot]
		if all[slot] > all[weakest]:
			weakest = slot
	var chance := 1.0 - fine
	if chance == 0.0: # nothing is close to failing, so name the most worn part
		for slot in all:
			if data.parts[slot].condition < data.parts[weakest].condition:
				weakest = slot
	# Parts you bought without knowing what to look for. The meter admits it has no idea.
	var mystery := []
	for slot in data.parts:
		if data.parts[slot].get("unknown", false):
			mystery.append(data.parts[slot].name)
	return {chance = chance, weakest = weakest, mystery = mystery, word = "Safe" if chance < 0.02 else "Spicy" if chance < 0.15 else "Stupid"}

func can_race() -> String:
	if car_away():
		return tr("The car is at Ferdi's")
	if not data.working.is_empty():
		return tr("The car is in pieces")
	for slot in info.slots:
		if slot != "oil" and data.parts[slot].condition <= 0.0:
			return tr("%s: broken") % info.slots[slot]
	return ""

## Free, so you can never get stuck.
func ferdi_patch() -> void:
	for slot in info.slots:
		if data.parts[slot].condition <= 0.0:
			data.parts[slot].condition = 22.0
	save_game()

## Picks what fails tonight, if anything: {slot, at} with at as a share of the distance. With nitro it only fails if you press the button.
func roll_failure() -> Dictionary:
	var all := risks()
	var calm := risks(false, false)
	for slot in all:
		var dice := rng.randf()
		if dice < calm[slot]:
			return {slot = slot, at = rng.randf_range(0.1, 0.9)}
		if dice < all[slot]:
			return {slot = slot, at = rng.randf_range(0.1, 0.9), nitro = true}
	return {}

## Pays out and wears the car. Returns the prize.
func after_race(sim: CarSim, won: bool, run_time: float, failure := {}) -> int:
	var keys: bool = not data.bet.is_empty() # for cars, so no money
	var paid := 0 if keys else prize() if won else 0 if rival < 0 or data.lost_day == data.day else int(10 + prize() * 0.08) # strangers race for all or nothing
	if won:
		earn_rep(8 if keys else 0)
		earn_rep(3 if rival == int(data.progress) else 2 if rival < 0 else 1 if paid else 0)
	if keys:
		data.bet.state = "won" if won else "lost"
	elif not won and rival >= 0: # losing pays once a night, or it would be a way to earn money
		data.lost_day = data.day
	elif rival >= 0 and rival < int(data.progress):
		data.rematch_day = data.day
	crowd = int(paid * mini(style(), 60) / 200.0) # up to 30% extra for a good looking car
	paid += crowd
	data.cash += paid
	if won and rival < 0: # and go home once they have lost it
		foe().done = true
	climbed = won and rival == int(data.progress)
	if climbed:
		data.progress += 1
		if info.rivals[rival].get("boss", false):
			data.boss_day = data.day
		if info.rivals[rival].has("trophy"): # they pay with what they love most
			data.next_uid += 1
			data.stash.append(info.rivals[rival].trophy.merged({uid = data.next_uid, condition = 100.0}))
	data.races += 1
	data.minute = minf(data.minute + RACE_MINUTES, NIGHT)
	data.wins += int(won)
	var record: String = RECORDS[mile()]
	if run_time > 0.0 and (data[record] == 0.0 or run_time < data[record]):
		data[record] = run_time
	var harsh := {
		tires = 1.0 + minf(sim.spin_time + maxf(sim.heat * 0.2, sim.heat - 1.0), 2.0), # a good burnout costs little, a long one a lot
		clutch = 1.0 + clampf((sim.launched_at - 4000.0) / 1000.0, 0.0, 2.0),
		engine = (1.0 + minf(sim.limiter_time, 2.0)) * (2.0 if data.parts.oil.condition < 30.0 else 1.0) * (2.0 if sim.spec.rotary else 1.0) * (1.0 + maxf(data.tune.ignition - 4.0, 0.0) * 0.3 if has("ecu") else 1.0),
		gearbox = 1.0 + sim.shift_loss * 4.0,
		shafts = 1.0 + maxf(sim.spec.tire_grip - 0.9, 0.0) * 5.0,
	}
	var torque := stress(sim.spec) if sim.nitro_used > 0.2 else peak_torque(sim.spec)
	if has("nitrous"):
		data.parts.nitrous.gas = sim.gas / data.parts.nitrous.effects.seconds
	data.parts.engine.condition = maxf(data.parts.engine.condition - sim.backfire * 10.0 - sim.over_rev * MONEY_SHIFT, 1.0)
	for slot in WEAR:
		if not has(slot):
			continue
		var part: Dictionary = data.parts[slot]
		var fit := lerpf(2.0, 1.0, minf(part.fit / 90.0, 1.0))
		var own: float = part.get("effects", {}).get("wear", 1.0) * (2.0 if part.get("fault", "") else 1.0)
		part.condition = maxf(part.condition - WEAR[slot] * harsh.get(slot, 1.0) * fit * own * (1.0 + overload(slot, torque) * 5.0), 1.0)
	for slot in data.parts: # driving it tells you more than any ad
		var part: Dictionary = data.parts[slot]
		if part.get("unknown", false) and rng.randf() < 0.5:
			part.unknown = false
			if part.fault:
				data.news.append(tr("Something is wrong with the %s: %s. The seller knew.") % [low(part.name), market.fault_text(part.fault)])
				if part.fault == "fake":
					part.merge({name = market.rim_name("replica", int(part.inch)), fault = ""}, true)
	if failure:
		data.parts[failure.slot].condition = 0.0
		if failure.slot == "belt": # the valves meet the pistons
			data.parts.engine.condition = 0.0
	save_game()
	return paid

# --- Predictions ------------------------------------------------------------

## A flawless run with this car: {launch, finish, spin, limiter}. Times are without reaction.
## turn: {at, grip} when the road changes on the way, see CarSim.
## dt: bigger is quicker to work out and a little less exact. The launch is always done in small steps.
## heat: of the tires, after a burnout
## Every run is only worked out once: the hint, the TUNE page and the race keep asking about the same ones, and each takes 0.15 s on a PC.
func flawless(s: CarSpec, length := EIGHTH, grip := 1.0, turn := {}, dt := 1.0 / 120.0, heat := 0.0) -> Dictionary:
	var key := var_to_bytes([length, grip, turn, dt, heat] + _run_keys.map(func(k: String) -> Variant: return s.get(k)))
	if not _runs.has(key):
		if _runs.size() > 500:
			_runs.clear()
		_runs[key] = _flawless(s, length, grip, turn, dt, heat)
		_runs[key].make_read_only()
	return _runs[key]

func _flawless(s: CarSpec, length: float, grip: float, turn: Dictionary, dt: float, heat: float) -> Dictionary:
	var sim := CarSim.new(s, grip)
	sim.heat = heat
	sim.turn = turn
	var ai := AiDriver.new(sim, 1.0, RandomNumberGenerator.new())
	var out := {}
	var t := -2.0
	while not out.has("finish") and t < 60.0:
		var step := dt if t < 0.0 or sim.x > 30.0 else 1.0 / 120.0
		t += step
		ai.update(step, t)
		sim.step(step)
		if not out.has("launch") and sim.x >= 20.0:
			out.launch = t
		if sim.x >= length:
			out.finish = t
	out.spin = sim.spin_time
	out.limiter = sim.limiter_time
	return out

## A safe, good tune. Not the best one: that is left for the player to find.
func auto_tune() -> void:
	var e := engine_of()
	data.tune.merge({pressure = 1.5, launch = int(e.get("launch", base.launch_rpm)), ignition = 3, height = -35, final = snappedf(e.get("final", base.final_drive) * 1.1, 0.1)}, true)
	if has("turbo"):
		_safe_boost()
	if has("nitrous"):
		_safe_shot()
	save_game()

## As much as everything behind the turbo can take.
func _safe_boost() -> void:
	data.tune.boost = data.parts.turbo.effects.boost
	while data.tune.boost > 0.05 and _too_much():
		data.tune.boost = snappedf(data.tune.boost - 0.1, 0.1)

## The same for the nitrous, with the boost as it is.
func _safe_shot() -> void:
	data.tune.shot = data.parts.nitrous.effects.nitro
	while data.tune.shot > 25.0 and _too_much():
		data.tune.shot -= 5.0

func _too_much() -> bool:
	var s := spec()
	var torque := stress(s)
	return torque > s.clutch_torque or info.slots.keys().any(func(slot: String) -> bool: return overload(slot, torque) > 0.0)
