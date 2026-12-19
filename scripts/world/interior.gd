extends Node3D

const Lang = preload("res://scripts/i18n/language.gd")

const CREAM := "fff2d6"
const TRIM := "fff8e7"
const WOOD := "b76a42"
const OAK := "e9a564"
const DARK := "553538"
const GREEN := "488d78"
const BLUE := "316d76"
const GOLD := "ffb638"
const PEACH := "f07550"

var font: SystemFont
var plan := preload("res://scripts/map/floor_plan.gd").new()
var mats := {}
var targets := {}
var dynamic := {}
var front_hinge: Node3D
var aunt: Node3D
var head: Node3D
var arms: Array[Node3D] = []
var aunt_legs: Array[Node3D] = []
var routine := preload("res://scripts/world/aunt_routine.gd").new()
var lcd: Label3D
var signs: Dictionary[Label3D, String] = {}
var sun: DirectionalLight3D
var env: Environment
var base_light: OmniLight3D
var fan_blades: Node3D
var robot: Node3D
var mess := []
var meal: Node3D


func group(p: Vector3, parent: Node3D = self) -> Node3D:
	var n := Node3D.new()
	parent.add_child(n)
	n.position = p
	return n


func mat(c: String) -> StandardMaterial3D:
	if not mats.has(c):
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(c)
		m.roughness = 0.86
		m.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
		if c.length() == 8:
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mats[c] = m
	return mats[c]


func piece(mesh: Mesh, p: Vector3, c: String, parent: Node3D) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = mat(c)
	parent.add_child(n)
	n.position = p
	if c.length() == 8:
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n


func solid(p: Vector3, size: Vector3, parent: Node3D = self):
	var body := StaticBody3D.new()
	parent.add_child(body)
	body.position = p
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)


func box(p: Vector3, size: Vector3, c: String, parent: Node3D = self, block := false) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	if block:
		solid(p, size, parent)
	return piece(mesh, p, c, parent)


func oval(p: Vector3, size: Vector3, c: String, parent: Node3D = self) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radial_segments = 18
	mesh.rings = 10
	var obj := piece(mesh, p, c, parent)
	obj.scale = size
	return obj


func cyl(p: Vector3, r: float, h: float, c: String, parent: Node3D = self, top := -1.0) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = r if top < 0 else top
	mesh.bottom_radius = r
	mesh.height = h
	mesh.radial_segments = 24
	return piece(mesh, p, c, parent)


func rod(a: Vector3, b: Vector3, r: float, c: String, parent: Node3D = self) -> MeshInstance3D:
	var node := cyl((a + b) / 2, r, a.distance_to(b), c, parent)
	node.quaternion = Quaternion(Vector3.UP, (b - a).normalized())
	return node


func refresh_signs():
	for sign_label in signs:
		update_sign(sign_label, signs[sign_label])


func update_sign(sign_label: Label3D, source: String):
	signs[sign_label] = source
	sign_label.text = Lang.t(source)
	var width := font.get_string_size(sign_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 64).x
	var original := font.get_string_size(source, HORIZONTAL_ALIGNMENT_LEFT, -1, 64).x
	var scale_factor := minf(1.0, (original + 32.0) / maxf(width, 1.0))
	sign_label.scale = Vector3.ONE * scale_factor


func label3(s: String, p: Vector3, h: float, c: String, parent: Node3D = self) -> Label3D:
	var l := Label3D.new()
	if s in Lang.EN:
		update_sign(l, s)
	else:
		l.text = s
	l.font = font
	l.font_size = 64
	l.pixel_size = h / 64
	l.modulate = Color(c)
	l.outline_size = 0
	parent.add_child(l)
	l.position = p
	return l


func spot(id: String, p: Vector3):
	targets[id] = p


func shadow(p: Vector3, w: float, d: float, parent: Node3D = self):
	oval(p + Vector3.UP * 0.009, Vector3(w, 0.012, d), "48202430", parent)


func lighting():
	var world := WorldEnvironment.new()
	add_child(world)
	env = Environment.new()
	world.environment = env
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("a0def8")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("ffefe7")
	env.ambient_light_energy = 0.64
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_white = 3.3
	sun = DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees = Vector3(-24, 153, 0)
	sun.light_color = Color("ffe3a8")
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 26
	sun.shadow_bias = 0.035
	sun.shadow_blur = 1.5
	for pos in [Vector3(1.3, 2.58, 0), Vector3(-3, 2.6, -2), Vector3(-2, 2.3, 3.5), Vector3(3.5, 2.5, 3.6)]:
		var light := OmniLight3D.new()
		add_child(light)
		light.position = pos
		light.omni_range = 6
		light.omni_attenuation = 0.85
		light.light_color = Color("ffe3c3")
		light.light_energy = 1.2
		if not base_light:
			base_light = light


