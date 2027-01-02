extends Node
## One drag race: the lights, the two cars, the weather and the time slip. The street comes from street.gd.
## Touch: right thumb = gas (slide up for more), left thumb = GO / shift, and the small button next to it = one gear down.
## Keyboard: Up or W = full gas, Down or S = launch revs on the line and half gas after that, Space = GO / shift, Left or A = one gear down, Right or D = nitrous, Enter = again, Escape = pause.

const LANE := 2.0
const PITCH := 16.0 ## low enough to see the buildings, high enough to see roofs and hoods
const RIVER_PITCH := 10.0 ## in the Harbour: at 16 the top of the screen is the horizon, and there would be no other side

const LOW_PITCH := 4.0 ## of the camera at the start
const LOW_YAW := 24.0 ## and how far it looks at the noses
const SIDE_YAW := 18.0 ## how far it swings to the right when the cars are side by side, or yours hides the other one
const SIDE := [2.5, 7.0] ## metres between them: up to here all of it, from there on none
const BEHIND := 3.5 ## metres from the burnout to the line

enum State { STAGING, RACING, DONE, BURNOUT }

var state := State.STAGING
var player: CarSim
var rival: CarSim
var clock := 0.0 ## seconds since green; negative while the lights count down
var foul := false
var distance: float ## 1/8, 1/4 or 1/2 mile, in metres

var _ai: AiDriver
var _ideal := {} ## splits of a flawless run, for "where you lost time"
var _me := {}
var _him := {}
var _foe: Dictionary ## tonight's rival, from the file of the district
var _turn := {} ## the weather changes on the way: {at = minute of the night, to = kind, x = metres from the start}
var _failure := {} ## what breaks in this run, if anything
var _broken := false
var _shifts: Array[String] = []
var _message_time := 0.0
var _rng := RandomNumberGenerator.new()
var _coach := false ## explains the controls during the first two races
var _steady := 0.0 ## how long a beginner has held good revs
var _keys := false ## this one is for the cars
var _pitch := PITCH
var _hiss: AudioStreamPlayer
var _idle := 0.0 ## seconds without gas during the burnout
var _burnt := 0.0 ## seconds since it began
var _low := 0.0 ## how far down the camera is, 0 to 1
var _side := 0.0 ## how far it has swung to the right, 0 to 1
var _punch := 0.0 ## the camera jumps closer for a moment
var _near := 0.0 ## the same for a close finish
var _photo := false ## a close finish is going on
var _hold := -INF ## the time slip waits until then
var _slow := 1.0 ## 1 = as always, less is slow motion
var _usual := 1.0 ## tests run faster

var _view := PixelView.new()
var _world := _view.world
var _camera := _view.camera
var _lead := 1.0
var _street: Street
var _hud := Hud.new()
var _talk := Talk.new()
var _menu := Menu.new()
var _board: Board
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
	_menu.heading = tr("PAUSED")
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
	for car in [_player_view, _rival_view]:
		car.glue()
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
	_process(0.0) # the camera is in place before the first picture

## Stopping early is free, until something breaks: from then on the race counts as lost.
func _pause() -> void:
	if state == State.DONE:
		return
	_hud.release()
	_hud.hide()
	_speed(1.0)
	_menu.choices = [[tr("GIVE UP: THE CAR IS LOST"), _give_up]] if _keys else [[tr("GIVE UP AND GO HOME"), _give_up]] if _broken or player.over_rev > 0.0 else [[tr("RESTART RACE"), restart], [tr("BACK TO GARAGE"), _go_home]]
	_menu.choices.append([tr("TAKE A PHOTO"), _take_photo])
	get_tree().paused = true
	_menu.open()

## The menu has just closed. It comes back when you have your picture.
func _take_photo() -> void:
	_hud.hide()
	var photo := Photo.new(_view, _player_view)
	add_child(photo)
	await photo.closed
	_pause()

func _exit_tree() -> void:
	_speed(1.0)

