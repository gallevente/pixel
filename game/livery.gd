class_name Livery extends SubViewport
## Vinyl on a car: up to twelve layers, drawn into one picture that paint.gdshader lays round the body.
## Upper strip: the side with the nose to the left. Middle: the other side, same design, but with readable text. Below: from above.
##
## Banned symbols can't be put together from these pieces, so nobody has to recognize them afterwards:
## - bands always run right across the car. They never end on it, and that is what every hooked cross needs
## - stickers are compact and harmless, twelve layers are too few to draw with, and the smallest is as big as a hand
## - bands lie below stickers, and stickers below text. Text leans a little, but never stands on its side
## - words, codes and numbers go through forbidden()

const METRE := 200.0 ## dots. The picture is 1024 wide, which is 5.12 metres
const HIGH := 1.7 ## upper edge of a side, in metres above the road
const HALF := 0.96 ## from the middle of the roof to its edge
const ROWS := [[0, 320], [320, 320], [640, 384]] ## where every strip begins, and how high it is
const MOST := 12 ## layers on one car
const MOST_TEXTS := 4
const LETTERS := 12 ## in one text
const PLATE := 8 ## on a number plate
const PRICE := [15, 5] ## the roll, and every layer

const BANDS := ["line", "double", "checker", "teeth", "half", "fade", "slash", "slashes", "swoosh", "flames", "triple", "pin", "wave", "dots", "honey", "drips", "hills", "pixels"] ## from one end of the car to the other
const STICKERS := ["gnome", "dog", "cat", "duck", "cherries", "tree", "dice", "turbo", "flame", "paw", "heart", "crown", "donut", "drop", "snail", "lemon", "pizza", "egg", "bee", "fox", "cup", "mushroom", "cone", "fish"] ## as in stickers.png
const COLORS := ["f2eee2", "9aa0a8", "26262c", "c43430", "8a1e2c", "e07a28", "f2c230", "8fc24a", "2f7a46", "3ab0a8", "62a8e0", "2f5cb0", "5a3c98", "e868a8", "b08a4a", "6a4630"]
const SHADES := [-0.6, -0.4, -0.2, 0.0, 0.25, 0.45, 0.65] ## of every colour, from dark to light
const SIZES := {"line": [0.03, 0.6], "double": [0.08, 0.7], "checker": [0.08, 0.5], "teeth": [0.08, 0.4], "half": [0.1, 0.1], "fade": [0.3, 1.4],
	"slash": [0.05, 0.9], "slashes": [0.1, 0.9], "swoosh": [0.2, 0.9], "flames": [0.25, 1.0],
	"triple": [0.08, 0.7], "pin": [0.08, 0.6], "wave": [0.1, 0.7], "dots": [0.08, 0.5], "honey": [0.2, 0.8], "drips": [0.15, 0.8], "hills": [0.2, 0.9], "pixels": [0.2, 0.9], "number": [0.2, 0.7], "text": [0.08, 0.6], "sticker": [0.12, 0.6]} ## in metres
const TURN := {"band": 15.0, "number": 20.0, "text": 20.0, "sticker": 180.0} ## how far each can be turned