func wall(x: float, z: float, length: float, angle := 0.0, color := "f5cf9e"):
	var g := group(Vector3(x, 0, z))
	g.rotation.y = angle
	box(Vector3(0, 1.6, 0), Vector3(length, 3.2, 0.14), color, g, true)
	box(Vector3(0, 0.46, 0), Vector3(length, 0.92, 0.16), "8abc9f", g)
	box(Vector3(0, 0.94, 0), Vector3(length, 0.065, 0.2), CREAM, g)
	box(Vector3(0, 0.085, 0), Vector3(length, 0.17, 0.21), TRIM, g)
	box(Vector3(0, 3.1, 0), Vector3(length, 0.2, 0.23), CREAM, g)
	for i in range(1, int(length / 0.32)):
		box(Vector3(i * 0.32 - length / 2, 0.49, 0), Vector3(0.015, 0.83, 0.17), "78a78e", g)
	return g


func garden():
	for i in 14:
		var x := -9.0 + i * 1.45
		var y := (i % 4) * 0.53
		cyl(Vector3(x, 0, -9), 0.22, 3, WOOD)
		oval(Vector3(x, 1.2 + y, -9 - i % 2), Vector3(3.9, 2.5, 3.6), ["7fb861", "b2ce63", "459574"][i % 3])
		oval(Vector3(x + 0.7, 0.42, -7.5), Vector3(2, 1.55, 2), "90c965")
	box(Vector3(0, -0.35, -10), Vector3(40, 0.5, 13), "97c568")
	for i in 12:
		box(Vector3(i * 0.56 - 1, 0.5, -7.15), Vector3(0.48, 1.1, 0.06), "fff7d7")


func window(p: Vector3, w: float, rot := 0.0):
	plan.window(p, w)
	var g := group(p)
	g.rotation.y = rot
	solid(Vector3(0, 1.6, 0), Vector3(w, 3.2, 0.14), g)
	box(Vector3(0, 0.39, 0), Vector3(w, 0.78, 0.15), "90bca4", g)
	box(Vector3(0, 3.0, 0), Vector3(w, 0.4, 0.15), CREAM, g)
	for y in [0.8, 1.85, 2.8]:
		box(Vector3(0, y, 0), Vector3(w + 0.15, 0.075, 0.24 if y < 1 else 0.12), TRIM, g)
	for i in 4:
		box(Vector3((i / 3.0 - 0.5) * w, 1.8, 0), Vector3(0.07, 2, 0.12), TRIM, g)
	rod(Vector3(-w / 2 - 0.24, 2.92, 0.25), Vector3(w / 2 + 0.24, 2.92, 0.25), 0.034, DARK, g)
	for side in [-1, 1]:
		for i in 5:
			var x: float = side * (w / 2 - 0.08 + (i - 2) * 0.105)
			cyl(
				Vector3(x, 1.72, 0.23 + 0.04 * (i % 2)),
				0.099,
				2.36,
				"ffbb57" if i % 2 else "ffda86",
				g,
				0.085
			)
		box(Vector3(side * (w / 2 - 0.08), 1.36, 0.33), Vector3(0.63, 0.14, 0.09), CREAM, g)


func plant(p: Vector3, s: float, parent: Node3D = self):
	var g := group(p, parent)
	g.scale = Vector3.ONE * s
	plan.place("plant", g, 2)
	shadow(Vector3.ZERO, 0.67, 0.64, g)
	cyl(Vector3(0, 0.22, 0), 0.22, 0.44, "d96545", g, 0.31)
	cyl(Vector3(0, 0.42, 0), 0.33, 0.09, "ff9365", g)
	cyl(Vector3(0, 0.47, 0), 0.28, 0.012, DARK, g)
	for i in 11:
		var a := i * 2.4
		var dir := Vector3(cos(a), 0, sin(a)) * (0.24 + i * 0.02) + Vector3.UP * (0.92 - i * 0.058)
		var start := Vector3(0, 0.43, 0)
		rod(start, start + dir, 0.016, GREEN, g)
		var leaf := oval(start + dir, Vector3(0.26, 0.68, 0.17), ["469964", "79b950", "22735c"][i % 3], g)
		leaf.quaternion = Quaternion(Vector3.UP, dir.normalized())


