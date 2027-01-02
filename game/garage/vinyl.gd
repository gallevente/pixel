class_name Vinyl extends Node
## The vinyl shop inside the job page: stripes, stickers, numbers and text, put together right on the car.
## DESIGN IT opens the desk: the car fills the screen, the tools are a bar below it. One finger drags a layer, also over the edge
## onto the roof, two fingers size and turn it. Trying out is free. What is allowed is decided in livery.gd.

const BACK := Color("5a5c68") ## behind the little pictures, so that black and white both show
const TABS := ["ADD", "DESIGNS", "LAYERS", "SHAPE", "COLOUR", "SIZE"]
const BAR := 146.0 ## how high the tools are
const NEAR := 7.2 ## metres from the camera to the car, and a bit more from above
const HIGH := 38.0 ## degrees in the warehouse: right below the beams
const STEPS := 40 ## that can be undone
var g ## the garage screen
var open := false ## the page is on the panel now
var worn := false ## the car on screen wears the design, not what is really on it
var chosen := -1 ## the layer you are working on
var desk: Control ## the editor, while it is open
var tab := "ADD"
var _picture: Livery
var _chips := {} ## layer -> its button
var _strip: HBoxContainer
var _undo: Button
var _past := [] ## [design, chosen layer] before every step
var _same_step := false ## dragging and typing are one step, however long they take
var _grip := Vector2.INF ## where you hold the layer, in metres from its middle
var _held := Vector2.ZERO ## where your finger was on the car the last time
var _tap := -1 ## the stripe under your finger: chosen when you let go without turning the car
var _way := 0.0 ## how far the finger went
var _fingers := {}
var _rise: Tween ## the camera on its way up or down
var _crossed := false ## the layer went over the edge: the camera follows when you let go

func draft() -> Array:
	return Game.data.livery.draft

## The job page.
func build() -> void:
	open = true
	_wear()
	g.add_text(tr("LAYERS:  %d OF %d") % [draft().size(), Livery.MOST], 20, g.ORANGE)
	if draft():
		_grid(draft().map(func(l: Dictionary) -> Button: return _chip(80, l, false, edit)), 6)
	else:
		g.add_text(tr("Trying out is free. It goes on both sides, and the text stays readable."), 20, g.GREY)
	g.add_button(tr("DESIGN IT  ▶"), edit).add_theme_color_override("font_color", g.ORANGE)

## The number plate, on the page about the car.
func plates() -> void:
	g.add_text(tr("NUMBER PLATE"), 20, g.ORANGE)
	var wish := [Game.data.livery.plate]
	var note: Label = g.add_text(tr("The office says no to that one."), 20, g.RED.lightened(0.25))
	note.hide()
	var button: Button = g.make_button(tr("NEW PLATES   €%d") % Game.PLATES, func() -> void:
		if Game.new_plate(wish[0]):
			g.refresh(true), false)
	var edit := field(wish[0], Livery.PLATE, func(text: String) -> String:
		wish[0] = Livery.letters(text).to_upper()
		note.visible = Livery.forbidden([wish[0]])
		button.disabled = not Game.can_have_plate(wish[0])
		return wish[0])
	edit.placeholder_text = tr("The old one")
	edit.focus_entered.connect(func() -> void: g._scroll.scroll_vertical = int(edit.position.y) - 40) # above the keyboard of a phone
	g.list.add_child(edit)
	g.list.move_child(note, -1)
	g.list.add_child(button)

# --- The desk ----------------------------------------------------------------

func edit() -> void:
	if desk:
		return
	chosen = -1
	tab = "LAYERS" if draft() else "ADD"
	_past.clear()
	_fingers.clear()
	desk = Control.new()
	desk.theme = Menu.look()
	desk.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g._ui.hide()
	g.add_child(desk)
	desk.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fill()

func done() -> void:
	_stay()
	desk.free()
	desk = null
	_chips.clear()
	chosen = -1
	Game.save_game()
	if Game.data.place == "warehouse": # back below the beams
		g._height = minf(g._height, 24.0)
	g._ui.show()
	g.refresh()

