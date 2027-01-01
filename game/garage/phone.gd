class_name Phone extends Node
## Your phone: Makobook, Tunershop, ShitboxForum and your own parts.
## Fills the garage's side panel. The rules are in market.gd.

const TEAL := Color("2f9c95")
const YELLOW := Color("e8c230")
const FORUM := Color("a8683c")
const PINK := Color("b0587c")
const SLATE := Color("7c90a8")
const MOSS := Color("8ca05c")
const QUAY := Color("6c8cb0")
const ME := Color("2f6f6a")
const THEM := Color("3a3b48")
const SHELVES := ["ALL", "CARS", "ENGINES", "PARTS", "TIRES", "WHEELS", "BODY"] ## what you can filter Makobook by
var g ## the garage screen
var page := "home"
var ad := {}
var item := {}
var _size := "" ## tire size on the shop page
var _type := "season"
var _inch := 0
var _kit := "sport"
var _chosen := {} ## what the order button buys
var _shelf := "ALL"
var _lot := 0 ## which container on the quay

var _market: Market = Game.market
var booth := PhotoBooth.new()

func _ready() -> void:
	add_child(booth)

# --- Building blocks --------------------------------------------------------

func _header(title: String, color: Color, slogan: String, back := "home") -> void:
	var bar := PanelContainer.new()
	bar.add_theme_stylebox_override("panel", g.box(color))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	bar.add_child(row)
	var b: Button = g.make_button("◀", open.bind(back))
	row.add_child(b)
	var texts := VBoxContainer.new()
	texts.add_theme_constant_override("separation", -2)
	for t in [[title, 30], [slogan, 20]]:
		var l := Label.new()
		l.text = t[0]
		l.add_theme_font_size_override("font_size", t[1])
		l.add_theme_color_override("font_color", g.INK)
		texts.add_child(l)
	row.add_child(texts)
	g.list.add_child(bar)

## A list row with a photo, two lines of text and something on the right.
func _row(picture: TextureRect, title: String, line: String, right: String, action: Callable, right_color := Color("f0a03c"), line_color := Color("9a98a0")) -> Button:
	var b: Button = g.add_button("", action)
	b.custom_minimum_size.y = 84
	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 6)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 12)
	b.add_child(row)
	row.add_child(picture)
	var texts := VBoxContainer.new()
	texts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texts.alignment = BoxContainer.ALIGNMENT_CENTER
	texts.add_theme_constant_override("separation", 0)
	row.add_child(texts)
	for t in [[title, 20, g.PAPER], [line, 20, line_color]]:
		var l := Label.new()
		l.text = t[0]
		l.clip_text = true
		l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		l.add_theme_font_size_override("font_size", t[1])
		l.add_theme_color_override("font_color", t[2])
		texts.add_child(l)
	var r := Label.new()
	r.text = right
	r.add_theme_font_size_override("font_size", 20)
	r.add_theme_color_override("font_color", right_color)
	row.add_child(r)
	return b

func _bubble(text: String, me: bool) -> void:
	var line := HBoxContainer.new()
	line.alignment = BoxContainer.ALIGNMENT_END if me else BoxContainer.ALIGNMENT_BEGIN
	var bubble := PanelContainer.new()
	var style: StyleBoxFlat = g.box(ME if me else THEM)
	style.set_corner_radius_all(10)
	bubble.add_theme_stylebox_override("panel", style)
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = minf(ThemeDB.fallback_font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x + 4.0, 390.0)
	l.add_theme_font_size_override("font_size", 20)
	bubble.add_child(l)
	line.add_child(bubble)
	g.list.add_child(line)

func _button_row(buttons: Array) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	for b: Button in buttons:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(b)
	g.list.add_child(row)

func open(where: String) -> void:
	page = where
	g.refresh()

## Opens Makobook or Tunershop from a job.
func go(where: String, shelf := "ALL") -> void:
	page = where
	_shelf = shelf
	g.open_tab(g.PHONE_TAB)

func build() -> void:
	match page:
		"makobook": _page_makobook()
		"ad": _page_ad()
		"tunershop": _page_tunershop()
		"tires": _page_tires()
		"rims": _page_rims()
		"kits": _page_kits()
		"place": _page_place()
		"work": _page_work()
		"forum": _page_forum()
		"parts": _page_parts()
		"item": _page_item()
		"quay": _page_quay()
		"lot": _page_lot()
		_: _page_home()

# --- Pages ------------------------------------------------------------------

