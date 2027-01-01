extends Node
## One drag race: the lights, the two cars, the weather and the time slip. The street comes from street.gd.
## Touch: right thumb = gas (slide up for more), left thumb = GO / shift, and the small button next to it = one gear down.
## Keyboard: Up or W = full gas, Down or S = launch revs on the line and half gas after that, Space = GO / shift, Left or A = one gear down, Right or D = nitrous, Enter = again, Escape = pause.

const LANE := 2.0
const PITCH := 16.0 ## low enough to see the buildings, high enough to see roofs and hoods
const RIVER_PITCH := 10.0 ## in the Harbour: at 16 the top of the screen is the horizon, and there would be no other side

enum State { STAGING, RACING, DONE }

var state := State.STAGING
var player: CarSim
var rival: CarSim
var clock := 0.0 ## seconds since green; negative while the lights count down
var foul := false
var distance := 201.168 ## 1/8, 1/4 or 1/2 mile

var _ai: AiDriver
var _ideal := {} ## splits of a flawless run, for "where you lost time"
var _me := {}
var _him := {}
var _foe: Dictionary ## tonight's rival, from the file of the district
var _turn := {} ## the weather changes on the way: {at = minute of the night, to = kind, x = metres from the start}
var _failure := {} ## what breaks in this run, if anything
var _broken := false
var _last_shift := 0
var _shifts: Array[String] = []
var _message_time := 0.0
var _rng := RandomNumberGenerator.new()
var _coach := false ## explains the controls during the first two races
var _steady := 0.0 ## how long a beginner has held good revs
var _keys := false ## this one is for the cars
var _pitch := PITCH
var _hiss: AudioStreamPlayer

var _view := PixelView.new()
var _world := _view.world
var _camera := _view.camera
var _lead := 1.0
var _street: Street
var _hud := Hud.new()
var _talk := Talk.new()
var _menu := Menu.new()
var _player_view: CarView
var _rival_view: CarView

func _ready() -> void:
	process_priority = 1 # the cars move first, then the camera follows. The other way round they jitter.
	_rng.randomize()
	_foe = Game.foe()
	distance = Game.distance()
	add_child(_view)
	add_child(_hud)
	add_child(_talk)
	_menu.heading = "PAUSED"
	_menu.theme = Menu.look()
	add_child(_menu)

	_keys = not Game.data.bet.is_empty()
	_street = Street.new(_world, Game.district_of(Game.rival).id, _foe.get("road", "asphalt"), distance)
	_pitch = RIVER_PITCH if _street.river else PITCH
	_view.sun.rotation_degrees = Vector3(-52, 28, 0)
	_player_view = CarView.new(Game.data.model, Game.colors(Game.data.color), 1.0, Game.data)
	_rival_view = CarView.new(_foe.model, Game.colors(_foe.paint), 0.35, Game.rival_state(_foe))
	_player_view.position.z = LANE
	_rival_view.position.z = -LANE
	_world.add_child(_player_view)
	_world.add_child(_rival_view)
	_camera.rotation_degrees.x = -_pitch
	if Game.road().get("loose", false):
		for car in [_player_view, _rival_view]:
			car.dusty()

	_hud.distance = distance
	_hud.shift_pressed.connect(_shift)
	_hud.down_pressed.connect(_shift_down)
	_hud.again_pressed.connect(restart)
	_hud.home_pressed.connect(_go_home)
	_hud.pause_pressed.connect(_pause)
	_menu.closed.connect(func() -> void:
		get_tree().paused = false
		_hud.show())
	_hud.rival_name = _foe.name
	_hud.keys = _keys
	_hiss = AudioStreamPlayer.new()
	_hiss.stream = load("res://sounds/nitro.wav")
	add_child(_hiss)
	restart()

## Stopping early is free, until something breaks: from then on the race counts as lost.
func _pause() -> void:
	if state == State.DONE:
		return
	_hud.release()
	_hud.hide()
	_menu.choices = [["GIVE UP: THE CAR IS LOST", _give_up]] if _keys else [["GIVE UP AND GO HOME", _give_up]] if _broken or player.over_rev > 0.0 else [["RESTART RACE", restart], ["BACK TO GARAGE", _go_home]]
	get_tree().paused = true
	_menu.open()