## 1 = as always. The sound gets deeper with it.
func _speed(share: float) -> void:
	if share == _slow:
		return
	if _slow == 1.0:
		_usual = Engine.time_scale
	_slow = share
	Engine.time_scale = _usual * share
	AudioServer.playback_speed_scale = lerpf(0.5, 1.0, share)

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
	_ideal = Game.flawless(player.spec, distance, player.surface, player.turn, 1.0 / 120.0, 1.0) # on warm tires. Takes too long for later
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
	_coach = Game.data.races < 2
	_steady = 0.0
	_lead = 1.0
	_hold = -INF
	_photo = false
	_low = 1.0
	_speed(1.0)
	state = State.BURNOUT
	clock = -9.0
	_idle = 0.0
	_burnt = 0.0
	_hud.burnout = true
	_hud.point = "gas" if _coach else ""
	for car in [_player_view, _rival_view]:
		car.sim.line_lock = true
		car.back = BEHIND
	_say(tr("Burnout: hold the GAS, let go in the green"), 60.0)

## Warm tires grip better, cooked ones worse. Who doesn't want to just doesn't touch the gas.
func _burn(dt: float) -> void:
	_burnt += dt
	_idle = 0.0 if player.burning() else _idle + dt
	if _coach:
		_hud.point = "gas" if player.heat < CarSim.WARM else ""
	rival.throttle = 0.8 if _burnt > 0.4 and _burnt < 1.9 else 0.0 # a bit short, as always
	player.step(dt)
	rival.step(dt)
	if player.heat >= CarSim.COOKED or _idle > 0.3 and player.heat > 0.1 or _idle > 3.0 and not _coach:
		_stage()

## On to the line, and the lights.
func _stage() -> void:
	state = State.STAGING
	# The way to the line, time to find your revs, then three ambers half a second apart
	clock = -2.8 - _rng.randf_range(1.0, 2.2)
	_hud.burnout = false
	player.line_lock = false
	rival.line_lock = false
	var road := Game.road()
	_say((tr("Tires too hot. ") if player.heat >= CarSim.TOO_HOT else tr("Tires warm. ") if player.heat >= CarSim.WARM else "") + (tr("One try. For the cars") if _keys else tr("Revs in the green, GO on green") if player.surface == 1.0 else tr("%s. Easy on the gas") % road.name if road.has("text") and Game.wetness() < 0.2 else Game.district.weather[Game.sky()].text if Game.sky() != "dry" else tr("The road is still wet")), 60.0)

func _physics_process(dt: float) -> void:
	var key := 1.0 if Input.is_physical_key_pressed(KEY_UP) or Input.is_physical_key_pressed(KEY_W) else player.half_gas() if Input.is_physical_key_pressed(KEY_DOWN) or Input.is_physical_key_pressed(KEY_S) else 0.0
	player.throttle = maxf(key, _hud.thumb)
	if state == State.BURNOUT:
		return _burn(dt)
	var lights := _hud.lights
	if _coach:
		_teach(dt)
	if not _coach or _steady >= 1.0:
		clock += dt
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
		_say(tr("TOO EARLY! Not below %d rpm") % snappedi(int(player.nitro_floor()), 100), 1.4)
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
	if _photo and _me.has("finish") and _him.has("finish"):
		_photo = false
		_hold = clock + 0.8
		_say(tr("YOU WIN BY %.3f s") % (_him.finish - _me.finish) if _me.finish < _him.finish else tr("%s WINS BY %.3f s") % [_foe.name.to_upper(), _me.finish - _him.finish], 3.0)
	if clock < _hold:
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
		if off < -CarSim.GOOD_LAUNCH:
			text = tr("Slide your thumb up the GAS bar") if phone else tr("Hold S, or drag up the GAS bar")
		elif off > CarSim.GOOD_LAUNCH:
			text = tr("Too much. Needle in the GREEN")
		else:
			_steady += dt
			text = tr("Good, hold it there...") if _steady < 1.0 else tr("Wait for the green light")
	elif state == State.RACING and player.gear == 0:
		_hud.point = "go"
		text = tr("GREEN! TAP GO") if phone else tr("GREEN! PRESS SPACE")
	elif state == State.RACING and not _me.has("finish"):
		if player.gear < player.spec.gears.size() and player.rpm() > player.spec.shift_rpm(player.gear) - 250.0 and not player.shifting():
			_hud.point = "go"
			text = tr("SHIFT NOW!") if phone else tr("SHIFT NOW! (Space)")
		elif player.spinning():
			_hud.point = "gas"
			text = tr("Wheelspin. Less gas!")
		elif player.throttle < 0.9 and player.v > 6.0:
			_hud.point = "gas"
			text = tr("Full gas!") if phone else tr("Full gas! Hold W")
		elif _message_time < 0.0:
			text = tr("Shift when the needle is in the green")
	if text:
		_say(text, 0.1)

