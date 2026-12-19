extends RefCounted

# A single uninterrupted attempt. Time, pose and sight tests advance together.
# Nothing here is saved until the attempt ends.
const CALL_WINDOW := 0.58
const GO := 2.35
const START := GO - 0.65
const SWITCH := Vector3(-0.57, 0, 0.79)
const MIN_HELP := 0.16
var driver: int
var caller: int
var scout: int
var first: int
var relay := -1
var lead := false
var player_drives := true
var clock := 0.0
var progress := 0.0
var input := false
var blocked_by := -1
var signaled := false
var outcome := ""
var credit := {}
var exposure := {}
var return_view: Transform3D
var delay: float
var end_call: float
var end_screen: float
var side: float


func _init(game, volunteer: bool):
	var s = game.state
	player_drives = volunteer
	var friend: int = s.stories.lounge(s)
	driver = s.room if player_drives else friend
	caller = friend if player_drives else s.room
	scout = s.cover_person()
	lead = s.has_lookout()
	var available := [0, 1, 2, 3, 4]
	for i in [driver, caller, scout]:
		available.erase(i)
	first = available[0]
	if s.crew.second_screen(s):
		relay = available[1]
	delay = 0.14 * s.crew.suspicion[caller]
	end_call = cue() + 1.08 + delay
	end_screen = 5.18 + delay - 0.12 * s.crew.suspicion[driver]
	side = -1.0 if s.activity() == "kitchen" else 1.0
	return_view = game.camera.global_transform


func cue() -> float:
	return START if lead else GO


func press(down: bool):
	if clock < cue() or not outcome.is_empty():
		return
	if player_drives:
		if down and not input:
			input = true
		elif input and not down:
			outcome = "abort"
	elif down and clock < cue() + CALL_WINDOW:
		input = true


func restore_view(game):
	game.camera.global_transform = return_view
	game.house.routine.attention = Vector3.ZERO
	game.house.head.position.x = 0.0
	game.house.people.arrange(game.state, game.time)


func tick(game, dt: float):
	# Substeps keep short interceptions real on slow machines.
	var left := dt
	while left > 0 and outcome.is_empty():
		var step := minf(left, 1.0 / 60.0)
		left -= step
		clock += step
		game.time += step
		if not signaled and clock >= cue():
			signaled = true
			game.sound.play("signal")
		var moving := input if player_drives else clock >= cue() + CALL_WINDOW
		var call := (player_drives or input) and clock >= cue() and clock < end_call
		stage(game, step, moving, call)
		if moving:
			credit[driver] = "switch"
			# A lookout only helped if someone acted inside the extra warning.
			if lead and clock < GO:
				credit[scout] = "scout"
			if call:
				contribute(caller, "call", step)
			else:
				var h = game.house
				var eyes: Vector3 = h.head.to_global(Vector3(0, -0.056, 0.355))
				var target: Vector3 = h.people.residents[driver].head.global_position
				blocked_by = blocking(h, eyes, target)
				if blocked_by < 0:
					outcome = "caught"
					break
				contribute(blocked_by, "first" if blocked_by == first else "relay", step)
			progress += step
			if progress >= game.HOLD:
				outcome = "on"
		if clock >= end_screen + 0.65 and outcome.is_empty():
			outcome = "abort"


func contribute(who: int, role: String, dt: float):
	exposure[who] = exposure.get(who, 0.0) + dt
	if exposure[who] >= MIN_HELP:
		credit[who] = role


# Test the finite eye-to-operator segment against each posed head. Only the
# nearest obstruction breaks the sightline when the two screens overlap.
func blocking(h, eyes: Vector3, target: Vector3) -> int:
	var nearest := INF
	var hit := -1
	for i in [first, relay]:
		if i < 0:
			continue
		var person = h.people.residents[i]
		if not person.visible:
			continue
		var center: Vector3 = person.head.global_position
		var point := Geometry3D.get_closest_point_to_segment(center, eyes, target)
		var distance := eyes.distance_squared_to(point)
		if point == eyes or point == target or distance >= nearest:
			continue
		if point.distance_to(center) <= 0.34 * person.scale.x:
			hit = i
			nearest = distance
	return hit


func stage(game, dt: float, moving: bool, call: bool):
	var h = game.house
	var base: Vector3 = h.aunt.position
	var actors: Array = h.people.residents
	var actor = actors[driver]
	var approach := smoothstep(0.0, 1.5, clock)
	actor.visible = true
	actor.position = SWITCH + Vector3.BACK * 1.65 * (1.0 - approach)
	actor.rotation.y = PI
	actor.pose(clock, sin(clock * 10) * (1.0 - approach))
	if moving:
		actor.hands[0].rotation.x = -1.83
	var call_spot := base + Vector3(0.99, 0, -1.15)
	if side < 0:
		call_spot = base + Vector3(-1.11, 0, -1.13)
	call_spot.y = 0
	var decoy = actors[caller]
	decoy.visible = true
	decoy.position = call_spot + Vector3.FORWARD * (1.0 - approach)
	decoy.rotation.y = atan2(base.x - call_spot.x, base.z - call_spot.z)
	decoy.pose(clock, sin(clock * 9) * (1.0 - approach), 0.95 if call else 0.0)
	h.routine.attention = decoy.head.global_position if call else actor.head.global_position
	h.animate(game.time, true, false, game.state.tension(), dt)
	# She tries to peek around the first person as the second one moves in.
	h.head.position.x = 0.14 * sin(smoothstep(end_call + 0.25, end_call + 1.17, clock) * PI)
	for i in [first, relay]:
		if i < 0:
			continue
		var person = actors[i]
		var second: bool = i == relay
		var arrival := (3.53 if second else 2.90) + cue() - START + delay
		var departure := end_screen if second or relay < 0 else 3.62 + cue() - START + delay
		var walk_in := 1.0 - smoothstep(arrival - 1.14, arrival, clock)
		var walk_out := smoothstep(departure, departure + 0.82, clock)
		var spot := SWITCH.lerp(base, 0.65 if second else 0.33)
		spot.y = 0
		var offset := Vector3.BACK if not second or h.routine.activity == "yoga" else Vector3.FORWARD
		person.visible = true
		person.position = spot + offset * (walk_in + walk_out) * 1.33
		person.rotation.y = (
			(PI * walk_in if offset == Vector3.BACK else PI * walk_out) + side * (0.57 if second else -0.61)
		)
		person.pose(clock, sin(clock * 10) * (walk_in + walk_out), 0.53 * (1.0 - walk_in - walk_out))
	var eye := Vector3(0.55, 2.30, 2.72) if side > 0 else Vector3(-2.34, 2.48, 4.98)
	var focus := base.lerp(SWITCH, 0.51 if side > 0 else 0.32) + Vector3.UP * 1.01
	if h.routine.activity == "sweep":
		eye = Vector3(-0.14, 2.47, 2.98)
		focus.x = 0.92
	eye.x += 0.22 * smoothstep(0, 4, clock)
	game.camera.global_transform = Transform3D(Basis.IDENTITY, eye).looking_at(focus)
