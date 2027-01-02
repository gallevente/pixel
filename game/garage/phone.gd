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
var _big: Button ## the photo you are looking at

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
func _row(picture: TextureRect, title: String, line: String, right: String, action: Callable, right_color := Hud.ORANGE, line_color := Menu.GREY) -> Button:
	var b: Button = g.add_button("", action)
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
	var r := Label.new()
	r.text = right
	r.add_theme_font_size_override("font_size", 20)
	r.add_theme_color_override("font_color", right_color)
	var font := ThemeDB.fallback_font # a button doesn't grow with what is in it, so the height has to be worked out
	var room := 518.0 - picture.custom_minimum_size.x - (font.get_string_size(right, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x + 12.0 if right else 12.0)
	var high := 12.0
	for t in [[title, 20, g.PAPER], [line, 20, line_color]]:
		var l := Label.new()
		l.text = t[0]
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		high += font.get_multiline_string_size(t[0], HORIZONTAL_ALIGNMENT_LEFT, room, 20).y / font.get_height(20) * (font.get_height(20) + l.get_theme_constant("line_spacing"))
		l.add_theme_font_size_override("font_size", t[1])
		l.add_theme_color_override("font_color", t[2])
		texts.add_child(l)
	row.add_child(r)
	b.custom_minimum_size.y = maxf(picture.custom_minimum_size.y + 12.0, high)
	return b

## The photo on the page of one thing. Tap it to see it big, next to the panel.
func _picture(what: Dictionary, style: String, size := PhotoBooth.BIG) -> Button:
	var b: Button = g.make_button("", _show_big.bind(what, style))
	b.custom_minimum_size = size
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	b.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var frame := booth.photo(what, style, size)
	b.add_child(frame)
	frame.draw.connect(func() -> void: # a magnifying glass
		for i in 2:
			var ink := [Hud.INK, Hud.PAPER][i] as Color
			frame.draw_line(size - Vector2(15, 15), size - Vector2(8, 8), ink, [8.0, 4.0][i])
			frame.draw_arc(size - Vector2(21, 21), 8.0, 0.0, TAU, 24, ink, [7.0, 3.0][i]))
	return b

func _show_big(what: Dictionary, style: String) -> void:
	put_away()
	var room := Vector2(g._ui.size.x - g.PANEL_WIDTH, g._ui.size.y) - Vector2(44, 44)
	var size := Vector2(minf(room.x, room.y * 4.0 / 3.0), minf(room.y, room.x * 0.75))
	_big = g.make_button("", put_away)
	_big.add_theme_stylebox_override("normal", g.box(Hud.PAPER, 0))
	_big.add_child(booth.photo(what, style, size))
	_big.size = size + Vector2(12, 12)
	_big.position = (Vector2(22, 22) + (room - size) / 2.0 - Vector2(6, 6)).round()
	_big.get_child(0).position = Vector2(6, 6)
	g._ui.add_child(_big)

func put_away() -> void:
	if is_instance_valid(_big):
		_big.queue_free()
	_big = null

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
	g.add_text(tr("Your phone"), 30, g.ORANGE)
	g.add_text(tr("Cracked screen, 14% battery"), 20, g.GREY)
	for app in [
		["makobook", "makobook", tr("Ferdi found you a car!") if _market.tip() else tr("%d ads near you") % Game.data.ads.size(), TEAL],
		["tunershop", tr("TUNERSHOP"), tr("New parts, here tomorrow"), YELLOW],
		["work", tr("Helping Hands"), tr("%d jobs today, paid in cash") % Game.gigs().filter(func(w: Dictionary) -> bool: return not w.done).size(), MOSS],
		["forum", tr("ShitboxForum"), tr("Learn what to look for"), FORUM],
		["parts", tr("Your parts"), tr("%d here, %d on the way, %d for sale") % [Game.data.stash.size(), Game.data.orders.size(), Game.data.selling.size()], PINK],
		["place", tr("Walls & Roofs"), tr("Warehouse to rent, 5 minutes away") if Game.data.place == "driveway" else tr("Your warehouse") if Game.has_lift() else tr("Your warehouse. It could use a lift"), SLATE],
	] + ([["quay", tr("Quay Auctions"), tr("Three containers today!") if _market.next_lots() == 0 else tr("Next auction in %s") % _days(_market.next_lots()), QUAY]] if Game.unlocked(_market.info.containers) else []):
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
	_header("makobook", TEAL, tr("Buy local. Regret local."))
	if Game.data.choosing:
		g.add_text(tr("Ferdi sent you three. Pick your first car."), 20, g.ORANGE)
	var tip := _market.tip()
	if tip: # on top whatever the filter says, in a frame nobody can miss
		g.add_text(tr("FERDI'S TIP"), 20, YELLOW)
		var b := _ad_row(tip)
		b.add_theme_stylebox_override("normal", g.box(Color("4c4216"), 4, YELLOW))
		b.add_theme_stylebox_override("hover", g.box(Color("5e521c"), 4, YELLOW))
	var ads: Array = Game.data.ads.filter(func(a: Dictionary) -> bool: return a != tip)
	if not Game.data.choosing:
		_choices(SHELVES, _shelf, func(s: String) -> String: return "%s %d" % [tr(s), ads.filter(_on_shelf.bind(s)).size()], func(s: String) -> void: _shelf = s, 4)
		ads = ads.filter(_on_shelf.bind(_shelf))
	for a in ads:
		_ad_row(a)
	if ads.is_empty():
		g.add_text(tr("Nobody sells any today. New ads every morning."), 20, g.GREY)

static func shelf_of(what: Dictionary) -> String:
	if what.has("car"):
		return "CARS"
	return {swap = "ENGINES", tires = "TIRES", wheels = "WHEELS"}.get(what.job, "BODY" if Game.job(what.job).get("kit", false) else "PARTS")

func _on_shelf(a: Dictionary, shelf: String) -> bool:
	return shelf == "ALL" or shelf_of(a.item) == shelf

func _ad_row(a: Dictionary) -> Button:
	var note: String = "%s   •   %s" % [a.who, tr("last day") if a.days <= 1 else tr("%d days left") % a.days]
	if a.get("scripted", false): note = a.who
	elif a.has("tip"): note = a.who + tr("   •   waits for you")
	if a.blocked: note = a.who + tr(" blocked you")
	elif a.seen: note = a.who + tr("   •   Seen ✓✓")
	elif a.visited: note = a.who + tr("   •   you had a look")
	elif a.chat: note = a.who + tr("   •   answered")
	return _row(booth.photo(a.item, _market.info.sellers[a.seller].photo, PhotoBooth.SMALL), a.item.name, note, "€%d" % a.price, func() -> void:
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
	top.add_child(_picture(ad.item, seller.photo))
	var side := VBoxContainer.new()
	side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(side)
	var whole_car: bool = ad.item.has("car")
	var note := ""
	if whole_car:
		var spec := Game.factory(ad.item.car)
		note = tr("%d hp, %d kg. %s") % [Game.power(spec), spec.mass - 75.0, Game.car_line(ad.item.car)]
	elif ad.item.get("engine", ""):
		var fits: Array = Game.market_cars().filter(func(id: String) -> bool: return ad.item.engine in Game.cars[id].swaps)
		var e: Dictionary = Game.engines[ad.item.engine]
		note = tr("%d hp. Rebuilt: €%d\n%s") % [roundi(e.power), ad.item.new_price, tr("Fits your %s") % Game.variants[Game.data.model].title if Game.data.model in fits else tr("Goes into: ") + ", ".join(fits.map(func(id: String) -> String: return Game.variants[id].short))]
	else:
		note = tr("New at Tunershop: €%d") % ad.item.new_price
		var why := Game.misfit(ad.item)
		if why or ad.item.has("size") or ad.item.has("model"):
			note += "\n" + (why if why else tr("Fits your %s") % Game.variants[Game.data.model].title)
	for t in [[ad.item.name, 20, g.PAPER], ["€%d" % ad.price, 30, g.ORANGE], [note, 20, g.GREY]]:
		var l := Label.new()
		l.text = t[0]
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.add_theme_font_size_override("font_size", t[1])
		l.add_theme_color_override("font_color", t[2])
		side.add_child(l)
	g.add_text("\"%s\"" % ad.text, 20)
	if ad.has("tip"):
		g.add_text(tr("Ferdi: %s") % ad.tip, 20, g.ORANGE)

	for line in ad.chat:
		_bubble(line.text, line.me)
	if ad.seen:
		var l: Label = g.add_text(tr("Seen ✓✓"), 20, g.GREY)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		g.add_text(tr("Maybe tomorrow."), 20, g.GREY)
		return
	if ad.blocked:
		g.add_text(tr("You can't reply to this conversation."), 20, g.GREY)
		return

	var expert := _market.expert(_market.subject(ad))
	if ad.visited:
		if expert:
			g.add_text(tr("You looked it over: %d%% condition.") % ad.item.condition, 20, g.PAPER)
			if whole_car:
				var state := []
				for slot in Game.info.slots:
					state.append("%s %d%%" % [Game.low(Game.info.slots[slot]), ad.item.car.parts[slot].condition])
				g.add_text(", ".join(state).capitalize().left(1) + ", ".join(state).substr(1), 20, g.GREY)
		else:
			g.add_text(tr("You had a look: somewhere between %d and %d%%.") % [ad.guess[0], ad.guess[1]], 20, g.PAPER)
		if not ad.found:
			g.add_text(tr("Nothing wrong with it.") if expert else tr("Looks fine to you. But you don't really know what to look for."), 20, g.GREEN if expert else g.GREY)
	if ad.found:
		g.add_text(tr("Problem: %s.") % _market.fault_text(ad.item.fault), 20, g.RED.lightened(0.25))
	if ad.visited and expert:
		g.add_text(tr("Worth about €%d.") % Market.round_price(_market.value(ad.item)), 20, g.GREEN)

	if not ad.asked and not ad.visited:
		g.add_button(tr("ASK ABOUT THE CONDITION"), func() -> void:
			_market.ask(ad)
			_after_message())
	if ad.patience > 0:
		_button_row(_market.offers(ad).map(func(o: int) -> Button:
			return g.make_button(tr("OFFER €%d") % o, func() -> void:
				_market.offer(ad, o)
				_after_message())))
	if ad.visited:
		if ad.found and not ad.get("pointed", false):
			g.add_button(tr("SHOW THEM THE PROBLEM"), func() -> void:
				_market.point_out(ad)
				_after_message())
		g.add_button(tr("BUY IT   €%d") % ad.price, func() -> void:
			if ad.get("scripted", false):
				var bought := ad # the page forgets it once it is sold
				if _market.buy(bought):
					g.welcome(bought)
			elif _market.buy(ad):
				open("makobook" if whole_car else "parts")
				if whole_car:
					g.refresh(true)
					g.say(tr("It's yours"), [tr("The %s is waiting at home.") % ad.item.name, tr("Switch to it on the CAR page.")]), Game.data.cash >= ad.price and (not whole_car or _market.room_for_car()))
		if whole_car and not _market.room_for_car():
			g.add_text(tr("No room at home. Sell a car first."), 20, g.RED.lightened(0.25))
		elif Game.data.cash < ad.price:
			g.add_text(tr("Not enough money"), 20, g.RED.lightened(0.25))
	else:
		g.add_button(tr("GO AND LOOK AT IT   1 h"), func() -> void:
			_market.visit(ad)
			_after_message(), Game.hours_left() >= 1.0)
		if Game.hours_left() < 1.0:
			g.add_text(tr("Too late to visit anyone today."), 20, g.GREY)

func _after_message() -> void:
	Game.play("seen" if ad.seen else "ping")
	Game.save_game()
	g.refresh()
	g.to_bottom()

func _page_tunershop() -> void:
	_header(tr("TUNERSHOP"), YELLOW, tr("If it fits, it ships. If not, it also ships."))
	if Game.data.orders:
		g.add_button(tr("%d ON THE WAY, HERE TOMORROW AT 08:00  ▶") % Game.data.orders.size(), open.bind("parts")).add_theme_color_override("font_color", g.GREEN)
	_button_row([g.make_button(tr("TIRES"), open.bind("tires")), g.make_button(tr("WHEELS"), open.bind("rims")), g.make_button(tr("BODY KITS"), open.bind("kits"))])
	g.add_text(tr("EVERYTHING ELSE"), 20, g.ORANGE)
	for j in Game.info.jobs:
		if not Game.unlocked(j):
			continue
		for i in j.get("products", []).size():
			var p: Dictionary = j.products[i]
			if not Game.unlocked(p):
				continue
			var got := _got(p.name)
			_row(booth.photo({photo = p.photo, condition = 100.0, uid = p.name.hash() % 1000}, "stock", PhotoBooth.SMALL), p.name, got if got else tr("Arrives tomorrow") + _too_hard(j), "€%d" % p.price,
				g.open_job_for.bind({job = j.id, make = {job = j.id, product = i}}), g.GREEN if got else g.ORANGE)

## Where you already have one of these, or "".
func _got(its_name: String) -> String:
	if Game.data.parts.values().any(func(p: Dictionary) -> bool: return p.get("name", "") == its_name):
		return tr("On your car")
	if Game.data.stash.any(func(i: Dictionary) -> bool: return i.name == its_name):
		return tr("With your parts")
	return tr("On its way") if Game.data.orders.any(func(o: Dictionary) -> bool: return o.item.name == its_name) else ""

## What you still have to learn before you can fit it yourself.
func _too_hard(j: Dictionary) -> String:
	return tr(". To fit: %s %d") % [Game.info.skills[j.skill], j.level] if Game.missing_levels(j) > Game.VIDEO_REACH[j.get("video", "none")] else ""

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
	g.add_button(tr("ORDER THIS SET   €%d") % price, func() -> void:
		if _market.order(make):
			_chosen = {}
			g.refresh()
			g.say(tr("Ordered"), [tr("It arrives tomorrow at 08:00.")]), Game.data.cash >= price)

func _page_tires() -> void:
	_header(tr("TUNERSHOP"), YELLOW, tr("Tires, round ones"), "tunershop")
	var car: Dictionary = Game.cars[Game.data.model]
	var stock := Game.size_of(car.tire)
	if _size not in car.sizes:
		_size = Game.tire_size()
	g.add_text(tr("Now: %s, %d%%") % [Game.data.parts.tires.name, Game.data.parts.tires.condition], 20, g.GREY)
	g.add_text(tr("Wheels: %d inch. Came from the factory on %s.") % [Game.rim_inch(), car.tire], 20, g.GREY)
	_choices(car.sizes, _size, func(s: String) -> String: return s, func(s: String) -> void: _size = s)
	var s := Game.size_of(_size)
	var notes := []
	if s.w != stock.w:
		notes.append(tr("more grip, rolls heavier") if s.w > stock.w else tr("less grip, rolls easier"))
	if s.a != stock.a:
		notes.append(tr("low side: snaps loose suddenly") if s.a < stock.a else tr("tall side: forgives wheelspin"))
	if s.inch != stock.inch:
		notes.append(tr("looks great, heavier to spin up") if s.inch > stock.inch else tr("light, but looks like a shopping trolley"))
	g.add_text("%s: %s" % [_size, ", ".join(notes) if notes else tr("just as the factory liked it")], 20, g.PAPER)
	if s.inch != Game.rim_inch():
		g.add_text(tr("You need %d inch wheels for these.") % s.inch, 20, g.RED.lightened(0.25))
	_choices(Game.tires.types.keys().filter(func(t: String) -> bool: return Game.tires.lines.any(func(l: Dictionary) -> bool: return l.type == t and Game.unlocked(l))), _type, func(t: String) -> String: return Game.tires.types[t], func(t: String) -> void: _type = t)
	for l in Game.tires.lines:
		if l.type != _type:
			continue
		var price := _market.tire_price(l, _size)
		_row(booth.photo({photo = "tire:" + _size, line = l.id, condition = 100.0, uid = 7}, "stock", PhotoBooth.SMALL), "%s %s" % [l.brand, l.name],
			tr("Grip %d   Life %d   Forgiving %d") % [_score(l.grip, 0.70, 1.10), _score(1.0 / l.wear, 0.35, 1.85), _score(l.slide, -0.10, 0.10)] if not Game.unlocked(Game.districts[1]) else tr("Dry %d   Wet %d   Gravel %d") % [_score(l.grip, 0.70, 1.10), _score(l.grip * l.get("wet", 1.0), 0.70, 1.28), _score(l.grip * l.get("loose", 1.0), 0.70, 1.28)], "€%d" % price, func() -> void:
				_chosen = {} if _chosen.get("line", "") == l.id else {job = "tires", line = l.id, size = _size}
				g.refresh())
		if _chosen.get("line", "") == l.id:
			g.add_text(Game.tires.brands[l.brand], 20, g.GREY)
			_order_button(_chosen, price)

func _score(v: float, low: float, high: float) -> int:
	return clampi(roundi(remap(v, low, high, 10.0, 100.0)), 10, 100)

func _page_rims() -> void:
	_header(tr("TUNERSHOP"), YELLOW, tr("Wheels"), "tunershop")
	var inches := Game.inches(Game.data.model)
	if _inch not in inches:
		_inch = Game.rim_inch()
	g.add_text(tr("You have %d inch wheels now.") % Game.rim_inch(), 20, g.GREY)
	_choices(inches, _inch, func(i: int) -> String: return tr("%d INCH") % i, func(i: int) -> void: _inch = i)
	if _inch != Game.rim_inch():
		var ready := Game.spare_tires(_inch).size()
		g.add_text(tr("You have tires for these.") if ready else tr("You also need a set of %d inch tires.") % _inch, 20, g.GREEN if ready else g.RED.lightened(0.25))
	for id in Game.tires.rims:
		var rim: Dictionary = Game.tires.rims[id]
		if _inch > int(rim.max) or not Game.unlocked(rim):
			continue
		var price := _market.rim_price(id, _inch)
		var bigger: int = _inch - Game.size_of(Game.cars[Game.data.model].tire).inch
		_row(booth.photo({photo = "rim:%s:%d" % [id, _inch], condition = 100.0, uid = 9}, "stock", PhotoBooth.SMALL), rim.name, tr("%+d kg   Style +%d") % [rim.mass + bigger * Game.INCH_KG, rim.style + maxi(bigger, 0) * Game.INCH_STYLE], "€%d" % price, func() -> void:
			_chosen = {} if _chosen.get("style", "") == id else {job = "wheels", style = id, inch = _inch}
			g.refresh())
		if _chosen.get("style", "") == id:
			g.add_text(rim.text, 20, g.GREY)
			_order_button(_chosen, price)

func _page_kits() -> void:
	_header(tr("TUNERSHOP"), YELLOW, tr("Body kits"), "tunershop")
	var id: String = Game.data.model
	g.add_text(tr("Made for your %s. Every piece fits with every other, so mix them as you like.") % Game.variants[id].title, 20, g.GREY)
	_choices(Market.KITS.keys(), _kit, func(k: String) -> String: return _market.kit_name(id, k).to_upper(), func(k: String) -> void: _kit = k, 2)
	g.add_text(tr(Market.KITS[_kit].text), 20, g.PAPER)
	var car := {parts = Game.data.parts.duplicate()}
	for k in ["model", "variant", "color", "paint", "removed", "tune"]:
		car[k] = Game.data[k]
	var pieces: Array = Market.KITS[_kit].pieces.map(func(slot: String) -> Dictionary: return _market.build({job = slot, model = id, kit = _kit}))
	for p in pieces:
		car.parts[p.job] = {look = p.look, fit = 100.0}
	var pictures := HBoxContainer.new()
	pictures.add_theme_constant_override("separation", 8)
	g.list.add_child(pictures)
	for behind in [false, true]:
		pictures.add_child(_picture({photo = "car", condition = 100.0, car = car.merged({behind = behind})}, "stock", Vector2(268, 201)))
	var wanted := []
	for p in pieces:
		var state := _got(p.name)
		if not state:
			wanted.append(p)
		_row(booth.photo({photo = p.photo, condition = 100.0, uid = p.look.hash() % 1000}, "stock", PhotoBooth.SMALL), p.name, state if state else tr("Style +%d, arrives tomorrow%s") % [Game.KIT_STYLE[p.job], _too_hard(Game.job(p.job))], "€%d" % p.new_price,
			g.open_job_for.bind({job = p.job, make = {job = p.job, model = id, kit = _kit}}), g.GREEN if state else g.ORANGE)
	if wanted.size() > 1:
		var total: int = wanted.reduce(func(sum: int, p: Dictionary) -> int: return sum + p.new_price, 0)
		g.add_button(tr("ORDER %s   €%d") % [tr("THE WHOLE KIT") if wanted.size() == pieces.size() else tr("THE OTHER %d") % wanted.size(), total], func() -> void:
			for p in wanted:
				_market.order({job = p.job, model = id, kit = _kit})
			g.refresh()
			g.say(tr("Ordered"), [tr("%d parcels, tomorrow at 08:00. You find them under YOUR PARTS on the JOBS page.") % wanted.size()]), Game.data.cash >= total)

func _page_work() -> void:
	_header(tr("Helping Hands"), MOSS, tr("Honest work. Mostly."))
	g.add_text(tr("Regular jobs. They pay less than racing, but nobody is faster than you."), 20, g.GREY)
	for w in Game.gigs():
		var what := Game.gig(w.id)
		g.add_text("%s%s" % ["✓  " if w.done else "", what.name], 20, g.ORANGE)
		g.add_text(what.text, 20, g.GREY)
		g.add_button(tr("DONE FOR TODAY") if w.done else tr("DO IT   %d h   +€%d") % [what.hours, what.pay], func() -> void:
			if Game.do_gig(w):
				g.refresh(true) # the hint may have been about money
				g.say("+€%d" % what.pay, [what.done], Hud.GOOD), not w.done and Game.hours_left() >= what.hours)
		if not w.done and Game.hours_left() < what.hours:
			g.add_text(tr("Not enough hours left today."), 20, g.GREY)
	g.add_text(tr("Two new ones every day."), 20, g.GREY)

func _page_place() -> void:
	_header(tr("Walls & Roofs"), SLATE, tr("Four walls. One of them is a door."))
	var offer: Dictionary = Game.PLACES.warehouse
	g.add_text(tr("Old warehouse, behind the blocks"), 20, g.ORANGE)
	g.add_text(tr("\"280 square metres. Roof only leaks in places where you would not stand. Fridge included, please do not open it yet.\""), 20)
	for line in [tr("Rain no longer slows you down"), tr("Everything you fit or paint turns out better"), tr("Room for %d cars") % offer.cars, tr("High enough for a lift")]:
		g.add_text("✓  " + line, 20, g.GREEN)
	if Game.data.place != "warehouse":
		g.add_button(tr("TAKE IT   €%d") % offer.price, func() -> void:
			if Game.move_to("warehouse"):
				get_tree().reload_current_scene(), Game.data.cash >= offer.price)
		if Game.data.cash < offer.price:
			g.add_text(tr("Not enough money yet"), 20, g.RED.lightened(0.25))
		return
	g.add_text(tr("This is yours."), 20, g.ORANGE)
	var lift: Dictionary = Game.info.tools.lift
	g.add_text(lift.name, 30, g.ORANGE)
	g.add_text(tr("Lifts 4.2 tonnes, which is four Corsettas. Work under the car takes a third less time, and you no longer need jack stands."), 20, g.GREY)
	if Game.has_lift():
		g.add_text(tr("✓  Bolted to the floor. Raise the car on the CAR page."), 20, g.GREEN)
		return
	g.add_button(tr("BUY IT   €%d") % lift.price, func() -> void:
		if Game.buy_tool("lift"):
			g.refresh(true)
			g.say(tr("The lift is in"), [tr("Ferdi came by to check the bolts. He nodded. Once.")]), Game.data.cash >= lift.price)
	if Game.data.cash < lift.price:
		g.add_text(tr("Not enough money yet"), 20, g.RED.lightened(0.25))
func _page_forum() -> void:
	_header(tr("ShitboxForum"), FORUM, tr("Use the search function!"))
	g.add_text(tr("Read a thread once and you can spot that problem on every visit."), 20, g.GREY)
	for id in _market.info.threads:
		if not Game.unlocked(Game.job(id)):
			continue
		var known: bool = id in Game.data.threads
		g.add_button("%s%s%s" % ["✓  " if known else "", _market.info.threads[id], "" if known else "   1 h"], func() -> void:
			_market.read_thread(id)
			g.refresh()
			if id == "car":
				g.say(tr("Now you know"), [tr("Look under the oil cap, listen to the clutch, try second gear and ask about the belt."), tr("You now see the real state of every car you visit.")])
			else:
				g.say(tr("Now you know"), [tr("Bad %s usually means: %s.") % [Game.job(id).get("short", Game.low(Game.job(id).name)), _market.fault_text(id)], tr("Ads often give it away: \"%s\"") % _market.info.faults[id].clue]),
			not known and Game.hours_left() >= 1.0)
	for dead in _market.info.dead_threads:
		g.add_button(dead[0], func() -> void: g.say(dead[0], [dead[1]]))

func _page_parts() -> void:
	_header(tr("Your parts"), PINK, tr("It's not junk, it's stock"))
	if Game.data.stash.is_empty() and Game.data.selling.is_empty() and Game.data.orders.is_empty():
		g.add_text(tr("Nothing yet. Take something off the car, or buy something."), 20, g.GREY)
	if Game.data.orders:
		g.add_text(tr("ON THE WAY"), 20, g.ORANGE)
	for o in Game.data.orders:
		_row(booth.photo(o.item, "stock", PhotoBooth.SMALL), o.item.name, tr("Here tomorrow at 08:00"), "", func() -> void: pass)
	var groups := {tr("FITS YOUR %s") % Game.variants[Game.data.model].short.to_upper(): [], tr("CAME OFF A CAR"): [], tr("DOESN'T FIT THIS CAR"): [], tr("ONLY GOOD FOR SELLING"): []}
	for i in Game.data.stash:
		groups.values()[3 if not i.has("job") else 2 if Game.misfit(i) else 1 if i.get("product", 0) == -1 else 0].append(i)
	for title in groups:
		if groups[title]:
			g.add_text(title, 20, g.ORANGE)
		for i in groups[title]:
			var fit: Array = g.fit_text(i) if i.has("job") else ["", g.GREY]
			_row(booth.photo(i, "bench", PhotoBooth.SMALL), i.name, fit[0] if fit[0] else _state_of(i), (tr("about %d%%") % snappedi(int(i.condition), 10) if i.get("unknown", false) else "%d%%" % i.condition) if i.has("job") else "", func() -> void:
				item = i
				open("item"), g.RED.lightened(0.25) if i.get("fault", "") else g.GREY, fit[1])
	if Game.data.selling:
		g.add_text(tr("FOR SALE"), 20, g.ORANGE)
	for s in Game.data.selling:
		_row(booth.photo(s.item, "bench", PhotoBooth.SMALL), s.item.name, tr("For sale. Tap to take it back"), "€%d" % s.price, func() -> void:
			_market.take_back(s)
			g.refresh(true))

func _state_of(i: Dictionary) -> String:
	if i.has("value"):
		return i.get("note", tr("Came out of your car"))
	if i.get("unknown", false):
		return tr("About %d%%, history unknown") % snappedi(int(i.condition), 10)
	return "%d%%%s" % [i.condition, ", " + _market.fault_text(i.fault) if i.get("fault", "") else ""]

func _page_item() -> void:
	if item not in Game.data.stash:
		page = "parts"
		return _page_parts()
	_header(tr("Your parts"), PINK, tr("Sell it or fit it"), "parts")
	g.list.add_child(_picture(item, "bench"))
	g.add_text(item.name, 20, g.ORANGE)
	g.add_text(_state_of(item), 20)
	if item.has("job") and not Game.car_away():
		var why := Game.misfit(item)
		g.add_button(tr("FIT IT"), g.open_job_for.bind(item), why == "")
		var fit: Array = g.fit_text(item)
		g.add_text(fit[0], 20, fit[1])
	g.add_text(tr("Sell it on makobook"), 20, g.GREY)
	_button_row(Market.ASKS.keys().map(func(how: String) -> Button:
		return g.make_button("%s  €%d" % [tr(how).to_upper(), Market.round_price(_market.value(item) * Market.ASKS[how])], func() -> void:
			_market.sell(item, how)
			open("parts"))))
	g.add_text(tr("Cheap sells fast. Greedy mostly gets you \"Is this still available?\""), 20, g.GREY)

# --- Quay auctions ------------------------------------------------------------

func _days(n: int) -> String:
	return tr("1 day") if n == 1 else tr("%d days") % n

func _kg(kg: int) -> String:
	return tr("{0},{1}").format([kg / 1000, "%03d" % (kg % 1000)]) if kg >= 1000 else str(kg)

func _page_quay() -> void:
	_header(tr("Quay Auctions"), QUAY, tr("Sealed. Unclaimed. Cash only."))
	var lots := _market.lots()
	if lots.is_empty():
		var n := _market.next_lots()
		g.add_text(tr("No auction today. The next one is in %s.") % _days(n), 20, g.ORANGE)
		g.add_text(tr("Every third day the containers nobody picked up are sold on the quay, three at a time. You only see what's inside after you paid. Read the customs form: the weight and the port never lie."), 20, g.GREY)
		return
	if Game.rep_counts() and Game.data.rep < Game.SHADY:
		g.add_text(tr("The auctioneer looks at you and shakes his head. Rats don't bid here."), 20, g.RED.lightened(0.25))
	if not Game.data.lots.went:
		g.add_text(tr("You can read the papers from here. To bid, you have to stand on the quay."), 20, g.GREY)
		g.add_button(tr("GO TO THE QUAY   2 h"), func() -> void:
			Game.data.hour += 2.0
			Game.data.lots.went = true
			Game.save_game()
			g.refresh(), Game.hours_left() >= 2.0)
		if Game.hours_left() < 2.0:
			g.add_text(tr("Too late today. The quay closes at eight."), 20, g.GREY)
	for i in lots.size():
		var lot: Dictionary = lots[i]
		var state: String = {"won": tr("yours, unpaid"), "opened": tr("opened"), "lost": tr("gone"), "passed": tr("let go")}.get(lot.state, "€%d" % lot.price if lot.holder else tr("no bids"))
		_row(booth.photo({photo = "container", uid = 300 + i, condition = 100.0}, "stock", PhotoBooth.SMALL), "%d. \"%s\"" % [i + 1, lot.form], tr("%s kg from %s, %s") % [_kg(lot.kg), lot.port, tr(lot.country)], state, func() -> void:
			_lot = i
			open("lot"), g.GREY if lot.state in ["lost", "passed", "opened"] else g.ORANGE)
	g.add_text(tr("The regulars: the scrap dealer only looks at the weight. The collector hardly ever bids, and when he does, he knows something. The flipper bids on everything and gives up early."), 20, g.GREY)

func _page_lot() -> void:
	var lots := _market.lots()
	if _lot >= lots.size():
		page = "quay"
		return _page_quay()
	var lot: Dictionary = lots[_lot]
	_header(tr("Quay Auctions"), QUAY, tr("Container %d") % (_lot + 1), "quay")
	g.add_text(tr("CUSTOMS FORM"), 20, g.ORANGE)
	g.add_text(tr("Goods: \"%s\"\nWeight: %s kg\nShipped from: %s, %s") % [lot.form, _kg(lot.kg), lot.port, tr(lot.country)], 30, g.PAPER)
	if Game.data.dominik == "friend":
		g.add_text(tr("Dominik: \"%s\"") % _market.info.containers.hints[lot.kind], 20, g.GREEN)
	for line in lot.log:
		g.add_text(line, 20, g.GREY)
	match lot.state:
		"open":
			var step := _market.bid_step(lot.price)
			var small: int = lot.price + step if lot.holder else maxi(lot.price, 100)
			var big := Market.round_price(maxf(small * 1.3, small + 200))
			_button_row([small, big].map(func(amount: int) -> Button:
				return g.make_button(tr("BID €%d") % amount, func() -> void:
					_market.bid(lot, amount)
					Game.play("ping")
					g.refresh(), _market.can_bid(lot, amount))))
			g.add_button(tr("LET IT GO"), func() -> void:
				_market.let_go(lot)
				g.refresh())
			if not Game.data.lots.went:
				g.add_text(tr("Go to the quay first."), 20, g.GREY)
			elif Game.data.cash < small:
				g.add_text(tr("Not enough cash on you."), 20, g.RED.lightened(0.25))
		"won":
			g.add_button(tr("PAY €%d AND OPEN IT") % lot.price, func() -> void:
				var found := _market.open_lot(lot)
				lot.found = found
				Game.save_game()
				g.refresh(true)
				Game.play("container")
				g.say(tr("Container %d") % (_lot + 1), [tr("The doors squeal. Dust everywhere. Somebody holds up a lamp.")] + found + [tr("Paid: €%d. Worth about €%d.") % [lot.price, Market.round_price(lot.value)]], g.INK), Game.data.cash >= lot.price)
		"opened":
			g.add_text(tr("Inside:"), 20, g.ORANGE)
			for line in lot.get("found", []):
				g.add_text(line, 20, g.PAPER)
		"lost":
			g.add_text(tr("Somebody else gets to find out what was in it."), 20, g.GREY)
		"passed":
			g.add_text(tr("You let it go."), 20, g.GREY)