## To start from. x: metres towards the nose, y: above the road, or from the middle to the left on top.
const READY := [
	{"name": "Race day", "layers": [
		{"kind": "band", "what": "double", "top": true, "y": 0.0, "size": 0.5, "color": "f2eee2"}, {"kind": "band", "what": "line", "y": 0.36, "size": 0.1, "color": "f2eee2"},
		{"kind": "number", "what": "50", "x": -0.1, "y": 0.68, "size": 0.44, "color": "f2eee2"}]},
	{"name": "Rally", "layers": [
		{"kind": "band", "what": "half", "y": 0.52, "color": "2f5cb0"}, {"kind": "band", "what": "line", "y": 0.56, "size": 0.05, "color": "f2c230"}, {"kind": "band", "what": "slashes", "x": -1.3, "y": 0.6, "size": 0.5, "color": "f2c230"},
		{"kind": "number", "what": "7", "x": 0.0, "y": 0.7, "size": 0.42, "color": "f2eee2"}, {"kind": "number", "what": "7", "top": true, "x": -0.3, "y": 0.0, "size": 0.6, "color": "f2eee2"}]},
	{"name": "Summer of 2003", "layers": [
		{"kind": "band", "what": "swoosh", "x": -0.1, "y": 0.6, "size": 0.5, "color": "3ab0a8"}, {"kind": "text", "what": "STREET", "x": -0.35, "y": 0.42, "size": 0.16, "color": "f2eee2"},
		{"kind": "sticker", "what": "dice", "x": -1.5, "y": 0.78, "size": 0.26, "turn": 12.0, "color": "f2eee2"}]},
	{"name": "Flames", "layers": [
		{"kind": "band", "what": "flames", "x": 0.7, "y": 0.58, "size": 0.62, "color": "e07a28"}, {"kind": "band", "what": "flames", "top": true, "x": 0.9, "y": 0.0, "size": 1.0, "color": "e07a28"}]},
	{"name": "Taxi, retired", "layers": [
		{"kind": "band", "what": "checker", "y": 0.66, "size": 0.16, "color": "26262c"}, {"kind": "text", "what": "TAXI", "x": 0.0, "y": 0.46, "size": 0.2, "color": "26262c"},
		{"kind": "text", "what": "TAXI", "top": true, "x": -0.3, "y": 0.0, "size": 0.34, "color": "26262c"}]},
	{"name": "Ferdi's van", "layers": [
		{"kind": "text", "what": "FERDI", "x": 0.0, "y": 0.72, "size": 0.26, "color": "8a1e2c"}, {"kind": "text", "what": "fixes it all", "x": 0.0, "y": 0.5, "size": 0.13, "color": "26262c"},
		{"kind": "sticker", "what": "drop", "x": 0.95, "y": 0.66, "size": 0.3, "color": "f2c230"}]},
	{"name": "Race truck", "layers": [
		{"kind": "band", "what": "slash", "x": -0.9, "y": 0.6, "size": 0.9, "color": "26262c"}, {"kind": "band", "what": "slashes", "x": -0.2, "y": 0.6, "size": 0.3, "color": "c43430"},
		{"kind": "text", "what": "DIESEL", "x": 0.55, "y": 0.6, "size": 0.22, "turn": 6.0, "color": "26262c"}]},
	{"name": "Petting zoo", "layers": [
		{"kind": "sticker", "what": "duck", "x": 0.55, "y": 0.66, "size": 0.34, "color": "f2c230"}, {"kind": "sticker", "what": "cat", "x": 0.05, "y": 0.64, "size": 0.32, "color": "e07a28"}, {"kind": "sticker", "what": "dog", "x": -0.45, "y": 0.66, "size": 0.34, "color": "b08a4a"},
		{"kind": "sticker", "what": "gnome", "top": true, "x": -0.3, "y": 0.0, "size": 0.6, "color": "c43430"}, {"kind": "sticker", "what": "paw", "x": -1.5, "y": 0.78, "size": 0.2, "turn": 20.0, "color": "f2eee2"}]},
	{"name": "Mountain pass", "layers": [
		{"kind": "band", "what": "hills", "x": 0.2, "y": 0.58, "size": 0.5, "color": "2f7a46"}, {"kind": "band", "what": "line", "y": 0.3, "size": 0.05, "color": "f2eee2"},
		{"kind": "number", "what": "19", "x": -0.1, "y": 0.72, "size": 0.4, "color": "f2eee2"}, {"kind": "band", "what": "pin", "top": true, "y": 0.0, "size": 0.4, "color": "2f7a46"}]},
	{"name": "Wet paint", "layers": [
		{"kind": "band", "what": "drips", "y": 0.72, "size": 0.5, "color": "e868a8"}, {"kind": "text", "what": "WET PAINT", "x": -0.1, "y": 0.42, "size": 0.14, "color": "26262c"},
		{"kind": "sticker", "what": "drop", "top": true, "x": 1.2, "y": 0.0, "size": 0.5, "color": "e868a8"}]},
	{"name": "Low resolution", "layers": [
		{"kind": "band", "what": "pixels", "y": 0.5, "size": 0.5, "color": "5a3c98"}, {"kind": "text", "what": "PIXEL", "x": -0.1, "y": 0.74, "size": 0.24, "color": "e07a28"},
		{"kind": "band", "what": "dots", "top": true, "y": 0.0, "size": 0.3, "color": "5a3c98"}]},
	{"name": "Honest lemon", "layers": [
		{"kind": "band", "what": "honey", "y": 0.5, "size": 0.5, "color": "f2c230"}, {"kind": "sticker", "what": "lemon", "x": 0.6, "y": 0.68, "size": 0.36, "color": "f2c230"},
		{"kind": "text", "what": "RUNS FINE!", "x": -0.35, "y": 0.68, "size": 0.16, "color": "26262c"}]},
	{"name": "Ice cream van", "layers": [
		{"kind": "band", "what": "wave", "y": 0.44, "size": 0.3, "color": "62a8e0"}, {"kind": "sticker", "what": "cone", "x": 0.7, "y": 0.68, "size": 0.38, "color": "e868a8"},
		{"kind": "text", "what": "ICE COLD", "x": -0.3, "y": 0.72, "size": 0.18, "color": "e868a8"}, {"kind": "sticker", "what": "cone", "top": true, "x": -0.3, "y": 0.0, "size": 0.6, "color": "e868a8"}]},
	{"name": "Slow but steady", "layers": [
		{"kind": "band", "what": "triple", "y": 0.56, "size": 0.3, "color": "8fc24a"}, {"kind": "sticker", "what": "snail", "x": -0.1, "y": 0.64, "size": 0.5, "color": "e07a28"},
		{"kind": "band", "what": "triple", "top": true, "y": 0.0, "size": 0.5, "color": "8fc24a"}]},
]

