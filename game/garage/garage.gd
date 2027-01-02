extends Node
## The driveway: your car on the left, what you can do with it on the right.
## Drag on the car to look around. All rules live in game.gd; this only shows them.

const HOMES := {"driveway": preload("res://models/driveway.glb"), "warehouse": preload("res://models/warehouse.glb")}
const LIFT_HEIGHT := 1.5 ## high enough to stand under
const PARTS := preload("res://models/parts.glb")
const PANEL_WIDTH := Menu.WIDTH
const TABS := ["JOBS", "TUNE", "CAR", "SKILLS", "RACE"]
const PHONE_TAB := 5
const INK := Hud.INK
const PAPER := Hud.PAPER
const ORANGE := Hud.ORANGE
const RED := Hud.RED
const GREEN := Hud.GREEN
const GREY := Menu.GREY
const AT_THE_BACK := ["exhaust", "rbumper", "diffuser", "wing", "carbon_lid"] ## jobs you want to see from behind

var _view := PixelView.new()
var _car: CarView
var _others: Array[CarView] = [] ## the rest of your cars, parked behind
var _bulbs: Array[OmniLight3D] = [] ## warehouse lamps
var _piles := {} ## removed part -> what lies on the lawn
var _stands: Array[Node3D] = []
var _hoist: Node3D ## rolls in front of the car for an engine swap, with the engine on its hook
var _lift: Array[Node3D] = [] ## the two-post lift: [posts, arms]. Empty on the driveway.
var _raised := 0.0 ## how high the car is now
var _goal := 0.0
var _rise: Tween
var _look_under := false ## you put the car up yourself, to look at it
var _yaw := 38.0
var _backwards := false ## the car is parked with its boot towards you
var _height := 17.0
var _tab := 0
var _job := {} ## job opened in the list
var _option := 0
var _busy := false
var _height_shown := 0.0 ## ride height the car on screen has now
var _phone := Phone.new()
var _vinyl := Vinyl.new()
var _talk := Talk.new()
var _menu := Menu.new()
var _hint: Button ## tells you what to do next, and takes you there
var _buttons := HBoxContainer.new()
var _phone_button: Button
var _photo_button: Button
var _tween: Tween ## the job scene that is playing
var _cash_shown := -1.0

var _ui := Control.new()
var _status := Label.new()
var _tab_row := HBoxContainer.new()
var _scroll := ScrollContainer.new()
var _page := "" ## what the panel shows now
var _left_at := {} ## page -> how far down you were when you left it
var _from := "" ## the shop page that opened this job
var list := VBoxContainer.new()
var _sleep_button: Button
var _popup := PanelContainer.new()
var _popup_text := VBoxContainer.new()
var _popup_shade := ColorRect.new() ## behind a question that has to be answered
var _clock := Label.new() ## big clock while working

func _ready() -> void:
	_view.roof = Game.data.place == "warehouse"
	add_child(_view)
	_build_world()
	_build_ui()
	_phone.g = self
	add_child(_phone)
	_vinyl.g = self
	add_child(_vinyl)
	_ui.add_child(_talk)
	_ui.add_child(_menu)
	if Game.climbed: # on to the next name
		Game.climbed = false
		Game.rival = Game.next_rival()
	elif Game.foe().get("done", false): # that money is yours already
		Game.rival = Game.next_rival()
	if Game.data.choosing: # nothing to do here yet except look for a car
		_tab = PHONE_TAB
		_phone.page = "makobook"
	refresh(true)
	if Game.at_title:
		_open_menu()
		await _menu.closed
		Game.at_title = false
	if Game.data.bet: # the cars come before anything else
		return _after_bet()
	_morning()

# --- World ------------------------------------------------------------------

func _build_world() -> void:
	var inside: bool = Game.data.place == "warehouse"
	if inside:
		_height = 8.0 # from lower down you see the windows and the lamps
		_yaw = 24.0
	var kits: Array = [HOMES[Game.data.place].instantiate()]
	if inside: # the gnome and the tools move with you
		kits.append(HOMES.driveway.instantiate())
	for k in kits:
		PixelView.dress(k)
	var put := func(part: String, pos := Vector3.ZERO, turn := 0.0) -> Node3D:
		var found: Node3D
		for k in kits:
			if not found:
				found = k.find_child(part, true, false)
		var n: Node3D = found.duplicate()
		n.position = pos
		n.rotation.y = turn
		_view.world.add_child(n)
		return n
	for part in ["ground_floor", "room", "furniture", "lamps", "shafts", "outside"] if inside else ["ground", "house", "fence"]:
		put.call(part)
	put.call("gnome", Vector3(1.35, 2.09, -8.55) if inside else Vector3(2.6, 0, -4.6), 0.3)
	put.call("toolbox", Vector3(3.4, 0.0, -2.5) if inside else Vector3(2.9, 0.06, -1.6), -0.4)
	if inside:
		for part in ["lift_base", "lift_arms"]:
			_lift.append(put.call(part))
		for spot in [Vector3(-7.0, 3.6, -3.2), Vector3(0.0, 3.6, -1.4), Vector3(7.0, 3.6, -3.2), Vector3(3.5, 3.6, 6.5)]: # under the lamps
			var bulb := OmniLight3D.new()
			bulb.position = spot
			bulb.light_color = Color(1.0, 0.86, 0.62)
			bulb.omni_range = 9.0
			_view.world.add_child(bulb)
			_bulbs.append(bulb)
	if not inside:
		put.call("bins", Vector3(-5.6, 0.06, -4.4))
	for x in [-1.05, 1.05]:
		for z in [-0.62, 0.62]:
			_stands.append(put.call("stand", Vector3(x, 0.06, z)))
	for k in kits:
		k.free()
	var parts := PARTS.instantiate()
	for pile in [["seats", Vector3(-3.4, 0, -3.6), 0.4], ["spare", Vector3(-1.9, 0, -3.8), 0.0], ["carpet", Vector3(4.2, 0, -3.2), 0.9]]:
		var n: Node3D = parts.find_child("pile_" + pile[0], true, false).duplicate()
		n.position = pile[1] if not inside else {"seats": Vector3(-5.0, 0.0, -7.4), "spare": Vector3(0.55, 0.0, -6.9), "carpet": Vector3(6.2, 0.0, -5.6)}[pile[0]]
		n.rotation.y = pile[2]
		_view.world.add_child(n)
		_piles[pile[0]] = n
	_hoist = parts.find_child("hoist", true, false).duplicate()
	_hoist.hide()
	_view.world.add_child(_hoist)
	parts.free()
	var porch := OmniLight3D.new()
	porch.position = Vector3(-2.4, 3.0, -7.6) if inside else Vector3(0.5, 2.6, -4.4)
	porch.light_color = Color(1.0, 0.36, 0.42) if inside else Color(1.0, 0.72, 0.4) # neon, or the lamp at the door
	porch.omni_range = 9.0
	porch.name = "porch"
	_view.world.add_child(porch)
	_view.sun.rotation_degrees = Vector3(-52, 25, 0) if inside else Vector3(-48, 32, 0) # through the skylights, onto the car

## Race night has its own clock and its own weather.
func _sky_now() -> String:
	return Game.sky() if Game.data.hour >= Game.DAY_END else Game.data.weather[0]