## Builds all buttons again.
func _fill() -> void:
	if not desk:
		return
	var was_at := _scrolled()
	for c in desk.get_children():
		desk.remove_child(c)
		c.queue_free()
	_chips.clear()
	_wear()
	var all := draft()
	chosen = mini(chosen, all.size() - 1)
	if chosen < 0 and tab in ["SHAPE", "COLOUR", "SIZE"]:
		tab = "LAYERS" if all else "ADD"
	var left := _row(Control.PRESET_TOP_LEFT, Vector2(22, 14))
	left.add_child(g.make_button(tr("DONE"), done))
	left.get_child(0).add_theme_color_override("font_color", g.ORANGE)
	_undo = g.make_button(tr("UNDO"), undo, not _past.is_empty())
	left.add_child(_undo)
	left.add_child(g.make_button(tr("TURN CAR"), g._turn_car))
	if chosen >= 0:
		var l: Dictionary = all[chosen]
		var right := _row(Control.PRESET_TOP_RIGHT, Vector2(-22, 14))
		for b in [[tr("TO THE SIDES") if l.top else tr("ON TOP"), _flip, true], [tr("COPY"), _copy, all.size() < Livery.MOST and not Livery.unfit(all + [l])],
				[tr("TO THE FRONT"), _to_front, chosen < all.size() - 1], [tr("DELETE"), _delete, true]]:
			right.add_child(g.make_button(b[0], b[1], b[2]))
		if Livery.is_text(l):
			_type_here(l)
	var bar := PanelContainer.new()
	bar.add_theme_stylebox_override("panel", g.box(Color(0.08, 0.08, 0.12, 0.94), 0))
	desk.add_child(bar)
	bar.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bar.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	bar.add_child(column)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size.y = 62
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	scroll.scroll_deadzone = 12
	column.add_child(scroll)
	_strip = HBoxContainer.new()
	_strip.add_theme_constant_override("separation", 8)
	_strip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_strip.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(_strip)
	{ADD = _tab_add, DESIGNS = _tab_designs, LAYERS = _tab_layers, SHAPE = _tab_shape, COLOUR = _tab_colour, SIZE = _tab_size}[tab].call()
	for b: Button in _strip.find_children("*", "Button", true, false):
		b.mouse_filter = Control.MOUSE_FILTER_PASS # or a swipe that starts on a button goes nowhere
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 6)
	column.add_child(tabs)
	for t: String in TABS:
		var b: Button = g.make_button(tr(t), _go.bind(t), chosen >= 0 or not t in ["SHAPE", "COLOUR", "SIZE"])
		b.toggle_mode = true
		b.set_pressed_no_signal(t == tab)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tabs.add_child(b)
	if was_at[0] == tab: # the strip stays where it was
		await get_tree().process_frame
		if is_instance_valid(scroll):
			scroll.scroll_horizontal = was_at[1]

var _shown := "" ## the tab on the strip

func _scrolled() -> Array:
	var was := [_shown, (_strip.get_parent() as ScrollContainer).scroll_horizontal if is_instance_valid(_strip) and _strip.is_inside_tree() else 0]
	_shown = tab
	return was

func _row(where: Control.LayoutPreset, off: Vector2) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	desk.add_child(row)
	row.set_anchors_and_offsets_preset(where)
	row.position += off
	if off.x < 0.0:
		row.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	return row

func _go(to: String) -> void:
	tab = to
	_fill()

func _say(text: String) -> void:
	var l := Label.new()
	l.text = text
	l.add_theme_color_override("font_color", g.GREY)
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_strip.add_child(l)

func _wide_button(text: String, action: Callable, enabled := true) -> void:
	var b: Button = g.make_button(text, action, enabled)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_strip.add_child(b)

func _tab_add() -> void:
	var all := draft()
	for k in [["band", tr("STRIPE")], ["sticker", tr("STICKER")], ["number", tr("NUMBER")], ["text", tr("TEXT")]]:
		_wide_button(k[1], _add.bind(k[0]), all.size() < Livery.MOST and (k[0] in ["band", "sticker"] or all.filter(Livery.is_text).size() < Livery.MOST_TEXTS))