## Parts of a word nobody may write, in capitals and without signs.
const NEVER := ["HITLER", "HIMMLER", "GOEBBELS", "GOERING", "MENGELE", "SIEGHEIL", "HEILH", "NAZI", "NATSOZ", "NSDAP", "WAFFENSS", "TOTENKOPF", "HAKENKREUZ", "SWASTIKA", "SVASTIKA", "HOROGKERESZT", "NYILASKERESZT", "SZALASI",
	"WEISSEMACHT", "WHITEPOWER", "WHITEPRIDE", "WHITEPOWR", "BLUTUNDEHRE", "BLOODANDHONO", "RAHOWA", "HOLOCAUST", "HOLOKAUST", "AUSCHWITZ", "VERGAS", "KKK", "DAESH", "ALQAIDA", "ALKAIDA", "TALIBAN",
	"NIGG", "NEGER", "KANAKE", "FAGGOT", "TRANNY", "JUDENR", "JUDENS", "SAUJUDE", "KIKES", "CHINK"]
## Only on their own. The first five are kept off German number plates too.
const NEVER_ALONE := ["SS", "SA", "HJ", "KZ", "NS", "WP", "ISIS", "Z", "KIKE", "GOOK", "SPIC", "PAKI", "RAPE", "RAPIST", "FAG"]
const NEVER_NUMBERS := ["88", "1488", "8814", "1888"]
const SAME := {"0": "O", "1": "I", "3": "E", "4": "A", "5": "S", "6": "G", "7": "T", "8": "B", "9": "G", "Ä": "A", "Ö": "O", "Ü": "U", "ß": "SS", "Á": "A", "É": "E", "!": "I"}

static var _done := {} ## design -> finished picture

var layers := []:
	set(to):
		layers = tidy(to)
		for row in get_children():
			row.queue_redraw()
		render_target_update_mode = UPDATE_ONCE

func _init() -> void:
	size = Vector2i(1024, 1024)
	transparent_bg = true
	disable_3d = true
	render_target_update_mode = UPDATE_ONCE
	canvas_item_default_texture_filter = DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	for i in ROWS.size():
		var row := Control.new()
		row.position = Vector2(0, ROWS[i][0])
		row.size = Vector2(1024, ROWS[i][1])
		row.clip_contents = true
		row.draw.connect(_draw_row.bind(row, i))
		add_child(row)

