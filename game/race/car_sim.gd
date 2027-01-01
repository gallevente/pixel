class_name CarSim extends RefCounted
## Straight-line car physics. The player and the AI use exactly the same code.
## Call step() at a fixed rate; it never looks at the frame rate.

const SUBSTEPS := 5
const G := 9.81
const RPM := 60.0 / TAU ## rad/s -> rpm
const PEAK_SLIP := 0.12
const WARM := 0.7 ## heat of the tires: from here on they grip best...
const TOO_HOT := 1.3 ## ...until here...
const COOKED := 2.0 ## ...and more than this they can't take
const GOOD_LAUNCH := 700.0 ## rpm a launch can be off the best revs and still be a good one
const PERFECT := 150.0 ## the same for a perfect shift

var spec: CarSpec
var surface := 1.0 ## 1.0 = dry asphalt
var turn := {} ## {at, grip}: from this many metres on, the road goes to this grip. Rain, mostly.

var throttle := 0.0
var gear := 0 ## 0 = staged with the clutch in
var x := 0.0
var v := 0.0
var slip := 0.0
var accel := 0.0
var nitro := false ## the button is held down
var gas := 0.0 ## seconds left in the bottle

# For the time slip
var spin_time := 0.0
var bog_time := 0.0
var limiter_time := 0.0
var shift_loss := 0.0
var launched_at := 0.0 ## rpm at launch
var last_shift := "" ## "perfect", "good", "early" or "late"
var over_rev := 0.0 ## how far downshifts threw the engine past its limiter, as a share. Adds up
var nitro_used := 0.0
var backfire := 0.0 ## seconds of nitrous at revs that were too low for it

var pull := 0.0 ## share of its torque the engine gives right now, which is what you hear
var parked := false ## stopped for good, with the engine off

var line_lock := false ## before the start: the car stands still, and the driven wheels turn with the gas
var heat := 0.0 ## of the driven tires: 0 = as they came, then WARM, TOO_HOT and COOKED

var _we: float ## engine speed, rad/s
var _ww := 0.0 ## driven wheel speed, rad/s
var _clutch := 0.0
var _locked := false
var _shift_left := 0.0
var _cut := 0.0

func _init(car: CarSpec, surface_grip := 1.0) -> void:
	spec = car
	surface = surface_grip
	_we = spec.idle / RPM
	gas = spec.nitro_time

func rpm() -> float:
	return _we * RPM

## Engine speed the wheels would give at this road speed without any slip.
func road_rpm(in_gear := gear) -> float:
	return v / spec.wheel_radius * spec.gears[maxi(in_gear, 1) - 1] * spec.final_drive * RPM

## Driven wheels, rad/s
func wheel_speed() -> float:
	return _ww

func on_limiter() -> bool:
	return _cut > 0.0

func shifting() -> bool:
	return _shift_left > 0.0

func spinning() -> bool:
	return gear > 0 and slip > 0.25

func burning() -> bool:
	return line_lock and gear == 0 and throttle > 0.3

## What a burnout does to the grip. Without one nothing changes.
func warmth() -> float:
	return 1.0 + 0.04 * (minf(heat / WARM, 1.0) if heat < TOO_HOT else lerpf(1.0, -1.0, (heat - TOO_HOT) / (COOKED - TOO_HOT)))

## Nitrous below these revs explodes where it shouldn't. Diesels never rev high, so theirs is lower.
func nitro_floor() -> float:
	return minf(3000.0, spec.limiter * 0.55)

func spraying() -> bool:
	return nitro and spec.nitro > 0.0 and gas > 0.0 and gear > 0 and throttle > 0.5 and not shifting() and _cut <= 0.0

## The second gas key. Every car wants different revs on the line, so there it holds exactly those.
func half_gas() -> float:
	return inverse_lerp(spec.idle, spec.limiter, spec.launch_rpm) if gear == 0 else 0.5

## What the boost gauge shows: bar from the turbo, or vacuum when the throttle closes. Diesels have no throttle to close.
func boost() -> float:
	var gas_now := 0.0 if shifting() or on_limiter() else throttle
	if gear == 0 and throttle > 0.05: # on the line the thumb picks the revs, not the load
		gas_now = 1.0
	return spec.boost_at(rpm()) * gas_now - (0.0 if spec.diesel else 0.7 * (1.0 - gas_now))

## Engine speed one gear down, at the speed the car has now.
func down_rpm() -> float:
	return road_rpm(gear - 1)

## One gear down. Nobody stops you when you are too fast for it: then the wheels drag the engine past its limiter.
func shift_down() -> void:
	if gear < 2 or shifting():
		return
	var over := down_rpm() / spec.limiter - 1.0
	if over > 0.03:
		over_rev += over
	_shift_left = 0.22 * spec.quick_shift
	shift_loss += _shift_left # a flawless run never needs one
	gear -= 1

## Launches when staged, otherwise goes one gear up.
func shift_up() -> void:
	if gear == 0:
		gear = 1
		launched_at = rpm()
		return
	if gear >= spec.gears.size() or shifting():
		return
	var error := rpm() - spec.shift_rpm(gear)
	var miss := maxf(absf(error) - PERFECT, 0.0)
	last_shift = "perfect" if miss == 0.0 else "good" if miss < 300.0 else "early" if error < 0.0 else "late"
	_shift_left = lerpf(0.22, 0.45, minf(miss / 1200.0, 1.0)) * spec.quick_shift
	shift_loss += _shift_left - 0.22 * spec.quick_shift
	gear += 1