func _give_up() -> void:
	Game.after_race(player, false, 0.0, _failure if _broken else {})
	_go_home()

func _go_home() -> void:
	get_tree().change_scene_to_file("res://garage/garage.tscn")

func restart() -> void:
	if Game.can_race():
		return _go_home()
	player = CarSim.new(Game.on_road(Game.spec()), Game.grip_tonight(true))
	rival = CarSim.new(Game.on_road(Game.rival_spec()), Game.grip_tonight(false))
	_turn = {}
	var later: float = Game.data.minute + Game.RACE_MINUTES
	for turn in Game.data.turns[0]:
		if turn.at > Game.data.minute and turn.at < later:
			_turn = {to = turn.to, x = _rng.randf_range(0.15, 0.5) * distance}
			player.turn = {at = _turn.x, grip = Game.grip_tonight(true, Game.rival, later)}
			rival.turn = {at = _turn.x, grip = Game.grip_tonight(false, Game.rival, later)}
	_mood(Game.sky(), Game.wetness())
	_ideal = Game.flawless(player.spec, distance, player.surface, player.turn)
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
	var road := Game.road()
	_say("One try. For the cars" if _keys else "Hold revs in the green zone, GO on green" if player.surface == 1.0 else "%s. Easy on the gas" % road.name if road.has("text") and Game.wetness() < 0.2 else Game.district.weather[Game.sky()].text if Game.sky() != "dry" else "The road is still wet", 60.0)

func _physics_process(dt: float) -> void:
	var lights := _hud.lights
	if _coach:
		_teach(dt)
	if not _coach or _steady >= 1.0:
		clock += dt
	var key := 1.0 if Input.is_physical_key_pressed(KEY_UP) or Input.is_physical_key_pressed(KEY_W) else player.half_gas() if Input.is_physical_key_pressed(KEY_DOWN) or Input.is_physical_key_pressed(KEY_S) else 0.0
	player.throttle = maxf(key, _hud.thumb)
	var bangs := player.backfire
	player.nitro = _hud.nitro or Input.is_physical_key_pressed(KEY_RIGHT) or Input.is_physical_key_pressed(KEY_D)
	if not _him.has("finish"):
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
	if _failure and not _broken and player.x > _failure.at * distance and (not _failure.get("nitro", false) or player.nitro_used > 0.3):
		_break()
	if player.backfire > bangs and _message_time < 0.8: # once per press is enough
		Game.play("bang", 0.6)
		_say("TOO EARLY! Not below %d rpm" % snappedi(int(player.nitro_floor()), 100), 1.4)
	if player.spraying():
		if not _hiss.playing:
			_hiss.play()
		_hiss.volume_linear = 1.0
	elif _hiss.playing: # the rest of the gas leaves the pipe
		_hiss.volume_linear = maxf(_hiss.volume_linear - dt * 7.0, 0.0)
		if _hiss.volume_linear == 0.0:
			_hiss.stop()
	if _turn and player.x > _turn.x:
		_turn_weather()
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

## Rain starts, gets worse or stops, for both cars at the same time.
func _turn_weather() -> void:
	var kind: String = _turn.to
	var before := Game.wetness()
	_turn = {}
	var wet: float = Game.district.weather[kind].wet
	_mood(kind, maxf(before, wet))
	_say("IT STARTS TO RAIN!" if before < 0.1 and wet > 0.0 else "IT'S POURING NOW!" if wet > before else "The rain stops", 2.5)

