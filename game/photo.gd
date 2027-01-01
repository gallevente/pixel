class_name Photo extends CanvasLayer
## Photo mode, in the garage and in a paused race: the world stands still, the buttons go, and you walk round your car.
## PC and Android: the picture goes to the pictures of the device. iPhone: to the folder of the game in the Files app.
## The game itself never sends one anywhere. SHARE opens the menu of the phone, and you choose.

signal closed

const LIGHTS := [["MORNING", 8.5], ["NOON", 13.0], ["EVENING", 18.4], ["NIGHT", 21.0]] ## hours of the day
const NEAR := 3.4 ## metres
const FAR := 11.0
var light := Callable() ## gets the hour. Only in the garage, a race stays as it is
var turn := Callable() ## turns the car round, also only there
var low := 3.0 ## how far down and up you can go, in degrees
var high := 48.0
var _view: PixelView
var _car: CarView
var _yaw := 32.0
var _pitch := 9.0
var _fingers := {}
var _lit := -1
var _ui := Control.new()
var _tools := HBoxContainer.new()
var _name := VBoxContainer.new() ## on the picture, if you like
var _zoom := HSlider.new()
var _light_button: Button
var _print: Control ## the finished picture

func _init(view: PixelView, car: CarView) -> void:
	_view = view
	_car = car
	layer = 20
	process_mode = PROCESS_MODE_ALWAYS

func _ready() -> void:
	get_tree().paused = true
	_ui.theme = Menu.look()
	_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_ui)
	_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_name.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	_name.position = Vector2(30, 22)
	_name.add_theme_constant_override("separation", 0)
	_ui.add_child(_name)
	for line in [[Game.car_name(), 40, Hud.ORANGE], [str(ProjectSettings.get_setting("application/config/name")), 20, Hud.PAPER]]:
		var l := Label.new()
		l.text = line[0]
		l.add_theme_font_size_override("font_size", line[1])
		l.add_theme_color_override("font_color", line[2])
		l.add_theme_color_override("font_outline_color", Hud.INK)
		l.add_theme_constant_override("outline_size", 12)
		_name.add_child(l)
	_tools.add_theme_constant_override("separation", 12)
	_ui.add_child(_tools)
	_button(tr("◀  BACK"), close)
	_zoom.min_value = -FAR
	_zoom.max_value = -NEAR
	_zoom.step = 0.05
	_zoom.value = -6.5
	_zoom.custom_minimum_size = Vector2(190, 52)
	_tools.add_child(_zoom)
	if light:
		_light_button = _button(tr("LIGHT"), _next_light)
	if turn:
		_button(tr("TURN CAR"), turn)
	_button(tr("NAME"), func() -> void: _name.visible = not _name.visible)
	_button(tr("TAKE THE PICTURE"), snap).add_theme_color_override("font_color", Hud.ORANGE)
	_tools.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE, 22)
	_look()

func _button(text: String, action: Callable, to: Control = _tools) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size.y = 52
	b.pressed.connect(action)
	to.add_child(b)
	return b

func _process(_dt: float) -> void:
	_look()

func _look() -> void:
	var yaw := deg_to_rad(_yaw)
	var pitch := deg_to_rad(_pitch)
	var target := _car._chassis.global_position + Vector3(0, 0.62, 0)
	_view.camera.h_offset = 0.0
	_view.camera.position = target + Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch)) * -_zoom.value
	_view.camera.look_at(target)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		if _print:
			_throw_away()
		else:
			close()
	elif _print:
		return
	elif event is InputEventScreenTouch:
		if event.pressed:
			_fingers[event.index] = event.position
		else:
			_fingers.erase(event.index)
	elif event is InputEventScreenDrag and _fingers.has(event.index):
		if _fingers.size() == 2: # pinch
			var other: Vector2 = _fingers[_fingers.keys().filter(func(i: int) -> bool: return i != event.index)[0]]
			_zoom.value *= other.distance_to(_fingers[event.index]) / maxf(other.distance_to(event.position), 20.0)
		else:
			_yaw = clampf(_yaw - event.relative.x * 0.25, -78.0, 78.0) # behind you there is nothing to see
			_pitch = clampf(_pitch + event.relative.y * 0.15, low, high)
		_fingers[event.index] = event.position
	elif event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		_zoom.value *= 0.94 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1.06

func _next_light() -> void:
	_lit = (_lit + 1) % LIGHTS.size()
	_light_button.text = tr(LIGHTS[_lit][0])
	light.call(LIGHTS[_lit][1])

func close() -> void:
	get_tree().paused = false
	closed.emit()
	queue_free()

# --- The picture ------------------------------------------------------------

