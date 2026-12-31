class_name CarSpec extends Resource
## Everything the physics needs to know about one car. SI units unless noted.

enum Drive { FRONT, REAR, ALL }

@export var name := ""
@export var drive := Drive.FRONT
@export var mass := 975.0 ## kg, driver included
@export var driven_load := 0.62 ## share of the weight on the driven wheels at rest
@export var cg_ratio := 0.22 ## centre of gravity height / wheelbase, sets weight transfer
@export var drag_area := 0.65 ## Cd x A
@export var torque: PackedVector2Array ## (rpm, Nm) points, rising rpm
@export var idle := 850.0
@export var limiter := 6400.0
@export var launch_rpm := 3500.0 ## what a good driver launches at
@export var gears: PackedFloat32Array
@export var final_drive := 4.2
@export var efficiency := 0.9
@export var clutch_torque := 180.0
@export var engine_inertia := 0.12
@export var wheel_inertia := 2.0 ## all driven wheels together
@export var wheel_radius := 0.28
@export var tire_grip := 0.8
@export var slide_grip := 0.5 ## share of grip left when the tires spin: high = forgiving, low = snaps loose
@export var rolling := 0.013 ## rolling resistance, goes up with soft tires
@export var cylinders := 4
@export var diesel := false
@export var rotary := false ## no pistons: revs high, buzzes, wears twice as fast
@export var voice := "" ## which of sounds/engines. The game fills it in from data/voices.json, which art/engines/build.js writes
@export var launch_control := 0.0 ## rpm held at the lights on full gas, 0 = off
@export var nitro := 0.0 ## horsepower of the nitrous shot, 0 = none
@export var nitro_time := 0.0 ## seconds of gas in the bottle
@export var quick_shift := 1.0 ## how long a shift takes, 0.5 with a race gearbox
@export var boost := 0.0 ## bar the turbo makes, 0 = no turbo. Only for the gauge: the torque curve already has it in it
@export var wakes := 0.0 ## share of the limiter where a turbo kit starts to push...
@export var awake := 0.0 ## ...and where all of it is there. 0 = a factory turbo, which is there when the torque peaks

var _best := {} ## answers of shift_rpm

func torque_at(rpm: float) -> float:
	for i in range(1, torque.size()):
		if rpm <= torque[i].x:
			var a := torque[i - 1]
			var b := torque[i]
			return lerpf(a.y, b.y, clampf((rpm - a.x) / (b.x - a.x), 0.0, 1.0))
	return torque[-1].y

## Bar at these revs on full gas.
func boost_at(rpm: float) -> float:
	var most := 0.0
	var peak := 0.0
	for p in torque:
		if p.y > most * 1.02:
			most = p.y
			peak = p.x / limiter
	if most == 0.0: # a broken engine blows nothing
		return 0.0
	return boost * smoothstep(wakes if awake else peak * 0.35, awake if awake else peak, rpm / limiter)

## Best rpm to leave gear g (1-based): where the next gear starts pulling harder.
func shift_rpm(g: int) -> float:
	if g >= gears.size():
		return limiter
	var key := hash([g, limiter, gears, torque]) # the gauges ask many times a frame, and the search below is long
	if not _best.has(key):
		_best[key] = _find_shift_rpm(g)
	return _best[key]

func _find_shift_rpm(g: int) -> float:
	var rpm := limiter * 0.6
	while rpm < limiter - 100.0:
		var drop := gears[g] / gears[g - 1]
		if torque_at(rpm) <= torque_at(rpm * drop) * drop:
			break
		rpm += 25.0
	return rpm