func picture(p: Vector3, s: float, angle := 0.0):
	var g := group(p)
	g.scale = Vector3.ONE * s
	g.rotation.y = angle
	box(Vector3.ZERO, Vector3(1, 0.83, 0.06), WOOD, g)
	box(Vector3(0, 0, 0.04), Vector3(0.93, 0.76, 0.025), TRIM, g)
	box(Vector3(0, 0, 0.056), Vector3(0.81, 0.63, 0.01), "ffd69a", g)
	oval(Vector3(0.15, 0.115, 0.066), Vector3(0.21, 0.21, 0.01), PEACH, g)
	oval(Vector3(-0.145, -0.09, 0.07), Vector3(0.51, 0.32, 0.012), GREEN, g)
	oval(Vector3(0.115, -0.14, 0.078), Vector3(0.56, 0.33, 0.01), "82b869", g)
	box(Vector3(0, -0.21, 0.087), Vector3(0.815, 0.21, 0.012), "54b6bf", g)
	for i in 3:
		box(
			Vector3(0.16 + 0.04 * (i % 2), -0.14 - i * 0.055, 0.097),
			Vector3(0.18 - 0.04 * i, 0.011, 0.005),
			CREAM,
			g
		)


func living():
	picture(Vector3(-1.34, 1.69, 0.14), 0.78)
	var unit := group(Vector3(-0.51, 1.47, 0.19))
	# A hinged cover, recessed LCD and two temperature keys.
	box(Vector3.ZERO, Vector3(0.65, 0.55, 0.104), "c2bbaa", unit)
	box(Vector3(0, 0.152, 0.04), Vector3(0.64, 0.228, 0.043), TRIM, unit)
	box(Vector3(0, -0.116, 0.043), Vector3(0.64, 0.29, 0.047), "f6f3e7", unit)
	box(Vector3(-0.083, 0.147, 0.066), Vector3(0.389, 0.154, 0.014), "c0bdb0", unit)
	box(Vector3(-0.083, 0.147, 0.074), Vector3(0.36, 0.13, 0.008), "92a493", unit)
	lcd = label3("86°F", Vector3(-0.083, 0.148, 0.081), 0.094, "213530", unit)
	for side in [-1, 1]:
		box(Vector3(0.213, 0.148 + side * 0.049, 0.068), Vector3(0.121, 0.065, 0.025), "e6e1cf", unit)
		label3("+" if side > 0 else "−", Vector3(0.213, 0.147 + side * 0.049, 0.083), 0.048, WOOD, unit)
	for i in 7:
		box(Vector3(-0.24 + i * 0.017, -0.213, 0.068), Vector3(0.007, 0.039, 0.005), "b6b3a2", unit)
	spot("ac", unit.position + Vector3(0, 0, 0.08))
	var note := group(Vector3(-0.55, 1.98, 0.148))
	dynamic.note = note
	note.rotation.z = -0.08
	box(Vector3.ZERO, Vector3(0.57, 0.32, 0.015), "ffe87e", note)
	label3("请开窗 :)", Vector3(0, 0, 0.014), 0.089, DARK, note)
	box(Vector3(0, 0.167, 0.014), Vector3(0.18, 0.065, 0.008), "f2bc81", note)
	plant(Vector3(-1.32, 0, 0.56), 0.68)
	shadow(Vector3(2.76, 0, -4.52), 4.6, 1.78)
	var sofa := group(Vector3(2.72, 0, -4.67))
	plan.place("sofa", sofa)
	for x in [-1.4, 1.4]:
		for z in [-0.45, 0.45]:
			cyl(Vector3(x, 0.14, z), 0.075, 0.28, WOOD, sofa)
	box(Vector3(0, 0.34, 0), Vector3(3.5, 0.34, 1.2), BLUE, sofa, true)
	box(Vector3(0, 0.81, -0.47), Vector3(3.5, 0.98, 0.32), GREEN, sofa)
	for i in 3:
		box(Vector3(i - 1, 0.56, 0.12), Vector3(0.98, 0.24, 0.94), "72b49b", sofa)
		box(Vector3(i - 1, 0.95, -0.22), Vector3(0.98, 0.68, 0.26), "63a991", sofa).rotation.x = -0.14
	for side in [-1, 1]:
		box(Vector3(1.62 * side, 0.65, 0), Vector3(0.3, 0.56, 1.22), GREEN, sofa)
		var pillow := box(
			Vector3(1.11 * side, 0.94, 0.13), Vector3(0.55, 0.55, 0.27), GOLD if side == 1 else PEACH, sofa
		)
		pillow.rotation = Vector3(-0.24, 0.22 * side, 0.29 * side)
	plant(Vector3(4.91, 0, -3.96), 1.35)
	var lamp := group(Vector3(0.48, 0, -4.92))
	plan.place("lamp", lamp)
	cyl(Vector3(0, 0.06, 0), 0.28, 0.1, DARK, lamp)
	cyl(Vector3(0, 1, 0), 0.04, 2, OAK, lamp)
	cyl(Vector3(0, 1.92, 0), 0.44, 0.51, GOLD, lamp, 0.245)
	var carpet := box(Vector3(2.34, 0.014, -0.28), Vector3(4.0, 0.025, 3.13), "ffdeaa")
	plan.place("yoga", carpet, 0)
	for i in 13:
		box(Vector3(2.34, 0.03, -1.73 + i * 0.24), Vector3(3.94, 0.008, 0.038), "f7bb83")
	box(Vector3(2.05, 0.049, -0.68), Vector3(2.19, 0.036, 0.93), "915488")
	box(Vector3(2.05, 0.071, -0.68), Vector3(2.04, 0.012, 0.83), "d486ae")
	rod(Vector3(3.18, 0.14, -1.14), Vector3(3.18, 0.14, -0.22), 0.102, "b16297")
	make_aunt()
	routine.build(self)
	# A broom, leaning against the wall of the bathroom.
	rod(Vector3(2.22, 0.16, 1.58), Vector3(2.55, 1.63, 1.73), 0.046, OAK)
	box(Vector3(2.22, 0.14, 1.58), Vector3(0.52, 0.25, 0.19), GOLD)
	box(Vector3(2.22, 0.27, 1.58), Vector3(0.56, 0.095, 0.21), PEACH)
	spot("clean", Vector3(2.41, 1, 1.65))
	picture(Vector3(10.88, 1.8, 1.8), 1.65, -PI / 2)


