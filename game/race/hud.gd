class_name Hud extends Control
## Dials, lights, touch controls and the time slip. Draws at full screen resolution.

signal shift_pressed
signal down_pressed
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
const GOOD := Color("2f7a3a") ## the three for letters on paper, which has to be darker
const FAIR := Color("a8761c")
const BAD := Color("b03028")
const DIM := Color(1, 1, 1, 0.28)
const FACE := Color("1c1d26") ## of a dial
const BEZEL := Color("6a6c7a")
const DIAL := 96.0 ## radius of the two big ones
const FROM := TAU * 5.0 / 12.0 ## where every needle rests, lower left...
const SWEEP := TAU * 2.0 / 3.0 ## ...and how far it can go

var sim: CarSim
var rival: CarSim
var distance: float ## of this race, in metres
var lights := 0 ## 0 = dark, 1-3 = ambers on, 4 = green, 5 = red light
var thumb := 0.0 ## throttle from the touch screen, 0 to 1
var burnout := false ## the tires get warm: their gauge instead of the lights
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
var _housing := StyleBoxFlat.new()
var _plate := Control.new() ## everything that stands still, such as the faces of the dials. Drawn again only when it changes
var _shown := [] ## what is on it now
var _bar := 0.0 ## where the needle of the boost gauge is. It needs a moment, like a turbo

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	_housing.bg_color = PANEL
	_housing.set_corner_radius_all(int(DIAL) + 10)
	_housing.corner_radius_bottom_left = 0
	_housing.corner_radius_bottom_right = 0
	_plate.show_behind_parent = true
	_plate.mouse_filter = MOUSE_FILTER_IGNORE
	_plate.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_plate.draw.connect(_draw_plate)
	add_child(_plate)

func _process(dt: float) -> void:
	if sim:
		var bar := sim.boost()
		_bar = lerpf(_bar, bar, minf(dt * (7.0 if bar > _bar else 14.0), 1.0))
		var now := [size, sim, sim.gear, lights, sim.x > 25.0, slip.hash(), slip_title, advice, can_repeat, burnout, message, _up_light(PAPER), _down_light(PAPER), sim.spinning()]
		if now != _shown:
			_shown = now
			_plate.queue_redraw()
	queue_redraw()

func _pad() -> Rect2:
	return Rect2(size.x - 190, size.y - 400, 130, 360)

func _shift_button() -> Vector2:
	return Vector2(135, size.y - 135)

## Next to SHIFT, small and only there from second gear on: a slip of the thumb is expensive.
func _down_button() -> Vector2:
	return Vector2(296, size.y - 76)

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
		elif event.pressed and sim and sim.gear > 1 and event.position.distance_to(_down_button()) < 52.0:
			down_pressed.emit()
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

func _text(pos: Vector2, text: String, font_size: int, color := PAPER, align := HORIZONTAL_ALIGNMENT_CENTER, width := 400.0, on: Control = self) -> void:
	var x := pos.x - (width / 2 if align == HORIZONTAL_ALIGNMENT_CENTER else width if align == HORIZONTAL_ALIGNMENT_RIGHT else 0.0)
	on.draw_string_outline(_font, Vector2(x, pos.y), text, align, width, font_size, 8, INK)
	on.draw_string(_font, Vector2(x, pos.y), text, align, width, font_size, color)

func _draw() -> void:
	if not sim:
		return
	_draw_progress()
	if slip.is_empty():
		_draw_needles()
		_draw_controls()

