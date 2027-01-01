class_name Board extends Control
## The moment after you take somebody's place: his name gets crossed out, and yours is sprayed over it. A tap skips it.

signal done

const SPRAY := Color("f0a03c")
const WIDE := 700.0

var _font := ThemeDB.fallback_font
var _rows := [] ## [number, name], the best on top
var _mine := 0 ## which row is yours now
var _time := 0.0
var _can := Control.new() ## only shows as much of your name as is sprayed already
var _dots := [] ## paint that went next to it: [where, size]

## rank: the number you have taken. names: who is on the Board from there upwards, the one you beat first.
func _init(rank: int, names: Array) -> void:
	for i in names.size():
		_rows.push_front([rank - i, names[i]])
	_mine = _rows.size() - 1

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_can.clip_contents = true
	_can.draw.connect(func() -> void:
		_can.draw_set_transform(Vector2(20, 88), -0.05)
		_can.draw_string_outline(_font, Vector2.ZERO, tr("YOU"), HORIZONTAL_ALIGNMENT_LEFT, -1, 90, 14, SPRAY.darkened(0.35))
		_can.draw_string(_font, Vector2.ZERO, tr("YOU"), HORIZONTAL_ALIGNMENT_LEFT, -1, 90, SPRAY))
	add_child(_can)
	for i in 70:
		_dots.append([Vector2(randf_range(0.0, 220.0), randfn(58.0, 24.0)), randi_range(1, 2) * 2.0])
	var hiss: AudioStreamPlayer = Game.play("nitro", 0.3) # a can is a small bottle
	hiss.pitch_scale = 1.7
	hiss.stream_paused = true
	get_tree().create_timer(0.5).timeout.connect(func() -> void:
		if is_instance_valid(hiss):
			hiss.stream_paused = false)
	get_tree().create_timer(1.25).timeout.connect(func() -> void:
		if is_instance_valid(hiss):
			hiss.queue_free())

func _sheet() -> Rect2:
	var high := 130.0 + _rows.size() * 78.0
	return Rect2((size - Vector2(WIDE, high)) / 2.0, Vector2(WIDE, high))

func _process(dt: float) -> void:
	_time += dt
	_can.position = _sheet().position + Vector2(230, 78.0 + _mine * 78.0)
	_can.size = Vector2(240.0 * clampf((_time - 0.5) / 0.7, 0.0, 1.0), 120)
	queue_redraw()
	if _time > 2.6:
		_end()

func _input(event: InputEvent) -> void:
	if (event is InputEventScreenTouch or event is InputEventKey) and event.pressed and _time > 0.2:
		_end()
	get_viewport().set_input_as_handled()

func _end() -> void:
	done.emit()
	queue_free()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.05, 0.05, 0.08, 0.8))
	var sheet := _sheet()
	draw_rect(sheet.grow(6), Hud.INK)
	draw_rect(sheet, Color("4c5464"))
	for y in range(0, int(sheet.size.y), 26): # a roller door
		draw_rect(Rect2(sheet.position + Vector2(0, y), Vector2(WIDE, 4)), Color("3c4352"))
	draw_string(_font, sheet.position + Vector2(0, 62), tr("THE BOARD"), HORIZONTAL_ALIGNMENT_CENTER, WIDE, 40, Hud.PAPER)
	for i in _rows.size():
		var at := sheet.position + Vector2(60, 142 + i * 78)
		var old := i == _mine
		draw_string(_font, at, "#%d" % _rows[i][0], HORIZONTAL_ALIGNMENT_LEFT, -1, 40, Hud.PAPER)
		draw_string(_font, at + Vector2(190, 0), _rows[i][1], HORIZONTAL_ALIGNMENT_LEFT, -1, 40, Color("8a92a2") if old else Hud.PAPER)
		if old:
			var cross := clampf((_time - 0.15) / 0.25, 0.0, 1.0)
			draw_line(at + Vector2(180, -12), at + Vector2(180 + (_font.get_string_size(_rows[i][1], HORIZONTAL_ALIGNMENT_LEFT, -1, 40).x + 20) * cross, -16), Hud.RED, 6)
	for d in _dots:
		if d[0].x < _can.size.x - 10.0:
			draw_rect(Rect2(_can.position + d[0], Vector2(d[1], d[1])), SPRAY)
	for run in [[48.0, 34.0], [112.0, 52.0], [176.0, 26.0]]: # too much paint in one place
		var long := clampf((_time - 0.9) / 1.4, 0.0, 1.0) * float(run[1])
		if _can.size.x > run[0]:
			draw_rect(Rect2(_can.position + Vector2(run[0], 84), Vector2(4, long)), SPRAY)