func make_aunt():
	aunt = group(Vector3(2.04, 0.09, -0.66))
	aunt.rotation.y = -0.21
	var skin := "ffc291"
	shadow(Vector3.ZERO, 1.18, 0.57, aunt)
	solid(Vector3(0, 0.78, 0), Vector3(0.58, 1.56, 0.55), aunt)
	for side in [-1, 1]:
		var hip := Vector3(0.11 * side, 0.79, 0)
		var knee := Vector3(0.36 * side, 0.45, 0.09)
		var foot := Vector3(0.57 * side, 0.09, 0)
		var leg := group(hip, aunt)
		aunt_legs.append(leg)
		rod(Vector3.ZERO, knee - hip, 0.119, "554569", leg)
		oval(knee - hip, Vector3.ONE * 0.23, "554569", leg)
		rod(knee - hip, foot - hip, 0.1, "554569", leg)
		oval(foot - hip + Vector3(0, -0.035, 0.05), Vector3(0.2, 0.12, 0.33), skin, leg)
		var arm := group(Vector3(side * 0.204, 1.22, 0), aunt)
		arms.append(arm)
		rod(Vector3.ZERO, Vector3(0.59 * side, 0, 0), 0.074, skin, arm)
		rod(Vector3.ZERO, Vector3(0.2 * side, 0, 0), 0.096, PEACH, arm)
		oval(Vector3(side * 0.65, 0, 0), Vector3(0.21, 0.12, 0.135), skin, arm)
	cyl(Vector3(0, 1, 0), 0.268, 0.53, "e85b51", aunt, 0.21)
	cyl(Vector3(0, 0.8, 0), 0.27, 0.09, "ff9a6a", aunt)
	cyl(Vector3(0, 1.32, 0), 0.108, 0.2, skin, aunt)
	head = group(Vector3(0, 1.63, 0), aunt)
	oval(Vector3(0, 0, -0.09), Vector3(0.83, 0.85, 0.72), DARK, head)
	oval(Vector3(0, -0.067, 0.037), Vector3(0.75, 0.68, 0.68), skin, head)
	oval(Vector3(0, 0.38, -0.145), Vector3(0.45, 0.4, 0.43), DARK, head)
	oval(Vector3(0, 0.235, -0.042), Vector3(0.76, 0.27, 0.66), GOLD, head)
	for side in [-1, 1]:
		oval(Vector3(0.19 * side, 0.186, 0.18), Vector3(0.46, 0.22, 0.35), DARK, head).rotation.z = (
			-side * 0.43
		)
		oval(Vector3(0.356 * side, -0.085, 0.05), Vector3(0.136, 0.17, 0.14), skin, head)
		oval(Vector3(0.37 * side, -0.17, 0.09), Vector3.ONE * 0.069, GOLD, head)
		oval(Vector3(side * 0.139, -0.056, 0.355), Vector3(0.052, 0.096, 0.045), "301f2a", head)
		oval(Vector3(side * 0.204, -0.152, 0.303), Vector3(0.102, 0.045, 0.03), "f28375", head)
		rod(Vector3(0.102 * side, 0.045, 0.35), Vector3(0.176 * side, 0.06, 0.331), 0.013, DARK, head)
		var rim := TorusMesh.new()
		rim.inner_radius = 0.098
		rim.outer_radius = 0.114
		piece(rim, Vector3(side * 0.135, -0.061, 0.384), DARK, head).rotation.x = PI / 2
	rod(Vector3(-0.03, -0.046, 0.384), Vector3(0.03, -0.046, 0.384), 0.011, DARK, head)
	oval(Vector3(0, -0.207, 0.349), Vector3(0.087, 0.025, 0.023), "b94848", head)