func _light(h: float = Game.data.hour) -> void:
	var dusk := smoothstep(17.0, 20.0, h)
	var early := 1.0 - smoothstep(8.0, 11.0, h)
	var inside: bool = Game.data.place == "warehouse"
	var wet := Game.wet_work()
	var raining := Game.raining(_sky_now())
	for part: MeshInstance3D in _view.world.find_children("ground*", "MeshInstance3D", true, false): # dry again tomorrow
		for i in part.get_surface_override_material_count():
			part.set_surface_override_material(i, null)
	_view.mood(
		Color("b4cbdc").lerp(Color("f0cfa4"), early * 0.7).lerp(Color("4a4a72"), dusk).lerp(Color("6c7684"), 0.75 if raining else 0.0),
		Color("b8c6dc").lerp(Color("7c86b4"), dusk), lerpf(0.62, 0.7, dusk),
		Color("fff0d4").lerp(Color("ffc484"), early).lerp(Color("8fa0d8"), dusk), lerpf(1.25, 0.4, dusk) * (0.45 if raining else 1.0),
		0.018 if wet else 0.002, 0.35 if raining else lerpf(0.5, 0.06, dusk))
	var porch: OmniLight3D = _view.world.get_node("porch")
	porch.light_energy = 7.0 * dusk
	if inside: # skylights by day, lamps in the evening
		_view.env.ambient_light_energy = lerpf(0.50, 0.42, dusk)
		_view.sun.light_energy *= lerpf(2.0, 0.6, dusk)
		porch.light_energy = 2.0
		_view.world.get_node("shafts").visible = dusk < 0.6 and not raining
		for bulb in _bulbs:
			bulb.light_energy = lerpf(2.2 if raining else 1.2, 5.0, dusk)
	_view.rain(wet)
	if wet:
		_view.wet(_view.world)
	_view.hum("rain" if raining else "tubes" if inside else "night" if dusk > 0.5 else "birds")

func _process(_dt: float) -> void:
	var yaw := deg_to_rad(_yaw)
	var pitch := deg_to_rad(_height)
	var desk := _vinyl.desk != null # the vinyl editor has the whole screen, and its tools are below the car
	var far := Vinyl.NEAR + maxf(_height - 17.0, 0.0) * 0.045 if desk else 10.4 if Game.data.place == "warehouse" else 9.6
	if _car:
		_car.lift = _raised
		if _lift: # the pads touch the sills, whatever tires are on it
			_lift[1].position.y = _raised + 0.17 + _car._ride
	var target := Vector3(0, 0.75 + _raised * 0.45, 0)
	_view.camera.position = target + Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch)) * far
	_view.camera.look_at(target)
	_view.camera.h_offset = 0.0 if desk else far * tan(deg_to_rad(16.0)) * PANEL_WIDTH / 576.0 # keep the car left of the panel
	_view.camera.v_offset = -far * tan(deg_to_rad(16.0)) * Vinyl.BAR / 576.0 if desk else 0.0

## A tap skips the job scene, Escape opens the menu.
func _input(event: InputEvent) -> void:
	if _busy and event is InputEventScreenTouch and event.pressed and _tween and _tween.is_valid():
		_tween.custom_step(10.0)
	elif event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_ESCAPE and not _busy and not _talk.visible:
		if _vinyl.desk:
			_vinyl.done()
		else:
			_open_menu()

func _open_menu() -> void:
	_phone.put_away()
	_show_left(false)
	_menu.open()

func _take_photo() -> void:
	var photo := Photo.new(_view, _car)
	photo.light = _light
	photo.turn = func() -> void:
		_backwards = not _backwards
		_car.rotation.y = _facing()
		_show_hoist()
	if Game.data.place == "warehouse": # stay below the beams
		photo.high = 24.0
	_ui.hide()
	add_child(photo)
	await photo.closed
	_ui.show()
	_light()

func _show_left(on: bool) -> void:
	for c: Control in [_status, _hint, _buttons, _photo_button]:
		c.visible = on

func _unhandled_input(event: InputEvent) -> void:
	if _vinyl.desk and _vinyl.touch(event):
		return
	if event is InputEventScreenDrag and (_vinyl.desk or event.position.x < _ui.size.x - PANEL_WIDTH):
		var inside: bool = Game.data.place == "warehouse" # stay below the beams
		_yaw = clampf(_yaw - event.relative.x * 0.35, -78.0, 78.0)
		_height = clampf(_height + event.relative.y * 0.2, 2.0 if inside else 6.0, (Vinyl.HIGH if _vinyl.desk else 24.0) if inside else 48.0) # the desk is closer, so still below the beams

func _rebuild_car() -> void:
	if _car:
		_car.free()
	_car = CarView.new(Game.data.model, Game.colors(Game.data.color), 0.0, Game.data)
	_view.world.add_child(_car)
	_car.rotation.y = _facing()
	_height_shown = Game.data.tune.height / 1000.0
	var inside: bool = Game.data.place == "warehouse"
	_car.position.y = 0.0 if inside else 0.06
	_car.visible = not Game.car_away() and not Game.data.choosing
	for c in _others:
		c.free()
	_others = []
	var waiting: Array = Game.data.garage.duplicate()
	for s in Game.data.selling:
		if s.item.has("car"):
			waiting.append(s.item.car)
	for w in waiting:
		if w.working.get("ferdi", false):
			continue
		var other := CarView.new(w.model, Game.colors(w.color), 0.0, w)
		_view.world.add_child(other)
		other.position = Vector3(-5.6 - 3.0 * _others.size(), 0, -3.4) if inside else Vector3(-5.6 - 4.8 * _others.size(), 0.06, -0.5)
		other.rotation_degrees.y = 8.0 if inside else 84.0
		_others.append(other)
	for id in _piles:
		var pile: String = Game.job(id).yields.name # on the lawn until you sell it
		_piles[id].visible = Game.data.stash.any(func(i: Dictionary) -> bool: return i.name == pile)
	_set_lift(Game.job(Game.data.working.id).get("lift", false) if not Game.data.working.is_empty() else false)
	_show_hoist()

## The nose points along +X like in a race, or the other way.
func _facing() -> float:
	return -PI / 2.0 if _backwards else PI / 2.0

## The camera only sees one side of the car, there are walls on the other. So the car turns.
func _turn_car() -> void:
	_backwards = not _backwards
	_car.create_tween().tween_property(_car, "rotation:y", _facing(), 0.6).set_trans(Tween.TRANS_SINE)
	_show_hoist()

## The hoist stands at the nose while an engine is being swapped. Returns the engine that hangs on it.
func _show_hoist() -> Node3D:
	for c in _hoist.get_children():
		if c.has_meta("load"):
			c.free()
	var w: Dictionary = Game.data.working
	_hoist.visible = w.get("id", "") == "swap" and not w.ferdi
	if not _hoist.visible:
		return null
	var side := -1.0 if Game.cars[Game.data.model].get("mid", false) != _backwards else 1.0 # where the engine sits
	_hoist.position = Vector3(side * (_car._nose - 0.35), _car.position.y, 0.0)
	_hoist.rotation.y = 0.0 if side > 0.0 else PI
	var parts := PARTS.instantiate()
	var engine: Node3D = parts.find_child(w.option.photo, true, false).duplicate()
	parts.free()
	engine.set_meta("load", true)
	engine.position = Vector3(-0.05, 1.15, 0)
	engine.rotation.y = PI # its front looks the same way as the car
	_hoist.add_child(engine)
	return engine

## Puts the car up: on the lift if you have one, otherwise on four stands.
func _set_lift(up: bool) -> void:
	var lift := Game.has_lift()
	var goal := 0.0
	if not Game.car_away() and (up or (_look_under and lift)):
		goal = LIFT_HEIGHT if lift else 0.34
	for s in _stands:
		s.visible = goal > 0.0 and not lift
	for part in _lift:
		part.visible = lift
	if goal == _goal:
		return
	var down := goal < _goal
	_goal = goal
	if _rise:
		_rise.kill()
	if not lift or not is_node_ready():
		_raised = goal
		return
	_rise = create_tween()
	_rise.tween_property(self, "_raised", goal, 1.2).set_trans(Tween.TRANS_SINE)
	# The catch falls in when the car stops: 1.2 s into the one recording, 0.7 s into the other
	_rise.parallel().tween_callback(Game.play.bind("lift_down" if down else "lift")).set_delay(0.5 if down else 0.0)
# --- Interface --------------------------------------------------------------

func box(color: Color, border := 0, border_color := INK) -> StyleBoxFlat:
	return Menu.box(color, border, border_color)