## The run is over: handbrake, and the key turned back.
func park() -> void:
	parked = true
	gear = 0
	throttle = 0.0
	v = 0.0
	slip = 0.0
	_we = 0.0
	_ww = 0.0

func step(dt: float) -> void:
	if parked:
		accel = lerpf(accel, 0.0, minf(dt * 8.0, 1.0))
		return
	if turn and x > turn.at:
		surface = move_toward(surface, turn.grip, dt * 0.08)
	for i in SUBSTEPS:
		_substep(dt / SUBSTEPS)
	if gear > 0:
		if spinning():
			spin_time += dt
		if gear == 1 and rpm() < 1500.0 and throttle > 0.4:
			bog_time += dt
		if on_limiter():
			limiter_time += dt

func _substep(h: float) -> void:
	var engine := _engine_torque(h)
	pull = clampf(engine / maxf(spec.torque_at(rpm()), 1.0), 0.0, 1.0)
	var open := gear == 0 or shifting()
	_shift_left = maxf(_shift_left - h, 0.0)

	if open:
		_clutch = 0.0
		_locked = false
		_we = maxf(_we + h * engine / spec.engine_inertia, 0.0)
		if gear == 0:
			_ww = move_toward(_ww, _we / spec.gears[0] / spec.final_drive if burning() else 0.0, h * 300.0)
			if burning():
				heat = minf(heat + h * 0.55 * throttle, COOKED)
			return
	var ratio: float = spec.gears[gear - 1] * spec.final_drive
	var radius := spec.wheel_radius

	# Tire force from slip and the weight on the driven wheels
	var transfer: float = [-1.0, 1.0, 0.0][spec.drive] * spec.mass * accel * spec.cg_ratio
	var load := maxf(spec.mass * G * spec.driven_load + transfer, 0.0)
	var max_force := spec.tire_grip * surface * warmth() * load
	var speed_ref := maxf(v, 2.0)
	slip = (_ww * radius - v) / speed_ref
	var s := absf(slip) / PEAK_SLIP
	var shape := s * (2.0 - s) if s < 1.0 else lerpf(1.0, spec.slide_grip, clampf((absf(slip) - PEAK_SLIP) / 0.3, 0.0, 1.0))
	var force := signf(slip) * max_force * shape
	# Tire stiffness goes into the wheel update, which keeps it stable at low speed
	var damping := h * radius * radius * max_force * 2.0 / (PEAK_SLIP * speed_ref) if s < 1.0 else 0.0

	if open:
		_ww += h * -force * radius / (spec.wheel_inertia + damping)
	else:
		_clutch = minf(_clutch + h / (0.45 if gear == 1 else 0.08), 1.0)
		var capacity := spec.clutch_torque * _clutch
		# The clutch slips rather than stalling the engine
		var stall := spec.idle * 0.8
		capacity *= clampf((rpm() - stall) / (spec.idle * 0.5), 0.0, 1.0)
		if _locked:
			var inertia := spec.wheel_inertia + spec.engine_inertia * ratio * ratio
			_ww += h * (engine * ratio * spec.efficiency - force * radius) / (inertia + damping)
			_we = _ww * ratio
			if rpm() < stall or absf(engine) > capacity:
				_locked = false
		else:
			var diff := _we - _ww * ratio
			var through := capacity * signf(diff)
			_we += h * (engine - through) / spec.engine_inertia
			_ww += h * (through * ratio * spec.efficiency - force * radius) / (spec.wheel_inertia + damping)
			if (_we - _ww * ratio) * diff <= 0.0 and rpm() >= stall:
				_locked = true
				_we = _ww * ratio

	var resist := 0.6125 * spec.drag_area * v * v + spec.rolling * spec.mass * G
	var a := (force - resist) / spec.mass
	if v <= 0.0 and a < 0.0:
		a = 0.0
	v = maxf(v + a * h, 0.0)
	x += v * h
	accel = lerpf(accel, a, minf(h / 0.06, 1.0))

func _engine_torque(h: float) -> float:
	var r := rpm()
	var friction := 8.0 + r * 0.004
	if gear == 0: # staged: the thumb picks the revs
		var target := lerpf(spec.idle, spec.limiter, throttle)
		if spec.launch_control > 0.0:
			target = minf(target, spec.launch_control)
		return clampf((target - r) * 0.1, -friction * 2.0, spec.torque_at(r))
	if shifting():
		return -friction
	if r > spec.limiter:
		_cut = 0.06
	else:
		_cut = maxf(_cut - h, 0.0)
	if _cut > 0.0:
		return -friction
	if r < spec.idle:
		return spec.torque_at(r)
	var shot := 0.0
	if spraying():
		gas = maxf(gas - h, 0.0)
		nitro_used += h
		if r < nitro_floor():
			backfire += h
			return throttle * spec.torque_at(r) * 0.5
		shot = spec.nitro * 7023.0 / r
	return throttle * spec.torque_at(r) + shot - (1.0 - throttle) * friction
