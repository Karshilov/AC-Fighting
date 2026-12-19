extends "res://scripts/world/interior.gd"

const Rental = preload("res://scripts/lease.gd")
const H := 3.4
const STAIRS := -6.75
const ACCENTS := ["378368", "c46243", "c88722", "3677a1", "8367be"]
const FABRICS := ["80c19a", "ed8968", "f0b346", "588dbc", "8867b4"]
const ROUTE := [
	Vector3(-6.75, -3.4, 4.45),
	Vector3(-6.75, -3.4, 3.6),
	Vector3(-6.75, 0, -2),
	Vector3(-6.75, 0, -2.52),
	Vector3(-5.18, 0, -2.52),
	Vector3(-2.52, 0, -1.78),
	Vector3(-2.46, 0, 1.12),
	Vector3(-0.52, 0, 1.08)
]
var beds := []
var windows := []
var shades := []
var flags := []
var plaques := []
var fan_points := []
var roommate: Node3D
var clocks := preload("res://scripts/world/clocks.gd").new()
var keepsakes := preload("res://scripts/world/keepsakes.gd").new()
var people := preload("res://scripts/world/household.gd").new()
var wheel: Node3D
var sun_patches := []
var route_length := 0.0
var desk_lights := []
var stain: Node3D
var puddles: Node3D
var showers: Node3D
var raindrops := []
var drip: Node3D


func build(typeface: SystemFont):
	font = typeface
	plan.setup(H, STAIRS, ACCENTS, FABRICS)
	lighting()
	garden()
	for floor_id in [-1, 0, 1]:
		storey(floor_id)
		east_side(floor_id)
	for low in [-1, 0]:
		stair(low)
	for index in 5:
		suite(index)
	make_fan()
	living()
	kitchen()
	entrance()
	details()
	communal()
	utilities()
	clocks.build(self)
	people.build(self)
	keepsakes.build(self)
	roommate = people.residents[4]
	for i in range(1, ROUTE.size()):
		route_length += ROUTE[i - 1].distance_to(ROUTE[i])
	leak()


func slab(x1: float, x2: float, z1: float, z2: float, y: float, paint: String):
	var size := Vector3(x2 - x1, 0.2, z2 - z1)
	var pos := Vector3((x1 + x2) / 2, y - 0.1, (z1 + z2) / 2)
	box(pos, size, CREAM, self, true)
	var n := ceili(size.z / 0.34)
	for i in n:
		var board := box(
			Vector3(pos.x, y - 0.004, z1 + (i + 0.5) * size.z / n),
			Vector3(size.x, 0.014, size.z / n - 0.006),
			paint
		)
		board.material_override = mat(paint if i % 4 else Color(paint).darkened(0.046).to_html(false))
		board.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func partition(y: float, x: float, z: float, length: float, vertical := false, paint := "f5cf9e"):
	plan.wall(Vector3(x, y, z), length, vertical)
	var node = wall(x, z, length, PI / 2 if vertical else 0.0, paint)
	node.position.y = y


func door(x: float, y: float, z: float, paint: String):
	plan.door(Vector3(x, y, z))
	for d in [-0.76, 0.76]:
		box(Vector3(x, y + 1.24, z + d), Vector3(0.22, 2.48, 0.13), paint, self, true)
	box(Vector3(x, y + 2.83, z), Vector3(0.18, 0.74, 1.65), paint, self, true)
	box(Vector3(x, y + 2.46, z), Vector3(0.23, 0.08, 1.64), OAK)


func light_at(p: Vector3, c: String, r: float, e: float) -> OmniLight3D:
	var l := OmniLight3D.new()
	add_child(l)
	l.position = p
	l.omni_range = r
	l.light_energy = e
	l.light_color = Color(c)
	return l


