class_name Talk extends Control
## A short scene: one face and one line at a time. Tap or press Space for the next line, or skip it all.

signal finished

var _lines: Array = []
var _at := 0
var _shown := 0.0
var _booth := PhotoBooth.new()
var _face := Control.new()
var _name := Label.new()
var _text := Label.new()
var _skip := Label.new()
var _panel := PanelContainer.new()

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_STOP
	hide()
	add_child(_booth)
	var shade := ColorRect.new()
	shade.color = Color(0.03, 0.03, 0.06, 0.55)
	shade.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	shade.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(shade)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("e8e2d0")
	style.border_color = Color("14141c")
	style.set_border_width_all(6)
	style.set_content_margin_all(16)
	_panel.add_theme_stylebox_override("panel", style)
	_panel.set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE)
	_panel.offset_left = 120
	_panel.offset_right = -120
	_panel.offset_top = -206
	_panel.offset_bottom = -24
	_panel.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	_panel.add_child(row)
	_face.custom_minimum_size = Vector2(192, 144)
	row.add_child(_face)
	var texts := VBoxContainer.new()
	texts.size_flags_horizontal = SIZE_EXPAND_FILL
	row.add_child(texts)
	for l in [[_name, 20, Color("b03028")], [_text, 30, Color("14141c")], [_skip, 20, Color("8a8478")]]:
		l[0].add_theme_font_size_override("font_size", l[1])
		l[0].add_theme_color_override("font_color", l[2])
		texts.add_child(l[0])
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.size_flags_vertical = SIZE_EXPAND_FILL
	_skip.text = tr("SKIP")
	_skip.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

## lines: [[who, text], ...]. Comes back when everything is said or skipped.
func play(lines: Array) -> void:
	if lines.is_empty():
		return
	_lines = lines
	_at = -1
	show()
	move_to_front()
	_next()
	await finished

func _next() -> void:
	_at += 1
	if _at >= _lines.size():
		return _end()
	var who: String = _lines[_at][0]
	for c in _face.get_children():
		c.queue_free()
	_face.add_child(_booth.photo({photo = "face:" + who, condition = 100.0}, "stock", Vector2(192, 144)))
	_name.text = Game.district.people[who].name.to_upper()
	_text.text = Game.fill(_lines[_at][1])
	_text.visible_ratio = 0.0
	_shown = 0.0

func _end() -> void:
	hide()
	finished.emit()

func _process(dt: float) -> void:
	if visible:
		_shown += dt * 55.0 # characters per second
		_text.visible_characters = int(_shown)

## Takes every tap and key while somebody is talking, so nothing behind it reacts.
func _input(event: InputEvent) -> void:
	if not visible:
		return
	get_viewport().set_input_as_handled()
	var tapped: bool = event is InputEventScreenTouch and event.pressed
	if tapped and _skip.get_global_rect().grow(16).has_point(event.position):
		return _end()
	if tapped or (event is InputEventKey and event.pressed and not event.echo and event.physical_keycode in [KEY_SPACE, KEY_ENTER]):
		if _text.visible_characters < _text.text.length():
			_shown = 1000.0 # first tap finishes the line
			_text.visible_characters = -1
			_text.visible_characters = _text.text.length()
		else:
			_next()
