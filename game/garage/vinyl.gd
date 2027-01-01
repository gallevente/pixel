class_name Vinyl extends Node
## The vinyl shop inside the job page: stripes, stickers, numbers and text, put together right on the car.
## Trying out is free. What is allowed is decided in livery.gd.

const BACK := Color("5a5c68") ## behind the little pictures, so that black and white both show
var g ## the garage screen
var open := false ## the page is on the panel now
var worn := false ## the car on screen wears the design, not what is really on it
var chosen := -1 ## the layer you are working on
var _ready_made := false ## the list of ready designs
var _picture: Livery
var _chips := [] ## the buttons of the layers
var _grip := Vector2.INF ## where you hold the layer, in metres from its middle
var _tap := -1 ## the stripe under your finger: chosen when you let go without turning the car
var _way := 0.0 ## how far the finger went

func draft() -> Array:
	return Game.data.livery.draft

func build() -> void:
	open = true
	_wear()
	var all := draft()
	if chosen >= all.size():
		chosen = -1
	if _ready_made:
		g._phone._button_row([g.make_button(tr("◀  MY DESIGN"), func() -> void:
			_ready_made = false
			g.refresh())])
		g._phone._choices(Livery.READY.map(func(r: Dictionary) -> String: return r.name) + ["Nothing at all"], "", func(n: String) -> String: return tr(n).to_upper(), _take_ready, 2)
		return
	g.add_text(tr("LAYERS:  %d OF %d") % [all.size(), Livery.MOST], 20, g.ORANGE)
	if all:
		_chips = range(all.size()).map(func(i: int) -> Button: return _chip(80, all[i], i == chosen, _choose.bind(i)))
		_grid(_chips, 6)
		g.add_text(tr("Tap a layer, then drag it on the car. Next to the car you turn the view."), 20, g.GREY)
	else:
		g.add_text(tr("Trying out is free. It goes on both sides, and the text stays readable."), 20, g.GREY)
	g._phone._button_row([["band", tr("STRIPE")], ["sticker", tr("STICKER")], ["number", tr("NUMBER")], ["text", tr("TEXT")]].map(func(k: Array) -> Button:
		return g.make_button(k[1], _add.bind(k[0]), all.size() < Livery.MOST and (k[0] in ["band", "sticker"] or all.filter(Livery.is_text).size() < Livery.MOST_TEXTS))))
	g.add_button(tr("READY DESIGNS  ▶"), func() -> void:
		_ready_made = true
		g.refresh())
	if chosen >= 0:
		_page_layer(all[chosen])

func _page_layer(l: Dictionary) -> void:
	g.add_text({band = tr("STRIPE"), sticker = tr("STICKER"), number = tr("NUMBER"), text = tr("TEXT")}[l.kind], 20, g.ORANGE)
	if Livery.is_text(l):
		var note: Label = g.add_text(tr("Not on a car in this street. Think of something else."), 20, g.RED.lightened(0.25))
		note.hide()
		var edit := field(l.what, Livery.LETTERS if l.kind == "text" else 3, func(text: String) -> String:
			text = Livery.letters(text, l.kind == "number")
			note.visible = not change({what = text})
			return text)
		if l.kind == "number":
			edit.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER
		g.list.move_child(note, -1)
	else:
		var all: Array = Livery.BANDS if l.kind == "band" else Livery.STICKERS
		_grid(all.map(func(what: String) -> Button:
			var size: Array = Livery.SIZES[what if l.kind == "band" else l.kind]
			return _chip(97 if l.kind == "band" else 67, l.merged({what = what, turn = 0.0, size = (size[0] + size[1]) / 2.0}, true), what == l.what, func() -> void:
				change({what = what})
				g.refresh())), 5 if l.kind == "band" else 7)
	_grid(Livery.COLORS.map(func(c: String) -> Button: return _chip(57, {kind = "", color = c}, c == l.color, func() -> void:
		change({color = c})
		g.refresh())), 8)
	g._phone._choices([false, true], l.top, func(top: bool) -> String: return tr("FROM ABOVE") if top else tr("ON THE SIDES"), func(top: bool) -> void:
		change({top = top, y = 0.0 if top else 0.6})
		g._height = maxf(g._height, 38.0) if top else minf(g._height, 17.0), 2)
	var room: Array = Livery.SIZES[l.what if l.kind == "band" else l.kind]
	if room[1] > room[0]:
		_slider(tr("SIZE"), room[0], room[1], 0.01, l.size, "size")
	var turn: float = Livery.TURN[l.kind]
	_slider(tr("TURN"), -turn, turn, 1.0, l.turn, "turn")
	g._phone._button_row([g.make_button(tr("COPY"), func() -> void:
		draft().append(draft()[chosen].merged({x = draft()[chosen].x - 0.25}, true))
		_choose(draft().size() - 1), draft().size() < Livery.MOST and not Livery.unfit(draft() + [l])), g.make_button(tr("TO THE FRONT"), func() -> void:
		draft().append(draft().pop_at(chosen))
		_choose(draft().size() - 1)), g.make_button(tr("DELETE"), func() -> void:
		draft().remove_at(chosen)
		_choose(-1))])