func storey(level: int):
	var y := H * level
	var floor_tint: String = ["d69461", "e9ac75", "719197"][level]
	var paint: String = ["f5cf9e", "f5d9b3", "859cab"][level]
	if level == -1:
		slab(-8, 11, -6, 10, y, floor_tint)
	else:
		slab(-8, -5.55, -6, -2, y, floor_tint)
		slab(-8, -5.55, 3.6, 10, y, floor_tint)
		slab(-5.55, 11, -6, 10, y, floor_tint)
	for x in [-8, 11]:
		partition(y, x, 2, 16.1, true, paint)
	if level == -1:
		partition(y, 1.5, -6, 19, false, paint)
	else:
		partition(y, -3.75, -6, 8.5, false, paint)
		window(Vector3(2.25, y, -6), 3.5)
		partition(y, 5.5, -6, 3, false, paint)
		window(Vector3(8.5, y, -6), 3)
		partition(y, 10.5, -6, 1, false, paint)
	# A separate front hall leads to the rooms at both sides.
	for side in [-1, 1]:
		var cx: float = side * 4.85
		partition(y, cx, 5.5, 6.3, false, paint)
		if level == -1 and side == 1:
			partition(y, cx, 10, 6.3, false, paint)
		else:
			partition(y, cx - 2.3, 10, 1.7, false, paint)
			partition(y, cx + 2.3, 10, 1.7, false, paint)
		partition(y, side * 1.7, 5.78, 0.56, true, paint)
		partition(y, side * 1.7, 8.8, 2.4, true, paint)
		door(1.7 * side, y, 6.83, CREAM)
	if level == 0:
		partition(y, -1.45, 10, 0.5)
		partition(y, 1.05, 10, 1.3)
		solid(Vector3(-0.4, 1.6, 10), Vector3(1.6, 3.2, 0.14))
		box(Vector3(-0.4, 2.82, 10), Vector3(1.61, 0.76, 0.16), paint)
	else:
		partition(y, 0, 10, 3.4, false, paint)
		picture(Vector3(0, y + 1.65, 9.86), 1.9, PI)
	if level >= 0:
		partition(y, 3.38, 1.92, 3.34)
		partition(y, 5.03, 3.7, 3.65, true)
		partition(y, 1.75, 4.45, 2.1, true)
		door(1.75, y, 2.68, CREAM)
		bathroom(level)
		for z in [-5.82, 1.94, 5.38]:
			box(Vector3(2.72, y + 3.12, z), Vector3(16.46, 0.16, 0.15), OAK)
		if level == 1:
			box(Vector3(1.5, 6.7, 2), Vector3(19.2, 0.2, 16.2), CREAM)
			for side in [-1, 1]:
				box(Vector3(1.5 + 4.8 * side, 8.25, 2), Vector3(10.4, 0.22, 16.65), "74423e").rotation.z = (
					-0.31 * side
				)
			for z in [-6, 10]:
				for i in 14:
					box(Vector3(1.5, 6.82 + i * 0.212, z), Vector3(19.0 - i * 1.35, 0.217, 0.14), CREAM)
	else:
		partition(y, 0.55, 2.2, 4.5, false, paint)
		partition(y, 8.3, 2.2, 5.4, false, paint)
	light_at(Vector3(-3.35, y + 2.56, 3.66), "ffd69e" if level >= 0 else "abcfff", 5.8, 1.1)
	light_at(Vector3(0, y + 2.6, 7.4), "ffdaa4", 4.5, 1.2)
	if level != 0:
		light_at(Vector3(1, y + 2.62, -0.56), "ffeab7" if level > 0 else "82bbf4", 7.5, 1.3)
	if level >= 0:
		light_at(Vector3(6, y + 2.42, -0.34), "ffdabe", 4.5, 0.8)


func east_side(level: int):
	var y := H * level
	partition(y, 9.5, 5.5, 3)
	partition(y, 9.5, 10, 3)
	if level == -1:
		for x in [8.1, 9.6]:
			for z in [7.28, 8.7]:
				var crate := box(Vector3(x, y + 0.48, z), Vector3(1.28, 0.96, 1.24), WOOD, self, true)
				plan.place("crate", crate)
				box(Vector3(x, y + 0.48, z), Vector3(0.2, 0.97, 1.26), OAK)
		for j in 4:
			plan.place(
				"cabinet",
				box(Vector3(7.2 + j * 0.89, y + 0.66, -5.42), Vector3(0.85, 1.32, 0.76), BLUE, self, true)
			)
		return
	# A window bench in the new bay and a quiet corner in each east bedroom.
	for z in [-5.28, 9.4]:
		var x := 8.51 if z < 0 else 9.42
		var bench := group(Vector3(x, y, z))
		plan.place("island", bench)
		box(Vector3(0, 0.26, 0), Vector3(2.32, 0.52, 0.81), OAK, bench, true)
		box(Vector3(0, 0.57, 0), Vector3(2.33, 0.11, 0.84), FABRICS[level * 2 + 1], bench)
		for side in [-1, 1]:
			oval(Vector3(0.79 * side, 0.76, 0), Vector3(0.59, 0.38, 0.52), GOLD if side > 0 else CREAM, bench)
		plant(Vector3(x - 0.98, y, z + 1.26) if z < 0 else Vector3(10.27, y, 6.25), 1.34)
	plan.place(
		"round_rug",
		oval(Vector3(8.5, y + 0.018, -2.19), Vector3(4.64, 0.022, 4.1), "7fb891" if level == 0 else "dea6bb"),
		0
	)
	for side in [-1, 1]:
		var pos := Vector3(8.5 + 1.36 * side, y + 0.33, -2.2)
		plan.place("pouf", oval(pos, Vector3(1.45, 0.65, 1.08), PEACH))
		solid(pos, Vector3(1.22, 0.53, 0.9))
	var table := Vector3(8.5, y + 0.55, -2.2)
	plan.place("dining", cyl(table, 0.68, 0.08, OAK))
	solid(table - Vector3.UP * 0.25, Vector3(1.13, 0.58, 1.12))
	cyl(table - Vector3.UP * 0.28, 0.13, 0.54, WOOD)
	for j in 3:
		box(table + Vector3(0, 0.07 + j * 0.06, 0), Vector3(0.54, 0.05, 0.37), FABRICS[j]).rotation.y = (
			j * 0.19
		)
	picture(Vector3(10.9, y + 1.73, -2.15), 1.67, -PI / 2)
	light_at(Vector3(8.5, y + 2.66, -2.0), "ffdbb5", 5, 1.45)
	light_at(Vector3(9.45, y + 2.7, 8.0), "ffe1bf", 4, 1.08)