func _tab_designs() -> void:
	for r in Livery.READY.map(func(r: Dictionary) -> String: return r.name) + ["Nothing at all"]:
		_strip.add_child(g.make_button(tr(r).to_upper(), _take_ready.bind(r)))

func _tab_layers() -> void:
	for i in draft().size():
		_chips[i] = _chip(80, draft()[i], i == chosen, _choose.bind(i))
		_strip.add_child(_chips[i])
	if draft().size() < 7:
		_say(tr("Tap a layer, then drag it on the car. Next to the car you turn the view.") if draft() else tr("Nothing on it yet."))

func _tab_shape() -> void:
	var l: Dictionary = draft()[chosen]
	if Livery.is_text(l):
		return _say(tr("Type it at the top. It stays readable on both sides."))
	for what: String in Livery.BANDS if l.kind == "band" else Livery.STICKERS:
		var size: Array = Livery.SIZES[what if l.kind == "band" else l.kind]
		_strip.add_child(_chip(97 if l.kind == "band" else 67, l.merged({what = what, turn = 0.0, size = (size[0] + size[1]) / 2.0}, true), what == l.what, func() -> void:
			change({what = what})
			_fill()))

## The shades of the colour it has, then all the others.
func _tab_colour() -> void:
	var now: String = draft()[chosen].color
	var base: String = (Livery.COLORS.filter(func(c: String) -> bool: return c == now) + Livery.COLORS.filter(func(c: String) -> bool:
		return Livery.SHADES.any(func(by: float) -> bool: return Livery.shade(c, by) == now)) + [Livery.COLORS[0]])[0]
	var paint := func(c: String, on: bool) -> void:
		_strip.add_child(_chip(52, {kind = "", color = c}, on, func() -> void:
			change({color = c})
			_fill()))
	for by: float in Livery.SHADES:
		paint.call(Livery.shade(base, by), Livery.shade(base, by) == now)
	_strip.add_child(VSeparator.new())
	for c: String in Livery.COLORS:
		paint.call(c, c == base)

func _tab_size() -> void:
	var l: Dictionary = draft()[chosen]
	var room: Array = Livery.SIZES[l.what if l.kind == "band" else l.kind]
	if room[1] > room[0]:
		_slider(tr("SIZE"), room[0], room[1], 0.01, l.size, "size")
	var turn: float = Livery.TURN[l.kind]
	_slider(tr("TURN"), -turn, turn, 1.0, l.turn, "turn")
	_say(tr("Two fingers on the car do both.") if OS.has_feature("mobile") else tr("The mouse wheel does it too, with Shift it turns."))

## At the top, or the keyboard of a phone would cover it.
func _type_here(l: Dictionary) -> void:
	var column := VBoxContainer.new()
	desk.add_child(column)
	column.position = Vector2(22, 78)
	var note := Label.new()
	note.text = tr("Not on a car in this street. Think of something else.")
	note.add_theme_color_override("font_color", g.RED.lightened(0.25))
	note.add_theme_constant_override("outline_size", 10)
	note.add_theme_color_override("font_outline_color", g.INK)
	note.hide()
	var edit := field(l.what, Livery.LETTERS if l.kind == "text" else 3, func(text: String) -> String:
		text = Livery.letters(text, l.kind == "number")
		note.visible = not change({what = text})
		return text)
	if l.kind == "number":
		edit.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER
	edit.focus_entered.connect(_step)
	edit.focus_exited.connect(func() -> void: _same_step = false)
	edit.custom_minimum_size.x = 290
	edit.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	column.add_child(edit)
	column.add_child(note)

# --- Changing things --------------------------------------------------------

## Remembers how it is now, for UNDO. What follows belongs to the same step until _same_step is false again.
func _step(same := true) -> void:
	if not _past or _past[-1][0] != draft():
		_past.append([draft().duplicate(true), chosen])
	if _past.size() > STEPS:
		_past.pop_front()
	_same_step = same
	if is_instance_valid(_undo):
		_undo.disabled = false

