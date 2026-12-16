extends Node
## One drag race: builds the street, runs the lights, the two cars and the time slip.
## Touch: right thumb = gas (slide up for more), left thumb = GO / shift.
## Keyboard: Up or W = full gas, Down or S = launch revs on the line and half gas after that, Space = GO / shift, Enter = again, Escape = pause.

const LANE := 2.0
const PITCH := 16.0 ## low enough to see the buildings, high enough to see roofs and hoods
const BLOCKS := preload("res://models/blocks.glb")

enum State { STAGING, RACING, DONE }

var state := State.STAGING
var player: CarSim
var rival: CarSim
var clock := 0.0 ## seconds since green; negative while the lights count down
var foul := false
var distance := 201.168 ## 1/8 mile, or 1/4 for the bigger names

var _ai: AiDriver
var _ideal := {} ## splits of a flawless run, for "where you lost time"
var _me := {}
var _him := {}
var _foe: Dictionary ## tonight's rival from garage.json
var _failure := {} ## what breaks in this run, if anything
var _broken := false
var _last_shift := 0
var _shifts: Array[String] = []
var _message_time := 0.0
var _rng := RandomNumberGenerator.new()
var _coach := false ## explains the controls during the first two races
var _steady := 0.0 ## how long a beginner has held good revs

var _view := PixelView.new()
var _world := _view.world
var _camera := _view.camera
var _lead := 1.0
var _bulbs: Array[MeshInstance3D] = []
var _fans: Array[Node3D] = []
var _hud := Hud.new()
var _talk := Talk.new()
var _menu := Menu.new()
var _player_view: CarView
var _rival_view: CarView

func _ready() -> void:
	process_priority = 1 # the cars move first, then the camera follows. The other way round they jitter.
	_rng.randomize()
	_foe = Game.info.rivals[Game.rival]
	distance = Game.distance()
	add_child(_view)
	add_child(_hud)
	add_child(_talk)
	_menu.heading = "PAUSED"
	_menu.theme = Menu.look()
	add_child(_menu)

	_build_street()
	_player_view = CarView.new(Game.data.model, Game.colors(Game.data.color), 1.0, Game.data)
	_rival_view = CarView.new(_foe.model, Game.colors(_foe.paint), 0.35, Game.rival_state(_foe))
	_player_view.position.z = LANE
	_rival_view.position.z = -LANE
	_world.add_child(_player_view)
	_world.add_child(_rival_view)
	_camera.rotation_degrees.x = -PITCH

	_hud.distance = distance
	_hud.shift_pressed.connect(_shift)
	_hud.again_pressed.connect(restart)
	_hud.home_pressed.connect(_go_home)
	_hud.pause_pressed.connect(_pause)
	_menu.closed.connect(func() -> void:
		get_tree().paused = false
		_hud.show())
	_hud.rival_name = _foe.name
	restart()

## Stopping early is free, until something breaks: from then on the race counts as lost.
func _pause() -> void:
	if state == State.DONE:
		return
	_hud.release()
	_hud.hide()
	_menu.choices = [["GIVE UP AND GO HOME", _give_up]] if _broken else [["RESTART RACE", restart], ["BACK TO GARAGE", _go_home]]
	get_tree().paused = true
	_menu.open()

func _give_up() -> void:
	Game.after_race(player, false, 0.0, _failure)
	_go_home()

func _go_home() -> void:
	get_tree().change_scene_to_file("res://garage/garage.tscn")

func restart() -> void:
	if Game.can_race():
		return _go_home()
	player = CarSim.new(Game.spec(), Game.surface())
	rival = CarSim.new(Game.rival_spec(), Game.surface())
	_ideal = Game.flawless(player.spec, distance, Game.surface())
	_failure = Game.roll_failure()
	_broken = false
	_ai = AiDriver.new(rival, _foe.skill, _rng)
	_player_view.sim = player
	_rival_view.sim = rival
	_hud.sim = player
	_hud.rival = rival
	_hud.slip = []
	_hud.lights = 0
	_hud.release()
	_me = {}
	_him = {}
	_shifts = []
	foul = false
	state = State.STAGING
	# Time to find your revs, then three ambers half a second apart
	clock = -2.0 - _rng.randf_range(1.0, 2.2)
	_coach = Game.data.races < 2
	_steady = 0.0
	_lead = 1.0
	_say("Hold revs in the green zone, GO on green" if Game.surface() == 1.0 else Game.district.weather[Game.data.weather[0]].text + ". Easy on the gas", 60.0)

