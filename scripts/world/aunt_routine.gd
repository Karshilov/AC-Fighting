extends RefCounted

const HALL := Vector3(0.15, 0, 3.86)
const LANDING := Vector3(0.45, 0, 1.16)
const OUTSIDE := Vector3(-0.31, 0, 10.78)
const STATIONS := {
	"guard": Vector3(-0.51, -0.21, 3.52),
	"out": OUTSIDE,
	"yoga": Vector3(2.04, 0.09, -0.66),
	"kitchen": Vector3(-3.18, 0.0, 1.99),
	"sweep": Vector3(3.12, 0.0, 0.34),
	"welcome": Vector3(0, 0.0, 6.89)
}
const FACING := {"guard": PI, "out": 0.0, "yoga": -0.21, "kitchen": 0.0, "sweep": -0.77, "welcome": 0.0}
var activity := "yoga"
var route: Array[Vector3] = []
var chair: Node3D
var bill: Node3D
var broom: Node3D
var prep: Node3D
var spoon: Node3D
var keys: Node3D
var stretch := 0.0
var stride := 0.0
var attention := Vector3.ZERO


func build(h):
	broom = h.group(Vector3.ZERO, h.aunt)
	h.rod(Vector3(0, 0, 0), Vector3(0, 1.53, 0), 0.032, h.WOOD, broom)
	h.box(Vector3(0, 0.12, 0), Vector3(0.56, 0.17, 0.17), h.GOLD, broom)
	h.box(Vector3(0, 0.22, 0), Vector3(0.59, 0.08, 0.19), h.PEACH, broom)
	for i in 11:
		h.box(Vector3((i - 5) * 0.051, 0.057, 0), Vector3(0.039, 0.105, 0.18), h.OAK, broom)
	prep = h.group(Vector3(-3.17, 1.16, 2.71))
	h.cyl(Vector3(0, 0.116, 0), 0.156, 0.23, h.BLUE, prep, 0.29)
	h.cyl(Vector3(0, 0.23, 0), 0.274, 0.014, "f4cc71", prep)
	spoon = h.group(Vector3(0, 0.22, 0), prep)
	h.rod(Vector3.ZERO, Vector3(0, 0.34, 0), 0.029, h.WOOD, spoon)
	h.oval(Vector3(0, 0.02, 0), Vector3(0.15, 0.18, 0.08), h.OAK, spoon)
	keys = h.group(Vector3.ZERO, h.aunt)
	var ring := TorusMesh.new()
	ring.inner_radius = 0.063
	ring.outer_radius = 0.081
	h.piece(ring, Vector3.ZERO, h.GOLD, keys).rotation.x = PI / 2
	for side in [-1, 1]:
		h.box(Vector3(side * 0.041, -0.151, 0), Vector3(0.04, 0.2, 0.03), h.GOLD, keys).rotation.z = (
			side * 0.24
		)
		h.box(Vector3(side * 0.049, -0.234, 0), Vector3(0.072, 0.035, 0.03), h.GOLD, keys)
	build_watch(h)
	set_activity(h, "yoga", true)