## Light, rain, puddles and sound for this sky.
func _mood(kind: String, wet: float) -> void:
	match kind:
		"cold":
			_view.mood(Color("6c7c98"), Color("9cb0dc"), 1.0, Color("c4d4ff"), 1.2, 0.010)
		"damp":
			_view.mood(Color("3c465a"), Color("7484ac"), 0.85, Color("98a8cc"), 0.7, 0.014)
		"storm":
			_view.mood(Color("323a4c"), Color("6c7aa4"), 1.05, Color("8c9cc4"), 0.6, 0.018)
		_:
			_view.mood(Color("5a6880"), Color("8a9cc4"), 0.9, Color("b4c4e8"), 1.1) # overcast dusk
	var raining := Game.raining(kind)
	if _street.river: # darker, and clear enough to see the other side of the Danube
		if kind == "dry":
			_view.mood(Color("46587c"), Color("7488b8"), 0.85, Color("a4b6e0"), 0.9, 0.006, 0.05)
		_view.env.fog_density *= 0.45
		var water: ShaderMaterial = _street.river.material_override
		water.set_shader_parameter("sky", _view.env.fog_light_color)
		water.set_shader_parameter("rain", wet if raining else 0.0)
	_view.wet(_world, wet > 0.15)
	_view.rain(raining, kind == "storm")
	_view.hum("rain" if raining else {blocks = "night", harbour = "harbour"}.get(Game.district_of(Game.rival).id, "factory"))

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
	if splits.has("finish") or (_broken and state == State.DONE):
		sim.throttle = 0.0
		sim.v = maxf(sim.v - splits.get("brake", 5.0) * dt, 0.0)
		if sim.v < 0.3 and not sim.parked:
			sim.park()
	sim.step(dt)
	for mark in [["launch", 20.0], ["hundred", 100.0], ["finish", distance]]:
		if not splits.has(mark[0]) and sim.x >= mark[1]:
			splits[mark[0]] = clock - (sim.x - mark[1]) / maxf(sim.v, 0.1)
			splits["speed"] = sim.v * 3.6
			splits["brake"] = maxf(5.0, sim.v * sim.v / 2.0 / Street.run_off(distance)) # nobody drives off the end of the street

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
		if Game.has("turbo"):
			Game.play("flutter", clampf(Game.data.tune.boost, 0.3, 1.0))
		if player.last_shift == "perfect":
			Game.play("perfect")
		_shifts.append(player.last_shift)
		_say(player.last_shift.to_upper() + (" SHIFT" if player.last_shift != "good" else " shift"), 0.9)

## Saves a run after shifting too early. At the wrong speed it is a money shift, and the engine pays for it.
func _shift_down() -> void:
	if state == State.DONE or _me.has("finish") or player.gear < 2 or player.shifting():
		return
	var before := player.over_rev
	player.shift_down()
	if player.over_rev > before:
		Game.play("bang")
		_say("MONEY SHIFT! The engine felt that", 2.5)
	else:
		Game.play("shift")
		_say("Down to %d" % player.gear, 0.9)

func _unhandled_key_input(event: InputEvent) -> void:
	if not event.pressed or event.echo:
		return
	if event.physical_keycode == KEY_SPACE:
		_shift()
	elif event.physical_keycode in [KEY_LEFT, KEY_A]:
		_shift_down()
	elif event.physical_keycode == KEY_ENTER and state == State.DONE and _hud.can_repeat:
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
	var record_key: String = Game.RECORDS[Game.mile()]
	var old_best: float = Game.data[record_key]
	var prize := Game.after_race(player, won, 0.0 if foul else run_time, _failure if _broken else {})
	var record: bool = Game.data[record_key] != old_best
	Game.play("cheer" if won else "bad")
	if _foe.id == "diesel":
		Game.play("horn", 0.6)
	Game.play("cash")
	_hud.point = ""
	_after_words(won)
	_hud.can_repeat = Game.can_race() == "" and not _foe.get("done", false) and not _keys
	_hud.slip_title = "RED LIGHT, YOU LOSE" if foul else "NUMBER %d IS YOURS!" % Game.my_rank() if Game.climbed else "YOU WIN" if won else "YOU BROKE DOWN" if out else "%s WINS" % _foe.name.to_upper()
	_hud.slip_color = Hud.GREEN if won else Hud.RED
	var pay := ["Prize", "€%d" % prize, "crowd: €%d" % Game.crowd if Game.crowd else "", Hud.INK]
	if _keys:
		pay = ["On the crate", "both keys", "YOURS" if won else "gone", Color("2f7a3a") if won else Color("b03028")]
	if out:
		_hud.slip = [
			["Broken", Game.info.slots[_failure.slot], "", Hud.INK],
			["Got to", "%.0f m" % player.x, "", Hud.INK],
			[_foe.name, "%.2f s" % (rival_time - _ai.reaction), "", Hud.INK],
			pay,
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
		["%s mile, %.0f km/h" % [Game.mile(), _me.speed], "%.2f s" % run_time] + loss.call(run_time - _ideal.finish),
		[_foe.name, "%.2f s" % (rival_time - _ai.reaction) if rival_time < INF else "still driving", ("%.2f behind" if rival_time > _me.finish else "%.2f ahead") % absf(rival_time - _me.finish) if rival_time < INF else "", Hud.INK],
		["Your best", "%.2f s" % Game.data[record_key] if Game.data[record_key] else "-", "NEW!" if record else "", Color("2f7a3a")],
		pay,
	]
	_hud.slip = rows
	_hud.advice = _advice(launch, shifts, rest)
	_hud.release()