func _page_home() -> void:
	g.add_text("Your phone", 30, g.ORANGE)
	g.add_text("Cracked screen, 14% battery", 20, g.GREY)
	for app in [
		["makobook", "makobook", "Ferdi found you a car!" if _market.tip() else "%d ads near you" % Game.data.ads.size(), TEAL],
		["tunershop", "TUNERSHOP", "New parts, here tomorrow", YELLOW],
		["work", "Helping Hands", "%d jobs today, paid in cash" % Game.gigs().filter(func(w: Dictionary) -> bool: return not w.done).size(), MOSS],
		["forum", "ShitboxForum", "Learn what to look for", FORUM],
		["parts", "Your parts", "%d here, %d on the way, %d for sale" % [Game.data.stash.size(), Game.data.orders.size(), Game.data.selling.size()], PINK],
		["place", "Walls & Roofs", "Warehouse to rent, 5 minutes away" if Game.data.place == "driveway" else "Your warehouse" if Game.has_lift() else "Your warehouse. It could use a lift", SLATE],
	] + ([["quay", "Quay Auctions", "Three containers today!" if _market.next_lots() == 0 else "Next auction in %d day%s" % [_market.next_lots(), "" if _market.next_lots() == 1 else "s"], QUAY]] if Game.unlocked(_market.info.containers) else []):
		var b: Button = g.add_button("%s\n%s" % [app[1], app[2]], open.bind(app[0]))
		b.custom_minimum_size.y = 84
		b.add_theme_stylebox_override("normal", g.box(app[3], 3))
		b.add_theme_stylebox_override("hover", g.box(app[3].lightened(0.15), 3))
		b.add_theme_color_override("font_color", g.INK)
		b.add_theme_color_override("font_hover_color", g.INK)
		if Game.data.choosing and app[0] != "makobook": # first things first
			b.disabled = true
			b.add_theme_stylebox_override("disabled", g.box(app[3].darkened(0.6), 3))

func _page_makobook() -> void:
	Game.data.ads_day = Game.data.day
	_header("makobook", TEAL, "Buy local. Regret local.")
	if Game.data.choosing:
		g.add_text("Ferdi sent you three. Pick your first car.", 20, g.ORANGE)
	var tip := _market.tip()
	if tip: # on top whatever the filter says, in a frame nobody can miss
		g.add_text("FERDI'S TIP", 20, YELLOW)
		var b := _ad_row(tip)
		b.add_theme_stylebox_override("normal", g.box(Color("4c4216"), 4, YELLOW))
		b.add_theme_stylebox_override("hover", g.box(Color("5e521c"), 4, YELLOW))
	var ads: Array = Game.data.ads.filter(func(a: Dictionary) -> bool: return a != tip)
	if not Game.data.choosing:
		_choices(SHELVES, _shelf, func(s: String) -> String: return "%s %d" % [s, ads.filter(_on_shelf.bind(s)).size()], func(s: String) -> void: _shelf = s, 4)
		ads = ads.filter(_on_shelf.bind(_shelf))
	for a in ads:
		_ad_row(a)
	if ads.is_empty():
		g.add_text("Nobody sells any today. New ads every morning.", 20, g.GREY)

static func shelf_of(what: Dictionary) -> String:
	if what.has("car"):
		return "CARS"
	return {swap = "ENGINES", tires = "TIRES", wheels = "WHEELS"}.get(what.job, "BODY" if Game.job(what.job).get("kit", false) else "PARTS")

func _on_shelf(a: Dictionary, shelf: String) -> bool:
	return shelf == "ALL" or shelf_of(a.item) == shelf

func _ad_row(a: Dictionary) -> Button:
	var note: String = "%s   •   %s" % [a.who, "last day" if a.days <= 1 else "%d days left" % a.days]
	if a.get("scripted", false): note = a.who
	elif a.has("tip"): note = a.who + "   •   waits for you"
	if a.blocked: note = a.who + " blocked you"
	elif a.seen: note = a.who + "   •   Seen ✓✓"
	elif a.visited: note = a.who + "   •   you had a look"
	elif a.chat: note = a.who + "   •   answered"
	return _row(booth.photo(a.item, _market.info.sellers[a.seller].photo, Vector2(96, 72)), a.item.name, note, "€%d" % a.price, func() -> void:
		ad = a
		open("ad"), g.GREY if a.seen or a.blocked else g.ORANGE)