func _build_ui() -> void:
	_ui.theme = Menu.look()
	_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_ui)
	_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", box(Color(0.08, 0.08, 0.12, 0.94), 0))
	panel.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
	panel.offset_left = -PANEL_WIDTH
	_ui.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	panel.add_child(column)
	_tab_row.add_theme_constant_override("separation", 6)
	column.add_child(_tab_row)
	for i in TABS.size():
		var b := make_button(tr(TABS[i]), open_tab.bind(i))
		b.toggle_mode = true
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_tab_row.add_child(b)
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.scroll_deadzone = 12 # a finger always wobbles a little, that is still a tap
	column.add_child(_scroll)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 8)
	_scroll.add_child(list)

	_status.position = Vector2(22, 10)
	_status.add_theme_stylebox_override("normal", box(Color(0.08, 0.08, 0.12, 0.85), 3))
	_status.add_theme_font_size_override("font_size", 30)
	_ui.add_child(_status)
	_hint = make_button("", _follow_hint)
	_hint.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hint.custom_minimum_size.x = 640
	_hint.position = Vector2(22, 62)
	for state in ["font_color", "font_hover_color"]:
		_hint.add_theme_color_override(state, ORANGE)
	_hint.add_theme_stylebox_override("normal", box(Color(0.08, 0.08, 0.12, 0.85), 3))
	_ui.add_child(_hint)
	_buttons.add_theme_constant_override("separation", 12)
	_buttons.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	_buttons.position += Vector2(22, -22)
	_buttons.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_ui.add_child(_buttons)
	_sleep_button = make_button(tr("GO TO SLEEP"), _sleep)
	_phone_button = make_button(tr("PHONE"), func() -> void:
		_phone.page = "home"
		open_tab(PHONE_TAB))
	for b: Button in [_sleep_button, _phone_button, make_button(tr("TURN CAR"), _turn_car), make_button(tr("MENU"), _open_menu)]:
		_buttons.add_child(b)
	_photo_button = make_button("", _take_photo)
	_photo_button.draw.connect(func() -> void: # a camera
		var ink := PAPER if not _photo_button.disabled else GREY
		_photo_button.draw_rect(Rect2(14, 18, 36, 24), ink)
		_photo_button.draw_rect(Rect2(24, 12, 14, 6), ink)
		_photo_button.draw_circle(Vector2(32, 30), 8.0, INK)
		_photo_button.draw_circle(Vector2(32, 30), 4.0, ink))
	_photo_button.custom_minimum_size.x = 64
	_photo_button.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	_photo_button.position += Vector2(22, -22 - 52 - 12)
	_photo_button.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_ui.add_child(_photo_button)
	_menu.closed.connect(_show_left.bind(true))
	_clock.add_theme_font_size_override("font_size", 60)
	_clock.add_theme_constant_override("outline_size", 14)
	_clock.add_theme_color_override("font_outline_color", INK)
	_clock.position = Vector2(230, 90)
	_clock.hide()
	_ui.add_child(_clock)

	_popup_shade.color = Color(0.03, 0.03, 0.06, 0.55)
	_popup_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_popup_shade.hide()
	_ui.add_child(_popup_shade)
	_popup.add_theme_stylebox_override("panel", box(PAPER, 6))
	_popup.hide()
	_popup_text.add_theme_constant_override("separation", 10)
	_popup_text.custom_minimum_size.x = 520
	_popup.add_child(_popup_text)
	_ui.add_child(_popup)

func make_button(text: String, action: Callable, enabled := true) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size.y = 52
	b.disabled = not enabled
	b.autowrap_mode = TextServer.AUTOWRAP_OFF
	b.pressed.connect(action)
	return b

func add_text(text: String, size := 20, color := PAPER) -> Label:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	list.add_child(l)
	return l

func add_button(text: String, action: Callable, enabled := true) -> Button:
	var b := make_button(text, action, enabled)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	list.add_child(b)
	return b

func add_bar(text: String, share: float, color: Color, right := "") -> void:
	var row := HBoxContainer.new()
	var name_label := Label.new()
	name_label.text = text
	name_label.custom_minimum_size.x = 170
	row.add_child(name_label)
	var bar := ProgressBar.new()
	bar.value = share * 100.0
	bar.show_percentage = false
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.custom_minimum_size.y = 18
	bar.add_theme_stylebox_override("background", box(Color("2a2b35")))
	bar.add_theme_stylebox_override("fill", box(color))
	row.add_child(bar)
	var value := Label.new()
	value.text = right + " " # room for the scroll bar
	value.custom_minimum_size.x = 120
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(value)
	list.add_child(row)

## choices: [[text on the button, what it does], ...]. Without them there is an OK button, and nothing waits for it.
func say(title: String, lines: Array, color := INK, choices := []) -> void:
	for c in _popup_text.get_children(): # one of them may be the button that was just pressed
		_popup_text.remove_child(c)
		c.queue_free()
	for i in lines.size() + 1:
		var l := Label.new()
		l.text = title if i == 0 else lines[i - 1]
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 520 # wrapped text needs a width to know its height
		l.add_theme_font_size_override("font_size", 30 if i == 0 else 20)
		l.add_theme_color_override("font_color", color if i == 0 else INK)
		_popup_text.add_child(l)
	for c in choices if choices else [[tr("OK"), func() -> void: pass]]:
		_popup_text.add_child(make_button(c[0], func() -> void:
			_popup.hide()
			_popup_shade.hide()
			c[1].call()))
	_popup_shade.visible = not choices.is_empty()
	_popup_shade.move_to_front()
	_popup.move_to_front()
	_popup.show()
	_popup.reset_size()
	_popup.position = (_ui.size - _popup.size) / 2.0

# --- Pages ------------------------------------------------------------------

## A name for what the panel shows, so every list can remember its place.
func _page_name() -> String:
	if _tab == PHONE_TAB:
		return "phone " + _phone.page
	return "%d %s" % [_tab, "" if _tab != 0 else "working" if not Game.data.working.is_empty() else _job.get("id", "")]

## Back where you were on a list. One job, ad, part or container always starts at the top.
func _turn_page(was_at: int) -> void:
	var now := _page_name()
	if now == _page:
		return
	_left_at[_page] = was_at
	_page = now
	var to: int = 0 if (_tab == 0 and not _job.is_empty()) or now in ["phone ad", "phone item", "phone lot"] else _left_at.get(now, 0)
	var bar := _scroll.get_v_scroll_bar()
	bar.max_value = maxf(bar.max_value, to + _scroll.size.y) # the new list has no height yet
	_scroll.scroll_vertical = to
	for i in 2: # long texts only know their height a moment later
		await get_tree().process_frame
		if not is_inside_tree() or _page != now:
			return
		_scroll.scroll_vertical = to

func refresh(car := false) -> void:
	_phone.put_away()
	var was_at := _scroll.scroll_vertical
	if car:
		_rebuild_car()
		_hint.text = Game.hint() + "  ▶"
		_hint.reset_size()
	_light()
	var d: Dictionary = Game.data
	_status.text = tr("Day %d   %s   €%d%s") % [d.day, Game.night_time() if d.hour >= Game.DAY_END else Game.clock_text(), d.cash, "" if _sky_now() == "dry" else "   " + Game.district.weather[_sky_now()].name]
	for b: Button in _buttons.get_children() + [_hint]:
		b.disabled = _busy
	_sleep_button.disabled = _busy or d.choosing
	_photo_button.disabled = _busy or d.choosing or Game.car_away()
	if _cash_shown >= 0.0 and _cash_shown != d.cash:
		Game.play("cash")
	_cash_shown = d.cash
	for i in TABS.size():
		(_tab_row.get_child(i) as Button).set_pressed_no_signal(i == _tab)
		(_tab_row.get_child(i) as Button).disabled = _busy or d.choosing
	for c in list.get_children():
		list.remove_child(c)
		c.queue_free()
	_vinyl.open = false
	[_page_jobs, _page_tune, _page_car, _page_skills, _page_race, _phone.build][_tab].call()
	for b: Button in list.find_children("*", "Button", true, false):
		b.mouse_filter = Control.MOUSE_FILTER_PASS # or a swipe that starts on a button goes nowhere
	if _vinyl.worn and not _vinyl.open: # back to what is really on it
		_vinyl.worn = false
		_rebuild_car()
	_turn_page(was_at)
	var fresh: bool = d.ads_day < d.day
	var tip := Game.market.tip()
	_phone_button.text = tr("PHONE: FERDI'S TIP") if tip else tr("PHONE: NEW ADS") if fresh else tr("PHONE")
	_phone_button.add_theme_color_override("font_color", GREEN if tip else ORANGE if fresh else PAPER)

