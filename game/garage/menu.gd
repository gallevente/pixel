class_name Menu extends Control
## Title screen, settings and the pause menu during a race. Keeps working while the game is paused.

signal closed

const WIDTH := 590.0
const GREY := Color("9a98a0")
const CREDITS := "Copyright (c) 2026 gallevente. All rights reserved.

You may play this game, and show it in pictures, videos and streams. Please don't copy it, change it, sell it or pass test versions on.

The cars, companies and people in it are made up. The danger of racing on real roads isn't: please keep it in the game."
## The same words as PRIVACY.md, which goes on the web. Both stores want it in both places
const PRIVACY := "Project Pixel, by gallevente. 1 January 2027.

Project Pixel doesn't collect anything about you. It has no accounts, no ads, nothing to buy and no tracking, it doesn't ask for any permissions, and it never goes online. Nothing is sent to us or shared with anybody.

What you do in the game is saved on your device and nowhere else: your cars, money, races and settings. We can't see it. It stays there until you delete the game, and then it is gone. START OVER keeps a copy of your old game on the device. If you make backups of your whole phone, they can contain it too.

The store you got the game from may count downloads and crashes and show us the totals, without names. Its own privacy policy covers that.

All of this is the same for children.

If this ever changes, the new text will be here and on the game's store page before it does. Questions? Write to the address on the store page."
## Recordings by other people. The first five have to be named, that is the price of using them. See LICENSE.md
const RECORDINGS := "Car lift: \"Automotive Two Post Lift\" by j_soundeffects, freesound.org/s/863975. Licence CC BY 4.0, creativecommons.org/licenses/by/4.0

Turbo: \"Peugeot 406 Turbo (turbocharged, HKS blow-off valve)\" by nick7100, youtu.be/kx0Tvu4_K04. Licence CC BY 3.0, creativecommons.org/licenses/by/3.0

Engine swap: \"Auto Repair Shop with Pneumatic Drill Sounds\" by ericreinert, freesound.org/s/120227. Licence CC BY 3.0

Nitrous: \"Co2Cannon\" by marcopeyre, freesound.org/s/338887. Licence CC BY 3.0

Crowd: \"Bolt wins the 200 meter\" by RTB45, freesound.org/s/380789. Licence CC BY 4.0

All five are cut. The engine is filtered out of the turbo, and the nitrous goes on for longer.

With thanks to Bowesy for the container door, qubodup for the heavy metal and thet00nedl00n for the train horn. They gave them away for free on freesound.org."

var heading := str(ProjectSettings.get_setting("application/config/name")).to_upper()
var choices := [] ## [[text, what it does], ...]. With these it is a pause menu, without them the title screen.
var _list := VBoxContainer.new()
var _shade := ColorRect.new()

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	process_mode = PROCESS_MODE_ALWAYS
	hide()
	_shade.color = Color(0.03, 0.03, 0.06, 0.55)
	_shade.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_shade.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_shade)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", box(Color(0.08, 0.08, 0.12)))
	panel.set_anchors_and_offsets_preset(PRESET_RIGHT_WIDE)
	panel.offset_left = -WIDTH
	add_child(panel)
	panel.add_child(_list)
	_list.add_theme_constant_override("separation", 12)
	_list.alignment = BoxContainer.ALIGNMENT_CENTER
	var title := Label.new()
	title.text = heading
	title.position = Vector2(30, 30)
	title.add_theme_font_size_override("font_size", 60)
	title.add_theme_color_override("font_color", Hud.ORANGE)
	title.add_theme_constant_override("outline_size", 16)
	title.add_theme_color_override("font_outline_color", Hud.INK)
	add_child(title)

func open() -> void:
	show()
	move_to_front()
	_shade.visible = not choices.is_empty()
	_main()

func close() -> void:
	hide()
	closed.emit()

func _input(event: InputEvent) -> void:
	if visible and event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled() # or the screen behind would open it again
		close()

func _clear() -> void:
	for c in _list.get_children():
		_list.remove_child(c)
		c.queue_free()

func _button(text: String, action: Callable, to: Container = _list) -> Button:
	var b := Button.new()
	b.text = text
	b.pressed.connect(action)
	b.custom_minimum_size.y = 64
	to.add_child(b)
	return b

func _text(text: String, size: int, color: Color, to: Container = _list) -> Label:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	to.add_child(l)
	return l

func _main() -> void:
	_clear()
	if choices:
		_button("RESUME", close)
		for c in choices:
			_button(c[0], func() -> void:
				close()
				c[1].call())
		_button("SETTINGS", _settings)
		return
	var d: Dictionary = Game.data
	if Game.is_fresh():
		_button("START", close)
	else:
		_button("CONTINUE   day %d%s" % [d.day, ", number %d" % Game.my_rank() if Game.my_rank() else ""], close)
		if Game.in_chapter():
			_button("BACK TO MY OWN GAME", _switch.bind(Game.back_to_own_game))
		else:
			_button("START OVER", _ask)
	if Game.testing and Game.can_save: # a game that never saves has nothing to come back to
		_button("CHAPTERS", _chapters)
	var small := HBoxContainer.new()
	small.add_theme_constant_override("separation", 12)
	_list.add_child(small)
	_button("CREDITS", _credits, small).size_flags_horizontal = SIZE_EXPAND_FILL
	_button("PRIVACY POLICY", _privacy, small).size_flags_horizontal = SIZE_EXPAND_FILL
	_sound_and_screen(_main)
	if not OS.has_feature("mobile"):
		_button("QUIT", func() -> void:
			Game.save_game()
			get_tree().quit())