func _page_ad() -> void:
	if ad not in Game.data.ads:
		page = "makobook"
		return _page_makobook()
	var seller: Dictionary = _market.info.sellers[ad.seller]
	_header("makobook", TEAL, ad.who, "makobook")
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 14)
	g.list.add_child(top)
	top.add_child(booth.photo(ad.item, seller.photo, Vector2(216, 162)))
	var side := VBoxContainer.new()
	side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(side)
	var whole_car: bool = ad.item.has("car")
	var note := ""
	if whole_car:
		var spec := Game.factory(ad.item.car)
		note = "%d hp, %d kg. %s" % [Game.power(spec), spec.mass - 75.0, Game.car_line(ad.item.car)]
	elif ad.item.get("engine", ""):
		var fits: Array = Game.market_cars().filter(func(id: String) -> bool: return ad.item.engine in Game.cars[id].swaps)
		var e: Dictionary = Game.engines[ad.item.engine]
		note = "%d hp. Rebuilt: €%d\n%s" % [roundi(e.power), ad.item.new_price, "Fits your %s" % Game.variants[Game.data.model].title if Game.data.model in fits else "Goes into: " + ", ".join(fits.map(func(id: String) -> String: return Game.variants[id].short))]
	else:
		note = "New at Tunershop: €%d" % ad.item.new_price
		var why := Game.misfit(ad.item)
		if why or ad.item.has("size") or ad.item.has("model"):
			note += "\n" + (why if why else "Fits your %s" % Game.variants[Game.data.model].title)
	for t in [[ad.item.name, 20, g.PAPER], ["€%d" % ad.price, 30, g.ORANGE], [note, 20, g.GREY]]:
		var l := Label.new()
		l.text = t[0]
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.add_theme_font_size_override("font_size", t[1])
		l.add_theme_color_override("font_color", t[2])
		side.add_child(l)
	g.add_text("\"%s\"" % ad.text, 20)
	if ad.has("tip"):
		g.add_text("Ferdi: %s" % ad.tip, 20, g.ORANGE)

	for line in ad.chat:
		_bubble(line.text, line.me)
	if ad.seen:
		var l: Label = g.add_text("Seen ✓✓", 20, g.GREY)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		g.add_text("Maybe tomorrow.", 20, g.GREY)
		return
	if ad.blocked:
		g.add_text("You can't reply to this conversation.", 20, g.GREY)
		return

	var expert := _market.expert(_market.subject(ad))
	if ad.visited:
		if expert:
			g.add_text("You looked it over: %d%% condition." % ad.item.condition, 20, g.PAPER)
			if whole_car:
				var state := []
				for slot in Game.info.slots:
					state.append("%s %d%%" % [Game.info.slots[slot].to_lower(), ad.item.car.parts[slot].condition])
				g.add_text(", ".join(state).capitalize().left(1) + ", ".join(state).substr(1), 20, g.GREY)
		else:
			g.add_text("You had a look: somewhere between %d and %d%%." % [ad.guess[0], ad.guess[1]], 20, g.PAPER)
		if not ad.found:
			g.add_text("Nothing wrong with it." if expert else "Looks fine to you. But you don't really know what to look for.", 20, g.GREEN if expert else g.GREY)
	if ad.found:
		g.add_text("Problem: %s." % _market.fault_text(ad.item.fault), 20, g.RED.lightened(0.25))
	if ad.visited and expert:
		g.add_text("Worth about €%d." % Market.round_price(_market.value(ad.item)), 20, g.GREEN)

	if not ad.asked and not ad.visited:
		g.add_button("ASK ABOUT THE CONDITION", func() -> void:
			_market.ask(ad)
			_after_message())
	if ad.patience > 0:
		_button_row(_market.offers(ad).map(func(o: int) -> Button:
			return g.make_button("OFFER €%d" % o, func() -> void:
				_market.offer(ad, o)
				_after_message())))
	if ad.visited:
		if ad.found and not ad.get("pointed", false):
			g.add_button("SHOW THEM THE PROBLEM", func() -> void:
				_market.point_out(ad)
				_after_message())
		g.add_button("BUY IT   €%d" % ad.price, func() -> void:
			if ad.get("scripted", false):
				var bought := ad # the page forgets it once it is sold
				if _market.buy(bought):
					g.welcome(bought)
			elif _market.buy(ad):
				open("makobook" if whole_car else "parts")
				if whole_car:
					g.refresh(true)
					g.say("It's yours", ["The %s is waiting at home." % ad.item.name, "Switch to it on the CAR page."]), Game.data.cash >= ad.price and (not whole_car or _market.room_for_car()))
		if whole_car and not _market.room_for_car():
			g.add_text("No room at home. Sell a car first.", 20, g.RED.lightened(0.25))
		elif Game.data.cash < ad.price:
			g.add_text("Not enough money", 20, g.RED.lightened(0.25))
	else:
		g.add_button("GO AND LOOK AT IT   1 h", func() -> void:
			_market.visit(ad)
			_after_message(), Game.hours_left() >= 1.0)
		if Game.hours_left() < 1.0:
			g.add_text("Too late to visit anyone today.", 20, g.GREY)

