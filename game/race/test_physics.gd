extends SceneTree
## Run: godot --headless --path game --script res://race/test_physics.gd
## Checks the physics against the targets in GDD.md section 4.

const DT := 1.0 / 120.0
var failed := 0

func check(ok: bool, what: String) -> void:
	print("  ok   " if ok else "  FAIL ", what)
	if not ok:
		failed += 1

## Drives with the AI and returns {t60, t201, t402, trap, sim}
## thumb: 0 = let the AI work the throttle, 1 = floor it and never lift
func run(spec: CarSpec, skill := 1.0, seed_value := 1, launch := 0.0, dt := DT, thumb := 0.0) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var sim := CarSim.new(spec)
	var ai := AiDriver.new(sim, skill, rng)
	if launch > 0.0:
		ai._launch_rpm = launch
	for i in int(3.0 / dt): # staging
		ai.update(dt, -1.0)
		sim.step(dt)
	var t := 0.0
	var out := {sim = sim, t60 = 0.0, t201 = 0.0}
	while sim.x < 402.3 and t < 40.0:
		ai.update(dt, t)
		if thumb > 0.0: sim.throttle = thumb
		sim.step(dt)
		t += dt
		if not out.t60 and sim.x >= 18.3: out.t60 = t
		if not out.t201 and sim.x >= 201.2: out.t201 = t
	out.t402 = t
	out.trap = sim.v * 3.6
	return out

## A generic well-geared rear/all-wheel drive car for checking the class table.
func build(hp: float, kg: float) -> CarSpec:
	var s := CarSpec.new()
	s.drive = CarSpec.Drive.ALL
	s.driven_load = 1.0
	s.mass = kg + 75.0
	s.limiter = 7500.0
	var peak := hp * 745.7 / (6800.0 / CarSim.RPM)
	s.torque = PackedVector2Array([Vector2(600, peak * .5), Vector2(3000, peak), Vector2(5000, peak * 1.12), Vector2(6800, peak), Vector2(7500, peak * .8)])
	s.launch_rpm = 4500.0
	s.clutch_torque = peak * 2.5
	s.wheel_radius = 0.32
	s.wheel_inertia = 4.0
	s.tire_grip = clampf(0.9 + hp / 600.0, 0.9, 2.6) # fast classes run sticky tires
	var top := 234.0 * pow(hp / (s.mass * 2.2046), 1.0 / 3.0) * 0.447 * 1.05 # finish near the top of 5th
	s.final_drive = 4.0
	var fifth := 7200.0 / CarSim.RPM / (top / s.wheel_radius) / s.final_drive
	for k in [3.3, 2.1, 1.5, 1.2, 1.0]:
		s.gears.append(fifth * k)
	return s