## Rain starts, gets worse or stops, for both cars at the same time.
func _turn_weather() -> void:
	var kind: String = _turn.to
	var before := Game.wetness()
	_turn = {}
	var wet: float = Game.district.weather[kind].wet
	_mood(kind, maxf(before, wet))
	_say(tr("IT STARTS TO RAIN!") if before < 0.1 and wet > 0.0 else tr("IT'S POURING NOW!") if wet > before else tr("The rain stops"), 2.5)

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
		var water := _street.river.material_override as ShaderMaterial
		if water:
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
	_say(tr("%s FAILED!") % Game.info.slots[_failure.slot].to_upper(), 4.0)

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
	if state == State.BURNOUT:
		return _stage()
	if player.gear == 0:
		player.shift_up()
		_me.reaction = clock
		if clock < 0.0:
			foul = true
			_say(tr("RED LIGHT! Too early"), 2.5)
		else:
			_say(tr("%.3f reaction") % clock, 1.5)
			if absf(player.launched_at - player.spec.launch_rpm) < CarSim.GOOD_LAUNCH:
				Input.vibrate_handheld(70)
		return
	var before := player.gear
	player.shift_up()
	if player.gear != before:
		Game.play("shift")
		if Game.has("turbo"):
			Game.play("flutter", clampf(Game.data.tune.boost, 0.3, 1.0))
		if player.last_shift == "perfect":
			Game.play("perfect")
			_punch = 1.0
			_player_view.pop(clampf(Game.power(player.spec) / 350.0, 0.0, 1.0))
			Input.vibrate_handheld(40)
		_shifts.append(player.last_shift)
		_say({perfect = tr("PERFECT SHIFT"), good = tr("GOOD shift"), early = tr("EARLY SHIFT"), late = tr("LATE SHIFT")}[player.last_shift], 0.9)

## Saves a run after shifting too early. At the wrong speed it is a money shift, and the engine pays for it.
func _shift_down() -> void:
	if state in [State.DONE, State.BURNOUT] or _me.has("finish") or player.gear < 2 or player.shifting():
		return
	var before := player.over_rev
	player.shift_down()
	if player.over_rev > before:
		Game.play("bang")
		_say(tr("MONEY SHIFT! The engine felt that"), 2.5)
	else:
		Game.play("shift")
		_say(tr("Down to %d") % player.gear, 0.9)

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
	if Game.climbed:
		_spray()
	_after_words(won)
	_hud.can_repeat = Game.can_race() == "" and not _foe.get("done", false) and not _keys
	_hud.slip_title = tr("RED LIGHT, YOU LOSE") if foul else tr("NUMBER %d IS YOURS!") % Game.my_rank() if Game.climbed else tr("YOU WIN") if won else tr("YOU BROKE DOWN") if out else tr("%s WINS") % _foe.name.to_upper()
	_hud.slip_color = Hud.GREEN if won else Hud.RED
	var pay := [tr("Prize"), "€%d" % prize, tr("crowd: €%d") % Game.crowd if Game.crowd else "", Hud.INK]
	if _keys:
		pay = [tr("On the crate"), tr("both keys"), tr("YOURS") if won else tr("gone"), Hud.GOOD if won else Hud.BAD]
	if out:
		_hud.slip = [
			[tr("Broken"), Game.info.slots[_failure.slot], "", Hud.INK],
			[tr("Got to"), "%.0f m" % player.x, "", Hud.INK],
			[_foe.name, "%.2f s" % (rival_time - _ai.reaction), "", Hud.INK],
			pay,
		]
		_hud.advice = tr("That part was worn or pushed too hard. Fix it at home, or ask Ferdi for a free patch-up.")
		_hud.release()
		return

	# Compare every phase with a flawless run in the same car
	var launch: float = _me.launch - _me.reaction - _ideal.launch
	var shifts := player.shift_loss + maxf(player.limiter_time - _ideal.limiter, 0.0)
	var rest := maxf(run_time - _ideal.finish - launch - shifts, 0.0)
	var loss := func(t: float) -> Array:
		return ["+%.2f s" % maxf(t, 0.0), Hud.GOOD if t < 0.1 else Hud.FAIR if t < 0.3 else Hud.BAD]
	var rows := [
		[tr("Reaction"), "%.3f s" % _me.reaction] + loss.call(absf(_me.reaction)),
		[tr("First 20 m"), "%.2f s" % (_me.launch - _me.reaction)] + loss.call(launch),
		[tr("Shifts"), " ".join(_shifts.map(func(s: String) -> String: return {perfect = "★", good = "●", early = "▼", late = "▲"}[s]))] + loss.call(shifts),
		["100 m", "%.2f s" % (_me.hundred - _me.reaction), "", Hud.INK],
		[tr("%s mile, %.0f km/h") % [Game.mile(), _me.speed], "%.2f s" % run_time] + loss.call(run_time - _ideal.finish),
		[_foe.name, "%.2f s" % (rival_time - _ai.reaction) if rival_time < INF else tr("still driving"), (tr("%.2f behind") if rival_time > _me.finish else tr("%.2f ahead")) % absf(rival_time - _me.finish) if rival_time < INF else "", Hud.INK],
		[tr("Your best"), "%.2f s" % Game.data[record_key] if Game.data[record_key] else "-", tr("NEW!") if record else "", Hud.GOOD],
		pay,
	]
	_hud.slip = rows
	_hud.advice = _advice(launch, shifts, rest)
	_hud.release()