## The number plate, on the page about the car.
func plates() -> void:
	g.add_text(tr("NUMBER PLATE"), 20, g.ORANGE)
	var wish := [Game.data.livery.plate]
	var note: Label = g.add_text(tr("The office says no to that one."), 20, g.RED.lightened(0.25))
	note.hide()
	var button: Button = g.make_button(tr("NEW PLATES   €%d") % Game.PLATES, func() -> void:
		if Game.new_plate(wish[0]):
			g.refresh(true), false)
	field(wish[0], Livery.PLATE, func(text: String) -> String:
		wish[0] = Livery.letters(text).to_upper()
		note.visible = Livery.forbidden([wish[0]])
		button.disabled = not Game.can_have_plate(wish[0])
		return wish[0]).placeholder_text = tr("The old one")
	g.list.move_child(note, -1)
	g.list.add_child(button)

# --- Changing things --------------------------------------------------------

## false when the rules don't allow it. Then the layer stays as it was.
func change(what: Dictionary) -> bool:
	var next := draft().duplicate(true)
	next[chosen].merge(what, true)
	if Livery.unfit(next):
		return false
	draft()[chosen].merge(Livery.tidy([next[chosen]])[0], true)
	if chosen < _chips.size() and is_instance_valid(_chips[chosen]):
		_chips[chosen].queue_redraw()
	_wear()
	return true

func _choose(i: int) -> void:
	chosen = i
	Game.save_game()
	g.refresh()

func _add(kind: String) -> void:
	var texts: Array = draft().filter(Livery.is_text)
	var what := {band = "line", sticker = Livery.STICKERS[Game.rng.randi() % Livery.STICKERS.size()], number = str(50 - texts.size()), text = "PIXEL"}
	var l := {kind = kind, what = what[kind], top = false, x = 0.0, y = 0.6, size = {band = 0.12, sticker = 0.35, number = 0.44, text = 0.24}[kind], turn = 0.0, color = Livery.COLORS[0]}
	draft().append(l)
	Game.data.livery.draft = Livery.tidy(draft())
	_choose(draft().size() - 1)

func _take_ready(its_name: String) -> void:
	var take := func() -> void:
		var found := Livery.READY.filter(func(r: Dictionary) -> bool: return r.name == its_name)
		Game.data.livery.draft = Livery.tidy(found[0].layers if found else [])
		_ready_made = not found.is_empty()
		_choose(-1)
	if draft().is_empty() or Livery.READY.any(func(r: Dictionary) -> bool: return Livery.tidy(r.layers) == draft()):
		take.call_deferred() # the button that was pressed refreshes the page itself
	else:
		g.say(tr("Your own design"), [tr("It isn't saved anywhere else. Throw it away?")], g.INK, [[tr("THROW IT AWAY"), take], [tr("KEEP IT"), func() -> void: pass]])