func _init() -> void:
	var car: CarSpec = load("res://data/corsetta.tres")
	print("Corsetta, flawless driver:")
	var best := run(car)
	print("  60ft %.2f  1/8 %.2f  1/4 %.2f at %.0f km/h" % [best.t60, best.t201, best.t402, best.trap])
	check(absf(best.t402 - 19.8) < 1.6, "1/4 mile within 1.6 s of the 19.8 s target")
	check(absf(best.trap - 111.0) < 10.0, "finish speed within 10 km/h of 111")

	print("Launch:")
	var fastest := 99.0
	for rpm in range(1500, 6300, 500):
		fastest = minf(fastest, run(car, 1.0, 1, rpm).t201)
	check(best.t201 - fastest < 0.1, "launch_rpm in the data is close to the best (%.2f vs %.2f)" % [best.t201, fastest])
	var floored: float = run(car, 1.0, 1, 0.0, DT, 1.0).t201
	check(floored - best.t201 > 0.5, "flooring it costs time (%.2f vs %.2f)" % [floored, best.t201])
	var bogged: float = run(car, 1.0, 1, 1200.0).t201
	check(bogged - best.t201 > 0.3, "too few revs cost time (%.2f vs %.2f)" % [bogged, best.t201])

	print("Skill matters:")
	var avg := {}
	for skill in [0.0, 0.5, 0.9]:
		var sum := 0.0
		for s in 12:
			sum += run(car, skill, s + 1).t201
		avg[skill] = sum / 12.0
		print("  skill %.1f: 1/8 average %.2f" % [skill, avg[skill]])
	check(avg[0.0] > avg[0.5] and avg[0.5] > avg[0.9] and avg[0.9] > best.t201, "better drivers are faster")

	print("Class table:")
	for row in [["E", 55, 900, 19.8], ["D", 150, 1100, 15.1], ["C", 300, 1150, 12.1], ["B", 600, 1200, 9.7], ["A", 1000, 1050, 7.9]]:
		var r := run(build(row[1], row[2]))
		print("  %s: %.1f s at %.0f km/h (target %.1f)" % [row[0], r.t402, r.trap, row[3]])
		check(absf(r.t402 / row[3] - 1.0) < 0.1, "class %s within 10%%" % row[0])

	print("The cars on tired tires:")
	for id in ["corsetta", "swallow", "gulf", "alba", "civet", "audax", "bayern", "loganov", "volta", "trabent", "semyorka", "klassik", "oktavia", "passage", "fiver", "audax6", "avantgard", "julietta", "imprezza", "bokster", "neo", "evo"]:
		var s: CarSpec = load("res://data/%s.tres" % id)
		var hp := 0.0
		for p in s.torque: hp = maxf(hp, p.x * p.y / 7023.0)
		var target := 5.825 * pow(s.mass * 2.2046 / hp, 1.0 / 3.0)
		var r := run(s)
		var quickest := 99.0
		for rpm in range(1200, int(s.limiter) - 200, 400):
			quickest = minf(quickest, run(s, 1.0, 1, rpm).t201)
		print("  %-9s %3.0f hp: 60ft %.2f  1/8 %.2f  1/4 %.2f (%+.0f%%), floored %.2f, best possible %.2f" % [id, hp, r.t60, r.t201, r.t402, (r.t402 / target - 1.0) * 100.0, run(s, 1.0, 1, 0.0, DT, 1.0).t201, quickest])
		check(r.t402 / target < 1.17 + maxf(hp - 150.0, 0.0) * 0.0006 and r.t402 / target > 0.95, "%s is believable" % id)
		check(r.t201 - quickest < 0.15, "its green launch zone is a good one")
		var staged := CarSim.new(s)
		staged.throttle = staged.half_gas()
		for i in 360:
			staged.step(DT)
		check(absf(staged.rpm() - s.launch_rpm) < 300.0, "the launch key holds %.0f rpm, wanted %.0f" % [staged.rpm(), s.launch_rpm])

	print("Going down a gear:")
	var times := []
	for rescue in [false, true]: # third gear far too early
		var sim := CarSim.new(car)
		sim.throttle = 0.5
		for i in 240: sim.step(DT)
		sim.shift_up()
		sim.throttle = 0.6
		var t := 0.0
		while sim.x < 201.2:
			if sim.gear == 1 and sim.v > 6.0: sim.shift_up()
			elif sim.gear == 2 and sim.v > 7.0 and t < 6.0: sim.shift_up()
			elif rescue and sim.gear == 3 and t > 6.0 and sim.v < 12.0: sim.shift_down()
			elif sim.gear == 2 and t > 6.0 and sim.rpm() > car.shift_rpm(2): sim.shift_up()
			if t > 3.0: sim.throttle = 1.0
			sim.step(DT)
			t += DT
		times.append(t)
		check(sim.over_rev == 0.0, "nothing gets hurt")
	check(times[1] < times[0] - 0.2, "it saves a run after shifting too early (%.2f instead of %.2f)" % [times[1], times[0]])
	var quick := CarSim.new(car)
	quick.gear = 3
	quick.v = 28.0
	quick._ww = 28.0 / car.wheel_radius
	quick._we = quick._ww * car.gears[2] * car.final_drive
	quick.throttle = 1.0
	quick.shift_down()
	quick.shift_down() # still busy with the first one
	check(quick.gear == 2 and quick.over_rev > 0.1, "at 100 km/h second gear is %.0f%% too much" % (quick.over_rev * 100.0))
	var most := 0.0
	for i in 120:
		quick.step(DT)
		most = maxf(most, quick.rpm())
	check(most > car.limiter * 1.08 and quick.v < 28.0, "the wheels drag the engine to %.0f rpm, and the car slows down" % most)

	print("Boost:")
	var evo := CarSim.new(load("res://data/evo.tres"))
	evo.gear = 3
	evo.throttle = 1.0
	evo._we = 1200.0 / CarSim.RPM
	var low := evo.boost()
	evo._we = 4500.0 / CarSim.RPM
	check(low < 0.2 and absf(evo.boost() - evo.spec.boost) < 0.01, "%.1f bar at 1200 rpm, %.1f at 4500" % [low, evo.boost()])
	evo.throttle = 0.0
	check(evo.boost() < -0.5 and CarSim.new(car).spec.boost == 0.0, "vacuum with a closed throttle, and no gauge without a turbo")

	var fine := run(car, 1.0, 1, 0.0, DT / 2.0)
	check(absf(fine.t402 - best.t402) < 0.05, "half the time step gives the same result (%.3f vs %.3f)" % [fine.t402, best.t402])
	print("FAILED: %d" % failed if failed else "ALL OK")
	quit(1 if failed else 0)