func stair(low: int):
	# A single sloped collision surface keeps the camera level over the steps.
	var y := low * H
	var slope := atan2(H, 5.6)
	var ramp := group(Vector3(STAIRS, y + H / 2, 0.8))
	ramp.rotation.x = slope
	solid(Vector3(0, -0.07, 0), Vector3(2.38, 0.14, Vector2(H, 5.6).length()), ramp)
	for i in 20:
		var z := 3.6 - (i + 0.5) * 0.28
		var top := y + (i + 0.5) * H / 20
		box(Vector3(STAIRS, top - 0.11, z), Vector3(2.36, 0.216, 0.28), WOOD)
		box(Vector3(STAIRS, top - 0.021, z), Vector3(2.4, 0.045, 0.292), OAK)
		for x in [-7.85, -5.65]:
			if i % 2 == 0:
				cyl(Vector3(x, top + 0.44, z), 0.036, 0.93, CREAM)
	for x in [-7.85, -5.65]:
		rod(Vector3(x, y + 0.93, 3.6), Vector3(x, y + H + 0.93, -2), 0.062, WOOD)
	# Fence the long side. The two short ends open onto opposite landings.
	partition(y, -5.55, 0.8, 5.6, true, "e9bb8e")
	if low == 0:
		plan.wall(Vector3(-5.55, H, 0.8), 5.6, true)
		plan.wall(Vector3(STAIRS, H, 3.6), 2.5, false)
		box(Vector3(-5.55, H + 0.5, 0.8), Vector3(0.16, 1, 5.6), GREEN, self, true)
		box(Vector3(-5.55, H + 1.03, 0.8), Vector3(0.22, 0.07, 5.6), OAK)
		box(Vector3(STAIRS, H + 0.52, 3.6), Vector3(2.5, 1.04, 0.13), GREEN, self, true)
		box(Vector3(STAIRS, H + 1.07, 3.6), Vector3(2.5, 0.07, 0.22), OAK)
	else:
		partition(y, STAIRS, -2, 2.53)
	for up in [true, false]:
		var h := y if up else y + H
		var z := 4.58 if up else -2.89
		for h_step in [1.65, 1.84]:
			box(Vector3(-7.91, h + h_step, z), Vector3(0.04, 0.052, 0.63), GOLD).rotation.x = (
				0.32 if up else -0.32
			)
	light_at(Vector3(STAIRS, y + 3.73, 0.8), "ffce83", 4.2, 1.25)