## Goes to the place the hint talks about.
func _follow_hint() -> void:
	match Game.hint_to:
		"jobs": open_tab(0)
		"tune": open_tab(1)
		"car": open_tab(2)
		"race", "money": open_tab(4)
		"makobook": _phone.go("makobook", "ALL" if Game.data.choosing else "CARS")
		"sleep": _sleep()
		"ad":
			_phone.ad = Game.hint_ad
			_phone.go("ad")
		_:
			_tab = 0
			_open_job(Game.job(Game.hint_to))

func open_tab(i: int) -> void:
	if i == _tab and _job.is_empty(): # the page you are on: back to the top
		_scroll.scroll_vertical = 0
	_tab = i
	_job = {}
	refresh()

func to_bottom() -> void:
	await get_tree().process_frame # the new messages need a size first
	await get_tree().process_frame
	_scroll.scroll_vertical = int(_scroll.get_v_scroll_bar().max_value)

## The first car has just been paid for: it stands on the driveway, and the story can begin.
func welcome(ad: Dictionary) -> void:
	_phone.page = "home"
	open_tab(0)
	refresh(true)
	var lines := Game.story()
	if lines:
		lines = lines.duplicate()
		lines.insert(1, ["ferdi", ad.remark])
	await _talk.play(lines)

## Opens the job that fits this part, with the part already picked. Works for parts you own and new ones.
func open_job_for(item: Dictionary) -> void:
	var shop: String = _phone.page if _tab == PHONE_TAB else ""
	_tab = 0
	_open_job(Game.job(item.job))
	_from = shop
	var all := Game.options(_job)
	for i in all.size():
		if all[i].get("uid", -1) == item.get("uid", -2) or (item.has("make") and all[i].get("make", {}) == item.make):
			_option = i
	refresh()

## Can this part go on the car now? In words, and in a color: green now, orange not yet, red never.
func fit_text(item: Dictionary) -> Array:
	var never := Game.misfit(item)
	if never:
		return [never, RED.lightened(0.25)]
	var why := Game.blocked(Game.job(item.job))
	return [tr("Fits. ") + why, ORANGE] if why else [tr("Fits, %s of work") % _hours(Game.my_hours(Game.job(item.job), item)), GREEN]

## What people have to say, and what happened overnight. When Ferdi has found something, he comes first.
func _morning() -> void:
	await _talk.play(Game.story()) # also the first morning in a new district
	var tip: Dictionary = Game.market.tip()
	var words := Game.tell("tip %d" % tip.id, Game.info.rivals[Game.next_rival()].get("tip_words", [])) if tip else []
	await _talk.play(words.map(func(w: Array) -> Array: return [w[0], w[1].format({who = tip.who, what = tip.item.name})]))
	if Game.data.news or words:
		say(tr("Day %d") % Game.data.day, Game.data.news.slice(0, 6), INK, [[tr("SHOW ME THE CAR"), _show_tip], [tr("LATER"), func() -> void: pass]] if words else [])
		Game.data.news = []

func _show_tip() -> void:
	_phone.ad = Game.market.tip()
	_phone.go("ad")

func _open_job(j: Dictionary) -> void:
	_job = j
	if j.get("id", "") in AT_THE_BACK and (_yaw > 0.0) != _backwards: # unless you are looking at the back already
		_turn_car()
	_from = ""
	_option = 0
	refresh()

func _hours(h: float) -> String:
	return ("%d h" if h == floorf(h) else "%.1f h") % h

func _page_jobs() -> void:
	var w: Dictionary = Game.data.working
	if not w.is_empty():
		var current: Dictionary = Game.job(w.id)
		add_text(current.name, 30, ORANGE)
		if w.ferdi:
			add_text(tr("Ferdi has the car. Ready on day %d at 08:00.") % w.ready_day)
			add_text(tr("You can still learn at his place, earn some money or go to sleep."), 20, GREY)
		else:
			add_text(tr("%s to go. The car is in pieces until it's done.") % _hours(w.left))
			add_button(tr("KEEP WORKING"), _work, not _busy and Game.hours_left() > 0.0)
			if Game.hours_left() <= 0.0:
				add_text(tr("It's dark. Go on tomorrow."), 20, GREY)
		return
	if not _job.is_empty():
		return _page_job()
	var here := {} # job -> parts of yours that fit this car, without what came off it
	for i in Game.data.stash:
		if i.has("job") and i.get("product", 0) != -1 and Game.misfit(i) == "":
			here[i.job] = here.get(i.job, 0) + 1
	var coming := {}
	for o in Game.data.orders:
		coming[o.item.job] = coming.get(o.item.job, 0) + 1
	if here or coming:
		var sum := func(all: Dictionary) -> int: return all.values().reduce(func(a: int, b: int) -> int: return a + b, 0)
		add_button(tr("YOUR PARTS:  %d to fit,  %d on the way  ▶") % [sum.call(here), sum.call(coming)], _phone.go.bind("parts")).add_theme_color_override("font_color", GREEN if here else PAPER)
	var group := ""
	for j in Game.info.jobs:
		if not Game.unlocked(j):
			continue
		if j.group != group:
			group = j.group
			add_text(group.to_upper(), 20, ORANGE)
		var short := Game.missing_levels(j)
		var mark := "✓  " if Game.is_done(j) else ""
		var need := "%s %d" % [Game.info.skills[j.skill], j.level]
		var b := add_button("%s%s" % [mark, j.name], _open_job.bind(j), not Game.is_done(j))
		var side := Label.new()
		side.text = need if short else _hours(Game.hours_at(j, Game.level(j.skill)))
		if here.has(j.id) or coming.has(j.id):
			side.text = (tr("PART HERE   ") if here.has(j.id) else tr("COMING TOMORROW   ")) + side.text
		side.add_theme_color_override("font_color", GREEN if here.has(j.id) and not short else RED.lightened(0.25) if short > Game.VIDEO_REACH[j.get("video", "none")] else ORANGE if short else GREY)
		side.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		side.offset_right = -14
		side.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		side.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		b.add_child(side)