## The finished picture for a car. It is empty until the next frame has been drawn.
static func picture(of: Array) -> Texture2D:
	var key := JSON.stringify(of)
	if not _done.has(key):
		if _done.size() > 12: # cars on screen keep theirs
			_done.clear()
		_done[key] = ImageTexture.create_from_image(Image.create_empty(4, 4, false, Image.FORMAT_RGBA8))
		var artist := Livery.new()
		artist.layers = of
		Engine.get_main_loop().root.add_child.call_deferred(artist) # not Game: the market and the tests load this file before there is one
		artist._develop(_done[key])
	return _done[key]

func _develop(to: ImageTexture) -> void:
	for i in 2:
		await RenderingServer.frame_post_draw
	var image := get_texture().get_image()
	if image: # not without a screen
		image.generate_mipmaps() # the car is drawn much smaller than this
		to.set_image(image)
	queue_free()

# --- Rules ------------------------------------------------------------------

## Only what the editor could have made, whatever a save file says.
static func tidy(of: Array) -> Array:
	var out := []
	var texts := 0
	for raw in of:
		if not raw is Dictionary or out.size() == MOST:
			continue
		var l: Dictionary = {"kind": "", "what": "", "top": false, "x": 0.0, "y": 0.6, "size": 0.3, "turn": 0.0, "color": COLORS[0]}.merged(raw, true)
		var known: bool = l.what in BANDS if l.kind == "band" else l.what in STICKERS if l.kind == "sticker" else l.kind in ["number", "text"]
		if not known:
			continue
		if is_text(l):
			texts += 1
			l.what = letters(l.what, l.kind == "number")
			if texts > MOST_TEXTS:
				continue
		var room: Array = SIZES[l.what if l.kind == "band" else l.kind]
		if not str(l.color).is_valid_html_color():
			l.color = COLORS[0]
		l.size = clampf(l.size, room[0], room[1])
		l.turn = clampf(l.turn, -TURN[l.kind], TURN[l.kind])
		l.x = clampf(l.x, -2.4, 2.4)
		l.y = clampf(l.y, -0.9 if l.top else 0.15, 0.9 if l.top else 1.6)
		out.append(l)
	return out.filter(func(l: Dictionary) -> bool: return not is_text(l)) if unfit(out) else out

## One of SHADES of a colour.
static func shade(color: String, by: float) -> String:
	return (Color(color).darkened(-by) if by < 0.0 else Color(color).lightened(by)).to_html(false)

static func is_text(l: Dictionary) -> bool:
	return l.kind in ["number", "text"]

## Do the texts on the sides, or those seen from above, say something forbidden?
static func unfit(of: Array) -> bool:
	return [false, true].any(func(top: bool) -> bool:
		return forbidden(of.filter(func(l: Dictionary) -> bool: return is_text(l) and l.top == top).map(func(l: Dictionary) -> String: return l.what)))

## What is left of a text when only letters, digits and a few signs count. Dashes and bars would be building blocks.
static func letters(text: String, number := false) -> String:
	var out := ""
	for c in text:
		if c.is_valid_int() or (not number and (c.to_upper() != c.to_lower() or c in " .!?&'")):
			out += c
	return out.left(3 if number else LETTERS)

## Would anybody have to be ashamed of these texts, one by one or side by side?
static func forbidden(texts: Array) -> bool:
	var all := texts.duplicate()
	for a in texts.size():
		for b in texts.size():
			if a != b:
				all.append(texts[a] + texts[b])
	all.append("".join(texts))
	for text: String in all:
		for line in [text, text.replace(" ", "")]:
			var run := ""
			for c in line + "x": # every number in it
				if c.is_valid_int():
					run += c
				elif run in NEVER_NUMBERS:
					return true
				else:
					run = ""
		for plain in [_plain(text, false), _plain(text, true)]:
			if plain in NEVER_ALONE or NEVER.any(func(word: String) -> bool: return word in plain or word in _single(plain)):
				return true
	return false

## Capitals only. swap: digits that stand for letters become those letters.
static func _plain(text: String, swap: bool) -> String:
	var out := ""
	for c in text.to_upper():
		if c in SAME and (swap or not (c.is_valid_int() or c == "!")):
			out += SAME[c]
		elif c.to_lower() != c or c.is_valid_int():
			out += c
	return out

## Without doubled letters: NNAAZZII
static func _single(text: String) -> String:
	var out := ""
	for c in text:
		if not out.ends_with(c):
			out += c
	return out