func suite(i: int):
	var level: int = Rental.LEVELS[i]
	var y := level * H
	var side := 1 if i % 2 == 0 else -1
	var x := -4.85 * side
	var accent: String = ACCENTS[i]
	var g := group(Vector3(x, y, 9.98))
	g.rotation.y = PI
	var nameplate := group(Vector3(-1.56 * side, y + 1.62, 8.32))
	nameplate.rotation.y = side * PI / 2
	box(Vector3.ZERO, Vector3(1.22, 0.59, 0.07), accent, nameplate)
	label3(Rental.ROOMS[i].left(3), Vector3(0, 0, 0.05), 0.21, TRIM, nameplate)
	plaques.append(nameplate)
	var win := group(Vector3(0, 0, 0.08), g)
	if i == 4:
		plan.window(Vector3(x, y, 10), 2.9)
		box(Vector3(0, 1.6, 0), Vector3(2.92, 3.2, 0.16), "728493", win, true)
		box(Vector3(0, 2.32, 0.1), Vector3(2.34, 0.8, 0.1), CREAM, win)
		box(Vector3(0, 2.32, 0.17), Vector3(2.22, 0.66, 0.06), "a5dcdf", win)
		for j in 5:
			box(Vector3(j * 0.43 - 0.86, 2.32, 0.21), Vector3(0.03, 0.67, 0.05), BLUE, win)
		spot("window4", Vector3(x, y + 2.22, 9.62))
	else:
		window(Vector3(x, y, 10), 2.9, PI)
		spot("window%d" % i, Vector3(x, y + 1.56, 9.82))
		var patch := box(Vector3(0, 0.016, 1.28), Vector3(2.36, 0.009, 2.18), "ffec984c", g)
		sun_patches.append(patch)
	var blind := group(Vector3(0, 0, 0.22), win)
	shades.append(blind)
	box(Vector3(0, 1.85, 0.07), Vector3(2.74, 2.05, 0.04), accent, blind)
	for j in 11:
		box(Vector3(0, 0.9 + j * 0.187, 0.1), Vector3(2.71, 0.018, 0.03), CREAM, blind)
	var flag := group(Vector3(0.75, 2.23 if i == 4 else 1.92, 0.39), win)
	flags.append(flag)
	box(Vector3(0, -0.27, 0), Vector3(0.105, 0.54, 0.013), "fffdf1", flag)
	windows.append(win)
	var bed := group(Vector3(1.97 * side, 0, 1.44), g)
	if i in [1, 4]:
		bed.position = Vector3(1.79 * side, 0, 2.04)
		bed.rotation.y = -side * PI / 2
	if i == 2:
		bed.position = Vector3(2.04, 0, 2.91)
		bed.rotation.y = PI
	plan.place("bed", bed, 1, i)
	shadow(Vector3.ZERO, 2.24, 3.14, bed)
	box(Vector3(0, 0.31, 0), Vector3(1.73, 0.54, 2.46), WOOD, bed, true)
	box(Vector3(0, 0.65, 0), Vector3(1.72, 0.22, 2.4), CREAM, bed)
	box(Vector3(0, 0.68, -1.19), Vector3(1.82, 1.28, 0.13), accent, bed)
	box(Vector3(0, 0.83, 0.35), Vector3(1.78, 0.23, 1.76), FABRICS[i], bed)
	for k in 3:
		box(Vector3(0, 0.951, 1.07 - 0.115 * k), Vector3(1.78, 0.019, 0.051), CREAM, bed)
	for dx in [-0.39, 0.39]:
		oval(Vector3(dx, 0.84, -0.78), Vector3(0.87, 0.31, 0.65), TRIM, bed)
	beds.append(bed)
	spot("bed%d" % i, bed.to_global(Vector3(-side * 0.23, 1.01, 0.52)))
	var desk := group(Vector3(-side * 2.04, 0, 0.76), g)
	if i == 2:
		desk.position = Vector3(1.83, 0, 0.58)
	if i == 4:
		desk.position = Vector3(0, 0, 0.58)
	plan.place("desk", desk, 1, i)
	box(Vector3(0, 0.76, 0), Vector3(1.78, 0.105, 0.84), OAK, desk)
	solid(Vector3(0, 0.41, 0), Vector3(1.78, 0.82, 0.84), desk)
	for dx in [-0.76, 0.76]:
		box(Vector3(dx, 0.38, 0), Vector3(0.1, 0.76, 0.81), accent, desk)
	fan_points.append(desk.global_position + Vector3(side * 0.61, 0.83, 0))
	cyl(Vector3(side * 0.63, 1.12, 0), 0.025, 0.65, WOOD, desk)
	cyl(Vector3(side * 0.63, 1.41, 0), 0.26, 0.29, accent, desk, 0.14)
	desk_lights.append(light_at(desk.global_position + Vector3(-side * 0.63, 1.24, 0), "ffba6c", 2.6, 0.8))
	var rug := group(Vector3(-side * 0.44, 0.018, 2.93), g)
	plan.place("rug", rug, 0, i)
	box(Vector3.ZERO, Vector3(2.64, 0.02, 1.76), accent, rug)
	for k in 5:
		oval(Vector3(0.49 * (k - 2), 0.015, 0), Vector3(0.42, 0.007, 1.15), "ffe4bc", rug)
	var board := group(Vector3(0, 1.68, 4.36), g)
	board.rotation.y = PI
	box(Vector3.ZERO, Vector3(6.12, 2.91, 0.04), ACCENTS[i], board)
	box(Vector3(0, 0.41, 0.07), Vector3(3.2, 0.69, 0.07), CREAM, board)
	label3(
		["花园  /  101", "B 面  /  102", "画室  /  201", "轨道  /  202", "录音中  /  B01"][i],
		Vector3(0, 0.41, 0.12),
		0.24,
		accent,
		board
	)
	var shelf := group(Vector3(1.85 * side, 0, 3.86), g)
	if i == 2:
		shelf.position = Vector3(-0.18, 0, 4.01)
	if i == 1:
		shelf.position = Vector3(-1.66, 0, 0.51)
	plan.place("shelf", shelf, 1, i)
	box(Vector3(0, 0.39, 0), Vector3(2.12, 0.78, 0.63), OAK, shelf, true)
	var feature := group(Vector3(2.97 * side, 1.87, 1.56), g)
	feature.rotation.y = -PI / 2 * side
	box(Vector3.ZERO, Vector3(2.18, 1.53, 0.065), TRIM, feature)
	box(Vector3(0, 0, 0.051), Vector3(2.02, 1.37, 0.046), accent, feature)
	decorate(i, g, desk, shelf, feature, side)
	light_at(Vector3(x, y + 2.46, 7.74), ["fff2ae", "ffd2a9", "ffcf7b", "c9eaff", "92bafb"][i], 5.8, 1.52)