func _page_job() -> void:
	var j := _job
	if _from:
		_phone._button_row([make_button(tr("◀  BACK TO YOUR PHONE"), _phone.go.bind(_from)), make_button(tr("ALL JOBS"), _open_job.bind({}))])
	else:
		add_button(tr("◀  ALL JOBS"), _open_job.bind({}))
	add_text(j.name, 30, ORANGE)
	add_text(j.text, 20, GREY)
	if j.kind == "livery":
		_vinyl.build()
		if Game.data.livery.on:
			add_button(tr("PEEL THE OLD ONE OFF"), func() -> void:
				say(tr("Peel it off?"), [tr("All of it comes off and can't be used again.")], INK, [[tr("PEEL IT OFF"), func() -> void:
					Game.peel_off()
					refresh(true)], [tr("LEAVE IT"), func() -> void: pass]]))
	var have := Game.level(j.skill)
	var options := Game.options(j)
	_option = clampi(_option, 0, maxi(options.size() - 1, 0))
	var picked: Dictionary = options[_option] if options else {}
	var hours := Game.my_hours(j, picked)
	add_text(tr("%s %d (you are %d)   •   %s of work") % [Game.info.skills[j.skill], j.level, have, _hours(hours)])
	if Game.wet_work():
		add_text(tr("It's raining: takes half as long again, and looks worse."), 20, RED.lightened(0.25))
	if j.has("slot") and Game.has(j.slot) and Game.info.slots.has(j.slot):
		add_text(tr("Now: %s, %d%%") % [Game.data.parts[j.slot].name, Game.data.parts[j.slot].condition], 20, GREY)

	if options.is_empty() and j.id == "swap":
		add_text(tr("You already have the strongest engine anybody has ever fitted in a %s.") % Game.variants[Game.data.model].short, 20, GREEN)
		return
	if options.is_empty(): # tires and wheels come from their own shop page
		add_text(tr("You have none lying around."), 20)
		add_button(tr("NEW AT TUNERSHOP"), _phone.go.bind(j.shop))
		add_button(tr("LOOK FOR A USED SET"), _phone.go.bind("makobook", Phone.shelf_of({job = j.id})))
		return
	if options.size() > 1:
		for i in options.size():
			var o: Dictionary = options[i]
			var text: String = "€%d   %s" % [o.get("price", 0), o.name]
			if o.has("uid"):
				text = tr("Yours:  %s, %s") % [o.name, _phone._state_of(o)]
			elif o.get("order", false):
				text = tr("New:  %s, €%d") % [o.name, o.price]
			var b := add_button(text, func() -> void:
				_option = i
				refresh())
			b.toggle_mode = true
			b.set_pressed_no_signal(i == _option)
	var option: Dictionary = options[_option]
	var price := int(option.get("price", 0))
	var extra := Game.extra_cost(option)
	if j.id == "swap":
		_describe_engine(option, extra)
	elif j.id == "turbo":
		var kit: Dictionary = j.products[int(option.get("product", option.get("make", {}).get("product", 0)))].effects
		add_text(tr("Up to %.1f bar. %s") % [kit.boost, tr("Wakes up early.") if kit.wakes < 0.35 else tr("Nothing happens at low revs. Then everything does.")], 20, GREEN)
	elif j.id == "nitrous":
		var kit: Dictionary = j.products[int(option.get("product", option.get("make", {}).get("product", 0)))].effects
		add_text(tr("Up to %d hp for %d seconds. You hold the button, so you choose which seconds. A refill is €%d.") % [kit.nitro, kit.seconds, Game.REFILL], 20, GREEN)
	var to_order: bool = option.get("order", false)
	if j.kind == "part" and options.size() == 1:
		add_text((tr("New: %s, €%d") % [option.name, price]) if to_order else tr("Yours: %s") % option.name)

	var why := Game.misfit(option) if option.has("uid") else ""
	if j.has("shop"):
		add_button(tr("NEW AT TUNERSHOP"), _phone.go.bind(j.shop))
	if not why:
		why = Game.blocked(j)
	if not (j.get("simple", false) or j.kind in ["remove", "practice"]):
		var fit := Game.expected_fit(j)
		add_text(tr("Your work would look: %s%s") % [tr(Game.fit_word(fit)), tr(", %d%% chance to damage it") % (Game.damage_chance(j) * 100.0) if Game.damage_chance(j) > 0.0 else ""], 20, RED.lightened(0.2) if fit < 35.0 else GREEN)
	if j.get("lift", false) and Game.has_lift():
		add_text(tr("On the lift: a third faster."), 20, GREEN)
	if Game.missing_tool(j):
		var tool: Dictionary = Game.info.tools[j.tool]
		if tool.has("rent"):
			add_button(tr("RENT %s   €%d a day") % [tool.name.to_upper(), tool.rent], func() -> void:
				Game.rent_tool(j.tool)
				refresh(), Game.data.cash >= tool.rent)
		add_button(tr("BUY %s   €%d") % [tool.name.to_upper(), tool.price], func() -> void:
			Game.buy_tool(j.tool)
			refresh(), Game.data.cash >= tool.price)
	if j.kind != "remove" and not j.id in Game.data.studied and j.get("video", "yes") != "none":
		add_button(tr("WATCH A VIDEO   1 h"), func() -> void:
			Game.study(j)
			refresh(), Game.hours_left() >= 1.0)
	var mine := tr("DO IT YOURSELF   %s") % _hours(hours)
	if price + extra:
		mine += "   €%d" % (price + extra)
	if to_order:
		var coming: bool = Game.data.orders.any(func(o: Dictionary) -> bool: return o.item.name == option.name)
		add_button(tr("ON ITS WAY, HERE TOMORROW") if coming else "%s   €%d" % [tr("ORDER IT REBUILT") if j.id == "swap" else tr("ORDER AT TUNERSHOP"), price], func() -> void:
			Game.market.order(option.make)
			refresh(), not coming and Game.data.cash >= price)
		if not j.get("fresh", false):
			add_button(tr("LOOK FOR A USED ONE"), _phone.go.bind("makobook", Phone.shelf_of({job = j.id})))
	else:
		add_button(mine, _start.bind(j, option, false), why == "" and Game.data.cash >= price + extra and not _busy)
	if why:
		add_text(why, 20, RED.lightened(0.25))
	elif Game.data.cash < price + extra:
		add_text(tr("Not enough money"), 20, RED.lightened(0.25))
	if j.kind != "practice":
		var total := price + extra + Game.labour(j, option)
		add_button("%s   €%d" % [tr("FERDI ORDERS AND FITS IT") if to_order else tr("LET FERDI DO IT"), total], _start.bind(j, option, true), Game.data.cash >= total and not _busy and not Game.is_done(j) and (not j.has("requires") or Game.has(j.requires)) and not (option.has("uid") and Game.misfit(option)))

## What this engine would do for the car, before you pay for it.
func _describe_engine(option: Dictionary, extra: int) -> void:
	var id: String = option.get("engine", option.get("make", {}).get("engine", ""))
	var now := Game.spec()
	var fitted: Dictionary = Game.data.parts.engine
	Game.data.parts.engine = {engine = id, condition = option.get("condition", 100.0), fit = 75.0, fault = ""}
	var after := Game.spec()
	var weak: Array = ["shafts"].filter(func(slot: String) -> bool: return Game.overload(slot, Game.peak_torque(after)) > 0.0)
	Game.data.parts.engine = fitted
	if id:
		add_text(Game.engines[id].text, 20, GREY)
	add_text(tr("%d hp, now %d.   %d Nm, now %d.   %+d kg") % [Game.power(after), Game.power(now), Game.peak_torque(after), Game.peak_torque(now), after.mass - now.mass], 20, GREEN if Game.power(after) > Game.power(now) else ORANGE)
	if extra:
		add_text(tr("Doesn't bolt straight in: a kit of mounts and wires is €%d extra, and it takes half as long again.") % extra, 20, ORANGE)
	if weak:
		add_text(tr("Too much torque for your driveshafts. Get forged ones, or they won't last."), 20, RED.lightened(0.25))