func build_watch(h):
	# Local floor is 0.21 above the seated rig's pivot.
	chair = h.group(Vector3.ZERO, h.aunt)
	h.shadow(Vector3(0, 0.21, 0.12), 1.27, 1.03, chair)
	for side in [-1, 1]:
		for z in [-0.28, 0.27]:
			h.rod(Vector3(side * 0.39, 0.21, z), Vector3(side * 0.32, 0.66, z), 0.044, h.WOOD, chair)
		h.rod(Vector3(side * 0.34, 0.65, -0.26), Vector3(side * 0.34, 1.37, -0.37), 0.046, h.OAK, chair)
		var knee := Vector3(side * 0.18, 0.78, 0.44)
		var ankle := Vector3(side * 0.18, 0.33, 0.5)
		h.rod(Vector3(side * 0.13, 0.78, 0), knee, 0.118, "554569", chair)
		h.oval(knee, Vector3.ONE * 0.234, "554569", chair)
		h.rod(knee, ankle, 0.103, "554569", chair)
		h.oval(ankle + Vector3(0, -0.047, 0.055), Vector3(0.21, 0.137, 0.35), h.GOLD, chair)
	h.box(Vector3(0, 0.62, 0.01), Vector3(0.79, 0.092, 0.68), h.WOOD, chair)
	h.box(Vector3(0, 0.679, 0.01), Vector3(0.76, 0.057, 0.66), h.BLUE, chair)
	for y in [1.04, 1.28]:
		h.box(Vector3(0, y, -0.35), Vector3(0.82, 0.166, 0.079), h.OAK, chair)
	bill = h.group(Vector3(0, 1.065, 0.637), chair)
	h.box(Vector3.ZERO, Vector3(0.54, 0.397, 0.024), h.TRIM, bill)
	h.box(Vector3(0, 0.159, 0.015), Vector3(0.54, 0.078, 0.01), "cc4137", bill)
	h.label3("kWh", Vector3(-0.136, 0.158, 0.024), 0.052, h.TRIM, bill)
	for i in 6:
		var height := 0.048 + 0.007 * i * i
		h.box(
			Vector3(-0.193 + i * 0.077, -0.149 + height / 2, 0.015),
			Vector3(0.053, height, 0.008),
			h.BLUE if i < 4 else "dd382c",
			bill
		)


func set_activity(h, next: String, snap := false):
	if activity == next and not snap:
		return
	stretch = 0.0
	route.clear()
	attention = Vector3.ZERO
	var previous := activity
	activity = next
	chair.visible = activity == "guard"
	for leg in h.aunt_legs:
		leg.visible = not chair.visible
	h.aunt.visible = activity != "out" or not snap
	h.aunt.process_mode = Node.PROCESS_MODE_INHERIT if h.aunt.visible else Node.PROCESS_MODE_DISABLED
	if snap and h.front_hinge:
		h.front_hinge.rotation.y = 0
	broom.visible = false
	prep.visible = false
	keys.visible = activity == "welcome"
	if not h.aunt.visible:
		return
	var destination: Vector3 = STATIONS[activity]
	if snap or previous in ["guard", "welcome"] or next in ["guard", "welcome"]:
		h.aunt.position = destination
		h.aunt.rotation.y = FACING[activity]
	else:
		if previous == "out":
			h.aunt.position = OUTSIDE
			h.aunt.rotation.y = PI
			route.append(HALL)
			route.append(LANDING)
		elif next == "out":
			route.append(LANDING)
			route.append(HALL)
		elif (destination.x < 0) != (h.aunt.position.x < 0):
			route.append(LANDING)
		route.append(destination)