func kitchen():
	box(Vector3(-3.24, 0.46, -5.48), Vector3(3.28, 0.92, 0.87), GREEN, self, true)
	var counter := box(Vector3(-3.24, 0.98, -5.48), Vector3(3.38, 0.12, 0.99), TRIM)
	plan.place("kitchen", counter)
	for i in 4:
		var x := -4.43 + i * 0.8
		box(Vector3(x, 0.51, -5.03), Vector3(0.775, 0.73, 0.045), "96c7a6")
		box(Vector3(x, 2.3, -5.61), Vector3(0.78, 0.87, 0.52), OAK)
		box(Vector3(x, 2.3, -5.33), Vector3(0.72, 0.78, 0.055), CREAM)
		for y in [0.77, 2.04]:
			box(Vector3(x, y, -4.98 if y < 1 else -5.27), Vector3(0.22, 0.035, 0.045), DARK)
	box(Vector3(-3.65, 1.045, -5.49), Vector3(1.08, 0.04, 0.58), "63909b")
	rod(Vector3(-3.6, 1.05, -5.82), Vector3(-3.6, 1.49, -5.82), 0.035, BLUE)
	rod(Vector3(-3.6, 1.49, -5.82), Vector3(-3.6, 1.49, -5.48), 0.035, BLUE)
	for i in 5:
		cyl(Vector3(-2.61, 1.07 + i * 0.036, -5.42), 0.24, 0.032, CREAM)
	plant(Vector3(-2.03, 1.04, -5.43), 0.49)
	var fridge := group(Vector3(-0.84, 0, -5.31))
	plan.place("fridge", fridge)
	box(Vector3(0, 1.1, 0), Vector3(1.23, 2.2, 1.07), "e04e3e", fridge, true)
	for y in [0.72, 1.82]:
		box(Vector3(0, y, 0.58), Vector3(1.21, 1.39 if y < 1 else 0.73, 0.145), "ff7653", fridge)
		box(Vector3(-0.47, 1.21 if y < 1 else 1.66, 0.69), Vector3(0.061, 0.34, 0.08), TRIM, fridge)
	box(Vector3(0.1, 1.83, 0.66), Vector3(0.63, 0.27, 0.013), "ffe98a", fridge).rotation.z = 0.07
	label3("一 人 一 格", Vector3(0.1, 1.83, 0.68), 0.092, DARK, fridge).rotation.z = 0.07
	for i in 3:
		oval(
			Vector3(i * 0.23 - 0.17, 1.04 + i % 2 * 0.18, 0.68),
			Vector3(0.128, 0.128, 0.067),
			[GREEN, GOLD, CREAM][i],
			fridge
		)
	spot("meal", Vector3(-0.84, 1.4, -4.61))
	meal = group(Vector3(-0.84, 2.21, -5.32))
	box(Vector3(0, 0.08, 0), Vector3(0.42, 0.16, 0.37), CREAM, meal)
	box(Vector3(0, 0.16, 0), Vector3(0.44, 0.04, 0.39), GOLD, meal)
	picture(Vector3(-5.47, 1.68, -1.32), 1.4, PI / 2)
	var table := Vector3(-3.73, 0, -0.56)
	plan.place("dining", cyl(table + Vector3.UP * 0.83, 0.78, 0.1, OAK))
	cyl(table + Vector3.UP * 0.4, 0.14, 0.8, WOOD)
	solid(table + Vector3.UP * 0.42, Vector3(1.28, 0.84, 1.28))
	cyl(table + Vector3.UP * 0.96, 0.17, 0.16, BLUE, self, 0.28)
	for i in 4:
		oval(
			table + Vector3(sin(i * 2.0) * 0.147, 1.06 + i % 2 * 0.059, cos(i * 2.0) * 0.14),
			Vector3.ONE * 0.18,
			[GOLD, PEACH][i % 2]
		)