## For testing: every chapter from a clean start, or on from where you left it.
func _chapters() -> void:
	_clear()
	_text("Chapters", 30, Hud.ORANGE)
	_text("For testing. Each one is a game of its own with its own save. Your real game waits for you.", 20, Hud.PAPER)
	for i in Game.districts.size():
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		_list.add_child(row)
		var clean := _button("%d. %s: CLEAN START" % [i + 1, Game.districts[i].name.to_upper()], _switch.bind(Game.play_chapter.bind(i + 1, true)), row)
		clean.size_flags_horizontal = SIZE_EXPAND_FILL
		var day: int = Game.chapter_day(i + 1)
		if day:
			_button("GO ON: DAY %d" % day, _switch.bind(Game.play_chapter.bind(i + 1, false)), row)
	_button("BACK", _main)

func _privacy() -> void:
	_text(PRIVACY, 20, Hud.PAPER, _page("Privacy policy"))

## An empty page that scrolls, with a way back.
func _page(title: String) -> VBoxContainer:
	_clear()
	_text(title, 30, Hud.ORANGE)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_list.add_child(scroll)
	var page := VBoxContainer.new()
	page.size_flags_horizontal = SIZE_EXPAND_FILL
	page.add_theme_constant_override("separation", 12)
	scroll.add_child(page)
	_button("BACK", _main)
	return page

## Who made it, and the licences that have to come with every copy. Godot knows its own, and those of all it is built from.
func _credits() -> void:
	var page := _page("Credits")
	_text(CREDITS, 20, Hud.PAPER, page)
	_text("Recordings", 20, Hud.ORANGE, page)
	_text(RECORDINGS, 20, Hud.PAPER, page)
	_text("Made with the Godot Engine", 20, Hud.ORANGE, page)
	_text(_flow(Engine.get_license_text()), 20, Hud.PAPER, page)
	_text("Godot is built with", 20, Hud.ORANGE, page)
	# the rest is over a hundred screens long. One piece per frame, or an old phone would stand still for seconds.
	for part: Dictionary in Engine.get_copyright_info():
		var lines := PackedStringArray([part.name])
		for p: Dictionary in part.parts:
			for c: String in p.copyright:
				lines.append("(c) " + c)
			lines.append("Licence: " + p.license)
		_text("\n".join(lines), 20, GREY, page)
		await get_tree().process_frame
		if not is_instance_valid(page): return # somebody pressed BACK
	var licences := Engine.get_license_info()
	for id: String in licences:
		_text(id, 20, Hud.ORANGE, page)
		_text(_flow(licences[id]), 20, GREY, page)
		await get_tree().process_frame
		if not is_instance_valid(page): return

## These texts are cut into lines for a wide screen. Only the empty lines stay.
func _flow(text: String) -> String:
	return "\n\n".join(Array(text.strip_edges().split("\n\n", false)).map(func(p: String) -> String: return " ".join(p.replace("\n", " ").split(" ", false))))

func _switch(to: Callable) -> void:
	to.call()
	get_tree().reload_current_scene()

func _settings() -> void:
	_clear()
	_text("Settings", 30, Hud.ORANGE)
	_sound_and_screen(_settings)
	_button("BACK", _main)

## redraw: the page to build again after a change.
func _sound_and_screen(redraw: Callable) -> void:
	var label := _text("Sound: %d%%" % Game.settings.volume, 20, Hud.PAPER)
	var slider := HSlider.new()
	slider.step = 5
	slider.value = Game.settings.volume
	slider.custom_minimum_size.y = 44
	slider.value_changed.connect(func(v: float) -> void:
		label.text = "Sound: %d%%" % v
		Game.set_setting("volume", v))
	slider.drag_ended.connect(func(_changed: bool) -> void: Game.play("ping"))
	_list.add_child(slider)
	if not OS.has_feature("mobile"):
		_button("FULL SCREEN: %s" % ("ON" if Game.settings.full_screen else "OFF"), func() -> void:
			Game.set_setting("full_screen", not Game.settings.full_screen)
			redraw.call())

func _ask() -> void:
	_clear()
	_text("Start over?", 30, Hud.ORANGE)
	_text("Back to day 1, with €1,000 and no car. A copy of your game from day %d stays on this device." % Game.data.day, 20, Hud.PAPER)
	_button("NO, KEEP MY GAME", _main)
	_button("YES, START OVER", func() -> void:
		Game.start_over()
		get_tree().reload_current_scene())

# --- Look, shared by every screen with buttons -------------------------------

static func box(color: Color, border := 0, border_color := Hud.INK) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.set_border_width_all(border)
	s.border_color = border_color
	s.set_content_margin_all(10)
	return s

static func look() -> Theme:
	var theme := Theme.new()
	theme.default_font_size = 20
	for state in [["normal", Color("33343f")], ["hover", Color("41424f")], ["pressed", Hud.ORANGE], ["disabled", Color("23242c")]]:
		theme.set_stylebox(state[0], "Button", box(state[1], 3))
	theme.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	theme.set_color("font_color", "Button", Hud.PAPER)
	theme.set_color("font_pressed_color", "Button", Hud.INK)
	theme.set_color("font_disabled_color", "Button", GREY)
	theme.set_color("font_color", "Label", Hud.PAPER)
	var knob := Image.create(26, 40, false, Image.FORMAT_RGBA8) # big enough for a thumb
	knob.fill(Hud.INK)
	knob.fill_rect(Rect2i(3, 3, 20, 34), Hud.ORANGE)
	for state in ["grabber", "grabber_highlight"]:
		theme.set_icon(state, "HSlider", ImageTexture.create_from_image(knob))
	var rail := box(Color("33343f"), 3)
	rail.set_content_margin_all(6)
	theme.set_stylebox("slider", "HSlider", rail)
	for state in ["grabber_area", "grabber_area_highlight"]:
		theme.set_stylebox(state, "HSlider", StyleBoxEmpty.new())
	return theme