## What a car without vinyl has.
static func none() -> Dictionary:
	return {on = [], fit = 0.0, off = [], draft = [], plate = ""}

static func price(of: Array) -> int:
	return PRICE[0] + PRICE[1] * of.size()

## The same design after somebody has put it on by hand. fit: how good they are, 0 to 100.
static func stuck_on(of: Array, fit: float, rng: RandomNumberGenerator) -> Array:
	var off := 1.0 - minf(fit / 90.0, 1.0)
	return tidy(of).map(func(l: Dictionary) -> Dictionary:
		l.x = snappedf(l.x + rng.randf_range(-0.10, 0.10) * off, 0.001)
		l.y = snappedf(l.y + rng.randf_range(-0.05, 0.05) * off, 0.001)
		l.turn = snappedf(l.turn + rng.randf_range(-8.0, 8.0) * off * (0.4 if l.kind == "band" else 1.0), 0.1)
		return l)

# --- Drawing ----------------------------------------------------------------

## row 0: a side with the nose to the left, 1: with the nose to the right, 2: from above, nose to the right.
func _draw_row(on: Control, row: int) -> void:
	for order in 3:
		for l in layers:
			if _order(l) == order and l.top == (row == 2):
				var nose := -1.0 if row == 0 else 1.0
				_draw_layer(on, l, Vector2(512.0 + nose * l.x * METRE, ((HALF if l.top else HIGH) - l.y) * METRE), 1.0, nose)

static func _order(l: Dictionary) -> int:
	return 2 if is_text(l) else ["band", "sticker"].find(l.kind)

static func _draw_layer(on: Control, l: Dictionary, at: Vector2, zoom := 1.0, nose := 1.0) -> void:
	on.draw_set_transform(at, deg_to_rad(-l.turn * nose), Vector2(1.0 if is_text(l) else nose, 1.0) * zoom)
	match l.kind:
		"band": _band(on, l.what, l.size * METRE, Color(l.color))
		"sticker": _sticker(on, l.what, l.size * METRE, Color(l.color))
		_: _write(on, l.what, l.size * METRE, Color(l.color), l.kind == "number")

## For a button: one layer in the middle, as big as it fits.
static func small(on: Control, l: Dictionary) -> void:
	var zoom: float = {"swoosh": 0.12, "flames": 0.16, "fade": 0.2}.get(l.what, 0.25) if l.kind == "band" else 40.0 / (l.size * METRE)
	if l.kind == "text":
		zoom = minf(zoom, (on.size.x - 14.0) / (_width(l.what, _big(l.size * METRE)) + 1.0))
	_draw_layer(on, l, on.size / 2.0 + Vector2(on.size.x * 0.25 if l.what == "flames" else 0.0, 0.0), zoom)

## The uppermost layer at this spot of the car, or -1.
static func under(of: Array, spot: Vector2, top: bool) -> int:
	var found := -1
	for i in of.size():
		var l: Dictionary = of[i]
		var d := spot - Vector2(l.x, l.y)
		var s: float = l.size / 2.0 + 0.05 # a finger is not a needle
		var wide := s
		if l.kind == "text":
			wide = _width(l.what, _big(l.size * METRE)) / METRE / 2.0 + 0.05
		var hit := absf(d.x) < wide and absf(d.y) < s
		if l.kind == "band":
			match l.what:
				"half": hit = d.y < 0.05
				"hills", "pixels": hit = d.y < s
				"fade": hit = d.x < s
				"slash", "slashes": hit = absf(d.x + d.y * 0.45) < s
				"swoosh": hit = absf(d.x) < 1.75 and absf(d.y) < s
				"flames": hit = d.x > -1.7 * l.size and absf(d.y) < s
				_: hit = absf(d.y) < s
		if hit and l.top == top and (found < 0 or _order(l) >= _order(of[found])):
			found = i
	return found

## Font size for capitals this many dots high: 7 of the 10 dots of a line.
static func _big(high: float) -> int:
	return maxi(roundi(high / 7.0), 1) * 10

static func _width(text: String, big: int) -> float:
	return ThemeDB.fallback_font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, big).x - big / 10.0

