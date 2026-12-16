class_name Hud extends Control
## Dials, lights, touch controls and the time slip. Draws at full screen resolution.

signal shift_pressed
signal again_pressed
signal home_pressed
signal pause_pressed

const INK := Color("14141c")
const PANEL := Color(0.08, 0.08, 0.12, 0.82)
const PAPER := Color("e8e2d0")
const ORANGE := Color("f0a03c")
const RED := Color("e0403a")
const GREEN := Color("58c060")
const BLUE := Color("6c98d8")
const DIM := Color(1, 1, 1, 0.28)

var sim: CarSim
var rival: CarSim
var distance := 201.168
var lights := 0 ## 0 = dark, 1-3 = ambers on, 4 = green, 5 = red light
var thumb := 0.0 ## throttle from the touch screen, 0 to 1
var message := ""
var slip := [] ## rows of [label, value, color]; empty = hidden
var slip_title := ""
var slip_color := GREEN
var advice := ""
var rival_name := ""
var can_repeat := true
var keys := false ## a race for cars: no second try
var nitro := false ## the button is held
var _nitro_finger := -1
var point := "" ## "gas" or "go": a pulsing ring shows beginners where to press

var _throttle_finger := -1
var _font := ThemeDB.fallback_font

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE

func _process(_dt: float) -> void:
	queue_redraw()

func _pad() -> Rect2:
	return Rect2(size.x - 190, size.y - 400, 130, 360)

func _shift_button() -> Vector2:
	return Vector2(135, size.y - 135)

## Next to the gas, above the dials, so the thumb that shifts can reach it too.
func _nitro_button() -> Vector2:
	return Vector2(135, size.y - 305)

func _pause_button() -> Rect2:
	return Rect2(20, 16, 72, 68)

func _again_button() -> Rect2:
	return Rect2(size.x / 2 + 10, size.y - 88, 270, 64)

func _home_button() -> Rect2:
	return Rect2(size.x / 2 - 280, size.y - 88, 270, 64)

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if not slip.is_empty():
			if event.pressed and can_repeat and _again_button().has_point(event.position):
				again_pressed.emit()
			elif event.pressed and _home_button().has_point(event.position):
				home_pressed.emit()
			return
		if event.pressed and _pause_button().has_point(event.position):
			pause_pressed.emit()
		elif event.pressed and sim and sim.spec.nitro > 0.0 and event.position.distance_to(_nitro_button()) < 72.0:
			_nitro_finger = event.index
			nitro = true
		elif event.index == _nitro_finger and not event.pressed:
			_nitro_finger = -1
			nitro = false
		elif event.pressed and event.position.x > size.x * 0.6:
			_throttle_finger = event.index
			_set_thumb(event.position.y)
		elif event.pressed:
			shift_pressed.emit()
		elif event.index == _throttle_finger:
			_throttle_finger = -1
			thumb = 0.0
	elif event is InputEventScreenDrag and event.index == _throttle_finger:
		_set_thumb(event.position.y)

func _set_thumb(y: float) -> void:
	var pad := _pad()
	thumb = clampf(inverse_lerp(pad.end.y - 10, pad.position.y + 30, y), 0.08, 1.0)

func release() -> void:
	_throttle_finger = -1
	_nitro_finger = -1
	nitro = false
	thumb = 0.0

func _text(pos: Vector2, text: String, font_size: int, color := PAPER, align := HORIZONTAL_ALIGNMENT_CENTER, width := 400.0) -> void:
	var x := pos.x - (width / 2 if align == HORIZONTAL_ALIGNMENT_CENTER else width if align == HORIZONTAL_ALIGNMENT_RIGHT else 0.0)
	draw_string_outline(_font, Vector2(x, pos.y), text, align, width, font_size, 8, INK)
	draw_string(_font, Vector2(x, pos.y), text, align, width, font_size, color)