func vinyl(p: Vector3, parent: Node3D):
	cyl(p, 0.414, 0.054, "37334e", parent).rotation.x = PI / 2
	cyl(p + Vector3(0, 0, 0.036), 0.146, 0.032, GOLD, parent).rotation.x = PI / 2
	cyl(p + Vector3(0, 0, 0.055), 0.028, 0.026, CREAM, parent).rotation.x = PI / 2


func decorate(i: int, g: Node3D, desk: Node3D, shelf: Node3D, feature: Node3D, side: int):
	match i:
		0:
			for k in 3:
				plant(Vector3(-0.74 + k * 0.73, 0.79, 0), 0.49 + k * 0.12, shelf)
				oval(Vector3(-0.54 + 0.54 * k, 0, 0.105), Vector3(0.38, 1.03, 0.064), "c6e886", feature).rotation.z = (
					0.3 * (k - 1)
				)
			plant(Vector3(0.32, 0.81, 0), 0.48, desk)
			plant(Vector3(-2.45, 0, 2.1), 1.16, g)
		1:
			for dx in [-0.52, 0.52]:
				vinyl(Vector3(dx, 0, 0.094), feature)
			box(Vector3(0, 0.84, 0), Vector3(1.96, 0.21, 0.56), DARK, shelf)
			for k in 17:
				box(Vector3(0.104 * (k - 8), 0.967, 0.04), Vector3(0.096, 0.055, 0.34), TRIM, shelf)
				if k % 7 in [0, 1, 3, 4, 5]:
					box(Vector3(0.104 * (k - 7.5), 1.01, -0.04), Vector3(0.063, 0.051, 0.18), DARK, shelf)
			var guitar := group(Vector3(2.54, 0, 1.73), g)
			plan.place("guitar", guitar)
			guitar.rotation.z = -0.21
			for cy in [0.45, 0.81]:
				oval(Vector3(0, cy, 0), Vector3(0.71 if cy < 0.5 else 0.55, 0.69, 0.24), WOOD, guitar)
			box(Vector3(0, 1.3, 0), Vector3(0.126, 1.15, 0.106), DARK, guitar)
			oval(Vector3(0, 0.64, 0.11), Vector3(0.26, 0.26, 0.044), DARK, guitar)
			for k in 4:
				rod(
					Vector3(k * 0.022 - 0.033, 0.32, 0.14),
					Vector3(k * 0.022 - 0.033, 1.84, 0.08),
					0.004,
					CREAM,
					guitar
				)
		2:
			var easel := group(Vector3(-1.53, 0, 1.38), g)
			easel.rotation.y = 0.25
			plan.place("easel", easel)
			solid(Vector3(0, 0.89, 0), Vector3(1.05, 1.78, 0.25), easel)
			for dx in [-0.51, 0.51]:
				rod(Vector3(dx, 0, 0), Vector3(0, 2.05, 0), 0.046, WOOD, easel)
			box(Vector3(0, 1.25, 0.12), Vector3(1.13, 1.18, 0.084), CREAM, easel)
			for k in 5:
				var c: String = FABRICS[k]
				oval(
					Vector3(0.28 * sin(k * 2), 1.57 - k * 0.15, 0.19 + 0.012 * k),
					Vector3(0.47, 0.38, 0.014),
					c,
					easel
				)
				cyl(Vector3(-0.74 + 0.34 * k, 0.94, 0), 0.135, 0.29, c, shelf)
				box(Vector3(-0.74 + 0.36 * k, 0.19 * sin(k), 0.126), Vector3(0.32, 0.71, 0.027), c, feature)
		3:
			for k in 24:
				oval(
					Vector3(0.95 * cos(k * 2.87), 0.6 * sin(k * 7.67), 0.104),
					Vector3.ONE * 0.05,
					CREAM,
					feature
				)
			oval(Vector3(0, 0, 0.144), Vector3(0.72, 0.72, 0.08), GOLD, feature)
			oval(Vector3(0, 0, 0.182), Vector3(1.32, 0.12, 0.05), CREAM, feature).rotation.z = 0.3
			for k in 13:
				box(
					Vector3(0.134 * (k - 6), 1.026, 0),
					Vector3(0.123, 0.43 + k % 3 * 0.088, 0.37),
					FABRICS[k % 5],
					shelf
				)
			var scope := group(Vector3(2.23, 0, 1.92), g)
			scope.rotation.y = 0.33
			plan.place("scope", scope)
			solid(Vector3(0, 0.73, 0), Vector3(0.47, 1.46, 0.47), scope)
			for k in 3:
				rod(
					Vector3(0.49 * sin(k * 2.1), 0, 0.49 * cos(k * 2.1)),
					Vector3(0, 1.32, 0),
					0.032,
					DARK,
					scope
				)
			rod(Vector3(0.19, 1.15, 0.48), Vector3(-0.19, 1.6, -0.43), 0.156, TRIM, scope)
			rod(Vector3(0.19, 1.15, 0.48), Vector3(0.218, 1.116, 0.55), 0.165, BLUE, scope)
			rod(Vector3(0.218, 1.116, 0.55), Vector3(0.278, 1.045, 0.69), 0.069, DARK, scope)
			rod(Vector3(-0.19, 1.6, -0.43), Vector3(-0.22, 1.636, -0.5), 0.165, BLUE, scope)
		4:
			for k in 13:
				box(
					Vector3((k - 6) * 0.144, 0, 0.137),
					Vector3(0.087, 0.19 + absf(sin(k * 1.3)) * 0.9, 0.041),
					MINT_COLOR,
					feature
				)
			for dx in [-0.61, 0.61]:
				box(Vector3(dx, 1.17, 0), Vector3(0.52, 0.78, 0.51), DARK, shelf)
				for dy in [1.06, 1.37]:
					cyl(Vector3(dx, dy, 0.26), 0.134, 0.03, GOLD, shelf).rotation.x = PI / 2
			for dx in [-0.19, 0.24]:
				box(Vector3(dx, 1.22, 0), Vector3(0.44, 0.56, 0.08), DARK, desk)
				box(Vector3(dx, 1.23, 0.05), Vector3(0.39, 0.47, 0.027), "74d4d8", desk)
				box(Vector3(dx, 0.89, 0), Vector3(0.061, 0.16, 0.05), BLUE, desk)
				for j in 8:
					var h := 0.06 + 0.31 * absf(sin(j * 1.07 + dx * 2))
					box(
						Vector3(dx - 0.156 + j * 0.044, 1.04 + h * 0.5, 0.071),
						Vector3(0.023, h, 0.009),
						BLUE,
						desk
					)
			box(Vector3(0, 0.84, 0.25), Vector3(0.72, 0.035, 0.19), BLUE, desk)
			rod(Vector3(1.08, 2.88, 0), Vector3(1.08, 2.88, 4.32), 0.24, "91a4bc", g)
			for z in [0.62, 1.82, 3.14]:
				rod(Vector3(1.08, 2.88, z), Vector3(1.08, 2.88, z + 0.1), 0.265, BLUE, g)