func undo() -> void:
	while _past: # a step that changed nothing is none
		var was: Array = _past.pop_back()
		if was[0] != draft():
			Game.data.livery.draft = was[0]
			chosen = was[1]
			break
	_same_step = false
	Game.save_game()
	_fill()

## false when the rules don't allow it. Then the layer stays as it was.
func change(what: Dictionary) -> bool:
	var next := draft().duplicate(true)
	next[chosen].merge(what, true)
	if Livery.unfit(next):
		return false
	if not _same_step:
		_step(false)
	draft()[chosen].merge(Livery.tidy([next[chosen]])[0], true)
	if _chips.has(chosen):
		_chips[chosen].queue_redraw()
	_wear()
	return true

func _choose(i: int) -> void:
	chosen = i
	Game.save_game()
	_fill()

func _add(kind: String) -> void:
	_step(false)
	var texts: Array = draft().filter(Livery.is_text)
	var what := {band = "line", sticker = Livery.STICKERS[Game.rng.randi() % Livery.STICKERS.size()], number = str(50 - texts.size()), text = "PIXEL"}
	var top: bool = desk and g._height > 30.0 # where you are looking
	draft().append({kind = kind, what = what[kind], top = top, x = 0.0, y = 0.0 if top else 0.6, size = {band = 0.12, sticker = 0.35, number = 0.44, text = 0.24}[kind], turn = 0.0, color = Livery.COLORS[0]})
	Game.data.livery.draft = Livery.tidy(draft())
	tab = "SHAPE"
	_choose(draft().size() - 1)

func _take_ready(its_name: String) -> void:
	_step(false)
	var found := Livery.READY.filter(func(r: Dictionary) -> bool: return r.name == its_name)
	Game.data.livery.draft = Livery.tidy(found[0].layers if found else [])
	_choose(-1)

func _flip() -> void:
	var top: bool = not draft()[chosen].top
	change({top = top, y = 0.0 if top else 0.6})
	_look(top)
	_fill()

func _copy() -> void:
	_step(false)
	draft().append(draft()[chosen].merged({x = draft()[chosen].x - 0.25}, true))
	_choose(draft().size() - 1)

func _to_front() -> void:
	_step(false)
	draft().append(draft().pop_at(chosen))
	_choose(draft().size() - 1)

func _delete() -> void:
	_step(false)
	draft().remove_at(chosen)
	_choose(-1)

func _wear() -> void:
	if not _picture:
		_picture = Livery.new()
		add_child(_picture)
	_picture.layers = draft()
	g._car.cover(_picture.get_texture())
	worn = true

## The camera goes up to see the roof, or down again.
func _look(top: bool) -> void:
	var to: float = maxf(g._height, 36.0) if top else minf(g._height, 17.0)
	_stay()
	_rise = create_tween()
	_rise.tween_property(g, "_height", to, 0.5).set_trans(Tween.TRANS_SINE)

func _stay() -> void:
	if _rise:
		_rise.kill()

# --- Fingers ----------------------------------------------------------------

## Your fingers on the car. true: they work on a layer, so the view doesn't turn.
func touch(event: InputEvent) -> bool:
	if event is InputEventMouseButton:
		var way := 1.0 if event.button_index == MOUSE_BUTTON_WHEEL_UP else -1.0 if event.button_index == MOUSE_BUTTON_WHEEL_DOWN else 0.0
		if way and event.pressed and chosen >= 0:
			_resize(1.0 if event.shift_pressed else 1.0 + way * 0.05, way * 2.0 if event.shift_pressed else 0.0)
		return false
	if event is InputEventScreenTouch:
		if event.pressed:
			_stay()
			_fingers[event.index] = event.position
			if _fingers.size() > 1: # from now on they size and turn it
				_grip = Vector2.INF
				_tap = -1
				if chosen >= 0:
					_step()
				return true
			return _take(event.position)
		_fingers.erase(event.index)
		_let_go()
		return false
	if not event is InputEventScreenDrag:
		return false
	_way += event.relative.length()
	if _fingers.size() > 1:
		if _fingers.has(event.index):
			if chosen >= 0:
				var other: Vector2 = _fingers[_fingers.keys().filter(func(i: int) -> bool: return i != event.index)[0]]
				var was: Vector2 = _fingers[event.index] - other
				var now: Vector2 = event.position - other
				if was.length() > 20.0 and now.length() > 20.0:
					_resize(now.length() / was.length(), -rad_to_deg(was.angle_to(now)))
			_fingers[event.index] = event.position
		return true
	if _fingers.has(event.index):
		_fingers[event.index] = event.position
	if _grip == Vector2.INF:
		return false
	_drag(event.position)
	return true