func _physics_process(dt: float) -> void:
	var lights := _hud.lights
	if _coach:
		_teach(dt)
	if not _coach or _steady >= 1.0:
		clock += dt
	var key := 1.0 if Input.is_physical_key_pressed(KEY_UP) or Input.is_physical_key_pressed(KEY_W) else player.half_gas() if Input.is_physical_key_pressed(KEY_DOWN) or Input.is_physical_key_pressed(KEY_S) else 0.0
	player.throttle = maxf(key, _hud.thumb)
	_ai.update(dt, clock)
	if state == State.STAGING:
		_hud.lights = 5 if foul else clampi(int(floor((clock + 2.0) / 0.5)), 0, 3)
		if clock >= 0.0:
			state = State.RACING
			if not foul:
				_hud.lights = 4
	if _hud.lights != lights and _hud.lights > 0:
		Game.play("foul" if _hud.lights == 5 else "go" if _hud.lights == 4 else "beep")
	_drive(player, _me, dt)
	_drive(rival, _him, dt)
	if _failure and not _broken and player.x > _failure.at * distance:
		_break()
	if state != State.RACING:
		return
	if _me.has("finish") and (_him.has("finish") or clock > _me.finish + 2.5):
		_finish()
	elif _broken and _him.has("finish") and (player.v < 0.5 or clock > _him.finish + 4.0):
		_finish()

## One step at a time. The lights wait until a beginner holds good revs.
func _teach(dt: float) -> void:
	var phone := OS.has_feature("mobile")
	var goal := player.spec.launch_rpm
	if player.spec.launch_control > 0.0:
		goal = minf(goal, player.spec.launch_control)
	var off := player.rpm() - goal
	var text := ""
	_hud.point = ""
	if state == State.STAGING and not foul:
		_hud.point = "gas"
		if off < -700.0:
			text = "Slide your thumb up the GAS bar" if phone else "Hold S, or drag up the GAS bar"
		elif off > 700.0:
			text = "Too much. Needle in the GREEN"
		else:
			_steady += dt
			text = "Good, hold it there..." if _steady < 1.0 else "Wait for the green light"
	elif state == State.RACING and player.gear == 0:
		_hud.point = "go"
		text = "GREEN! TAP GO" if phone else "GREEN! PRESS SPACE"
	elif state == State.RACING and not _me.has("finish"):
		if player.gear < player.spec.gears.size() and player.rpm() > player.spec.shift_rpm(player.gear) - 250.0 and not player.shifting():
			_hud.point = "go"
			text = "SHIFT NOW!" if phone else "SHIFT NOW! (Space)"
		elif player.slip > 0.25:
			_hud.point = "gas"
			text = "Wheelspin. Less gas!"
		elif player.throttle < 0.9 and player.v > 6.0:
			_hud.point = "gas"
			text = "Full gas!" if phone else "Full gas! Hold W"
		elif _message_time < 0.0:
			text = "Shift when the needle is in the green"
	if text:
		_say(text, 0.1)

## The weakest part gives up, and the car has to deal with it.
func _break() -> void:
	_broken = true
	var s := player.spec
	match _failure.slot:
		"tires":
			s.tire_grip *= 0.35
			s.rolling *= 8.0
		"clutch":
			s.clutch_torque *= 0.15
		"gearbox", "shafts":
			s.clutch_torque = 0.0
		_: # engine or belt
			for i in s.torque.size():
				s.torque[i] = Vector2(s.torque[i].x, 0.0)
	Game.play("bang")
	_say("%s FAILED!" % Game.info.slots[_failure.slot].to_upper(), 4.0)

## Steps one car and records its splits.
func _drive(sim: CarSim, splits: Dictionary, dt: float) -> void:
	if splits.has("finish"):
		sim.throttle = 0.0
		sim.v = maxf(sim.v - 5.0 * dt, 0.0)
	sim.step(dt)
	for mark in [["launch", 20.0], ["hundred", 100.0], ["finish", distance]]:
		if not splits.has(mark[0]) and sim.x >= mark[1]:
			splits[mark[0]] = clock - (sim.x - mark[1]) / maxf(sim.v, 0.1)
			splits["speed"] = sim.v * 3.6