static func _write(on: Control, text: String, high: float, color: Color, number: bool) -> void:
	var ink := color
	if number: # on a round white field, as on a real race car
		on.draw_circle(Vector2.ZERO, high / 2.0, Color("14141c"))
		on.draw_circle(Vector2.ZERO, high / 2.0 - 4.0, color)
		ink = Color("14141c") if color.get_luminance() > 0.35 else Color("f2eee2")
		high *= 0.66 if text.length() < 3 else 0.46
	var big := _big(high)
	on.draw_string(ThemeDB.fallback_font, Vector2(-_width(text, big) / 2.0, big * 0.35), text, HORIZONTAL_ALIGNMENT_LEFT, -1, big, ink)

static func _sticker(on: Control, what: String, wide: float, color: Color) -> void:
	var sheet := preload("res://textures/stickers.png")
	var place := Rect2(-wide / 2.0, -wide / 2.0, wide, wide)
	var from := Rect2(STICKERS.find(what) * 16, 0, 16, 16)
	on.draw_texture_rect_region(sheet, place, from, color)
	from.position.y = 16
	on.draw_texture_rect_region(sheet, place, from)

## The nose is to the right. t: how thick.
static func _band(on: Control, what: String, t: float, color: Color) -> void:
	const FAR := 1200.0
	match what:
		"line":
			on.draw_rect(Rect2(-FAR, -t / 2.0, FAR * 2.0, t), color)
		"double":
			for side in [-1.0, 1.0]:
				on.draw_rect(Rect2(-FAR, side * t * 0.31 - t * 0.19, FAR * 2.0, t * 0.38), color)
		"checker":
			var s := t / 2.0
			for i in range(-int(FAR / s), int(FAR / s)):
				on.draw_rect(Rect2(i * s, -s if i % 2 else 0.0, s, s), color)
		"teeth":
			var line := PackedVector2Array()
			for i in range(-int(FAR / t) * 2, int(FAR / t) * 2):
				line.append(Vector2(i * t * 0.5, t * (0.3 if i % 2 else -0.3)))
			on.draw_polyline(line, color, t * 0.32)
		"half":
			on.draw_rect(Rect2(-FAR, 0, FAR * 2.0, FAR), color)
		"triple":
			for y in [-0.4, 0.0, 0.4]:
				on.draw_rect(Rect2(-FAR, (y - 0.1) * t, FAR * 2.0, t * 0.2), color)
		"pin": # a broad one between two thin ones
			for part in [[-0.5, 0.08], [-0.3, 0.6], [0.42, 0.08]]:
				on.draw_rect(Rect2(-FAR, part[0] * t, FAR * 2.0, maxf(part[1] * t, 2.0)), color)
		"wave":
			var line := PackedVector2Array()
			for x in range(-int(FAR), int(FAR), 8):
				line.append(Vector2(x, sin(x / (t * 1.1)) * t * 0.3))
			on.draw_polyline(line, color, t * 0.34)
		"dots":
			for i in range(-int(FAR / t), int(FAR / t)):
				on.draw_circle(Vector2(i * t * 1.35, 0.0), t / 2.0, color)
		"honey": # three rows of cells
			var r := t / 5.2
			for row in [-1, 0, 1]:
				for i in range(-int(FAR / r / 1.8), int(FAR / r / 1.8)):
					var cell := PackedVector2Array()
					for k in 6:
						cell.append(Vector2((i + 0.5 * absi(row)) * r * 1.8, row * r * 1.56) + Vector2.from_angle((k + 0.5) * PI / 3.0) * r * 0.9)
					on.draw_colored_polygon(cell, color)
		"drips": # runs down from a line that never ends
			on.draw_rect(Rect2(-FAR, -t / 2.0, FAR * 2.0, t * 0.3), color)
			var wide := maxf(t * 0.16, 8.0)
			for i in range(-int(FAR / wide), int(FAR / wide)):
				var long: float = t * [0.1, 0.45, 0.2, 0.62, 0.05, 0.3, 0.5, 0.15, 0.38][posmod(i, 9)]
				on.draw_rect(Rect2(i * wide * 1.1, -t * 0.21, wide * 0.9, long), color)
				on.draw_circle(Vector2(i * wide * 1.1 + wide * 0.45, -t * 0.21 + long), wide * 0.45, color)
		"hills": # a ridge, and everything below it
			var ridge := PackedVector2Array([Vector2(FAR, FAR), Vector2(-FAR, FAR)])
			for i in range(-12, 13):
				ridge.append(Vector2(i * 100.0, t * [0.5, -0.2, 0.25, -0.5, 0.1, -0.05, 0.4, -0.35][posmod(i, 8)]))
			on.draw_colored_polygon(ridge, color)
		"pixels": # solid below, and it crumbles upwards
			const DOT := 16.0
			var rows := maxi(int(t / DOT), 2)
			on.draw_rect(Rect2(-FAR, t / 2.0, FAR * 2.0, FAR), color)
			for row in rows:
				for i in range(-int(FAR / DOT), int(FAR / DOT)):
					if posmod(i * 7919 + row * 104729 + i * i * 31 * (row + 3), 97) / 97.0 < 1.0 - (row + 1.0) / (rows + 1.0):
						on.draw_rect(Rect2(i * DOT, t / 2.0 - (row + 1) * DOT, DOT, DOT), color)
		"fade": # from the back, smaller and smaller dots towards the nose
			var step := 20.0
			on.draw_rect(Rect2(-FAR, -FAR, FAR - t * METRE / 100.0, FAR * 2.0), color)
			for i in int(t * METRE / 50.0 / step) + 1:
				var left := 1.0 - i * step / (t * METRE / 50.0)
				for k in range(-16, 17):
					var dot := step * left * 1.15
					on.draw_rect(Rect2(-t * METRE / 100.0 + i * step - dot / 2.0 + step / 2.0, (k + (i % 2) * 0.5) * step - dot / 2.0, dot, dot), color)
		"slash", "slashes":
			var lean := 0.45 # back at the top
			var left := -t / 2.0
			for part in [[0.0, 1.0]] if what == "slash" else [[0.0, 0.5], [0.6, 0.22], [0.9, 0.1]]:
				var a: float = left + part[0] * t
				var b: float = a + part[1] * t
				on.draw_colored_polygon(PackedVector2Array([Vector2(a - FAR * lean, -FAR), Vector2(b - FAR * lean, -FAR), Vector2(b + FAR * lean, FAR), Vector2(a + FAR * lean, FAR)]), color)
		"swoosh": # always two thirds of the car long
			for part in [[0.0, 1.0, color], [0.55, 0.5, color.lightened(0.35) if color.get_luminance() < 0.7 else color.darkened(0.3)]]:
				var upper := PackedVector2Array()
				var lower := PackedVector2Array()
				for i in 25:
					var k := i / 24.0
					var x := lerpf(-340.0, 340.0, k)
					var y: float = (sin(k * PI * 1.15 + 0.35) * -0.55 + 0.35 + part[0] * 0.5) * t
					var thick: float = sin(k * PI) * sin(k * PI * 0.5 + 0.4) * 0.26 * t * part[1]
					upper.append(Vector2(x, y - thick))
					lower.append(Vector2(x, y + thick))
				lower.reverse()
				on.draw_colored_polygon(upper + lower.slice(1, 24), part[2])
		"flames": # out of the nose
			for part in [[1.0, color.darkened(0.35)], [0.84, color], [0.55, color.lerp(Color("f8d848"), 0.65)]]:
				var edge := PackedVector2Array([Vector2(FAR, -t / 2.0 * part[0])])
				var tongues := [1.25, 0.8, 1.7, 1.0, 1.45]
				for i in tongues.size():
					var top: float = (i / 5.0 - 0.5) * t * part[0]
					var deep: float = t * part[0] / 5.0
					var tip: float = -tongues[i] * t * part[0] + (1.0 - part[0]) * t * 0.5
					edge.append_array([Vector2(t * 0.25, top + deep * 0.1), Vector2(tip * 0.35, top + deep * 0.05), Vector2(tip * 0.7, top - deep * 0.05), Vector2(tip, top - deep * 0.25),
						Vector2(tip * 0.65, top + deep * 0.6), Vector2(tip * 0.3, top + deep * 0.92)])
				edge.append(Vector2(FAR, t / 2.0 * part[0]))
				on.draw_colored_polygon(edge, part[1])
