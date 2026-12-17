extends SceneTree
## Numbers and pictures for the Obsidian notes, taken from the running game. Called by build_vault.py.
## Run: godot --path game --resolution 1600x720 --script <this file> -- <folder for facts.json and pictures>

var out := ""
var game

func _initialize() -> void:
	out = OS.get_cmdline_user_args()[0].replace("\\", "/")
	game = root.get_node("Game")
	game.can_save = false
	game.at_title = false
	_run()

func _run() -> void:
	await create_timer(0.3).timeout
	game.new_game()
	game.skip_choice()
	var facts := {cars = {}, racers = {}, engines = {}, types = {}}
	for id in game.engines:
		var e: Dictionary = game.engines[id]
		facts.engines[id] = {hp = roundi(e.power), torque = e.curve.reduce(func(best: float, p: Array) -> float: return maxf(best, p[1]), 0.0), holds = e.strength, price = e.price}
	for id in game.variants:
		facts.types[id] = {}
		for type in game.variants[id].types:
			var car: Dictionary = game.make_car(id, "", 100.0, type)
			var s = game.factory(car)
			facts.types[id][type] = {name = game.car_name(car), hp = game.power(s), torque = game.peak_torque(s), mass = s.mass - 75.0, drive = ["Front", "Rear", "All"][s.drive], price = game.car_price(car), quarter = game.flawless(s, game.QUARTER).finish}
	for id in game.specs:
		var s = game.specs[id]
		var most := Vector2.ZERO
		for p in s.torque:
			if p.y > most.y:
				most = p
		facts.cars[id] = {
			name = s.name, drive = ["Front", "Rear", "All"][s.drive], mass = s.mass - 75.0, hp = game.power(s), torque = most.y, torque_rpm = most.x,
			limiter = s.limiter, gears = s.gears.size(), diesel = s.diesel, cylinders = s.cylinders, rotary = s.rotary,
			eighth = game.flawless(s, game.EIGHTH).finish, quarter = game.flawless(s, game.QUARTER).finish,
		}
	for i in game.info.rivals.size():
		game.rival = i
		var foe: Dictionary = game.info.rivals[i]
		facts.racers[foe.id] = {
			rank = game.rank_of(i), hp = game.power(game.rival_spec()), mass = game.rival_spec().mass - 75.0,
			time = game.run_time(false, i), length = game.mile(i), road = game.road(i).name,
		}
	var file := FileAccess.open(out + "/facts.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(facts, "\t"))
	file.close()

	game.data.heard = []
	for k in game.district.story:
		game.data.heard.append("story " + k)
	game.data.hour = 12.0
	change_scene_to_file("res://garage/garage.tscn")
	await create_timer(0.9).timeout
	var screen = current_scene
	for c in screen.get_children():
		if c is Control:
			c.hide()
	for id in game.cars:
		if game.cars[id].get("npc", false):
			continue
		var strip := Image.create(400 * 3, 230, false, Image.FORMAT_RGB8)
		for i in 3:
			var car: Dictionary = game.make_car(id, game.cars[id].colors[0], 70.0)
			for k in game.CAR_KEYS:
				game.data[k] = car[k]
			screen._rebuild_car()
			screen._yaw = [0.0, 40.0, -52.0][i]
			screen._height = [7.0, 16.0, 16.0][i]
			await create_timer(0.2).timeout
			await RenderingServer.frame_post_draw
			var picture: Image = screen._view._view.get_texture().get_image()
			picture.convert(Image.FORMAT_RGB8)
			strip.blit_rect(picture, Rect2i(0, 90, 400, 230), Vector2i(i * 400, 0))
		strip.save_png("%s/car-%s.png" % [out, id])
	for who in game.district.people:
		var frame: TextureRect = screen._phone.booth.photo({photo = "face:" + who, condition = 100.0}, "stock", Vector2(96, 72))
		for i in 60:
			await process_frame
			if frame.texture:
				break
		var face: Image = frame.texture.get_image()
		face.resize(384, 288, Image.INTERPOLATE_NEAREST)
		face.save_png("%s/face-%s.png" % [out, who])
	print("facts and pictures: %d cars, %d racers, %d people" % [facts.cars.size(), facts.racers.size(), game.district.people.size()])
	quit()