func _shift() -> void:
	if state == State.DONE or _me.has("finish"):
		return
	if player.gear == 0:
		player.shift_up()
		_me.reaction = clock
		if clock < 0.0:
			foul = true
			_say("RED LIGHT! Too early", 2.5)
		else:
			_say("%.3f reaction" % clock, 1.5)
		return
	var before := player.gear
	player.shift_up()
	if player.gear != before:
		Game.play("shift")
		if player.last_shift == "perfect":
			Game.play("perfect")
		_shifts.append(player.last_shift)
		_say(player.last_shift.to_upper() + (" SHIFT" if player.last_shift != "good" else " shift"), 0.9)

func _unhandled_key_input(event: InputEvent) -> void:
	if not event.pressed or event.echo:
		return
	if event.physical_keycode == KEY_SPACE:
		_shift()
	elif event.physical_keycode == KEY_ENTER and state == State.DONE:
		restart()
	elif event.physical_keycode == KEY_ESCAPE:
		_pause()

func _say(text: String, seconds: float) -> void:
	_hud.message = text
	_message_time = seconds

func _finish() -> void:
	state = State.DONE
	var rival_time: float = _him.get("finish", INF)
	var out := not _me.has("finish") # broke down on the way
	var won: bool = not foul and not out and _me.finish < rival_time
	var run_time: float = 0.0 if out else _me.finish - _me.reaction
	var record_key := "best" if distance == Game.EIGHTH else "best_quarter"
	var old_best: float = Game.data[record_key]
	var prize := Game.after_race(player, won, 0.0 if foul else run_time, _failure if _broken else {})
	var record: bool = Game.data[record_key] != old_best
	Game.play("cheer" if won else "bad")
	Game.play("cash")
	_hud.point = ""
	_after_words(won)
	_hud.can_repeat = Game.can_race() == ""
	_hud.slip_title = "RED LIGHT, YOU LOSE" if foul else "NUMBER %d IS YOURS!" % Game.my_rank() if Game.climbed else "YOU WIN" if won else "YOU BROKE DOWN" if out else "%s WINS" % _foe.name.to_upper()
	_hud.slip_color = Hud.GREEN if won else Hud.RED
	if out:
		_hud.slip = [
			["Broken", Game.info.slots[_failure.slot], "", Hud.INK],
			["Got to", "%.0f m" % player.x, "", Hud.INK],
			[_foe.name, "%.2f s" % (rival_time - _ai.reaction), "", Hud.INK],
			["Prize", "€%d" % prize, "crowd: €%d" % Game.crowd if Game.crowd else "", Hud.INK],
		]
		_hud.advice = "That part was worn or pushed too hard. Fix it at home, or ask Ferdi for a free patch-up."
		_hud.release()
		return

	# Compare every phase with a flawless run in the same car
	var launch: float = _me.launch - _me.reaction - _ideal.launch
	var shifts := player.shift_loss + maxf(player.limiter_time - _ideal.limiter, 0.0)
	var rest := maxf(run_time - _ideal.finish - launch - shifts, 0.0)
	var loss := func(t: float) -> Array:
		return ["+%.2f s" % maxf(t, 0.0), Color("2f7a3a") if t < 0.1 else Color("a8761c") if t < 0.3 else Color("b03028")]
	var rows := [
		["Reaction", "%.3f s" % _me.reaction] + loss.call(absf(_me.reaction)),
		["First 20 m", "%.2f s" % (_me.launch - _me.reaction)] + loss.call(launch),
		["Shifts", " ".join(_shifts.map(func(s: String) -> String: return {perfect = "★", good = "●", early = "▼", late = "▲"}[s]))] + loss.call(shifts),
		["100 m", "%.2f s" % (_me.hundred - _me.reaction), "", Hud.INK],
		["%s mile, %.0f km/h" % ["1/8" if distance == Game.EIGHTH else "1/4", _me.speed], "%.2f s" % run_time] + loss.call(run_time - _ideal.finish),
		[_foe.name, "%.2f s" % (rival_time - _ai.reaction) if rival_time < INF else "still driving", ("%.2f behind" if rival_time > _me.finish else "%.2f ahead") % absf(rival_time - _me.finish) if rival_time < INF else "", Hud.INK],
		["Your best", "%.2f s" % Game.data[record_key] if Game.data[record_key] else "-", "NEW!" if record else "", Color("2f7a3a")],
		["Prize", "€%d" % prize, "crowd: €%d" % Game.crowd if Game.crowd else "", Hud.INK],
	]
	_hud.slip = rows
	_hud.advice = _advice(launch, shifts, rest)
	_hud.release()