func _after_message() -> void:
	Game.play("seen" if ad.seen else "ping")
	Game.save_game()
	g.refresh()
	g.to_bottom()

func _page_tunershop() -> void:
	_header("TUNERSHOP", YELLOW, "If it fits, it ships. If not, it also ships.")
	if Game.data.orders:
		g.add_button("%d ON THE WAY, HERE TOMORROW AT 08:00  ▶" % Game.data.orders.size(), open.bind("parts")).add_theme_color_override("font_color", g.GREEN)
	_button_row([g.make_button("TIRES", open.bind("tires")), g.make_button("WHEELS", open.bind("rims")), g.make_button("BODY KITS", open.bind("kits"))])
	g.add_text("EVERYTHING ELSE", 20, g.ORANGE)
	for j in Game.info.jobs:
		if not Game.unlocked(j):
			continue
		for i in j.get("products", []).size():
			var p: Dictionary = j.products[i]
			if not Game.unlocked(p):
				continue
			var got := _got(p.name)
			_row(booth.photo({photo = p.photo, condition = 100.0, uid = p.name.hash() % 1000}, "stock", Vector2(96, 72)), p.name, got if got else "Arrives tomorrow" + _too_hard(j), "€%d" % p.price,
				g.open_job_for.bind({job = j.id, make = {job = j.id, product = i}}), g.GREEN if got else g.ORANGE)

## Where you already have one of these, or "".
func _got(its_name: String) -> String:
	if Game.data.parts.values().any(func(p: Dictionary) -> bool: return p.get("name", "") == its_name):
		return "On your car"
	if Game.data.stash.any(func(i: Dictionary) -> bool: return i.name == its_name):
		return "With your parts"
	return "On its way" if Game.data.orders.any(func(o: Dictionary) -> bool: return o.item.name == its_name) else ""

## What you still have to learn before you can fit it yourself.
func _too_hard(j: Dictionary) -> String:
	return ". To fit: %s %d" % [Game.info.skills[j.skill], j.level] if Game.missing_levels(j) > Game.VIDEO_REACH[j.get("video", "none")] else ""

## One toggle button per choice.
func _choices(all: Array, chosen: Variant, text: Callable, pick: Callable, in_a_row := 3) -> void:
	for i in range(0, all.size(), in_a_row):
		_button_row(all.slice(i, i + in_a_row).map(func(c: Variant) -> Button:
			var b: Button = g.make_button(text.call(c), func() -> void:
				pick.call(c)
				_chosen = {}
				g.refresh())
			b.toggle_mode = true
			b.set_pressed_no_signal(c == chosen)
			return b))

func _order_button(make: Dictionary, price: int) -> void:
	g.add_button("ORDER THIS SET   €%d" % price, func() -> void:
		if _market.order(make):
			_chosen = {}
			g.refresh()
			g.say("Ordered", ["It arrives tomorrow at 08:00."]), Game.data.cash >= price)