const MINT_COLOR := "a0ebda"


func communal():
	partition(0, -0.88, 0.05, 2.05)
	for x in [-0.01, -1.78]:
		box(Vector3(x, 1.6, 0.05), Vector3(0.115, 3.2, 0.19), OAK)
	# Dining island on the open side of the kitchen, with a clear route to the stairs.
	box(Vector3(-3.72, 0.52, 2.86), Vector3(2.2, 1.04, 0.76), GREEN, self, true)
	plan.place("island", box(Vector3(-3.72, 1.09, 2.86), Vector3(2.35, 0.116, 0.93), TRIM))
	plant(Vector3(-4.36, 1.154, 2.86), 0.44)
	for i in 3:
		cyl(Vector3(-3.68 + i * 0.29, 1.26, 2.84), 0.108, 0.231, FABRICS[i])
	for y in [0.0, H]:
		var g := group(Vector3(8.49, y, 0.5))
		plan.place("tv", g)
		box(Vector3(0, 0.46, 0.46), Vector3(2, 0.91, 0.63), OAK, g, true)
		box(Vector3(0, 1.63, 0.53), Vector3(1.87, 1.12, 0.08), DARK, g)
		box(Vector3(0, 1.63, 0.46), Vector3(1.77, 1.02, 0.07), BLUE, g)
		label3("北岸", Vector3(0, 1.63, 0.4), 0.17, TRIM, g).rotation.y = PI
		plant(Vector3(10.43, y, -4.96), 1.54)
		for j in 3:
			plan.place(
				"cabinet",
				box(Vector3(5.78 + j * 0.72, y + 0.43, 4.95), Vector3(0.67, 0.8, 0.54), WOOD, self, true)
			)
			box(Vector3(5.78 + j * 0.72, y + 0.43, 4.65), Vector3(0.58, 0.68, 0.07), CREAM)
		plant(Vector3(6.07, y + 0.83, 4.86), 0.65)
	# Reading loft with a low library and a checkers table.
	for j in 2:
		var bookcase := group(Vector3(-3.63 + j * 2.4, H, -5.61))
		plan.place("library", bookcase)
		box(Vector3(0, 1.32, 0), Vector3(2.22, 2.64, 0.49), WOOD, bookcase, true)
		for k in 4:
			for m in 10:
				box(
					Vector3(m * 0.2 - 0.91, 0.42 + 0.59 * k, 0.27),
					Vector3(0.177, 0.35 + (k + m) % 4 * 0.056, 0.29),
					FABRICS[(k + m * 2) % 5],
					bookcase
				)
			box(Vector3(0, 0.14 + 0.59 * k, 0.27), Vector3(2.13, 0.056, 0.42), CREAM, bookcase)
	plan.place("round_rug", oval(Vector3(1, H + 0.021, -1), Vector3(5, 0.04, 4.4), "78a9b6"), 0)
	plan.place("chess", box(Vector3(1, H + 0.37, -1), Vector3(1.69, 0.75, 1.69), OAK, self, true))
	for i in 8:
		for j in 8:
			var p := Vector3(0.3 + 0.2 * i, H + 0.756, -1.7 + 0.2 * j)
			box(p, Vector3(0.2, 0.03, 0.2), DARK if (i + j) % 2 else CREAM)
			if (i + j) % 2 and (j < 2 or j > 5):
				cyl(p + Vector3.UP * 0.06, 0.072, 0.08, PEACH if j < 2 else GREEN)
	for z in [-2.64, 0.56]:
		plan.place("pouf", oval(Vector3(1, H + 0.31, z), Vector3(1.83, 0.69, 1.2), PEACH))
		solid(Vector3(1, H + 0.26, z), Vector3(1.38, 0.56, 0.86))
	plant(Vector3(3.97, H, -2.67), 1.31)
	picture(Vector3(3.39, H + 1.7, 1.79), 1.83, PI)
	box(Vector3(0, -0.31, 20), Vector3(80, 0.44, 20), "98be69")
	for j in 41:
		box(Vector3(j * 0.5 - 10, 0.58, 15.1), Vector3(0.44, 1.19, 0.07), "ffedc0")
	for i in 15:
		var x := i * 1.6 - 11
		cyl(Vector3(x, 1.92, 19 + i % 3), 0.26, 4.1, WOOD)
		oval(
			Vector3(x, 3.1 + i % 3, 19 + i % 3),
			Vector3(3.9, 3.85, 4.2),
			["a6c962", "669865", "86ba74"][i % 3]
		)