func _page_tune() -> void:
	if Game.car_away():
		add_text(tr("The car is at Ferdi's."), 20, GREY)
		return
	var result := add_text("", 20, GREEN)
	var show_time := func() -> void:
		result.text = tr("A flawless 1/8 mile: %.2f s") % Game.flawless(Game.spec()).finish
		if Game.rival < 0 or Game.rival >= Game.districts[1].from:
			result.text += tr("\nTonight against %s, %s mile on %s: %.2f s") % [Game.foe().name, Game.mile(), Game.low(Game.road().name), Game.run_time(true, Game.rival, true)]
	show_time.call()
	if Game.sky() != "dry":
		add_text(tr("Tonight: %s. Softer tires help.") % Game.low(Game.district.weather[Game.sky()].text), 20, ORANGE)
	var risk := add_text("", 20)
	var show_risk := func() -> void:
		var r := Game.risk()
		risk.text = tr("Risk: %s, weakest: %s") % [Game.low(tr(r.word)), Game.low(Game.info.slots[r.weakest])]
		risk.add_theme_color_override("font_color", {Safe = GREEN, Spicy = ORANGE, Stupid = RED.lightened(0.2)}[r.word])
	show_risk.call()
	for s in Game.info.sliders:
		if s.id in ["boost", "shot"] and not Game.unlocked(Game.job(s.needs)):
			continue
		var open: bool = not s.has("needs") or Game.has(s.needs)
		var digits := 0 if s.step >= 1.0 else 1
		var title := add_text("", 20, PAPER if open else GREY)
		if not open:
			var need: Dictionary = {}
			for j in Game.info.jobs:
				if j.get("slot", "") == s.needs:
					need = j
			title.text = tr("%s: needs %s") % [s.name, need.name]
			continue
		var label := func(v: float) -> void:
			title.text = "%s: %s %s" % [s.name, String.num(v, digits).pad_decimals(digits), tr(s.unit) if s.unit else ""]
		label.call(Game.data.tune.get_or_add(s.id, s.stock))
		var slider := HSlider.new()
		slider.min_value = s.min
		slider.max_value = Game.data.parts.turbo.effects.boost if s.id == "boost" else Game.data.parts.nitrous.effects.nitro if s.id == "shot" else s.max
		slider.step = s.step
		slider.value = Game.data.tune[s.id]
		slider.custom_minimum_size.y = 44
		slider.value_changed.connect(func(v: float) -> void:
			Game.data.tune[s.id] = v
			label.call(v)
			show_risk.call()
			if s.id == "height":
				_car._ride += v / 1000.0 - _height_shown
				_height_shown = v / 1000.0)
		slider.drag_ended.connect(func(_changed: bool) -> void:
			show_time.call()
			Game.save_game())
		list.add_child(slider)
		add_text(s.text, 20, GREY)
	if Game.race_box():
		add_text(tr("RACE GEARBOX"), 20, ORANGE)
		var stock := Game.stock_gears()
		for i in stock.size():
			var key := "gear%d" % (i + 1)
			var title := add_text("", 20)
			var label := func(v: float) -> void:
				title.text = tr("Gear %d: %.2f") % [i + 1, v]
			label.call(Game.data.tune.get(key, stock[i]))
			var slider := HSlider.new()
			slider.min_value = snappedf(stock[i] * 0.75, 0.01)
			slider.max_value = snappedf(stock[i] * 1.25, 0.01)
			slider.step = 0.01
			slider.value = Game.data.tune.get(key, stock[i])
			slider.custom_minimum_size.y = 44
			slider.value_changed.connect(func(v: float) -> void:
				Game.data.tune[key] = v
				label.call(v))
			slider.drag_ended.connect(func(_changed: bool) -> void:
				show_time.call()
				Game.save_game())
			list.add_child(slider)
		add_text(tr("Shorter gears pull harder, taller ones reach further. Shifts take half the time."), 20, GREY)
	add_button(tr("AUTO-TUNE"), func() -> void:
		Game.auto_tune()
		refresh(true))

func _page_car() -> void:
	var s := Game.spec()
	add_text(Game.car_name(), 30, ORANGE)
	add_text(Game.car_line(), 20, GREY)
	add_text(tr("%d hp   •   %d kg with you in it%s") % [Game.power(s), s.mass, tr("   •   best %.2f s") % Game.data.best if Game.data.best else ""])
	add_text(tr("%s on %d inch %s") % [Game.data.parts.tires.name, Game.rim_inch(), tr("wheels") if not Game.has("wheels") else Game.low(Game.rim(Game.data.parts.wheels.style).name)], 20, GREY)
	var looks := Game.style()
	add_text(tr("Style %d: %s") % [looks, tr("nobody looks up") if looks < 10 else tr("a few heads turn") if looks < 30 else tr("people take pictures") if looks < 60 else tr("the whole block comes out")], 20, ORANGE if looks >= 30 else PAPER)
	var r := Game.risk()
	add_text(tr("Risk tonight: %s") % Game.low(tr(r.word)), 20, {Safe = GREEN, Spicy = ORANGE, Stupid = RED.lightened(0.2)}[r.word])
	if r.mystery:
		add_text(tr("Unknown history: %s") % Game.low(", ".join(r.mystery)), 20, ORANGE)
	if Game.has_lift() and Game.data.working.is_empty():
		add_button(tr("LOWER THE CAR") if _look_under else tr("RAISE THE CAR"), func() -> void:
			_look_under = not _look_under
			_set_lift(false)
			refresh(), not _busy)
	if Game.data.parts.engine.get("engine", "") != Game.engine_id(Game.data.model, Game.data.variant):
		add_text(tr("Engine: %s") % Game.data.parts.engine.name, 20, ORANGE)
	if Game.has("nitrous"):
		add_bar(tr("Nitrous"), Game.data.parts.nitrous.get("gas", 1.0), Hud.BLUE, tr("%d%% full") % roundi(Game.data.parts.nitrous.get("gas", 1.0) * 100.0))
	for slot in Game.info.slots.keys() + (["turbo"] if Game.has("turbo") else []):
		var c: float = Game.data.parts[slot].condition
		add_bar(Game.info.slots.get(slot, tr("Turbo")), c / 100.0, GREEN if c >= 60.0 else ORANGE if c >= 30.0 else RED, (tr("about %d%%") % snappedi(int(c), 10)) if Game.data.parts[slot].get("unknown", false) else "%d%%" % roundi(c))
	var broken := false
	for slot in Game.info.slots:
		broken = broken or (slot != "oil" and Game.data.parts[slot].condition <= 0.0)
	if broken:
		add_button(tr("FERDI PATCHES IT UP FOR FREE"), func() -> void:
			Game.ferdi_patch()
			refresh(true)
			say(tr("It runs. Sort of."), [tr("Ferdi used wire, tape and a word I can't repeat."), tr("It will hold for a race or two.")]))
	var extras := []
	for slot in Game.data.parts:
		if not Game.info.slots.has(slot):
			extras.append(tr("%s (%s fit)") % [Game.data.parts[slot].name, Game.low(tr(Game.fit_word(Game.data.parts[slot].fit)))])
	add_text(tr("Fitted: ") + (", ".join(extras) if extras else tr("nothing yet")), 20, GREY)
	for i in Game.data.garage.size():
		var other: Dictionary = Game.data.garage[i]
		var its_name := Game.car_name(other)
		add_text(its_name, 20, ORANGE)
		if not other.working.is_empty():
			add_text(tr("At Ferdi's until day %d") % other.working.ready_day if other.working.ferdi else tr("In pieces: %s") % Game.low(Game.job(other.working.id).name), 20, GREY)
		add_button(tr("SWITCH TO THIS CAR"), func() -> void:
			Game.switch_car(i)
			Game.save_game()
			_job = {}
			refresh(true), not _busy)
		if other.get("fathers", false) and other.working.is_empty():
			add_button(tr("GIVE IT BACK TO DOMINIK"), _give_back.bind(i), not _busy)
		if other.working.is_empty():
			var item := Game.market.car_item(other)
			_phone._button_row(Market.ASKS.keys().map(func(how: String) -> Button:
				return make_button("%s €%d" % [tr(how).to_upper(), Market.round_price(Game.market.value(item) * Market.ASKS[how])], func() -> void:
					Game.market.sell_car(i, how)
					refresh(true)
					say(tr("On makobook"), [tr("The %s is for sale. Now we wait for \"Is this still available?\"") % its_name]))))
	if Game.data.fathers and not Game.data.garage.is_empty() and Game.data.working.is_empty():
		add_button(tr("GIVE THIS CAR BACK TO DOMINIK"), _give_back.bind(-1), not _busy)
	_vinyl.plates()
	if Game.data.garage.is_empty():
		add_text(tr("One car. There is room for %d.") % Game.car_limit(), 20, GREY)

func _give_back(i: int) -> void:
	Game.give_back(i)
	refresh(true)
	await _talk.play(Game.district.scenes.dominik_late)

func _page_skills() -> void:
	for skill in Game.info.trainable:
		var lvl := Game.level(skill)
		add_text(tr("%s   level %d") % [Game.info.skills[skill], lvl], 20, ORANGE)
		add_bar(tr("To next level"), Game.data.skills[skill].xp / Game.xp_needed(skill), GREEN, "%d / %d" % [Game.data.skills[skill].xp, Game.xp_needed(skill)])
		add_button(tr("LEARN AT FERDI'S   6 h"), func() -> void:
			var gained := Game.shift_at_ferdis(skill)
			refresh()
			if gained:
				Game.play("level")
				say(tr("Level up!"), [tr("%s is now level %d.") % [Game.info.skills[skill], Game.level(skill)]], Hud.GOOD),
			Game.hours_left() >= 6.0 and not _busy)
	add_text(tr("Ferdi doesn't pay. \"You want money? Then race, or look at your phone. Here you learn something.\""), 20, PAPER)
	add_text(tr("Every level makes you faster and tidier. Jobs on your own car count too, once a day each. Videos double what you learn."), 20, GREY)