func _page_tires() -> void:
	_header("TUNERSHOP", YELLOW, "Tires, round ones", "tunershop")
	var car: Dictionary = Game.cars[Game.data.model]
	var stock := Game.size_of(car.tire)
	if _size not in car.sizes:
		_size = Game.tire_size()
	g.add_text("Now: %s, %d%%" % [Game.data.parts.tires.name, Game.data.parts.tires.condition], 20, g.GREY)
	g.add_text("Wheels: %d inch. Came from the factory on %s." % [Game.rim_inch(), car.tire], 20, g.GREY)
	_choices(car.sizes, _size, func(s: String) -> String: return s, func(s: String) -> void: _size = s)
	var s := Game.size_of(_size)
	var notes := []
	if s.w != stock.w:
		notes.append("more grip, rolls heavier" if s.w > stock.w else "less grip, rolls easier")
	if s.a != stock.a:
		notes.append("low side: snaps loose suddenly" if s.a < stock.a else "tall side: forgives wheelspin")
	if s.inch != stock.inch:
		notes.append("looks great, heavier to spin up" if s.inch > stock.inch else "light, but looks like a shopping trolley")
	g.add_text("%s: %s" % [_size, ", ".join(notes) if notes else "just as the factory liked it"], 20, g.PAPER)
	if s.inch != Game.rim_inch():
		g.add_text("You need %d inch wheels for these." % s.inch, 20, g.RED.lightened(0.25))
	_choices(Game.tires.types.keys().filter(func(t: String) -> bool: return Game.tires.lines.any(func(l: Dictionary) -> bool: return l.type == t and Game.unlocked(l))), _type, func(t: String) -> String: return Game.tires.types[t], func(t: String) -> void: _type = t)
	for l in Game.tires.lines:
		if l.type != _type:
			continue
		var price := _market.tire_price(l, _size)
		_row(booth.photo({photo = "tire:" + _size, line = l.id, condition = 100.0, uid = 7}, "stock", Vector2(96, 72)), "%s %s" % [l.brand, l.name],
			"Grip %d   Life %d   Forgiving %d" % [_score(l.grip, 0.70, 1.10), _score(1.0 / l.wear, 0.35, 1.85), _score(l.slide, -0.10, 0.10)] if not Game.unlocked(Game.districts[1]) else "Dry %d   Wet %d   Gravel %d" % [_score(l.grip, 0.70, 1.10), _score(l.grip * l.get("wet", 1.0), 0.70, 1.28), _score(l.grip * l.get("loose", 1.0), 0.70, 1.28)], "€%d" % price, func() -> void:
				_chosen = {} if _chosen.get("line", "") == l.id else {job = "tires", line = l.id, size = _size}
				g.refresh())
		if _chosen.get("line", "") == l.id:
			g.add_text(Game.tires.brands[l.brand], 20, g.GREY)
			_order_button(_chosen, price)

func _score(v: float, low: float, high: float) -> int:
	return clampi(roundi(remap(v, low, high, 10.0, 100.0)), 10, 100)

func _page_rims() -> void:
	_header("TUNERSHOP", YELLOW, "Wheels", "tunershop")
	var inches := Game.inches(Game.data.model)
	if _inch not in inches:
		_inch = Game.rim_inch()
	g.add_text("You have %d inch wheels now." % Game.rim_inch(), 20, g.GREY)
	_choices(inches, _inch, func(i: int) -> String: return "%d INCH" % i, func(i: int) -> void: _inch = i)
	if _inch != Game.rim_inch():
		var ready := Game.spare_tires(_inch).size()
		g.add_text("You have tires for these." if ready else "You also need a set of %d inch tires." % _inch, 20, g.GREEN if ready else g.RED.lightened(0.25))
	for id in Game.tires.rims:
		var rim: Dictionary = Game.tires.rims[id]
		if _inch > int(rim.max) or not Game.unlocked(rim):
			continue
		var price := _market.rim_price(id, _inch)
		var weight: float = rim.mass + (_inch - Game.size_of(Game.cars[Game.data.model].tire).inch) * 2.5
		_row(booth.photo({photo = "rim:%s:%d" % [id, _inch], condition = 100.0, uid = 9}, "stock", Vector2(96, 72)), rim.name, "%+d kg   Style +%d" % [weight, rim.style + maxi(_inch - Game.size_of(Game.cars[Game.data.model].tire).inch, 0) * 6], "€%d" % price, func() -> void:
			_chosen = {} if _chosen.get("style", "") == id else {job = "wheels", style = id, inch = _inch}
			g.refresh())
		if _chosen.get("style", "") == id:
			g.add_text(rim.text, 20, g.GREY)
			_order_button(_chosen, price)