## What they have to say about it, once per person and result.
func _after_words(won: bool) -> void:
	var lines: Array = Game.tell(("beaten " if won else "lost to ") + _foe.id, Game.lines_of(_foe, "beaten" if won else "wins"))
	if lines:
		await get_tree().create_timer(1.6).timeout
		await _talk.play(lines)

func _advice(launch: float, shifts: float, rest: float) -> String:
	if player.over_rev > 0.0:
		return "Money shift: you went down a gear while too fast for it. That cost the engine %d%% of its condition." % ceili(player.over_rev * Game.MONEY_SHIFT)
	if foul:
		return "You left before the green light. Wait for it, then tap GO."
	if _broken:
		return "Your %s failed on the way. Fix it at home, or ask Ferdi for a free patch-up." % Game.info.slots[_failure.slot].to_lower()
	var reaction: float = _me.reaction
	var worst := maxf(maxf(reaction - 0.2, launch), maxf(shifts, rest))
	if player.backfire > 0.1:
		return "You pressed NITRO at low revs. It bangs, and the engine pays for it. Wait for %d rpm." % snappedi(int(player.nitro_floor()), 100)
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
			return "You sat on the rev limiter. Shift when the arrow turns green."
		return "Your shifts cost you the most. Wait for the green mark on the dial."
	return "Slow reaction. Watch the third amber, green comes half a second later."

func _process(dt: float) -> void:
	_message_time -= dt
	if _message_time < 0.0 or (state == State.RACING and player.gear == 0):
		_hud.message = "GO! GO! GO!" if state == State.RACING and player.gear == 0 and not _coach else _hud.message if _message_time >= 0.0 else ""
	for i in _street.bulbs.size():
		# bulbs: 0 red, 1-3 amber, 4 green
		var on := (i == 0 and _hud.lights == 5) or (i in [1, 2, 3] and _hud.lights < 4 and i <= _hud.lights) or (i == 4 and _hud.lights == 4)
		_street.bulbs[i].get_surface_override_material(0).emission_enabled = on
	var fans := _street.fans
	for i in fans.size(): # some of them jump when the cars go past
		var near := state != State.STAGING and i % 3 != 1 and absf(fans[i].position.x - player.x) < 16.0 and player.gear > 0
		fans[i].position.y = 0.11 + (absf(sin(Time.get_ticks_msec() / 130.0 + i * 1.7)) * 0.16 if near else 0.0)
	# The camera looks further ahead and pulls back as the car gets faster
	var speed := clampf(player.v / 30.0, 0.0, 1.0)
	var ahead := lerpf(1.2, 4.6, speed)
	_lead = ahead if absf(ahead - _lead) < 0.01 else lerpf(_lead, ahead, minf(dt * 2.0, 1.0))
	var far := lerpf(13.5, 16.0, speed)
	var aim := deg_to_rad(_pitch + 1.0) # keeps the cars just above the dials
	_camera.position = Vector3(_player_view.position.x + _lead, 0.7 + far * sin(aim), LANE + far * cos(aim))
	_street.update(_camera.position.x, dt)