func _spot(at: Vector2) -> Dictionary:
	var ray: Array = g._view.ray(at)
	var spot: Dictionary = g._car.touched(ray[0], ray[1])
	return {} if spot and spot.top and spot.normal.y < 0.0 else spot # nobody puts stickers under a car

func _take(at: Vector2) -> bool:
	_way = 0.0
	_tap = -1
	_grip = Vector2.INF
	var spot := _spot(at)
	var i := Livery.under(draft(), spot.at, spot.top) if spot else -1
	if i < 0:
		return false
	if draft()[i].kind == "band" and i != chosen: # they are everywhere, you might only want to look around
		_tap = i
		return false
	_grip = spot.at - Vector2(draft()[i].x, draft()[i].y)
	_held = at
	if i != chosen:
		if tab == "ADD" or Livery.is_text(draft()[i]):
			tab = "SHAPE"
		_choose(i)
	_step()
	return true

func _drag(at: Vector2) -> void:
	var spot := _spot(at)
	if not spot: # from low down the roof is only a line: past it, the layer lands in the middle, and the camera shows it when you let go
		if not draft()[chosen].top and at.y < _held.y and change({top = true, y = 0.0}):
			_grip.y = 0.0
			_crossed = true
		return
	_held = at
	if absf(spot.normal.z) > 0.85: # on its face there is no vinyl
		return
	if spot.top != draft()[chosen].top:
		if maxf(absf(spot.normal.x), absf(spot.normal.y)) < 0.7: # right on the edge it could be either
			return
		if not change({top = spot.top, x = spot.at.x - _grip.x, y = spot.at.y}):
			return
		_grip.y = 0.0 # over the edge, it hangs on your finger by its middle
		_crossed = true
	change({x = spot.at.x - _grip.x, y = spot.at.y - _grip.y})

func _let_go() -> void:
	_same_step = false
	if _grip != Vector2.INF:
		Game.save_game()
		if _crossed:
			_look(draft()[chosen].top)
			_fill()
	elif _tap >= 0 and _way < 14.0:
		if tab == "ADD":
			tab = "SHAPE"
		_choose(_tap)
	_crossed = false
	_grip = Vector2.INF
	_tap = -1

## turn: degrees against the clock, as you see it on the screen.
func _resize(by: float, turn: float) -> void:
	var l: Dictionary = draft()[chosen]
	change({size = l.size * by, turn = l.turn + turn * (-1.0 if g._backwards and not l.top else 1.0)})
	if tab == "SIZE" and not _fingers:
		_fill()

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
	return edit

func _slider(text: String, from: float, to: float, step: float, now: float, key: String) -> void:
	var l := Label.new()
	l.text = text
	_strip.add_child(l)
	var slider := HSlider.new()
	slider.min_value = from
	slider.max_value = to
	slider.step = step
	slider.value = now
	slider.custom_minimum_size = Vector2(200, 44)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slider.drag_started.connect(_step)
	slider.value_changed.connect(func(v: float) -> void: change({key: v}))
	slider.drag_ended.connect(func(_changed: bool) -> void:
		_same_step = false
		Game.save_game())
	_strip.add_child(slider)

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
	b.custom_minimum_size = Vector2(wide, 52)
	b.clip_contents = true
	b.draw.connect(func() -> void:
		b.draw_rect(Rect2(Vector2.ZERO, b.size), BACK if l.kind else Color(l.color))
		if l.kind:
			Livery.small(b, l)
		b.draw_set_transform(Vector2.ZERO)
		b.draw_rect(Rect2(Vector2.ZERO, b.size).grow(-2.0), g.ORANGE if on else g.INK, false, 6.0 if on else 4.0))
	return b