func _page_kits() -> void:
	_header("TUNERSHOP", YELLOW, "Body kits", "tunershop")
	var id: String = Game.data.model
	g.add_text("Made for your %s. Every piece fits with every other, so mix them as you like." % Game.variants[id].title, 20, g.GREY)
	_choices(Market.KITS.keys(), _kit, func(k: String) -> String: return _market.kit_name(id, k).to_upper(), func(k: String) -> void: _kit = k, 2)
	g.add_text(Market.KITS[_kit].text, 20, g.PAPER)
	var car := {parts = Game.data.parts.duplicate()}
	for k in ["model", "variant", "color", "paint", "removed", "tune"]:
		car[k] = Game.data[k]
	var pieces: Array = Market.KITS[_kit].pieces.map(func(slot: String) -> Dictionary: return _market.build({job = slot, model = id, kit = _kit}))
	for p in pieces:
		car.parts[p.job] = {look = p.look, fit = 100.0}
	var pictures := HBoxContainer.new()
	pictures.add_theme_constant_override("separation", 14)
	g.list.add_child(pictures)
	for behind in [false, true]:
		pictures.add_child(booth.photo({photo = "car", condition = 100.0, car = car.merged({behind = behind})}, "stock", Vector2(216, 162)))
	var wanted := []
	for p in pieces:
		var state := _got(p.name)
		if not state:
			wanted.append(p)
		_row(booth.photo({photo = p.photo, condition = 100.0, uid = p.look.hash() % 1000}, "stock", Vector2(96, 72)), p.name, state if state else "Style +%d, arrives tomorrow%s" % [Game.KIT_STYLE[p.job], _too_hard(Game.job(p.job))], "€%d" % p.new_price,
			g.open_job_for.bind({job = p.job, make = {job = p.job, model = id, kit = _kit}}), g.GREEN if state else g.ORANGE)
	if wanted.size() > 1:
		var total: int = wanted.reduce(func(sum: int, p: Dictionary) -> int: return sum + p.new_price, 0)
		g.add_button("ORDER %s   €%d" % ["THE WHOLE KIT" if wanted.size() == pieces.size() else "THE OTHER %d" % wanted.size(), total], func() -> void:
			for p in wanted:
				_market.order({job = p.job, model = id, kit = _kit})
			g.refresh()
			g.say("Ordered", ["%d parcels, tomorrow at 08:00. You find them under YOUR PARTS on the JOBS page." % wanted.size()]), Game.data.cash >= total)

func _page_work() -> void:
	_header("Helping Hands", MOSS, "Honest work. Mostly.")
	g.add_text("Regular jobs. They pay less than racing, but nobody is faster than you.", 20, g.GREY)
	for w in Game.gigs():
		var what := Game.gig(w.id)
		g.add_text("%s%s" % ["✓  " if w.done else "", what.name], 20, g.ORANGE)
		g.add_text(what.text, 20, g.GREY)
		g.add_button("DONE FOR TODAY" if w.done else "DO IT   %d h   +€%d" % [what.hours, what.pay], func() -> void:
			if Game.do_gig(w):
				g.refresh(true) # the hint may have been about money
				g.say("+€%d" % what.pay, [what.done], Color("2f7a3a")), not w.done and Game.hours_left() >= what.hours)
		if not w.done and Game.hours_left() < what.hours:
			g.add_text("Not enough hours left today.", 20, g.GREY)
	g.add_text("Two new ones every day.", 20, g.GREY)

func _page_place() -> void:
	_header("Walls & Roofs", SLATE, "Four walls. One of them is a door.")
	var offer: Dictionary = Game.PLACES.warehouse
	g.add_text("Old warehouse, behind the blocks", 20, g.ORANGE)
	g.add_text("\"280 square metres. Roof only leaks in places where you would not stand. Fridge included, please do not open it yet.\"", 20)
	for line in ["Rain no longer slows you down", "Everything you fit or paint turns out better", "Room for %d cars" % offer.cars, "High enough for a lift"]:
		g.add_text("✓  " + line, 20, g.GREEN)
	if Game.data.place != "warehouse":
		g.add_button("TAKE IT   €%d" % offer.price, func() -> void:
			if Game.move_to("warehouse"):
				get_tree().reload_current_scene(), Game.data.cash >= offer.price)
		if Game.data.cash < offer.price:
			g.add_text("Not enough money yet", 20, g.RED.lightened(0.25))
		return
	g.add_text("This is yours.", 20, g.ORANGE)
	var lift: Dictionary = Game.info.tools.lift
	g.add_text(lift.name, 30, g.ORANGE)
	g.add_text("Lifts 4.2 tonnes, which is four Corsettas. Work under the car takes a third less time, and you no longer need jack stands.", 20, g.GREY)
	if Game.has_lift():
		g.add_text("✓  Bolted to the floor. Raise the car on the CAR page.", 20, g.GREEN)
		return
	g.add_button("BUY IT   €%d" % lift.price, func() -> void:
		if Game.buy_tool("lift"):
			g.refresh(true)
			g.say("The lift is in", ["Ferdi came by to check the bolts. He nodded. Once."]), Game.data.cash >= lift.price)
	if Game.data.cash < lift.price:
		g.add_text("Not enough money yet", 20, g.RED.lightened(0.25))