func _wear() -> void:
	if not _picture:
		_picture = Livery.new()
		add_child(_picture)
	_picture.layers = draft()
	g._car.cover(_picture.get_texture())
	worn = true

## Your finger on the car. true: it holds a layer, so the view doesn't turn.
func touch(event: InputEvent) -> bool:
	if event is InputEventScreenTouch and not event.pressed:
		if _grip != Vector2.INF:
			Game.save_game()
		elif _tap >= 0 and _way < 14.0:
			_choose(_tap)
		_grip = Vector2.INF
		_tap = -1
		return false
	if event is InputEventScreenDrag:
		_way += event.relative.length()
		if _grip == Vector2.INF:
			return false
	elif not event is InputEventScreenTouch:
		return false
	var ray: Array = g._view.ray(event.position)
	var spot: Dictionary = g._car.touched(ray[0], ray[1])
	if event is InputEventScreenDrag:
		if spot and spot.top == draft()[chosen].top: # round the corner it waits for you
			change({x = spot.at.x - _grip.x, y = spot.at.y - _grip.y})
		return true
	_way = 0.0
	var i := Livery.under(draft(), spot.at, spot.top) if spot else -1
	if i < 0:
		return false
	if draft()[i].kind == "band" and i != chosen: # they are everywhere, you might only want to look around
		_tap = i
		return false
	_grip = spot.at - Vector2(draft()[i].x, draft()[i].y)
	if i != chosen:
		_choose(i)
	return true

# --- Building blocks --------------------------------------------------------

## A line to type in. checked: gets the text and gives back what is left of it.
func field(text: String, longest: int, checked: Callable) -> LineEdit:
	var edit := LineEdit.new()
	edit.text = text
	edit.max_length = longest
	edit.select_all_on_focus = true
	edit.context_menu_enabled = false
	edit.custom_minimum_size.y = 52
	edit.text_changed.connect(func(now: String) -> void:
		var left: String = checked.call(now)
		if left != now:
			var at := edit.caret_column
			edit.text = left
			edit.caret_column = at)
	edit.text_submitted.connect(func(_t: String) -> void: edit.release_focus())
	edit.focus_entered.connect(func() -> void: g._scroll.scroll_vertical = int(edit.position.y) - 40) # above the keyboard of a phone
	g.list.add_child(edit)
	return edit

func _slider(text: String, from: float, to: float, step: float, now: float, key: String) -> void:
	var row := HBoxContainer.new()
	var l := Label.new()
	l.text = text
	l.custom_minimum_size.x = 100
	row.add_child(l)
	var slider := HSlider.new()
	slider.min_value = from
	slider.max_value = to
	slider.step = step
	slider.value = now
	slider.custom_minimum_size.y = 44
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.value_changed.connect(func(v: float) -> void: change({key: v}))
	slider.drag_ended.connect(func(_changed: bool) -> void: Game.save_game())
	row.add_child(slider)
	g.list.add_child(row)

func _grid(chips: Array, columns: int) -> void:
	var grid := GridContainer.new()
	grid.columns = columns
	for side in ["h_separation", "v_separation"]:
		grid.add_theme_constant_override(side, 8)
	for c in chips:
		grid.add_child(c)
	g.list.add_child(grid)

## A button with a picture of a layer on it, or only its colour.
func _chip(wide: float, l: Dictionary, on: bool, action: Callable) -> Button:
	var b: Button = g.make_button("", action)
	b.custom_minimum_size = Vector2(wide, 48)
	b.clip_contents = true
	b.draw.connect(func() -> void:
		b.draw_rect(Rect2(Vector2.ZERO, b.size), BACK if l.kind else Color(l.color))
		if l.kind:
			Livery.small(b, l)
		b.draw_set_transform(Vector2.ZERO)
		b.draw_rect(Rect2(Vector2.ZERO, b.size).grow(-2.0), g.ORANGE if on else g.INK, false, 6.0 if on else 4.0))
	return b