## What they have to say about it, once per person and result.
func _after_words(won: bool) -> void:
	var lines: Array = Game.tell(("beaten " if won else "lost to ") + _foe.id, _foe.beaten if won else _foe.wins)
	if lines:
		await get_tree().create_timer(1.6).timeout
		await _talk.play(lines)

func _advice(launch: float, shifts: float, rest: float) -> String:
	if foul:
		return "You left before the green light. Wait for it, then tap GO."
	if _broken:
		return "Your %s failed on the way. Fix it at home, or ask Ferdi for a free patch-up." % Game.info.slots[_failure.slot].to_lower()
	var reaction: float = _me.reaction
	var worst := maxf(maxf(reaction - 0.2, launch), maxf(shifts, rest))
	if worst < 0.12 and _him.get("finish", INF) < _me.finish:
		return "Clean run, but %s" % ("the light caught you out. Tap GO a touch sooner." if _me.finish - _me.reaction < _him.finish - _ai.reaction else "%s has the faster car. Time to wrench." % _foe.name)
	if worst < 0.12:
		return "Clean run. From here, only a better car makes you faster."
	if worst == launch or worst == rest:
		if player.spin_time > _ideal.spin + 0.4:
			return "Wheelspin cost you the most. Ease off the gas when it shows red, then squeeze it back on."
		return "Slow off the line. Launch with the needle in the green and give it more gas."
	if worst == shifts:
		if player.limiter_time > 0.3:
			return "You sat on the rev limiter. Shift when the light turns green."
		return "Your shifts cost you the most. Wait for the green mark on the dial."
	return "Slow reaction. Watch the third amber, green comes half a second later."

func _process(dt: float) -> void:
	_message_time -= dt
	if _message_time < 0.0 or (state == State.RACING and player.gear == 0):
		_hud.message = "GO! GO! GO!" if state == State.RACING and player.gear == 0 and not _coach else _hud.message if _message_time >= 0.0 else ""
	for i in _bulbs.size():
		# bulbs: 0 red, 1-3 amber, 4 green
		var on := (i == 0 and _hud.lights == 5) or (i in [1, 2, 3] and _hud.lights < 4 and i <= _hud.lights) or (i == 4 and _hud.lights == 4)
		_bulbs[i].get_surface_override_material(0).emission_enabled = on
	for i in _fans.size(): # some of them jump when the cars go past
		var near := state != State.STAGING and i % 3 != 1 and absf(_fans[i].position.x - player.x) < 16.0 and player.gear > 0
		_fans[i].position.y = 0.11 + (absf(sin(Time.get_ticks_msec() / 130.0 + i * 1.7)) * 0.16 if near else 0.0)
	# The camera looks further ahead and pulls back as the car gets faster
	var speed := clampf(player.v / 30.0, 0.0, 1.0)
	var ahead := lerpf(1.2, 4.6, speed)
	_lead = ahead if absf(ahead - _lead) < 0.01 else lerpf(_lead, ahead, minf(dt * 2.0, 1.0))
	var far := lerpf(13.5, 16.0, speed)
	var aim := deg_to_rad(PITCH + 1.0) # keeps the cars just above the dials
	_camera.position = Vector3(_player_view.position.x + _lead, 0.7 + far * sin(aim), LANE + far * cos(aim))

# --- Street -----------------------------------------------------------------