func snap() -> void:
	_tools.hide()
	_view._rate.modulate.a = 0.0
	for i in 2:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	_view._rate.modulate.a = 1.0
	_show(image, save(image) if image else "")

## Puts it where you find it again. Returns the path, or "" when there is no room.
static func save(image: Image) -> String:
	var its_name := "%s %s.png" % [ProjectSettings.get_setting("application/config/name"), Time.get_datetime_string_from_system(false, true).replace(":", "-")]
	var places := ["user://photos"]
	if OS.has_feature("android"): # this copy is only for SHARE, the one you keep goes into the gallery
		for old in DirAccess.get_files_at(places[0]):
			DirAccess.remove_absolute(places[0].path_join(old))
	elif Game.can_save and not OS.has_feature("ios"): # the real pictures folder is not for tests
		places.push_front(OS.get_system_dir(OS.SYSTEM_DIR_PICTURES).path_join(ProjectSettings.get_setting("application/config/name")))
	for place: String in places:
		DirAccess.make_dir_recursive_absolute(place)
		var path := place.path_join(its_name)
		if image.save_png(path) == OK and FileAccess.file_exists(path):
			return ProjectSettings.globalize_path(path)
	return ""

## Android only takes a picture into the gallery through its own list, a plain file is refused. Before Android 10 that needs a permission, so there SHARE has to do.
static func _to_gallery(path: String) -> bool:
	if not path or JavaClassWrapper.wrap("android.os.Build$VERSION").SDK_INT < 29:
		return false
	var values = JavaClassWrapper.wrap("android.content.ContentValues").ContentValues()
	values.put("_display_name", path.get_file())
	values.put("mime_type", "image/png")
	values.put("relative_path", "Pictures/" + ProjectSettings.get_setting("application/config/name"))
	var resolver = Engine.get_singleton("AndroidRuntime").getActivity().getContentResolver()
	var uri = resolver.insert(JavaClassWrapper.wrap("android.provider.MediaStore$Images$Media").getContentUri("external"), values)
	var out = resolver.openOutputStream(uri) if uri else null
	if out == null:
		return false
	out.write(FileAccess.get_file_as_bytes(path))
	out.close()
	return JavaClassWrapper.get_exception() == null

## The print in your hand.
func _show(image: Image, path: String) -> void:
	_name.hide()
	_print = CenterContainer.new()
	_ui.add_child(_print)
	_print.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var shade := ColorRect.new()
	shade.color = Color(0.03, 0.03, 0.06, 0.6)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_print.add_child(shade)
	var paper := PanelContainer.new()
	paper.add_theme_stylebox_override("panel", Menu.box(Hud.PAPER, 6))
	_print.add_child(paper)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	paper.add_child(column)
	if image:
		var photo := TextureRect.new()
		photo.texture = ImageTexture.create_from_image(image)
		photo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		photo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		photo.custom_minimum_size = Vector2(420.0 * image.get_width() / image.get_height(), 420.0)
		photo.modulate = Color(6, 6, 6) # the flash
		photo.create_tween().tween_property(photo, "modulate", Color.WHITE, 0.5)
		column.add_child(photo)
	var kept := not path.begins_with(OS.get_user_data_dir()) or (OS.has_feature("android") and _to_gallery(path))
	var words := Label.new()
	words.text = tr("There is no room for it on this device.") if not path else tr("Saved with your pictures.") if kept else tr("Saved in the Files app, in the folder of the game.") if OS.has_feature("ios") else tr("Share it to keep it.")
	words.add_theme_color_override("font_color", Hud.INK)
	words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(words)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 12)
	column.add_child(row)
	_button(tr("ANOTHER ONE"), _throw_away, row)
	if path and OS.has_feature("android"):
		_button(tr("SHARE"), _share.bind(path), row)
	elif path and not OS.has_feature("mobile"):
		_button(tr("SHOW THE FILE"), func() -> void: OS.shell_show_in_file_manager(path), row)
	_button(tr("DONE"), close, row)

func _throw_away() -> void:
	_print.queue_free()
	_print = null
	_name.show()
	_tools.show()

## Android's own menu: send it, post it, print it. Needs no permission.
func _share(path: String) -> void:
	var activity = Engine.get_singleton("AndroidRuntime").getActivity()
	var file = JavaClassWrapper.wrap("java.io.File").File(path)
	var uri = JavaClassWrapper.wrap("androidx.core.content.FileProvider").getUriForFile(activity, activity.getPackageName() + ".fileprovider", file)
	var Intent = JavaClassWrapper.wrap("android.content.Intent")
	var intent = Intent.Intent(Intent.ACTION_SEND)
	intent.setType("image/png")
	intent.putExtra(Intent.EXTRA_STREAM, uri)
	intent.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
	activity.startActivity(Intent.createChooser(intent, tr("SHARE")))