func _draw_plate() -> void:
	if not sim:
		return
	var bar := _progress()
	_plate.draw_rect(bar.grow(4), INK)
	_plate.draw_rect(bar, Color("4a4c58"))
	if not slip.is_empty():
		return _draw_slip()
	_draw_lights()
	_draw_dash()
	_draw_buttons()
	if message:
		var wide := _font.get_string_size(message, HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x + 36.0
		_plate.draw_rect(Rect2(size.x / 2 - wide / 2, 152, wide, 46), PANEL)
		_text(Vector2(size.x / 2, 186), message, 30, ORANGE, HORIZONTAL_ALIGNMENT_CENTER, 900, _plate)

func _progress() -> Rect2:
	return Rect2(size.x * 0.2, 26, size.x * 0.6, 8)

func _draw_progress() -> void:
	var bar := _progress()
	for row in [[rival, BLUE, -15.0], [sim, RED, 15.0]]:
		var x: float = bar.position.x + bar.size.x * clampf(row[0].x / distance, 0.0, 1.0)
		draw_circle(Vector2(x, bar.get_center().y), 11, INK)
		draw_circle(Vector2(x, bar.get_center().y), 8, row[1])
	var gap := rival.x - sim.x
	if sim.gear > 0 and absf(gap) > 0.5 and slip.is_empty():
		_text(Vector2(size.x / 2, 66), tr("%s is %.0f m ahead") % [rival_name, gap] if gap > 0 else tr("You lead by %.0f m") % -gap, 20, BLUE if gap > 0 else GREEN)

## How warm the tires are, before the start.
func _tires() -> Rect2:
	return Rect2(size.x / 2 - 136, 120, 272, 14)

func _draw_tires() -> void:
	var bar := _tires()
	_plate.draw_rect(Rect2(bar.position - Vector2(14, 38), bar.size + Vector2(28, 50)), INK)
	var warm := CarSim.WARM / CarSim.COOKED
	var hot := CarSim.TOO_HOT / CarSim.COOKED
	for zone in [[0.0, warm, BLUE, tr("COLD")], [warm, hot, GREEN, tr("GOOD")], [hot, 1.0, RED, tr("HOT")]]:
		var part := Rect2(bar.position.x + bar.size.x * zone[0], bar.position.y, bar.size.x * (zone[1] - zone[0]), bar.size.y)
		_plate.draw_rect(part, zone[2])
		_plate.draw_string(_font, part.position - Vector2(0, 8), zone[3], HORIZONTAL_ALIGNMENT_CENTER, part.size.x, 20, PAPER)

func _draw_lights() -> void:
	if burnout:
		return _draw_tires()
	if lights == 4 and sim.x > 25.0:
		return
	var c := Vector2(size.x / 2, 112)
	_plate.draw_rect(Rect2(c - Vector2(150, 30), Vector2(300, 60)), INK)
	for i in 4:
		var on := (lights == 4 and i == 3) or (lights < 4 and i < lights)
		var color := GREEN if i == 3 else ORANGE
		if lights == 5:
			on = true
			color = RED
		_plate.draw_circle(c + Vector2(-108 + i * 72, 0), 22, color if on else color.darkened(0.78))

## Where a needle points for a share of the whole scale.
func _angle(share: float) -> float:
	return FROM + SWEEP * clampf(share, 0.0, 1.0)

## A coloured band on the scale, between two shares.
func _zone(c: Vector2, r: float, from: float, to: float, color: Color) -> void:
	_plate.draw_arc(c, r - 12, _angle(from), _angle(to), 24, color, 8)

## The marks of one dial: `steps` in all, every `big`th one longer, with a number that goes up by `each`.
func _marks(c: Vector2, r: float, steps: int, big: int, each: int) -> void:
	for i in steps + 1:
		var dir := Vector2.from_angle(_angle(float(i) / steps))
		var main := i % big == 0
		_plate.draw_line(c + dir * (r - (22 if main else 15)), c + dir * (r - 7), PAPER if main else Color("9a9ca8"), 3 if main else 2)
		if main:
			_plate.draw_string(_font, c + dir * (r - 37) + Vector2(-30, 7), str(i / big * each), HORIZONTAL_ALIGNMENT_CENTER, 60, 20, PAPER)

func _face(c: Vector2, r: float) -> void:
	_plate.draw_circle(c, r, INK)
	_plate.draw_circle(c, r - 2, BEZEL)
	_plate.draw_circle(c, r - 5, FACE)
	_plate.draw_circle(c, r * 0.13, BEZEL)
	_plate.draw_circle(c, r * 0.13 - 2, INK)

func _needle(c: Vector2, r: float, share: float) -> void:
	var dir := Vector2.from_angle(_angle(share))
	draw_line(c + dir * r * 0.13, c + dir * (r - 10), ORANGE, 5 if r > 60.0 else 4)

func _triangle(c: Vector2, wide: float, high: float, color: Color) -> void:
	_plate.draw_colored_polygon(PackedVector2Array([c + Vector2(-wide, high), c + Vector2(wide, high), c + Vector2(0, -high)]), color)

## Green when it is time for the next gear, red when it is late.
func _up_light(off: Color) -> Color:
	var best := sim.spec.shift_rpm(maxi(sim.gear, 1))
	if sim.gear == 0 or sim.gear >= sim.spec.gears.size() or sim.shifting() or sim.rpm() < best - 350.0:
		return off
	return RED if sim.rpm() > best + CarSim.PERFECT else GREEN

## Orange when the engine is far below its power and the gear below would pull harder.
func _down_light(off: Color) -> Color:
	var lazy := sim.gear > 1 and sim.throttle > 0.5 and not sim.shifting() and sim.down_rpm() < sim.spec.shift_rpm(sim.gear - 1) * 0.75
	return ORANGE if lazy else off

## Two round dials like in an old hatchback, the gear between them, and a boost gauge on top if there is a turbo.
func _draw_dash() -> void:
	var spec := sim.spec
	var middle := Vector2(size.x / 2, size.y - 100)
	_plate.draw_style_box(_housing, Rect2(middle - Vector2(DIAL + 130, DIAL + 10), Vector2(2.0 * DIAL + 260, DIAL + 110)))

	var revs := middle - Vector2(120, 0)
	var top := _top_revs()
	var best := spec.shift_rpm(maxi(sim.gear, 1))
	_face(revs, DIAL)
	_zone(revs, DIAL, spec.limiter / top, 1.0, RED)
	if sim.gear == 0: # where a good launch happens
		_zone(revs, DIAL, (spec.launch_rpm - CarSim.GOOD_LAUNCH) / top, (spec.launch_rpm + CarSim.GOOD_LAUNCH) / top, GREEN)
	elif sim.gear < spec.gears.size():
		_zone(revs, DIAL, (best - CarSim.PERFECT) / top, (best + CarSim.PERFECT) / top, GREEN)
	_marks(revs, DIAL, roundi(top / 500.0), 2, 1)
	_plate.draw_string(_font, revs + Vector2(-50, 52), "x1000", HORIZONTAL_ALIGNMENT_CENTER, 100, 20, Color("9a9ca8"))

	# The speedometer ends where top gear does. Nobody gets past 300 on half a mile
	var speed := middle + Vector2(120, 0)
	var each := _speed_step()
	_face(speed, DIAL)
	_marks(speed, DIAL, _top_speed() / 20, each / 20, each)
	_plate.draw_string(_font, speed + Vector2(-50, 52), "km/h", HORIZONTAL_ALIGNMENT_CENTER, 100, 20, Color("9a9ca8"))
	_triangle(middle - Vector2(0, 2), 18, 11, _up_light(Color("33353f"))) # time for another gear
	_triangle(middle + Vector2(0, 80), 18, -11, _down_light(Color("33353f")))
	_text(middle + Vector2(0, 54), "N" if sim.gear == 0 else str(sim.gear), 40, PAPER, HORIZONTAL_ALIGNMENT_CENTER, 400.0, _plate)

	if spec.boost > 0.0:
		var pod := middle - Vector2(0, 66)
		var most := ceilf(spec.boost + 0.1)
		_face(pod, 40)
		for i in int(most) + 2:
			var dir := Vector2.from_angle(_angle(i / (most + 1.0)))
			_plate.draw_line(pod + dir * 24, pod + dir * 34, PAPER, 3)
		_plate.draw_arc(pod, 31, _angle(1.0 / (most + 1.0)), _angle((spec.boost + 1.0) / (most + 1.0)), 16, BLUE, 5)

func _fastest() -> float:
	return minf(sim.spec.limiter / CarSim.RPM / (sim.spec.gears[-1] * sim.spec.final_drive) * sim.spec.wheel_radius * 3.6, 300.0)

## The scales of the two big dials. Their marks and their needles both go by these.
func _top_revs() -> float:
	return ceilf((sim.spec.limiter + 300.0) / 1000.0) * 1000.0

func _speed_step() -> int:
	return 40 if _fastest() <= 240.0 else 60

func _top_speed() -> int:
	return ceili(_fastest() / _speed_step()) * _speed_step()

## What moves on the dashboard.
func _draw_needles() -> void:
	var middle := Vector2(size.x / 2, size.y - 100)
	_needle(middle - Vector2(120, 0), DIAL, sim.rpm() / _top_revs())
	_needle(middle + Vector2(120, 0), DIAL, sim.v * 3.6 / _top_speed())
	if sim.spec.boost > 0.0:
		var pod := middle - Vector2(0, 66)
		_needle(pod, 40, (_bar + 1.0) / (ceilf(sim.spec.boost + 0.1) + 1.0))
		draw_string(_font, pod + Vector2(-30, 32), "%.1f" % maxf(_bar, 0.0), HORIZONTAL_ALIGNMENT_CENTER, 60, 20, PAPER)

func _draw_buttons() -> void:
	var stop := _pause_button()
	_plate.draw_rect(stop, PANEL)
	_plate.draw_rect(stop, PAPER, false, 4)
	for x in [22, 40]:
		_plate.draw_rect(Rect2(stop.position + Vector2(x, 19), Vector2(10, 30)), PAPER)
	_plate.draw_circle(_shift_button(), 88, PANEL)
	_plate.draw_arc(_shift_button(), 88, 0, TAU, 40, _up_light(PAPER), 5 if _up_light(PAPER) == PAPER else 9)
	_text(_shift_button() + Vector2(0, 11), tr("READY") if burnout else tr("GO") if sim.gear == 0 else tr("SHIFT"), 30, PAPER, HORIZONTAL_ALIGNMENT_CENTER, 400.0, _plate)
	if sim.gear > 1:
		var d := _down_button()
		_plate.draw_circle(d, 48, PANEL)
		_plate.draw_arc(d, 48, 0, TAU, 32, _down_light(PAPER), 4)
		_plate.draw_colored_polygon(PackedVector2Array([d + Vector2(-16, -24), d + Vector2(16, -24), d + Vector2(0, -4)]), PAPER)
		_text(d + Vector2(0, 24), tr("DOWN"), 20, PAPER, HORIZONTAL_ALIGNMENT_CENTER, 400.0, _plate)
	_plate.draw_rect(_pad(), PANEL)
	_plate.draw_rect(_pad(), PAPER, false, 5)
	_text(Vector2(_pad().get_center().x, _pad().position.y - 28), tr("WHEELSPIN") if sim.spinning() else tr("GAS"), 20, RED if sim.spinning() else PAPER, HORIZONTAL_ALIGNMENT_CENTER, 400.0, _plate)

func _draw_controls() -> void:
	if burnout:
		var bar := _tires()
		draw_rect(Rect2(bar.position + Vector2(bar.size.x * sim.heat / CarSim.COOKED - 4, -5), Vector2(8, 24)), PAPER)
	if sim.spec.nitro > 0.0: # the ring is what is left in the bottle
		var n := _nitro_button()
		var full: float = clampf(sim.gas / maxf(sim.spec.nitro_time, 0.01), 0.0, 1.0) if sim.spec.nitro_time > 0.0 else 0.0
		var ready := sim.gas > 0.0 and sim.gear > 0 and sim.rpm() > sim.nitro_floor()
		draw_circle(n, 58, Color(0.18, 0.34, 0.62, 0.9) if sim.spraying() else PANEL)
		draw_arc(n, 58, 0, TAU, 36, DIM, 7)
		if full > 0.01:
			draw_arc(n, 58, -PI / 2, -PI / 2 + TAU * full, 36, BLUE if ready else BLUE.darkened(0.45), 7)
		_text(n + Vector2(0, 8), tr("NITRO") if full > 0.01 else tr("EMPTY"), 20, PAPER if ready else Color("8a8c96"))
	var pad := _pad()
	var fill := pad.grow(-8)
	fill.position.y += fill.size.y * (1.0 - sim.throttle)
	fill.size.y *= sim.throttle
	draw_rect(fill, RED if sim.spinning() else ORANGE)
	var pulse := 8.0 + 6.0 * sin(Time.get_ticks_msec() / 90.0)
	if point == "go":
		draw_arc(_shift_button(), 92 + pulse, 0, TAU, 40, GREEN, 8)
	elif point == "gas":
		draw_rect(pad.grow(4 + pulse), GREEN, false, 8)

func _draw_slip() -> void:
	var w := 560.0
	var box := Rect2(size.x / 2 - w / 2, 56, w, size.y - 166)
	_plate.draw_rect(box.grow(5), INK)
	_plate.draw_rect(box, PAPER)
	_plate.draw_rect(Rect2(box.position, Vector2(w, 54)), slip_color)
	_plate.draw_string(_font, box.position + Vector2(0, 39), slip_title, HORIZONTAL_ALIGNMENT_CENTER, w, 30, INK)
	var y := box.position.y + 90
	for row in slip:
		_plate.draw_string(_font, Vector2(box.position.x + 28, y), row[0], HORIZONTAL_ALIGNMENT_LEFT, 250, 20, INK)
		_plate.draw_string(_font, Vector2(box.position.x + 250, y), row[1], HORIZONTAL_ALIGNMENT_RIGHT, 130, 20, INK)
		_plate.draw_string(_font, Vector2(box.position.x + 390, y), row[2], HORIZONTAL_ALIGNMENT_RIGHT, 142, 20, row[3])
		y += 31
	_plate.draw_multiline_string(_font, Vector2(box.position.x + 28, y + 12), advice, HORIZONTAL_ALIGNMENT_LEFT, w - 56, 20, 3, Color("9c3428"))
	for button in [[_home_button(), tr("HOME"), true], [_again_button(), tr("RACE AGAIN"), can_repeat]]:
		var r: Rect2 = button[0]
		_plate.draw_rect(r.grow(5), INK)
		_plate.draw_rect(r, ORANGE if button[2] else Color("6a6a70"))
		_plate.draw_string(_font, r.position + Vector2(0, 43), button[1], HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 30, INK)