func _build_street() -> void:
	var kit := BLOCKS.instantiate()
	PixelView.dress(kit)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	var put := func(part: String, pos: Vector3, turn := 0.0) -> Node3D:
		var n: Node3D = kit.find_child(part, true, false).duplicate()
		n.position = pos
		n.rotation.y = turn
		_world.add_child(n)
		return n

	var x := -80.0
	while x < distance + 160.0:
		put.call("street", Vector3(x, 0, 0))
		x += 40.0
	x = -60.0
	while x < distance + 160.0:
		put.call("skyline", Vector3(x, 0, -58.0))
		x += 120.0
	x = -60.0
	while x < distance + 130.0: # far side: buildings, garages, a kiosk
		var pick := rng.randi_range(0, 4)
		var part: String = ["block_a", "block_b", "block_c", "garages", "kiosk"][pick]
		var width: float = [33.0, 27.0, 18.0, 18.5, 9.0][pick]
		var building: Node3D = put.call(part, Vector3(x + width / 2.0, 0.05, [-16.5, -15.8, -17.5, -14.0, -14.2][pick]))
		if part == "kiosk":
			var shine := OmniLight3D.new()
			shine.position = Vector3(-0.6, 1.9, 2.0)
			shine.light_color = Color(1.0, 0.82, 0.5)
			shine.light_energy = 3.0
			shine.omni_range = 8.0
			building.add_child(shine)
		if pick >= 3:
			put.call("block_c", Vector3(x + width / 2.0, 0, -30.0))
		var gap := rng.randf_range(4.0, 8.0)
		put.call(["bush", "cabinet", "billboard_tuner", "bush", "billboard_tires"][rng.randi() % 5], Vector3(x + width + gap / 2.0, 0.05, -14.6))
		x += width + gap
	x = -50.0
	while x < distance + 130.0: # lamps every 20 m give the sense of speed
		put.call("lamp", Vector3(x, 0, -5.4))
		var glow := OmniLight3D.new()
		glow.position = Vector3(x, 5.6, -2.6)
		glow.light_color = Color(1.0, 0.66, 0.32)
		glow.light_energy = 9.0
		glow.omni_range = 11.0
		glow.distance_fade_enabled = true
		glow.distance_fade_begin = 45.0
		_world.add_child(glow)
		if rng.randf() < 0.6:
			put.call("tree" if rng.randf() < 0.6 else "tree_autumn", Vector3(x + rng.randf_range(5.0, 15.0), 0.05, -rng.randf_range(10.6, 11.3)), rng.randf() * TAU)
		var extra: String = ["", "bins", "bench", "couch", "moped", "cabinet", "road_sign", "bus_stop", ""][rng.randi() % 9]
		if extra and (x < -12.0 or x > 8.0): # the start belongs to the crowd
			put.call(extra, Vector3(x + rng.randf_range(6.0, 14.0), 0.05 if extra == "bins" else 0.11, {"bins": -10.9, "road_sign": -6.3, "bench": -6.1, "bus_stop": -6.4}.get(extra, -5.9)))
		if rng.randf() < 0.6:
			var kind: String = Game.cars.keys()[rng.randi() % Game.cars.size()]
			var paints: Array = Game.cars[kind].colors
			var parked := CarView.new(kind, Game.colors(paints[rng.randi() % paints.size()]), 0.0)
			parked.position = Vector3(x + rng.randf_range(6.0, 14.0), 0.05, -8.6)
			parked.rotation.y = PI / 2.0 if rng.randf() < 0.75 else -PI / 2.0
			_world.add_child(parked)
		x += 20.0
	for i in 13: # the crowd at the start
		_fans.append(put.call("fan_%d" % (i * 7 % 10), Vector3(-8.6 + i * 1.15 + rng.randf() * 0.5, 0.11, -rng.randf_range(4.8, 6.2)), rng.randf_range(-0.5, 0.5)))
	for i in 5: # and a few at the finish
		_fans.append(put.call("fan_%d" % (i * 3 % 10), Vector3(distance + 1.5 + i * 1.4 + rng.randf() * 0.5, 0.11, -rng.randf_range(4.8, 6.0)), rng.randf_range(-0.8, 0.2)))

	put.call("start_line", Vector3.ZERO)
	put.call("finish_line", Vector3(distance, 0, 0))
	for side in [-5.0, 5.0]:
		put.call("finish_flag", Vector3(distance, 0.1, side))
	var tree: Node3D = put.call("start_light", Vector3(4.2, 0.1, -4.9), -0.35)
	for i in 5:
		var bulb: MeshInstance3D = tree.find_child("bulb_%d" % i, true, false)
		var m := StandardMaterial3D.new()
		m.albedo_color = [Color("5a1c1c"), Color("5a421e"), Color("5a421e"), Color("5a421e"), Color("1c4a28")][i]
		m.emission = [Color("ff3020"), Color("ffa020"), Color("ffa020"), Color("ffa020"), Color("30ff60")][i]
		m.emission_energy_multiplier = 3.0
		bulb.set_surface_override_material(0, m)
		_bulbs.append(bulb)
	kit.free()

	match Game.data.weather[0]:
		"cold":
			_view.mood(Color("6c7c98"), Color("9cb0dc"), 1.0, Color("c4d4ff"), 1.2, 0.010)
		"damp":
			_view.mood(Color("3c465a"), Color("7484ac"), 0.85, Color("98a8cc"), 0.7, 0.014)
			_view.wet(_world)
			_view.rain(true)
		_:
			_view.mood(Color("5a6880"), Color("8a9cc4"), 0.9, Color("b4c4e8"), 1.1) # overcast dusk
	_view.sun.rotation_degrees = Vector3(-52, 28, 0)
	_view.hum("rain" if Game.data.weather[0] == "damp" else "night")