func _page_forum() -> void:
	_header("ShitboxForum", FORUM, "Use the search function!")
	g.add_text("Read a thread once and you can spot that problem on every visit.", 20, g.GREY)
	for id in _market.info.threads:
		if not Game.unlocked(Game.job(id)):
			continue
		var known: bool = id in Game.data.threads
		g.add_button("%s%s%s" % ["✓  " if known else "", _market.info.threads[id], "" if known else "   1 h"], func() -> void:
			_market.read_thread(id)
			g.refresh()
			if id == "car":
				g.say("Now you know", ["Look under the oil cap, listen to the clutch, try second gear and ask about the belt.", "You now see the real state of every car you visit."])
			else:
				g.say("Now you know", ["Bad %s usually means: %s." % [Game.job(id).get("short", Game.job(id).name.to_lower()), _market.fault_text(id)], "Ads often give it away: \"%s\"" % _market.info.faults[id].clue]),
			not known and Game.hours_left() >= 1.0)
	for dead in _market.info.dead_threads:
		g.add_button(dead[0], func() -> void: g.say(dead[0], [dead[1]]))

func _page_parts() -> void:
	_header("Your parts", PINK, "It's not junk, it's stock")
	if Game.data.stash.is_empty() and Game.data.selling.is_empty() and Game.data.orders.is_empty():
		g.add_text("Nothing yet. Take something off the car, or buy something.", 20, g.GREY)
	if Game.data.orders:
		g.add_text("ON THE WAY", 20, g.ORANGE)
	for o in Game.data.orders:
		_row(booth.photo(o.item, "stock", Vector2(96, 72)), o.item.name, "Here tomorrow at 08:00", "", func() -> void: pass)
	var groups := {"FITS YOUR %s" % Game.variants[Game.data.model].short.to_upper(): [], "CAME OFF A CAR": [], "DOESN'T FIT THIS CAR": [], "ONLY GOOD FOR SELLING": []}
	for i in Game.data.stash:
		groups.values()[3 if not i.has("job") else 2 if Game.misfit(i) else 1 if i.get("product", 0) == -1 else 0].append(i)
	for title in groups:
		if groups[title]:
			g.add_text(title, 20, g.ORANGE)
		for i in groups[title]:
			var fit: Array = g.fit_text(i) if i.has("job") else ["", g.GREY]
			_row(booth.photo(i, "bench", Vector2(96, 72)), i.name, fit[0] if fit[0] else _state_of(i), ("about %d%%" % snappedi(int(i.condition), 10) if i.get("unknown", false) else "%d%%" % i.condition) if i.has("job") else "", func() -> void:
				item = i
				open("item"), g.RED.lightened(0.25) if i.get("fault", "") else g.GREY, fit[1])
	if Game.data.selling:
		g.add_text("FOR SALE", 20, g.ORANGE)
	for s in Game.data.selling:
		_row(booth.photo(s.item, "bench", Vector2(96, 72)), s.item.name, "For sale. Tap to take it back", "€%d" % s.price, func() -> void:
			_market.take_back(s)
			g.refresh(true))

func _state_of(i: Dictionary) -> String:
	if i.has("value"):
		return i.get("note", "Came out of your car")
	if i.get("unknown", false):
		return "About %d%%, history unknown" % snappedi(int(i.condition), 10)
	return "%d%%%s" % [i.condition, ", " + _market.fault_text(i.fault) if i.get("fault", "") else ""]

func _page_item() -> void:
	if item not in Game.data.stash:
		page = "parts"
		return _page_parts()
	_header("Your parts", PINK, "Sell it or fit it", "parts")
	g.list.add_child(booth.photo(item, "bench", Vector2(216, 162)))
	g.add_text(item.name, 20, g.ORANGE)
	g.add_text(_state_of(item), 20)
	if item.has("job") and not Game.car_away():
		var why := Game.misfit(item)
		g.add_button("FIT IT", g.open_job_for.bind(item), why == "")
		var fit: Array = g.fit_text(item)
		g.add_text(fit[0], 20, fit[1])
	g.add_text("Sell it on makobook", 20, g.GREY)
	_button_row(Market.ASKS.keys().map(func(how: String) -> Button:
		return g.make_button("%s  €%d" % [how.to_upper(), Market.round_price(_market.value(item) * Market.ASKS[how])], func() -> void:
			_market.sell(item, how)
			open("parts"))))
	g.add_text("Cheap sells fast. Greedy mostly gets you \"Is this still available?\"", 20, g.GREY)

# --- Quay auctions ------------------------------------------------------------

func _kg(kg: int) -> String:
	return "{0},{1}".format([kg / 1000, "%03d" % (kg % 1000)]) if kg >= 1000 else str(kg)

