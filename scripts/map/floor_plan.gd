extends RefCounted

# Keep an orthographic X/Z projection of the furnished house. Only scenery
# registered during construction belongs here, never actors or their routes.
const Art = preload("res://scripts/map/furniture.gd")
const UNIT := 40.0
const SIZE := Vector2(816, 720)
const ORIGIN := Vector2(348, 280)
var height: float
var stair_x: float
var art := Art.new()
var walls := {}
var windows := {}
var doors := {}
var props := {}
var cache := {}


func setup(h: float, stairs: float, accents: Array, fabrics: Array):
	height = h
	stair_x = stairs
	art.accents = accents
	art.fabrics = fabrics
	for level in [-1, 0, 1]:
		walls[level] = []
		windows[level] = []
		doors[level] = []
		props[level] = [[], [], [], [], []]


static func project(p: Vector3) -> Vector2:
	return ORIGIN + Vector2(p.x, p.z) * UNIT


func wall(p: Vector3, length: float, vertical: bool):
	var span := Vector2.DOWN if vertical else Vector2.RIGHT
	walls[roundi(p.y / height)].append(Rect2(project(p) - span * length * UNIT / 2, span * length * UNIT))


func window(p: Vector3, width: float):
	windows[roundi(p.y / height)].append([project(p), width * UNIT])


func door(p: Vector3):
	doors[roundi(p.y / height)].append(project(p))


func place(kind: String, node: Node3D, layer := 1, room := -1):
	var p := node.global_position
	# Include ceiling fixtures in the storey below them. Allow for transform rounding at floor level.
	var level := floori((p.y + 0.001) / height)
	var axis := node.global_basis.x
	var angle := rad_to_deg(atan2(axis.z, axis.x))
	var ratio := (axis.length() if kind == "plant" else 1.0) * UNIT / 48.0
	props[level][layer].append([kind, project(p), angle, ratio, room])


func texture(level: int) -> Texture2D:
	if not cache.has(level):
		var img := Image.new()
		var err := img.load_svg_from_string(compose(level), 2.0)
		if err != OK:
			push_error("Floor plan SVG %d: %s" % [level, error_string(err)])
			return null
		img.generate_mipmaps()
		cache[level] = ImageTexture.create_from_image(img)
	return cache[level]


func compose(level: int) -> String:
	var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="816" height="720" viewBox="0 0 816 720" stroke-linejoin="round" stroke-linecap="round">'
	svg += art.GRADIENTS + flooring(level)
	for i in props[level].size():
		if i == 3:
			svg += structure(level)
		for item in props[level][i]:
			var point: Vector2 = item[1]
			svg += (
				'<g transform="translate(%.2f %.2f) rotate(%.2f) scale(%.3f)">'
				% [point.x, point.y, item[2], item[3]]
			)
			svg += art.draw(item[0], item[4], level) + "</g>"
	return svg + "</svg>"


func flooring(level: int) -> String:
	var svg := ""
	for i in [9, 6, 3]:
		svg += art.rect(28 - i, 51 - i, 760 + 2 * i, 640 + 2 * i, 8, "#082331", 0.28)
	svg += art.rect(28, 40, 760, 640, 0, "#8b6050" if level >= 0 else "#486379")
	var tints := ["#edb47e", "#efbe8c", "#ebb27a", "#e7ac75", "#edb782", "#f3c18e"]
	if level > 0:
		tints = ["#f3c593", "#f5ca94", "#edba85", "#efbc81", "#f6c994", "#f1c690"]
	if level < 0:
		tints = ["#8fafb7", "#88a8b3", "#94b4b8", "#8aaab6", "#88a7b4", "#8caeba"]
	var rng := RandomNumberGenerator.new()
	rng.seed = 311 + level
	for row in 40:
		var y := 40 + row * 16
		var x := 28
		while x < 788:
			var w := mini(788 - x, rng.randi_range(52, 156) if x == 28 else rng.randi_range(116, 214))
			svg += art.rect(x, y, w - 0.6, 15.45, 0, tints[rng.randi_range(0, 5)])
			svg += art.rect(x, y, w - 0.6, 1.8, 0, "#fff2cc", 0.24)
			if w > 64 and level >= 0:
				svg += art.rect(
					x + 8,
					y + rng.randi_range(4, 11),
					w * rng.randf_range(0.26, 0.84),
					1.5,
					1,
					"#995128",
					0.13
				)
			x += w
	svg += art.rect(28, 40, 760, 640, 0, "url(#daylight)", 0.48)
	for win in windows[level]:
		var pt: Vector2 = win[0]
		var w: float = win[1]
		var sign_y := 1 if pt.y < 100 else -1
		for pane in 3:
			var x: float = pt.x - w / 2 + w * pane / 3
			svg += (
				'<path d="M%.1f %.1f h%.1f l56 %d h%.1f Z" fill="#fff8c9" opacity=".22"/>'
				% [x, pt.y, w / 3 - 4, sign_y * 95, -w / 3 + 4]
			)
	var step_x := project(Vector3(stair_x, 0, 0)).x
	var step_y := project(Vector3(stair_x, 0, -2)).y
	svg += art.rect(step_x - 48, step_y, 96, 224, 0, "#744335")
	for i in 20:
		var y := step_y + i * 11.2
		svg += art.rect(step_x - 47, y, 94, 10, 0, "#cf8858")
		svg += art.rect(step_x - 47, y + 7, 94, 3.5, 1, "#ffca85")
	svg += art.rect(step_x - 48, step_y, 96, 224, 0, "url(#stairShade)")
	for d in [-1, 1]:
		svg += art.raised(step_x + d * 43 - 3, step_y - 1, 6, 226, 2, "#d1995f", "#784634", 2)
	return svg


func structure(level: int) -> String:
	var svg := ""
	# Draw each course across the whole floor so wall junctions stay seamless.
	for course in [
		[10, 9, "#482a36", 0.12],
		[8, 5, "#55343c", 0.28],
		[7, 4, "#754939", 1],
		[7, 0, "#563c39", 1],
		[5, 0, "#ffe6b7", 1],
		[3, -2, "#fff9e5", 1]
	]:
		for line: Rect2 in walls[level]:
			var b := line.grow(course[0])
			svg += art.rect(
				b.position.x, b.position.y + course[1], b.size.x, b.size.y, 2, course[2], course[3]
			)
	for pt: Vector2 in doors[level]:
		svg += art.rect(pt.x - 6, pt.y - 28, 12, 56, 1, "#ffe1a0", 0.59)
		for dy in [-30.4, 30.4]:
			svg += art.raised(pt.x - 8, pt.y + dy - 5, 16, 10, 2, "#fff7e3", "#915330", 2)
	for win in windows[level]:
		var pt: Vector2 = win[0]
		var w: float = win[1]
		var x := pt.x - w / 2
		svg += art.raised(x, pt.y - 7, w, 15, 2, "#70c9d6", "#315d68", 3)
		svg += art.rect(x, pt.y - 4, w, 4, 0, "#d9faff")
		for i in 4:
			svg += art.rect(x + i * w / 3 - 2, pt.y - 7, 4, 14, 0, "#fffde7")
		for side in [-1, 1]:
			var a: float = pt.x + side * (w / 2 - 8)
			for i in 4:
				svg += art.rect(
					a - 12 + i * 5,
					pt.y + (5 if pt.y < 100 else -16),
					5,
					12,
					2,
					"#ffb448" if i % 2 else "#ffe187"
				)
	return svg