## The new name on the Board, before the time slip.
func _spray() -> void:
	var names := []
	for i in range(Game.rival, mini(Game.rival + 3, Game.info.rivals.size())):
		names.append(Game.info.rivals[i].name)
	_board = Board.new(Game.my_rank(), names)
	_hud.hide()
	_board.done.connect(_hud.show)
	add_child(_board)

## What they have to say about it, once per person and result.
func _after_words(won: bool) -> void:
	if is_instance_valid(_board):
		await _board.done
	await get_tree().create_timer(1.6).timeout
	if state == State.DONE: # somebody was quick with RACE AGAIN: then they say it after another one, not in the middle of it
		await _talk.play(Game.tell(("beaten " if won else "lost to ") + _foe.id, Game.lines_of(_foe, "beaten" if won else "wins")))

func _advice(launch: float, shifts: float, rest: float) -> String:
	if player.over_rev > 0.0:
		return tr("Money shift: you went down a gear while too fast for it. That cost the engine %d%% of its condition.") % ceili(player.over_rev * Game.MONEY_SHIFT)
	if foul:
		return tr("You left before the green light. Wait for it, then tap GO.")
	if _broken:
		return tr("Your %s failed on the way. Fix it at home, or ask Ferdi for a free patch-up.") % Game.low(Game.info.slots[_failure.slot])
	var reaction: float = _me.reaction
	var worst := maxf(maxf(reaction - 0.2, launch), maxf(shifts, rest))
	if worst < 0.3 and (worst < 0.12 or worst in [launch, rest]): # anything bigger has another reason
		if player.heat >= CarSim.TOO_HOT:
			return tr("You cooked the tires. End the burnout while the needle is in the green.")
		if player.heat < CarSim.WARM:
			return tr("Cold tires. A burnout until the needle is in the green gives you more grip.")
	if player.backfire > 0.1:
		return tr("You pressed NITRO at low revs. It bangs, and the engine pays for it. Wait for %d rpm.") % snappedi(int(player.nitro_floor()), 100)
	if worst < 0.12 and _him.get("finish", INF) < _me.finish:
		return tr("Clean run, but %s") % (tr("the light caught you out. Tap GO a touch sooner.") if _me.finish - _me.reaction < _him.finish - _ai.reaction else tr("%s has the faster car. Time to wrench.") % _foe.name)
	if worst < 0.12:
		return tr("Clean run. From here, only a better car makes you faster.")
	if worst == launch or worst == rest:
		if player.spin_time > _ideal.spin + 0.4:
			return tr("Wheelspin cost you the most. Ease off the gas when it shows red, then squeeze it back on.")
		return tr("Slow off the line. Launch with the needle in the green and give it more gas.")
	if worst == shifts:
		if player.limiter_time > 0.3:
			return tr("You sat on the rev limiter. Shift when the arrow turns green.")
		return tr("Your shifts cost you the most. Wait for the green mark on the dial.")
	return tr("Slow reaction. Watch the third amber, green comes half a second later.")