func _page_quay() -> void:
	_header("Quay Auctions", QUAY, "Sealed. Unclaimed. Cash only.")
	var lots := _market.lots()
	if lots.is_empty():
		var n := _market.next_lots()
		g.add_text("No auction today. The next one is in %d day%s." % [n, "" if n == 1 else "s"], 20, g.ORANGE)
		g.add_text("Every third day the containers nobody picked up are sold on the quay, three at a time. You only see what's inside after you paid. Read the customs form: the weight and the port never lie.", 20, g.GREY)
		return
	if Game.rep_counts() and Game.data.rep < Game.SHADY:
		g.add_text("The auctioneer looks at you and shakes his head. Rats don't bid here.", 20, g.RED.lightened(0.25))
	if not Game.data.lots.went:
		g.add_text("You can read the papers from here. To bid, you have to stand on the quay.", 20, g.GREY)
		g.add_button("GO TO THE QUAY   2 h", func() -> void:
			Game.data.hour += 2.0
			Game.data.lots.went = true
			Game.save_game()
			g.refresh(), Game.hours_left() >= 2.0)
		if Game.hours_left() < 2.0:
			g.add_text("Too late today. The quay closes at eight.", 20, g.GREY)
	for i in lots.size():
		var lot: Dictionary = lots[i]
		var state: String = {"won": "yours, unpaid", "opened": "opened", "lost": "gone", "passed": "let go"}.get(lot.state, "€%d" % lot.price if lot.holder else "no bids")
		_row(booth.photo({photo = "container", uid = 300 + i, condition = 100.0}, "stock", Vector2(96, 72)), "%d. \"%s\"" % [i + 1, lot.form], "%s kg from %s, %s" % [_kg(lot.kg), lot.port, lot.country], state, func() -> void:
			_lot = i
			open("lot"), g.GREY if lot.state in ["lost", "passed", "opened"] else g.ORANGE)
	g.add_text("The regulars: the scrap dealer only looks at the weight. The collector hardly ever bids, and when he does, he knows something. The flipper bids on everything and gives up early.", 20, g.GREY)

func _page_lot() -> void:
	var lots := _market.lots()
	if _lot >= lots.size():
		page = "quay"
		return _page_quay()
	var lot: Dictionary = lots[_lot]
	_header("Quay Auctions", QUAY, "Container %d" % (_lot + 1), "quay")
	g.add_text("CUSTOMS FORM", 20, g.ORANGE)
	g.add_text("Goods: \"%s\"\nWeight: %s kg\nShipped from: %s, %s" % [lot.form, _kg(lot.kg), lot.port, lot.country], 30, g.PAPER)
	if Game.data.dominik == "friend":
		g.add_text("Dominik: \"%s\"" % _market.info.containers.hints[lot.kind], 20, g.GREEN)
	for line in lot.log:
		g.add_text(line, 20, g.GREY)
	match lot.state:
		"open":
			var step := _market.bid_step(lot.price)
			var small: int = lot.price + step if lot.holder else maxi(lot.price, 100)
			var big := Market.round_price(maxf(small * 1.3, small + 200))
			_button_row([small, big].map(func(amount: int) -> Button:
				return g.make_button("BID €%d" % amount, func() -> void:
					_market.bid(lot, amount)
					Game.play("ping")
					g.refresh(), _market.can_bid(lot, amount))))
			g.add_button("LET IT GO", func() -> void:
				_market.let_go(lot)
				g.refresh())
			if not Game.data.lots.went:
				g.add_text("Go to the quay first.", 20, g.GREY)
			elif Game.data.cash < small:
				g.add_text("Not enough cash on you.", 20, g.RED.lightened(0.25))
		"won":
			g.add_button("PAY €%d AND OPEN IT" % lot.price, func() -> void:
				var found := _market.open_lot(lot)
				lot.found = found
				Game.save_game()
				g.refresh(true)
				Game.play("container")
				g.say("Container %d" % (_lot + 1), ["The doors squeal. Dust everywhere. Somebody holds up a lamp."] + found + ["Paid: €%d. Worth about €%d." % [lot.price, Market.round_price(lot.value)]], g.INK), Game.data.cash >= lot.price)
		"opened":
			g.add_text("Inside:", 20, g.ORANGE)
			for line in lot.get("found", []):
				g.add_text(line, 20, g.PAPER)
		"lost":
			g.add_text("Somebody else gets to find out what was in it.", 20, g.GREY)
		"passed":
			g.add_text("You let it go.", 20, g.GREY)