func make_fan():
	var fan := group(Vector3.ZERO)
	dynamic.fan = fan
	cyl(Vector3(0, 0.04, 0), 0.21, 0.063, TRIM, fan)
	cyl(Vector3(0, 0.23, 0), 0.045, 0.4, TRIM, fan)
	cyl(Vector3(0, 0.44, 0), 0.29, 0.12, BLUE, fan).rotation.x = PI / 2
	fan_blades = group(Vector3(0, 0.44, -0.09), fan)
	for i in 3:
		var g := group(Vector3.ZERO, fan_blades)
		g.rotation.z = i * TAU / 3
		oval(Vector3(0, 0.126, 0), Vector3(0.16, 0.24, 0.05), TRIM, g)


func bathroom(level: int):
	var room := group(Vector3(0, 3.4 * level, 0))
	plan.place("tiles", room, 0)
	for i in 8:
		for j in 8:
			box(
				Vector3(1.98 + i * 0.39, 0.012, 2.19 + j * 0.436),
				Vector3(0.386, 0.025, 0.43),
				("bdded5" if not level else "eeb8a0") if (i + j) % 2 else TRIM,
				room
			)
	var wc := group(Vector3(4.22, 0, 3.39), room)
	wc.rotation.y = -PI / 2
	plan.place("wc", wc)
	solid(Vector3(0, 0.41, 0), Vector3(0.75, 0.82, 1.15), wc)
	cyl(Vector3(0, 0.25, 0), 0.24, 0.51, TRIM, wc, 0.176)
	oval(Vector3(0, 0.49, 0), Vector3(0.79, 0.49, 1.02), TRIM, wc)
	oval(Vector3(0, 0.711, 0), Vector3(0.57, 0.06, 0.65), "72bacd", wc)
	box(Vector3(0, 0.81, -0.51), Vector3(0.73, 0.81, 0.34), CREAM, wc)
	box(Vector3(0, 1.23, -0.51), Vector3(0.77, 0.073, 0.38), TRIM, wc)
	cyl(Vector3(0, 1.28, -0.51), 0.083, 0.047, BLUE, wc)
	cyl(Vector3(0.67, 0.163, 0.17), 0.21, 0.24, "c24738", wc, 0.085)
	cyl(Vector3(0.67, 0.73, 0.17), 0.036, 0.94, OAK, wc)
	spot("wc" if level == 0 else "wc2", Vector3(4.23, 0.95 + level * 3.4, 3.37))
	plan.place("sink", box(Vector3(3.25, 0.48, 4.98), Vector3(1.53, 0.96, 0.62), BLUE, room, true))
	oval(Vector3(3.25, 1, 4.91), Vector3(1.37, 0.21, 0.77), CREAM, room)
	box(Vector3(3.25, 1.8, 5.37), Vector3(1.44, 1.22, 0.06), OAK, room)
	box(Vector3(3.25, 1.8, 5.32), Vector3(1.34, 1.12, 0.06), "abd7da", room)