func utilities():
	var g := group(Vector3(0, -H, -2))
	for x in [-3.85, 1.55, 5.24]:
		rod(Vector3(x, 2.91, -3.91), Vector3(x, 2.91, 5.5), 0.114, "95a9b3", g)
	for x in [-3.81, 0.24, 4.31]:
		box(Vector3(x, 2.96, 0), Vector3(1.57, 0.11, 0.43), CREAM, g)
		var bulb := light_at(Vector3(x, -0.73, -0.52), "bbecff", 5.3, 1.18)
		plan.place("utility_light", bulb, 0)
	for i in 2:
		var x := 1.03 + i * 1.57
		plan.place("washer", box(Vector3(x, 0.86, -3.14), Vector3(1.44, 1.72, 1.34), TRIM, g, true))
		box(Vector3(x, 1.49, -2.43), Vector3(1.27, 0.29, 0.09), "617881", g)
		cyl(Vector3(x, 0.79, -2.41), 0.56, 0.2, BLUE, g).rotation.x = PI / 2
		cyl(Vector3(x, 0.79, -2.28), 0.45, 0.12, "7cb5c9", g).rotation.x = PI / 2
		label3("洗衣" if i == 0 else "烘干", Vector3(x, 1.49, -2.365), 0.14, TRIM, g)
	spot("wash", Vector3(1.63, -H + 1.25, -4.22))
	plan.place("unit", box(Vector3(-2.95, 1.26, -3.08), Vector3(2.61, 2.52, 1.6), "477080", g, true))
	box(Vector3(-2.95, 1.36, -2.21), Vector3(2.32, 2.05, 0.13), "314957", g)
	cyl(Vector3(-2.95, 1.44, -2.11), 0.79, 0.09, "97abb9", g).rotation.x = PI / 2
	wheel = group(Vector3(-2.95, 1.44, -2.02), g)
	for i in 5:
		var blade := group(Vector3.ZERO, wheel)
		blade.rotation.z = TAU * i / 5
		oval(Vector3(0, 0.33, 0), Vector3(0.27, 0.8, 0.08), BLUE, blade)
	for i in 11:
		box(Vector3(-2.95, 0.71 + i * 0.145, -1.95), Vector3(1.68, 0.024, 0.03), CREAM, g)
	spot("unit", Vector3(-2.95, -H + 1.35, -3.88))
	label3("风机    /    01", Vector3(-2.95, 0.48, -1.95), 0.179, TRIM, g)
	for i in 18:
		var stack := group(Vector3(3.08 + 1.35 * (i % 3), 0, 6.45 + 1.4 * ((i / 3) % 3)))
		stack.position.y = -H + 0.47 + int(i / 9) * 0.93
		if i < 9:
			plan.place("crate", stack)
		box(Vector3.ZERO, Vector3(1.29, 0.91, 1.34), "c48c57", stack, true)
		box(Vector3(0, 0, 0), Vector3(0.14, 0.935, 1.38), "f0c579", stack)