func _process(dt: float) -> void:
	_message_time -= dt
	if _message_time < 0.0 or (state == State.RACING and player.gear == 0):
		_hud.message = tr("GO! GO! GO!") if state == State.RACING and player.gear == 0 and not _coach else _hud.message if _message_time >= 0.0 else ""
	for i in _street.bulbs.size():
		# bulbs: 0 red, 1-3 amber, 4 green
		var on := (i == 0 and _hud.lights == 5) or (i in [1, 2, 3] and _hud.lights < 4 and i <= _hud.lights) or (i == 4 and _hud.lights == 4)
		_street.bulbs[i].get_surface_override_material(0).emission_enabled = on
	var fans := _street.fans
	for i in fans.size(): # some of them jump when the cars go past
		var near := state != State.STAGING and i % 3 != 1 and absf(fans[i].position.x - player.x) < 16.0 and player.gear > 0
		fans[i].position.y = 0.11 + (absf(sin(Time.get_ticks_msec() / 130.0 + i * 1.7)) * 0.16 if near else 0.0)
	var real := dt / Engine.time_scale
	var close := _close_finish()
	_photo = _photo or close
	_speed(move_toward(_slow, 0.25 if close else 1.0, real * 6.0))
	for car in [_player_view, _rival_view]:
		if state != State.BURNOUT:
			car.back = move_toward(car.back, 0.0, dt * clampf(car.back * 4.0, 0.6, 3.5))
	# The camera looks further ahead and pulls back as the car gets faster
	var speed := clampf(player.v / 30.0, 0.0, 1.0)
	var ahead := lerpf(1.2, 4.6, speed)
	_lead = ahead if absf(ahead - _lead) < 0.01 else lerpf(_lead, ahead, minf(dt * 2.0, 1.0))
	var far := lerpf(13.5, 16.0, speed)
	# Low and close at the start, a jump for a perfect shift, and right at the line when it is close
	_low = move_toward(_low, 1.0 if player.gear == 0 and state != State.DONE and not _me.has("finish") else 0.0, real / 1.3)
	var together := 1.0 - smoothstep(SIDE[0], SIDE[1], absf(rival.x - player.x)) if state != State.DONE else 0.0
	_side = move_toward(_side, together, real / 1.2)
	_punch = move_toward(_punch, 0.0, real / 0.35)
	_near = move_toward(_near, 1.0 if close or clock < _hold else 0.0, real * 2.5)
	var down := smoothstep(0.0, 1.0, _low)
	var near := smoothstep(0.0, 1.0, _near)
	far = lerpf(lerpf(far, 9.0, down), 11.0, near) * (1.0 - 0.07 * _punch * _punch)
	var pitch := lerpf(lerpf(_pitch, LOW_PITCH, down), 10.0, near)
	var yaw := deg_to_rad(lerpf(SIDE_YAW * smoothstep(0.0, 1.0, _side), LOW_YAW, down))
	_camera.rotation = Vector3(deg_to_rad(-pitch), yaw, 0)
	var aim := deg_to_rad(pitch + 1.0) # keeps the cars just above the dials
	_camera.position = Vector3(_player_view.position.x + lerpf(lerpf(_lead, 0.6, down), 1.5, near), 0.7, LANE) + Vector3(0, sin(aim), cos(aim)).rotated(Vector3.UP, yaw) * far
	_street.update(_camera.position.x, dt)

## Both cars get to the line within a blink of each other, and the first one is almost there.
func _close_finish() -> bool:
	if state != State.RACING or foul or _broken or (_me.has("finish") and _him.has("finish")):
		return false
	var mine: float = _me.get("finish", clock + (distance - player.x) / maxf(player.v, 1.0))
	var his: float = _him.get("finish", clock + (distance - rival.x) / maxf(rival.v, 1.0))
	return absf(mine - his) < 0.15 and clock > minf(mine, his) - 0.45