func entrance():
	var g := group(Vector3(-0.4, 0, 9.84))
	plan.place("front", g, 4)
	g.rotation.y = PI
	for x in [-0.76, 0.76]:
		box(Vector3(x, 1.2, 0), Vector3(0.13, 2.4, 0.13), WOOD, g)
	box(Vector3(0, 2.4, 0), Vector3(1.62, 0.16, 0.14), WOOD, g)
	front_hinge = group(Vector3(-1.11, 0, 9.79))
	var door := group(Vector3(0.71, 0, 0), front_hinge)
	box(Vector3(0, 0.79, 0), Vector3(1.42, 1.58, 0.087), BLUE, door)
	box(Vector3(0, 1.97, 0), Vector3(1.42, 0.83, 0.062), "96cfd831", door)
	for x in [-0.676, 0.0, 0.676]:
		box(Vector3(x, 1.96, 0), Vector3(0.065, 0.81, 0.085), BLUE, door)
	for y in [1.55, 2.34]:
		box(Vector3(0, y, 0), Vector3(1.42, 0.08, 0.091), BLUE, door)
	for x in [-0.33, 0.33]:
		box(Vector3(x, 0.68, -0.05), Vector3(0.55, 1.19, 0.034), "3d8888", door)
	box(Vector3(0, 1.41, -0.05), Vector3(0.76, 0.1, 0.04), GOLD, door)
	oval(Vector3(0.51, 1.07, -0.095), Vector3.ONE * 0.136, GOLD, door)
	spot("drive", Vector3(-0.4, 1.44, 9.77))
	box(Vector3(0, -0.06, 16.5), Vector3(12, 0.09, 14), "acada1")
	for i in 2:
		var car := group(Vector3(-0.36, 0, 12.83 + i * 3.62))
		var paint := PEACH if i == 0 else BLUE
		box(Vector3(0, 0.66, 0), Vector3(1.95, 0.72, 3.46), paint, car)
		box(Vector3(0, 1.27, 0), Vector3(1.76, 0.71, 2.03), "476379", car)
		box(Vector3(0, 1.66, 0), Vector3(1.84, 0.11, 2.1), paint, car)
		for x in [-0.7, 0.7]:
			box(Vector3(x, 0.75, -1.74), Vector3(0.47, 0.2, 0.05), CREAM, car)
		if i == 0:
			dynamic.car = car
	for x in [-3.5, 3.5]:
		oval(Vector3(x, 1, 13.5), Vector3(4.5, 3.4, 6), "8fb861")


func details():
	robot = group(Vector3(3.3, 0, 1.04))
	cyl(Vector3(0, 0.117, 0), 0.35, 0.13, BLUE, robot)
	cyl(Vector3(0, 0.19, 0), 0.34, 0.028, CREAM, robot)
	cyl(Vector3(0, 0.22, 0), 0.078, 0.059, PEACH, robot)
	for i in 10:
		var x := [-3.34, 4.04, 0.54, 3.99, -2.25][i % 5] as float
		var z := [1.28, 0.18, -2.17, 1.26, -2.58][i % 5] as float
		var g := group(Vector3(x, 0.051, z + (0.56 if i >= 5 else 0.0)))
		g.rotation.y = 0.71 * i
		mess.append(g)
		box(Vector3(0, 0.17, 0), Vector3(0.54, 0.34, 0.42), "c98b52", g)
		box(Vector3(0, 0.29, 0), Vector3(0.1, 0.111, 0.43), "f6c892", g)
		cyl(Vector3(0.13, 0.47, 0.04), 0.078, 0.26, PEACH, g)
		cyl(Vector3(0.13, 0.599, 0.04), 0.078, 0.019, TRIM, g)


func sync(state):
	lcd.text = "%d°F" % state.temperature()
	dynamic.fan.visible = state.fan
	dynamic.car.position.x = -0.36 if state.parking else 2.1
	robot.visible = state.robot
	dynamic.note.visible = state.day > 1
	routine.set_activity(self, state.activity())
	meal.visible = state.stock
	for i in mess.size():
		mess[i].visible = state.dirt >= (i + 1) * 10
	var tense: float = state.tension()
	env.ambient_light_color = Color("ffefe7").lerp(Color("97a6d7"), tense)
	env.ambient_light_energy = 0.64 - tense * 0.24
	sun.light_energy = (1.15 if state.daylight() else 0.92) - tense * 0.72
	base_light.light_color = Color("ffe3c3").lerp(Color("9ab9d4"), tense)


func animate(time: float, watch: bool, alert: bool, tense: float, dt: float):
	routine.animate(self, time, watch, alert, tense, dt)
	if dynamic.fan.visible:
		fan_blades.rotation.z += 8 * dt
	if robot.visible:
		robot.position.x = 2.96 + 0.97 * sin(time * 0.6)
