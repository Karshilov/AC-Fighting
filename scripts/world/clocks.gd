extends RefCounted

# The bit order follows the perimeter clockwise from the top, then the middle.
const MASKS := [63, 6, 91, 79, 102, 109, 125, 7, 127, 111]
var hours: Array[Node3D] = []
var minutes: Array[Node3D] = []
var pendulum: Node3D
var digits := []
var displayed := -1


func build(h):
	# A sunburst on the wall across from the living room sofa.
	var sun: Node3D = h.group(Vector3(3.46, 2.05, 1.77))
	sun.rotation.y = PI
	for i in 12:
		var ray: Node3D = h.group(Vector3.ZERO, sun)
		ray.rotation.z = i * TAU / 12
		h.oval(Vector3(0, 0.53, 0), Vector3(0.16, 0.46, 0.07), h.GOLD if i % 2 else h.PEACH, ray)
	dial(h, sun, 0.49, h.BLUE)

	# Oak longcase clock in the upstairs hall.
	var oak: Node3D = h.group(Vector3(-3.24, h.H, 5.03))
	oak.rotation.y = PI
	h.box(Vector3(0, 1.28, 0), Vector3(1.0, 2.56, 0.55), h.WOOD, oak, true)
	h.box(Vector3(0, 0.97, 0.28), Vector3(0.76, 1.33, 0.03), h.DARK, oak)
	for y in [0.15, 1.64, 2.56]:
		h.box(Vector3(0, y, 0), Vector3(1.14, 0.13, 0.63), h.OAK, oak)
	for side in [-1, 1]:
		h.cyl(Vector3(0.429 * side, 0.94, 0.29), 0.052, 1.4, h.OAK, oak)
		h.oval(Vector3(0.43 * side, 2.71, 0), Vector3.ONE * 0.18, h.GOLD, oak)
	dial(h, h.group(Vector3(0, 2.11, 0.32), oak), 0.445, h.GOLD)
	pendulum = h.group(Vector3(0, 1.55, 0.35), oak)
	h.box(Vector3(0, -0.47, 0), Vector3(0.04, 0.94, 0.03), h.GOLD, pendulum)
	h.cyl(Vector3(0, -0.91, 0), 0.17, 0.073, h.GOLD, pendulum).rotation.x = PI / 2

	# Cool green seven-segment display over the basement laundry.
	var led: Node3D = h.group(Vector3(1.76, 2.2 - h.H, -5.77))
	h.box(Vector3.ZERO, Vector3(1.74, 0.71, 0.16), h.BLUE, led)
	h.box(Vector3(0, 0, 0.09), Vector3(1.62, 0.57, 0.04), "152731", led)
	var light: StandardMaterial3D = h.mat("79ffc5")
	light.emission_enabled = true
	light.emission = Color("79ffc5")
	for sign_y in [-1, 1]:
		h.box(Vector3(0, 0.085 * sign_y, 0.12), Vector3(0.04, 0.04, 0.024), "79ffc5", led)
	for x in [-0.58, -0.23, 0.23, 0.58]:
		var segments: Array[Node3D] = []
		for pos in [
			Vector2(0, 2),
			Vector2(1, 1),
			Vector2(1, -1),
			Vector2(0, -2),
			Vector2(-1, -1),
			Vector2(-1, 1),
			Vector2.ZERO
		]:
			var size := Vector3(0.19, 0.041, 0.025) if pos.x == 0 else Vector3(0.041, 0.16, 0.025)
			segments.append(h.box(Vector3(x + pos.x * 0.115, pos.y * 0.102, 0.12), size, "79ffc5", led))
		digits.append(segments)


func dial(h, node: Node3D, radius: float, rim: String):
	h.cyl(Vector3.ZERO, radius, 0.11, rim, node).rotation.x = PI / 2
	h.cyl(Vector3(0, 0, 0.06), radius * 0.9, 0.03, h.CREAM, node).rotation.x = PI / 2
	for i in 12:
		var tick: Node3D = h.group(Vector3.ZERO, node)
		tick.rotation.z = i * TAU / 12
		h.box(
			Vector3(0, radius * 0.76, 0.08),
			Vector3(0.03, 0.093 if i % 3 == 0 else 0.053, 0.012),
			h.DARK,
			tick
		)
	var short: Node3D = h.group(Vector3(0, 0, 0.095), node)
	var long: Node3D = h.group(Vector3(0, 0, 0.12), node)
	h.box(Vector3(0, radius * 0.225, 0), Vector3(0.05, radius * 0.55, 0.02), h.DARK, short)
	h.box(Vector3(0, radius * 0.325, 0), Vector3(0.032, radius * 0.81, 0.02), h.BLUE, long)
	h.cyl(Vector3(0, 0, 0.135), 0.041, 0.03, h.PEACH, node).rotation.x = PI / 2
	hours.append(short)
	minutes.append(long)


func update(minute: float):
	for i in hours.size():
		hours[i].rotation.z = -TAU * minute / 720
		minutes[i].rotation.z = -TAU * minute / 60
	pendulum.rotation.z = 0.2 * sin(minute * PI / 2)
	if displayed == int(minute):
		return
	displayed = int(minute)
	var value := "%02d%02d" % [floori(minute / 60), displayed % 60]
	for i in 4:
		for j in 7:
			digits[i][j].visible = bool(MASKS[value[i].to_int()] & (1 << j))