func _page_race() -> void:
	var d: Dictionary = Game.data
	var names: Dictionary = Game.district.weather
	var zone: bool = Game.unlocked(Game.districts[1])
	var foe := Game.foe()
	var climbing: bool = Game.rival == int(d.progress)
	add_text(tr("THE BOARD   %s") % Game.district_of(Game.rival).name, 30, ORANGE)
	var place := tr("You are number %d") % Game.my_rank() if Game.my_rank() else tr("You are not on it yet")
	if zone: # out here the sky changes its mind
		add_text(tr("%s   •   Tomorrow: %s") % [place, Game.low(names[d.weather[1]].name)], 20, GREY)
		add_text("%s   %s." % [Game.night_time(), Game.forecast()], 20, PAPER if Game.wetness() < 0.1 else ORANGE)
	else:
		add_text(tr("%s   •   Tonight: %s   •   Tomorrow: %s") % [place, Game.low(names[d.weather[0]].name), Game.low(names[d.weather[1]].name)], 20, GREY)
	var why := Game.can_race()
	var r := Game.risk()
	if why:
		add_text(why + ".", 20, RED.lightened(0.2))
	else:
		add_text(tr("You drive the %s. Risk: %s, weakest: %s") % [Game.car_name(), Game.low(tr(r.word)), Game.low(Game.info.slots[r.weakest])], 20, {Safe = GREEN, Spicy = ORANGE, Stupid = RED.lightened(0.2)}[r.word])
	if Game.rep_counts():
		add_text(tr("Around here you are %s.   Reputation %d") % [Game.rep_word(), d.rep], 20, GREEN if d.rep >= Game.SOLID else PAPER if d.rep >= Game.TRUST else RED.lightened(0.2))
	if Game.refill_price() > 0:
		add_button(tr("FILL UP THE NITROUS   €%d") % Game.refill_price(), func() -> void:
			Game.refill()
			refresh(), not why and d.cash >= Game.refill_price() and not _busy)
	if foe.has("like"):
		add_text(tr("%s About as quick as %s. All or nothing.") % [foe.line, foe.like], 20, GREY)
	if Game.road().has("text"):
		add_text("%s. %s" % [Game.road().name, Game.road().text], 20, GREY)
	if not foe.get("only_cars", false):
		add_button(tr("RACE %s   %s mile   %s%s") % [foe.name.to_upper(), Game.mile(), _prize_text(Game.rival), tr("   (skips to 20:00)") if Game.hours_left() > 0.0 else ""], _go_racing, not why and not _busy)
	if Game.rival >= 0 and Game.district_of(Game.rival).get("for_cars", false):
		var no := Game.no_bet()
		add_button(tr("RACE %s FOR CARS   %s mile") % [foe.name.to_upper(), Game.mile()], _offer_keys, not why and not no and not _busy)
		if no:
			add_text(no + ".", 20, GREY)
	if zone and d.minute < Game.NIGHT:
		add_button(tr("WAIT 20 MINUTES%s") % (tr("   (skips to 20:20)") if Game.hours_left() > 0.0 else ""), func() -> void:
			Game.wait()
			refresh(true), not _busy)
	if climbing:
		_board_row(Game.rival, tr("YOUR NEXT RIVAL"))
	elif Game.next_rival() == int(d.progress): # somebody else is picked, but the climb stays in sight
		_board_row(Game.next_rival(), tr("YOUR NEXT RIVAL"))
	add_text(tr("RACES FOR MONEY, ONLY TONIGHT"), 20, ORANGE)
	for k in Game.meet().size():
		_stranger_row(k)
	var above := range(Game.next_rival() + 1, Game.info.rivals.size())
	for i in above:
		var first: bool = i == above[0] or Game.districts.any(func(z: Dictionary) -> bool: return z.from == i)
		_board_row(i, "" if not first else tr("STILL TO COME") if Game.district_of(i) == Game.district_of(Game.next_rival()) else tr("%s, AFTER %s") % [Game.district_of(i).name.to_upper(), Game.info.rivals[i - 1].name.to_upper()])
	for i in range(int(d.progress) - 1, -1, -1):
		_board_row(i, tr("BEATEN. ONE REMATCH A NIGHT PAYS HALF") if i == int(d.progress) - 1 else "")

## Somebody who isn't on the Board and doesn't want to be. The picture shows the car.
func _stranger_row(k: int) -> void:
	var who: Dictionary = Game.meet()[k]
	var picture := {photo = "car", uid = 90000 + int(Game.data.day) * 10 + k, condition = 100.0, car = {model = who.model, variant = who.variant, color = who.paint, parts = Game.rival_state(who).parts, paint = {}}}
	_phone._row(_phone.booth.photo(picture, "bench", PhotoBooth.SMALL), "%s%s" % ["✓ " if who.done else "", who.name], tr("%s mile%s. %s") % [who.mile, "" if who.road == "asphalt" else ", " + Game.low(Game.road(-1 - k).name), who.car], "€%d" % who.prize, func() -> void:
		if who.done:
			say(who.name, [tr("Went home without the money. Somebody new comes tomorrow.")])
		else:
			Game.rival = -1 - k
			_scroll.scroll_vertical = 0 # the race itself is at the top
			refresh(), GREY if who.done else ORANGE)

func _prize_text(i: int) -> String:
	return "€%d" % Game.prize(i) if Game.prize(i) else tr("for fun")

func _board_row(i: int, heading: String) -> void:
	var foe: Dictionary = Game.info.rivals[i]
	var open := Game.can_challenge(i)
	if heading:
		add_text(heading, 20, ORANGE)
	var mark := "✓ " if i < int(Game.data.progress) else ""
	var about: String = (tr("%s mile, %s. ") % [Game.mile(i), Game.low(Game.road(i).name)] if i >= Game.districts[1].from else "") + foe.car
	if foe.id in Game.data.shunned:
		about = tr("His name has a line through it. Nobody stands next to him any more.")
	_phone._row(_phone.booth.photo({photo = "face:" + foe.id, condition = 100.0}, "stock", Vector2(96, 72)), "%s#%d  %s%s" % [mark, Game.rank_of(i), foe.name, "  BOSS" if foe.get("boss", false) else ""], about, _prize_text(i), func() -> void:
		if open:
			Game.rival = i
			_scroll.scroll_vertical = 0 # the race itself is at the top
			refresh()
		else:
			say(foe.name, [tr("Beat %s first.") % Game.info.rivals[Game.next_rival()].name if i > Game.data.progress or Game.next_rival() == Game.data.progress else tr("Tomorrow. Get some sleep first.")]), ORANGE if open else GREY)

# --- Races for cars -----------------------------------------------------------

func _car_text(car: Dictionary) -> String:
	var engine: String = car.parts.engine.get("engine", "")
	var inside: Array = [Game.engines[engine].name] if engine and engine != Game.engine_id(car.model, car.variant) else []
	if car.parts.has("turbo"): inside.append(tr("turbo"))
	if car.parts.has("nitrous"): inside.append(tr("nitrous"))
	return tr("%s%s, %d hp, worth about €%d") % [Game.car_name(car), tr(" with ") + tr(" and ").join(inside) if inside else "", Game.power(Game.spec_of(car)), Game.car_value(car)]

## Both cars next to each other, and a way out. Then the same question again.
func _offer_keys() -> void:
	var foe := Game.foe()
	var gap := Game.bet_gap()
	var mine := {}
	for k in Game.CAR_KEYS:
		mine[k] = Game.data[k]
	say(tr("Two keys on a crate"), [
		tr("You put up:  %s") % _car_text(mine),
		"%s:  %s%s" % [foe.name, _car_text(Game.stake()), tr(". That used to be yours") if Game.data.lost.get(foe.id, []) else ""],
		tr("If both of you drive well, %s") % (tr("it's too close to call.") if absf(gap) < 0.15 else (tr("you are about %.1f s quicker.") if gap < 0.0 else tr("you are about %.1f s too slow.")) % absf(gap) + (tr(" Not much, for one try.") if gap < 0.0 and gap > -Game.edge() else "")),
		tr("Risk: %s.") % Game.low(tr(Game.risk().word))],
		INK, [[tr("PUT YOUR KEYS DOWN"), _really], [tr("NOT TONIGHT"), func() -> void: pass]])