func _draw() -> void:
	if not sim:
		return
	_draw_progress()
	if slip.is_empty():
		_draw_lights()
		_draw_tacho()
		_draw_controls()
		if message:
			var wide := _font.get_string_size(message, HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x + 36.0
			draw_rect(Rect2(size.x / 2 - wide / 2, 152, wide, 46), PANEL)
			_text(Vector2(size.x / 2, 186), message, 30, ORANGE, HORIZONTAL_ALIGNMENT_CENTER, 900)
	else:
		_draw_slip()

func _draw_progress() -> void:
	var bar := Rect2(size.x * 0.2, 26, size.x * 0.6, 8)
	draw_rect(bar.grow(4), INK)
	draw_rect(bar, Color("4a4c58"))
	for row in [[rival, BLUE, -15.0], [sim, RED, 15.0]]:
		var x: float = bar.position.x + bar.size.x * clampf(row[0].x / distance, 0.0, 1.0)
		draw_circle(Vector2(x, bar.get_center().y), 11, INK)
		draw_circle(Vector2(x, bar.get_center().y), 8, row[1])
	var gap := rival.x - sim.x
	if sim.gear > 0 and absf(gap) > 0.5 and slip.is_empty():
		_text(Vector2(size.x / 2, 66), "%s is %.0f m ahead" % [rival_name, gap] if gap > 0 else "You lead by %.0f m" % -gap, 20, BLUE if gap > 0 else GREEN)

func _draw_lights() -> void:
	if lights == 4 and sim.x > 25.0:
		return
	var c := Vector2(size.x / 2, 112)
	draw_rect(Rect2(c - Vector2(150, 30), Vector2(300, 60)), INK)
	for i in 4:
		var on := (lights == 4 and i == 3) or (lights < 4 and i < lights)
		var color := GREEN if i == 3 else ORANGE
		if lights == 5:
			on = true
			color = RED
		draw_circle(c + Vector2(-108 + i * 72, 0), 22, color if on else color.darkened(0.78))

func _draw_tacho() -> void:
	var c := Vector2(size.x / 2, size.y - 92)
	var r := 118.0
	var top := sim.spec.limiter + 600.0
	var from := deg_to_rad(150)
	var sweep := deg_to_rad(240)
	var at := func(rpm: float) -> float: return from + sweep * clampf(rpm / top, 0.0, 1.0)
	var best := sim.spec.shift_rpm(maxi(sim.gear, 1))
	draw_circle(c, r + 14, PANEL)
	draw_arc(c, r, from, from + sweep, 48, DIM, 8)
	draw_arc(c, r, at.call(sim.spec.limiter), from + sweep, 12, RED, 8)
	if sim.gear == 0: # where a good launch happens
		draw_arc(c, r, at.call(sim.spec.launch_rpm - 700), at.call(sim.spec.launch_rpm + 700), 12, GREEN, 8)
	elif sim.gear < sim.spec.gears.size():
		draw_arc(c, r, at.call(best - 150), at.call(best + 150), 8, GREEN, 8)
	for k in range(0, int(top / 1000) + 1):
		var dir := Vector2.from_angle(at.call(k * 1000.0))
		draw_line(c + dir * (r - 14), c + dir * (r - 4), PAPER, 3)
		_text(c + dir * (r - 30) + Vector2(0, 6), str(k), 20)
	var needle := Vector2.from_angle(at.call(sim.rpm()))
	draw_line(c - needle * 14, c + needle * (r - 8), RED, 5)
	draw_circle(c, 36, INK)
	_text(c + Vector2(0, 15), "N" if sim.gear == 0 else str(sim.gear), 40)
	_text(c + Vector2(0, 74), "%d km/h" % (sim.v * 3.6), 20)
	var flash := sim.gear > 0 and sim.gear < sim.spec.gears.size() and sim.rpm() > best - 350 and not sim.shifting()
	draw_circle(c + Vector2(0, -r - 2), 13, INK)
	draw_circle(c + Vector2(0, -r - 2), 10, (RED if sim.rpm() > best + 150 else GREEN) if flash else Color("2a2c36"))

func _draw_controls() -> void:
	var stop := _pause_button()
	draw_rect(stop, PANEL)
	draw_rect(stop, PAPER, false, 4)
	for x in [22, 40]:
		draw_rect(Rect2(stop.position + Vector2(x, 19), Vector2(10, 30)), PAPER)
	var b := _shift_button()
	var label := "GO" if sim.gear == 0 else "SHIFT"
	draw_circle(b, 88, PANEL)
	draw_arc(b, 88, 0, TAU, 40, PAPER, 5)
	_text(b + Vector2(0, 11), label, 30)
	if sim.spec.nitro > 0.0: # the ring is what is left in the bottle
		var n := _nitro_button()
		var full: float = clampf(sim.gas / maxf(sim.spec.nitro_time, 0.01), 0.0, 1.0) if sim.spec.nitro_time > 0.0 else 0.0
		var ready := sim.gas > 0.0 and sim.gear > 0 and sim.rpm() > sim.nitro_floor()
		draw_circle(n, 58, Color(0.18, 0.34, 0.62, 0.9) if sim.spraying() else PANEL)
		draw_arc(n, 58, 0, TAU, 36, DIM, 7)
		if full > 0.01:
			draw_arc(n, 58, -PI / 2, -PI / 2 + TAU * full, 36, BLUE if ready else BLUE.darkened(0.45), 7)
		_text(n + Vector2(0, 8), "NITRO" if full > 0.01 else "EMPTY", 20, PAPER if ready else Color("8a8c96"))
	var pad := _pad()
	draw_rect(pad, PANEL)
	var spinning := sim.gear > 0 and sim.slip > 0.25
	var fill := pad.grow(-8)
	fill.position.y += fill.size.y * (1.0 - sim.throttle)
	fill.size.y *= sim.throttle
	draw_rect(fill, RED if spinning else ORANGE)
	draw_rect(pad, PAPER, false, 5)
	var pulse := 8.0 + 6.0 * sin(Time.get_ticks_msec() / 90.0)
	if point == "go":
		draw_arc(b, 92 + pulse, 0, TAU, 40, GREEN, 8)
	elif point == "gas":
		draw_rect(pad.grow(4 + pulse), GREEN, false, 8)
	_text(Vector2(pad.get_center().x, pad.position.y - 28), "WHEELSPIN" if spinning else "GAS", 20, RED if spinning else PAPER)

func _draw_slip() -> void:
	var w := 560.0
	var box := Rect2(size.x / 2 - w / 2, 56, w, size.y - 166)
	draw_rect(box.grow(5), INK)
	draw_rect(box, PAPER)
	draw_rect(Rect2(box.position, Vector2(w, 54)), slip_color)
	draw_string(_font, box.position + Vector2(0, 39), slip_title, HORIZONTAL_ALIGNMENT_CENTER, w, 30, INK)
	var y := box.position.y + 90
	for row in slip:
		draw_string(_font, Vector2(box.position.x + 28, y), row[0], HORIZONTAL_ALIGNMENT_LEFT, 250, 20, INK)
		draw_string(_font, Vector2(box.position.x + 250, y), row[1], HORIZONTAL_ALIGNMENT_RIGHT, 130, 20, INK)
		draw_string(_font, Vector2(box.position.x + 390, y), row[2], HORIZONTAL_ALIGNMENT_RIGHT, 142, 20, row[3])
		y += 31
	draw_multiline_string(_font, Vector2(box.position.x + 28, y + 12), advice, HORIZONTAL_ALIGNMENT_LEFT, w - 56, 20, 3, Color("9c3428"))
	for button in [[_home_button(), "HOME", true], [_again_button(), "RACE AGAIN", can_repeat]]:
		var r: Rect2 = button[0]
		draw_rect(r.grow(5), INK)
		draw_rect(r, ORANGE if button[2] else Color("6a6a70"))
		draw_string(_font, r.position + Vector2(0, 43), button[1], HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 30, INK)
