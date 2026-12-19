extends RefCounted

const Resident = preload("res://scripts/world/resident.gd")
var props := {}
var glints := {}
var portrait: Node3D


func build(h):
	var receipt: Node3D = h.group(Vector3(-3.29, 0.889, -0.35))
	props.receipt = receipt
	receipt.rotation.y = -0.35
	h.box(Vector3.ZERO, Vector3(0.25, 0.012, 0.41), "fff5d3", receipt)
	h.box(Vector3(0, 0.01, -0.16), Vector3(0.19, 0.006, 0.045), "d5472b", receipt)
	for i in 8:
		h.box(
			Vector3(-0.025, 0.01, i * 0.035 - 0.098),
			Vector3(0.13 - 0.03 * (i % 3), 0.006, 0.011),
			h.DARK,
			receipt
		)
		h.box(Vector3(0.073, 0.01, i * 0.035 - 0.098), Vector3(0.041, 0.006, 0.011), h.DARK, receipt)
	h.box(Vector3(0, 0.022, 0.227), Vector3(0.25, 0.013, 0.073), "fff5d3", receipt).rotation.x = -0.56

	var badge: Node3D = h.group(Vector3.ZERO)
	props.badge = badge
	badge.rotation.y = 0.37
	h.box(Vector3.ZERO, Vector3(0.22, 0.02, 0.31), "234582", badge)
	h.box(Vector3(0, 0.013, 0.02), Vector3(0.2, 0.012, 0.22), h.CREAM, badge)
	h.box(Vector3(0, 0.024, 0.094), Vector3(0.168, 0.01, 0.026), "cf4126", badge)
	h.cyl(Vector3(0, 0.025, -0.03), 0.052, 0.014, "4a678d", badge)
	for side in [-1, 1]:
		var tip := Vector3(0.09 * side, 0, -0.28)
		h.rod(Vector3(0, 0, -0.153), tip, 0.017, "2158d4", badge)
		h.rod(tip, Vector3(-0.065, 0, -0.43), 0.017, "2158d4", badge)
	h.box(Vector3(0, 0, -0.162), Vector3(0.054, 0.045, 0.049), h.GOLD, badge)

	var box: Node3D = h.box(Vector3(4.39, -h.H + 0.44, 5.25), Vector3(1.15, 0.88, 0.88), "c48c57", h, true)
	h.plan.place("crate", box)
	h.box(Vector3.ZERO, Vector3(0.16, 0.89, 0.89), "f0c579", box)
	var tape: Node3D = h.group(Vector3(4.38, -h.H + 0.92, 5.19))
	props.tape = tape
	tape.rotation.y = -0.28
	h.box(Vector3.ZERO, Vector3(0.46, 0.062, 0.285), h.DARK, tape)
	h.box(Vector3(0, 0.033, 0), Vector3(0.41, 0.01, 0.21), h.PEACH, tape)
	h.box(Vector3(0, 0.04, -0.06), Vector3(0.38, 0.012, 0.075), h.CREAM, tape)
	for side in [-1, 1]:
		h.cyl(Vector3(0.095 * side, 0.043, 0.02), 0.051, 0.017, h.DARK, tape)
		h.cyl(Vector3(0.095 * side, 0.05, 0.02), 0.027, 0.017, h.CREAM, tape)
	props.photo = picture(h, Vector3(1.0, h.H + 0.785, -1.0), true)
	portrait = picture(h, Vector3(8.5, 0.775, -2.2), false)
	var glint := StandardMaterial3D.new()
	glint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glint.albedo_color = Color("ffed87")
	for id in props:
		var sparkle: Node3D = h.group(Vector3(0, 0.19, 0), props[id])
		glints[id] = sparkle
		for axis in [Vector3.UP, Vector3.RIGHT, Vector3.BACK]:
			var ray: MeshInstance3D = h.oval(
				Vector3.ZERO,
				Vector3.ONE * 0.026 + axis * (0.17 if axis == Vector3.UP else 0.097),
				"ffed87",
				sparkle
			)
			ray.material_override = glint
			ray.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func picture(h, p: Vector3, faded: bool) -> Node3D:
	var frame: Node3D = h.group(p)
	frame.rotation.y = -0.24
	h.box(Vector3.ZERO, Vector3(0.52, 0.012, 0.374), h.CREAM, frame)
	h.box(Vector3(0, 0.009, -0.018), Vector3(0.476, 0.008, 0.266), "c2976c" if faded else "519daf", frame)
	for i in 5:
		var x := (i - 2) * 0.089
		var y := -0.04 - 0.013 * (i % 2)
		h.box(
			Vector3(x, 0.018, 0.066), Vector3(0.087, 0.007, 0.09), "986045" if faded else h.ACCENTS[i], frame
		)
		h.cyl(Vector3(x, 0.022, y), 0.045, 0.008, "563a2c" if faded else Resident.HAIR[i], frame)
		h.cyl(Vector3(x, 0.027, y + 0.018), 0.037, 0.007, "ffdc96" if faded else Resident.SKIN[i], frame)
	return frame


func sync(h, s):
	var bench: bool = s.stories.roll("bench") % 2 == 0
	props.badge.position = Vector3(8.54, 0.644, -5.13) if bench else Vector3(2.7, 0.703, -4.28)
	for id in props:
		props[id].visible = s.stories.present(s, id)
		if props[id].visible:
			h.spot(id, props[id].position + Vector3.UP * 0.066)
		else:
			h.targets.erase(id)
	portrait.visible = s.stories.portrait_day > 0
	if portrait.visible:
		h.spot("portrait", portrait.position + Vector3.UP * 0.08)
	else:
		h.targets.erase("portrait")


func animate(t: float):
	for id in props:
		if props[id].visible:
			var pulse := sin(t * 3.3 + id.length())
			glints[id].scale = Vector3.ONE * (0.79 + 0.33 * pulse)
			glints[id].position.y = 0.21 + pulse * 0.044
			glints[id].rotation.y = t