func _really() -> void:
	say(tr("Really?"), [tr("One try. No restart."), tr("A red light, a breakdown, going home or closing the game: all of that counts as lost.")], Hud.BAD,
		[[tr("RACE FOR THE CARS"), func() -> void:
			Game.put_keys_down()
			_go_racing()], [tr("TAKE THEM BACK"), func() -> void: pass]])

## Back from the harbour. Whatever happened there has to be settled first, also after closing the game in the middle of it.
func _after_bet() -> void:
	var bet: Dictionary = Game.data.bet
	var who: Dictionary = Game.info.rivals[int(bet.i)]
	if bet.state == "racing":
		Game.rival = int(bet.i)
		Game.after_race(CarSim.new(Game.spec()), false, 0.0)
		say(tr("You left"), [tr("Two keys on the crate, and only one driver. That counts as lost.")], Hud.BAD, [[tr("OH"), _lost_keys.bind(who)]])
	elif bet.state == "won":
		_won_keys(who)
	else:
		_lost_keys(who)

func _won_keys(who: Dictionary) -> void:
	var car := Game.stake(int(Game.data.bet.i))
	if who.get("welsher", false) and not Game.data.lost.get(who.id, []): # he drives off with his own key
		await _talk.play(who.get("welsh", []))
		Game.welsh()
		_settled()
		return
	await _talk.play(who.get("pays", []))
	if car.get("fathers", false):
		_fathers_car(car)
		return
	_take_or_sell(car)

## Dominik is standing at the end of the quay.
func _fathers_car(car: Dictionary) -> void:
	if Game.data.dominik == "kept": # decided before the game was closed
		return _take_or_sell(car)
	await _talk.play(Game.district.scenes.dominik_asks)
	say(tr("Dominik's father's car"), [tr("The %s. Dominik's father raced it, then Dominik lost it. Now it's yours.") % Game.car_name(car),
		tr("Give it back, and you have a friend. Keep it, and everybody here sees you keep it: reputation %d becomes %d.") % [Game.data.rep, maxi(int(Game.data.rep) - Game.KEPT_JUNIOR, 0)],
		tr("You can still give it back later, as long as you own it.")], INK,
		[[tr("GIVE IT BACK"), func() -> void:
			Game.hand_to_dominik()
			await _talk.play(Game.district.scenes.dominik_back)
			_settled()],
		[tr("KEEP IT"), func() -> void:
			Game.keep_junior()
			await _talk.play(Game.district.scenes.dominik_kept)
			_take_or_sell(car)]])

func _take_or_sell(car: Dictionary) -> void:
	var room: bool = Game.market.room_for_car()
	var choices := [[tr("SELL IT ON THE QUAY   €%d") % Game.quay_price(car), func() -> void:
		Game.take_prize(false)
		_settled()]]
	if room:
		choices.push_front([tr("TAKE IT HOME"), func() -> void:
			Game.take_prize(true)
			_settled()])
	say(tr("Both keys are yours"), ["%s." % _car_text(car), tr("Home with it, or sell it here and now? Everybody knows whose it was, so it only brings half.") if room else tr("There is no room at home, so it has to go here and now. Everybody knows whose it was, so it only brings half.")], Hud.GOOD, choices)

func _lost_keys(who: Dictionary) -> void:
	say(tr("%s holds out a hand") % who.name, [
		tr("The %s, with everything on it. That was the deal.") % Game.car_name(),
		tr("Pay, and people respect you. You can try to win it back."),
		tr("Refuse, and you keep the car. But nobody here forgets it: reputation %d becomes %d.") % [Game.data.rep, maxi(int(Game.data.rep) - Game.WELSHED, 0)]], Hud.BAD,
		[[tr("HAND OVER THE KEYS"), func() -> void:
			Game.settle(true)
			await _talk.play(who.get("takes", []))
			_settled()],
		[tr("REFUSE"), func() -> void:
			Game.settle(false)
			await _talk.play(who.get("cheated", []))
			_settled()]])

func _settled() -> void:
	Game.climbed = false
	Game.rival = Game.next_rival()
	refresh(true)
	_morning()

func _go_racing() -> void:
	var foe := Game.foe()
	await _talk.play(Game.tell("before " + foe.id, Game.lines_of(foe, "before")))
	Game.data.hour = maxf(Game.data.hour, Game.DAY_END)
	Game.save_game()
	get_tree().change_scene_to_file("res://race/race.tscn")
# --- Doing things -----------------------------------------------------------

func _sleep() -> void:
	Game.sleep()
	_left_at.clear() # new day, new ads
	refresh(true)
	await _morning()

func _start(j: Dictionary, option: Dictionary, ferdi: bool) -> void:
	if not Game.start(j, option, ferdi):
		return
	_job = {}
	if ferdi:
		refresh(true)
		say(tr("Ferdi takes the car"), [tr("Ready on day %d at 08:00.") % Game.data.working.ready_day])
	else:
		_work()

## Plays a short scene while the clock runs, then shows how it went.
func _work() -> void:
	var w: Dictionary = Game.data.working
	var j := Game.job(w.id)
	var from: float = Game.data.hour
	_busy = true
	refresh()
	_set_lift(j.get("lift", false))
	var result := Game.work()
	var to: float = Game.data.hour
	_clock.show()
	var engine := _show_hoist()
	var wait := 1.2 if _rise and _rise.is_running() else 0.0 # first the lift, then the spanner
	create_tween().tween_callback(Game.play.bind("swap" if engine else "ratchet")).set_delay(wait)
	_tween = create_tween()
	var long := 5.0 if engine else 2.4 + wait # an engine swap should feel special
	_tween.tween_method(func(h: float) -> void:
		_clock.text = "%02d:%02d" % [int(h), int(fmod(h, 1.0) * 60.0)]
		if engine: # in over the nose, and down
			var done := inverse_lerp(from, to, h) if to > from else 1.0
			_hoist.position.x = signf(_hoist.position.x) * (_car._nose + lerpf(1.3, -0.35, smoothstep(0.1, 0.55, done)))
			engine.position.y = lerpf(1.15, 0.62, smoothstep(0.6, 0.95, done))
		# The car rocks while you wrestle with it
		_car.rotation.z = roundf(sin(Time.get_ticks_msec() / 110.0)) * (0.014 if _raised < 1.0 and not engine else 0.0), from, to, long)
	await _tween.finished
	_clock.hide()
	_busy = false
	refresh(true)
	if result.is_empty():
		say(tr("It's getting dark"), [tr("%s to go. The car stays in pieces tonight.") % _hours(Game.data.working.left)])
		return
	var lines := []
	var title := "Done"
	var color := INK
	if j.kind != "remove" and not j.get("simple", false) and j.kind != "practice":
		title = Game.fit_word(result.fit)
		color = Hud.BAD if result.fit < 35.0 else Hud.FAIR if result.fit < 65.0 else Hud.GOOD
		lines.append({Horrible = tr("It's on. Best seen from far away, at night."), Decent = tr("Not bad. Nobody will notice from three metres."), Clean = tr("That looks properly tidy."), Perfect = tr("Better than the factory did it.")}[title])
	if result.failed:
		lines.append(tr("Something slipped and the part took damage."))
	if result.xp:
		lines.append(tr("+%d experience in %s") % [result.xp, Game.info.skills[j.skill]])
	else:
		lines.append(tr("You already did this today, so you learned nothing new."))
	if result.gained:
		lines.append(tr("LEVEL UP! %s is now level %d.") % [Game.info.skills[j.skill], Game.level(j.skill)])
	if result.gained or result.failed:
		Game.play("level" if result.gained else "bad")
	say(tr(title), lines, color)
