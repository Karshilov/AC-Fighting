extends RefCounted

const Resident = preload("res://scripts/world/resident.gd")
const Lease = preload("res://scripts/lease.gd")
const DOOR_Z := 6.83
const OPEN := 1.395
const AJAR := 0.48
var residents := []
var doors: Array[Node3D] = []
var origins: Array[Vector3] = []
var travel := [0.0, 0.0, 0.0, 0.0, 0.0]
var answering := -1
var visitor := -1
var talking := -1
var listener := Vector3.ZERO
var mattress: Node3D
var loan_fan: Node3D
var blades: Node3D
var helper_id := -1


func build(h):
	for i in 5:
		var person := Resident.new()
		h.add_child(person)
		person.build(h, i)
		residents.append(person)
		var side := -1 if i % 2 == 0 else 1
		var center := Vector3(1.7 * side, Lease.LEVELS[i] * h.H, DOOR_Z)
		origins.append(center)
		var leaf: Node3D = h.group(center)
		doors.append(leaf)
		# The panel and collision slide together into the pocket beside the door.
		h.box(Vector3(0, 1.2, 0), Vector3(0.07, 2.4, 1.405), h.WOOD, leaf, true)
		for face in [-1, 1]:
			for panel in [0.62, 1.71]:
				h.box(Vector3(face * 0.036, panel, 0), Vector3(0.012, 0.91, 1.16), h.OAK, leaf)
				h.box(Vector3(face * 0.046, panel, 0), Vector3(0.009, 0.79, 1.045), h.ACCENTS[i], leaf)
			h.box(Vector3(face * 0.054, 1.15, -0.53), Vector3(0.012, 0.28, 0.096), h.GOLD, leaf)
		h.spot("door%d" % i, center + Vector3.UP * 1.37)
	loan_fan = h.dynamic.fan.duplicate()
	h.add_child(loan_fan)
	blades = loan_fan.get_child(h.fan_blades.get_index())
	mattress = h.group(Vector3.ZERO)
	h.box(Vector3.ZERO, Vector3(1.14, 0.075, 2.03), h.CREAM, mattress)
	h.box(Vector3(0, 0.046, -0.16), Vector3(1.15, 0.07, 1.63), "359a92", mattress)
	for j in 6:
		h.box(Vector3(0, 0.086, -0.86 + j * 0.22), Vector3(1.14, 0.009, 0.022), "9cddbf", mattress)
	h.oval(Vector3(0, 0.114, 0.72), Vector3(0.86, 0.17, 0.47), h.GOLD, mattress)


func reset_doors(state):
	answering = -1
	visitor = -1
	talking = -1
	for i in 5:
		travel[i] = OPEN if i == state.room else 0.0
		doors[i].position = origins[i] + Vector3.BACK * travel[i]


func is_open(i: int) -> bool:
	return travel[i] == OPEN


func near_panel(i: int, pos: Vector3) -> bool:
	var local := pos - origins[i]
	return absf(local.y) < 1.5 and absf(local.x) < 0.44 and absf(local.z) < 1.06


func toggle(i: int, pos: Vector3) -> bool:
	if is_open(i) and near_panel(i, pos):
		return false
	travel[i] = 0.0 if is_open(i) else OPEN
	return true


func at_home(i: int, state) -> bool:
	if i == 4 and (state.agreed or state.reaction >= 2):
		return false
	return i != helper_id and i != common_tenant(state) and i != visitor


func knock(i: int):
	answering = i
	travel[i] = AJAR


func finish_knock(state):
	if answering >= 0:
		travel[answering] = OPEN if state.can_enter(answering) else 0.0
		answering = -1


func tick_doors(dt: float, pos: Vector3, state):
	for i in 5:
		var at_door := near_panel(i, pos)
		var side := -1 if i % 2 == 0 else 1
		var inside := pos.x * side > 1.68 and pos.z > 5.45 and absf(pos.y - origins[i].y) < 1.6
		if is_open(i) and not state.can_enter(i) and not at_door and not inside:
			travel[i] = 0.0
		var leaf := doors[i]
		var goal: float = DOOR_Z + travel[i]
		if goal < leaf.position.z and at_door:
			continue
		leaf.position.z = move_toward(leaf.position.z, goal, dt * 3.7)


func sync(h, state):
	var owner: int = state.fan_host()
	loan_fan.visible = state.day >= state.fan_day()
	loan_fan.position = h.fan_points[owner]
	mattress.visible = state.guest_nights > 0
	mattress.position = Vector3(-4.66 if owner % 2 == 0 else 4.66, Lease.LEVELS[owner] * h.H + 0.085, 7.42)
	var airflow: Vector3 = h.beds[owner].global_position
	if mattress.visible:
		airflow = airflow.lerp(mattress.position, 0.5)
		h.targets["mat"] = mattress.position + Vector3.UP * 0.2
	else:
		h.targets.erase("mat")
	h.aim_fan(loan_fan, airflow)
	helper_id = (1 if state.room == 4 else 4) if state.helper and state.carpet == Lease.Carpet.FLOODED else -1
	arrange(state, 0.0)


func arrange(state, t: float):
	if loan_fan.visible:
		blades.rotation.z = t * 10.0
	var neighbor := common_tenant(state)
	# A tenant always has exactly one role, including during a favor.
	for i in 5:
		var person = residents[i]
		if i == 4 and state.reaction >= 2:
			continue
		person.visible = i != state.room
		if not person.visible or i == visitor:
			continue
		var side := -1 if i % 2 == 0 else 1
		var wave := 0.0
		if answering == i:
			person.position = origins[i] + Vector3(0.55 * side, 0, -0.468)
			person.rotation.y = -side * PI / 2
			wave = 0.87
		elif i == helper_id:
			person.position = Vector3(-3.24, -3.4, 8.43)
			person.rotation.y = -2.25
			wave = 0.23
		elif i == 4 and state.agreed:
			person.position = Vector3(1.68, 0, -3.54)
			person.rotation.y = 0.98
		elif i == neighbor:
			person.position = Vector3(6.68, 0, -1.04)
			person.rotation.y = 0.45 + 0.28 * sin(t * 0.8)
			wave = smoothstep(0.55, 0.96, sin(t * 1.4))
		else:
			person.position = origins[i] + Vector3(2.98 * side, 0, 2.29)
			person.rotation.y = PI + 0.47 * sin(t * 0.68 + i)
		if i == talking:
			var offset: Vector3 = listener - person.position
			person.rotation.y = atan2(offset.x, offset.z)
			wave = 0.18 + 0.14 * sin(t * 2.8)
		person.pose(t, 0.0, wave)
		if i == talking:
			person.head.rotation.x = sin(t * 4.4) * 0.06
		else:
			person.head.rotation.x = 0.0


func common_tenant(state) -> int:
	return state.stories.lounge(state)


func cover(state, t: float, kitchen: bool) -> Vector3:
	visitor = state.cover_person()
	var person = residents[visitor]
	person.visible = true
	var end := Vector3(-1.53, 0, 1.95) if kitchen else Vector3(0.33, 0, 0.97)
	if state.guarding():
		end = Vector3(1.13, 0.0, 2.93)
	var p := smoothstep(0.0, 1.36, t)
	var start := Vector3(1.03, 0, 5.12) if state.guarding() else Vector3(0.93, 0, 3.0)
	person.position = start.lerp(end, p)
	person.rotation.y = lerp_angle(PI, -1.55 if kitchen or state.guarding() else 2.26, p)
	person.pose(t, sin(t * 11) * (1.0 - p), smoothstep(0.43, 1.22, t))
	return person.position + Vector3.UP * 1.36