func position_tenant(t: float, returning: bool):
	roommate.visible = true
	var distance := clampf(t, 0, 1) * route_length
	for i in range(1, ROUTE.size()):
		var start: Vector3 = ROUTE[i - 1]
		var end: Vector3 = ROUTE[i]
		var length := start.distance_to(end)
		if distance <= length or i == ROUTE.size() - 1:
			roommate.position = start.lerp(end, distance / length)
			var dir := (end - start) * (-1 if returning else 1)
			roommate.rotation.y = atan2(dir.x, dir.z)
			people.residents[4].pose(t * 10.0, sin(t * 53), smoothstep(0.96, 1.0, t))
			break
		distance -= length


func aim_fan(fan: Node3D, target: Vector3):
	# Keep the base on the desk. Blades face local -Z.
	target.y = fan.position.y
	fan.look_at(target)


func sync(state):
	super(state)
	clocks.update(state.minute)
	dynamic.fan.position = fan_points[state.room]
	aim_fan(dynamic.fan, beds[state.room].global_position)
	for i in 5:
		plaques[i].get_child(0).material_override = mat(GOLD if i == state.room else ACCENTS[i])
		shades[i].visible = state.blind and i == state.room
		flags[i].visible = state.window_open and i == state.room
		desk_lights[i].light_energy = 1.3 if not state.daylight() else 0.42
		if i < 4:
			sun_patches[i].visible = state.daylight() and not shades[i].visible and state.weather < 3
	sun.rotation_degrees.y = 153 if not state.daylight() else 26
	if state.daylight():
		sun.light_energy *= 0.68
		env.background_color = Color("a0def8")
	else:
		evening(state.hour())
	showers.visible = state.weather >= 3
	if showers.visible:
		sun.light_energy = minf(0.24, sun.light_energy)
		env.background_color = Color("8398a2") if state.hour() < 21 else Color("232f46")
		env.ambient_light_color = Color("c3d1e1")
	stain.visible = state.carpet != Rental.Carpet.DRY
	puddles.visible = state.carpet == Rental.Carpet.FLOODED
	drip.visible = showers.visible and stain.visible
	people.sync(self, state)
	keepsakes.sync(self, state)
	if stain.visible:
		targets.carpet = Vector3(-4.45, -3.11, 7.39)
	else:
		targets.erase("carpet")


func evening(hour: int):
	var night := hour >= 21
	sun.light_energy = 0.08 if night else 0.34
	env.ambient_light_energy *= 0.67 if night else 0.86
	env.ambient_light_color = env.ambient_light_color.lerp(Color("9baae3"), 0.65 if night else 0.25)
	env.background_color = Color("293556") if night else Color("f9ae85")
	for lamp in desk_lights:
		lamp.light_energy = 1.3
	for patch in sun_patches:
		patch.visible = false


func ambience(s, t: float, dt: float):
	keepsakes.animate(t)
	if s.ac:
		wheel.rotation.z += dt * 6.4
	flags[s.room].rotation.x = 0.09 if s.weather == 1 else 0.7 + sin(t * 4.3) * 0.38
	if drip.visible:
		drip.position.y = -1.24 - fmod(t * 2.4, 1.89)
	if showers.visible:
		var speed := 8.5 if s.weather == 4 else 5.0
		for drop in raindrops:
			drop.position.y = fposmod(drop.position.y - dt * speed, 7.8)


func leak():
	stain = group(Vector3(-4.41, -3.36, 7.1))
	oval(Vector3.ZERO, Vector3(2.47, 0.016, 1.66), "424c6f", stain)
	for i in 4:
		oval(
			Vector3(0.71 * cos(i * 2), 0.012, 0.39 * sin(i * 2)), Vector3(0.93, 0.014, 0.64), "506484", stain
		)
	puddles = group(Vector3(0, 0.016, 0), stain)
	for i in 6:
		var p := Vector3(0.83 * cos(i * 1.88), 0.012 * i, 0.52 * sin(i * 1.88))
		oval(p, Vector3(1.35, 0.022, 0.87), "609fc0", puddles)
		oval(p + Vector3(0.1, 0.021, 0.12), Vector3(0.42, 0.007, 0.06), "bdedf5", puddles)
	var bucket := group(Vector3(0.97, 0, 0.72), puddles)
	cyl(Vector3(0, 0.21, 0), 0.2, 0.41, GOLD, bucket, 0.29)
	cyl(Vector3(0, 0.427, 0), 0.25, 0.027, "459ab8", bucket)
	rod(Vector3(0, 0.29, 0), Vector3(0.32, 1.42, 0), 0.037, WOOD, bucket)
	drip = oval(Vector3(-4.09, -1.56, 9.53), Vector3(0.075, 0.174, 0.075), "85c6f5")
	showers = group(Vector3.ZERO)
	for i in 230:
		var drop := rod(Vector3.ZERO, Vector3(0.046, 0.37, 0), 0.012, "c5ecffb8", showers)
		drop.position = Vector3(
			-8 + fposmod(i * 3.567, 19),
			fposmod(i * 1.017, 7.8),
			10.5 + fposmod(i * 0.835, 2.9) if i % 4 else -6.46
		)
		raindrops.append(drop)