func animate(h, t: float, watch: bool, alert: bool, tense: float, dt: float):
	var actor: Node3D = h.aunt
	var passing := not route.is_empty() and actor.position.z > 8.34
	h.front_hinge.rotation.y = move_toward(h.front_hinge.rotation.y, PI / 2 if passing else 0.0, dt * 5.6)
	if not actor.visible:
		return
	var walking := not route.is_empty()
	var facing: float = FACING[activity]
	var looking := attention != Vector3.ZERO
	if walking and not looking:
		var to := route.front() as Vector3
		var d := to - actor.position
		facing = atan2(d.x, d.z)
		actor.position = actor.position.move_toward(to, dt * 1.68)
		stride += dt * 9.6
		if actor.position.is_equal_approx(to):
			route.pop_front()
			if route.is_empty() and activity == "out":
				actor.visible = false
				actor.process_mode = Node.PROCESS_MODE_DISABLED
				return
	stretch = 0.0
	if activity == "yoga" and not (walking or looking or alert or watch):
		stretch = smoothstep(-0.26, 0.36, sin(t * 0.74))
		facing += stretch * 0.67
	var target := attention if looking else Vector3(-0.51, 1.45, 0.28)
	var yaw := atan2(target.x - actor.position.x, target.z - actor.position.z)
	if looking or watch:
		facing = lerp_angle(facing, yaw, 0.27 if chair.visible else 0.71 if looking else 0.46)
	actor.rotation.y = lerp_angle(actor.rotation.y, facing, 1.0 - exp(-dt * 6.5))
	var glance := clampf(wrapf(yaw - actor.rotation.y, -PI, PI), -1.18, 1.18)
	var turn := glance if watch or looking else (0.06 if alert else 0.44 * sin(t * 0.85))
	if activity == "welcome":
		turn = 0.06 * sin(t * 2.5)
	h.head.rotation.y = lerp_angle(h.head.rotation.y, turn, 1.0 - exp(-dt * (7 + tense * 10)))
	h.head.rotation.z = sin(t * 1.2) * 0.06 + (0.16 * tense if watch else 0.0)
	h.head.rotation.x = 0.19 if activity == "kitchen" and not (watch or walking or looking) else 0.0
	h.head.position.y = 1.63 + sin(t * 2) * 0.018 + (0.023 * absf(sin(stride)) if walking else 0.0)
	if stretch > 0:
		h.head.rotation.y = lerp_angle(h.head.rotation.y, 0.66, stretch)
		h.head.rotation.z -= 0.28 * stretch
		h.head.rotation.x += 0.25 * stretch
	if chair.visible:
		bill.rotation.x = -0.21 + 0.04 * sin(t * 2.7)
		bill.position.y = 1.065 + sin(t * 2.7) * 0.012
		h.head.rotation.x = 0.0 if looking else 0.073 * sin(t * 2.7) - 0.035
	var busy := not (walking or looking or watch or alert)
	broom.visible = activity == "sweep" and not walking
	prep.visible = activity == "kitchen" and not walking
	if broom.visible:
		broom.position = Vector3(0.43 * sin(t * 3.9) if busy else 0.0, 0.0, 0.74)
		broom.rotation.x = -0.29
		broom.rotation.z = broom.position.x * 0.56
	if prep.visible and busy:
		spoon.position.x = 0.108 * cos(t * 5.2)
		spoon.position.z = 0.108 * sin(t * 5.2)
		spoon.rotation.z = 0.37 * sin(t * 5.2)
	keys.position = Vector3(-0.38, 1.08, 0.63)
	keys.rotation.z = 0.15 * sin(t * 3)
	for i in 2:
		var side := i * 2 - 1
		var leg: Node3D = h.aunt_legs[i]
		leg.rotation.z = 0.0 if activity == "yoga" and not walking else -side * 0.41
		leg.rotation.x = 0.41 * side * sin(stride) if walking and not looking else 0.0
		var arm: Node3D = h.arms[i]
		var dir := Vector3(side * 0.14, -0.75, 0.17)
		if walking:
			dir.z = side * 0.41 * sin(stride)
		elif chair.visible:
			dir = bill.position + Vector3(side * 0.277, 0, 0) - arm.position
		elif activity == "welcome":
			dir = Vector3(0.51, 0.59 + 0.22 * sin(t * 8), 0.22) if i == 1 else keys.position - arm.position
		elif activity == "yoga":
			dir = Vector3(side, 0.74 + 0.62 * sin(t * 1.45) + side * stretch, 0.18 * stretch)
		elif activity == "sweep":
			dir = actor.to_local(broom.to_global(Vector3(0, 0.86 + i * 0.38, 0))) - arm.position
		elif activity == "kitchen":
			dir = (
				Vector3(-0.06, 0.08, 0.58)
				if i == 0
				else actor.to_local(spoon.to_global(Vector3(0, 0.21, 0))) - arm.position
			)
		var q := Quaternion(Vector3.RIGHT * side, dir.normalized())
		arm.quaternion = arm.quaternion.slerp(q, 1.0 - exp(-dt * 13.0))
