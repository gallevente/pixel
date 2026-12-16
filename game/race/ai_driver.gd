class_name AiDriver extends RefCounted
## Drives a CarSim with human mistakes. skill 1.0 = flawless, 0.0 = first day with a licence.

var reaction: float
var _sim: CarSim
var _rng: RandomNumberGenerator
var _skill: float
var _launch_rpm: float
var _slip_target: float
var _next_shift: float

func _init(sim: CarSim, skill: float, rng: RandomNumberGenerator) -> void:
	_sim = sim
	_skill = skill
	_rng = rng
	var miss := 1.0 - skill
	reaction = 0.0 if skill >= 1.0 else 0.18 + miss * absf(rng.randfn(0.25, 0.2))
	_launch_rpm = clampf(sim.spec.launch_rpm + miss * rng.randfn(0.0, 1800.0), 1500.0, sim.spec.limiter - 300.0)
	_slip_target = 0.1 + miss * rng.randf_range(0.0, 0.8)
	_pick_shift()

func update(dt: float, since_green: float) -> void:
	if _sim.gear == 0:
		_sim.throttle = inverse_lerp(_sim.spec.idle, _sim.spec.limiter, _launch_rpm)
		if since_green >= reaction:
			_sim.shift_up()
			_pick_shift()
		return
	# Ease off as the tires start to spin, squeeze back on when they grip
	var wanted := clampf(1.0 - (_sim.slip - _slip_target) * 5.0, 0.15, 1.0)
	_sim.throttle = move_toward(_sim.throttle, wanted, dt * 8.0)
	# Nitrous only helps while the tires have grip to spare
	_sim.nitro = _sim.gear >= 2 and wanted > 0.95 and _sim.rpm() > _sim.nitro_floor() + 200.0
	# Revs from wheelspin or a slipping clutch don't count as a reason to shift
	if _sim.rpm() >= _next_shift and _sim.road_rpm() > _next_shift * 0.7 and not _sim.shifting():
		_sim.shift_up()
		_pick_shift()

func _pick_shift() -> void:
	var spec := _sim.spec
	var best := spec.shift_rpm(maxi(_sim.gear, 1))
	_next_shift = minf(best + (1.0 - _skill) * _rng.randfn(-300.0, 900.0), spec.limiter - 40.0)
