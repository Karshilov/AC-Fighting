extends Node3D

const Lang = preload("res://scripts/i18n/language.gd")
const Lease = preload("res://scripts/lease.gd")
const House = preload("res://scripts/world/house.gd")
const HUD = preload("res://scripts/ui/hud.gd")
const Sound = preload("res://scripts/sound.gd")
const SAVE_PATH := "user://lease_v1.save"
const CHAT := ["neighbor", "deep", "reply", "gossip"]
const NAMES := {
	"ac": "温控器",
	"wc": "厕所值日",
	"wc2": "厕所值日",
	"clean": "扫帚",
	"drive": "车道",
	"meal": "冰箱",
	"wash": "洗衣房",
	"unit": "风机",
	"tenant": "和室友说话"
}
const WELCOME := [
	["阿姨", "可算到啦！快进来，我特意给你冰了半个西瓜。"],
	["阿姨", "叔叔和我都挺大方的。住在这儿就当自己家，有什么需要尽管开口。"],
	["阿姨", "来，钥匙拿好。先去放行李吧，晚点儿咱们群里聊！"]
]
const ScreenPlay = preload("res://scripts/screen_play.gd")
const HOLD := 2.1
const SIGNAL := 2.15
const WINDOW := 5.0
var announced := 0
var state := Lease.new()
var house := House.new()
var hud := HUD.new()
var save_path := SAVE_PATH
var sound := Sound.new()
var player := CharacterBody3D.new()
var camera := Camera3D.new()
var screen := "title"
var focus := ""
var speaker := -1
var keepsake := ""
var dialogue := []
var line := 0
var cover_time := 0.0
var pickup: ScreenPlay
var yoga_hold := false
var return_view := Transform3D.IDENTITY
var time := 0.0
var glance := 0.0
var alert := false
var watching := false
var holding := false
var progress := 0.0
var angle := 0.0
var message_time := 0.0
var elapsed_hint := ""
var elapsed_hint_time := 0.0
var recap_time := 0.0
var recap_change := Vector2i.ZERO
var slept_at_midnight := false
var hint := ""
var hint_time := 0.0
var walk := 0.0
var saved := false
var failed_save := false
var testing := OS.get_cmdline_user_args().has("--test")
var pitch := 0.0
var aim_at_art := false
var glance_period := 8.0
var title_camera := Transform3D.IDENTITY
var room_return := "title"
var settings_return := "title"
var settings_path := Lang.SETTINGS_PATH
var runner_step := -1
var box_pos := Vector2i(3, 0)
var pack_shape := []


func _ready():
	if testing:
		settings_path = ""
	Lang.load_settings(settings_path)
	get_window().title = Lang.t("北郊 86°F")
	var font := SystemFont.new()
	font.font_names = PackedStringArray(
		["PingFang SC", "Microsoft YaHei UI", "Microsoft YaHei", "Noto Sans CJK SC", "Arial"]
	)
	font.font_weight = 650
	add_child(house)
	house.build(font)
	add_child(player)
	var col := CollisionShape3D.new()
	var body := CapsuleShape3D.new()
	body.height = 1.74
	body.radius = 0.255
	col.shape = body
	col.position.y = 0.87
	player.add_child(col)
	player.floor_snap_length = 0.36
	player.floor_constant_speed = true
	player.floor_max_angle = deg_to_rad(43)
	player.add_child(camera)
	camera.near = 0.035
	camera.fov = 70
	camera.current = true
	add_child(sound)
	var layer := CanvasLayer.new()
	add_child(layer)
	hud.game = self
	hud.font = font
	layer.add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	reset_position()
	house.sync(state)
	if testing:
		save_path = ""
	saved = not testing and FileAccess.file_exists(save_path)
	title_camera = Transform3D(Basis.IDENTITY, Vector3(-0.84, 1.53, 2.69)).looking_at(
		Vector3(0.32, 1.34, -0.4)
	)
	camera.global_transform = title_camera
	if testing:
		print("Scene loaded with ", house.targets.size(), " interactions")


func reset_position():
	var side := 1 if state.room % 2 == 0 else -1
	player.position = Vector3(-3.14 * side, Lease.LEVELS[state.room] * House.H + 0.055, 6.69)
	player.rotation.y = PI - 0.72 * side
	player.velocity = Vector3.ZERO
	camera.position = Vector3(0, 1.54, 0)
	pitch = -0.18 if state.room != 4 else -0.33
	camera.rotation = Vector3(pitch, 0, 0)
	walk = 0
	focus = ""
	aim_at_art = false
	glance = 0
	glance_period = randf_range(7.1, 9.6) - state.tension() * 1.5 - 0.36 * state.meter.level
	watching = false
	alert = false


func save_game():
	if save_path.is_empty():
		return
	var file := FileAccess.open(save_path, FileAccess.WRITE)
	failed_save = not file
	if file:
		file.store_var(state.snapshot())
		file.close()
		saved = true


func start_game(resume := false, room_id := 0):
	var fresh := Lease.new()
	if resume:
		var file := FileAccess.open(save_path, FileAccess.READ)
		var data = file.get_var() if file else null
		if not data is Dictionary or not fresh.restore(data):
			notify(Lang.t("存档无法读取，可选择重新入住。"))
			return
	else:
		fresh.move_in(room_id)
	state = fresh
	recap_time = 0.0
	start_evening()
	time = 0
	hint_time = 0
	commit()
	if state.ending.is_empty():
		sound.play("start")


func start_evening():
	elapsed_hint_time = 0.0
	reset_position()
	house.people.reset_doors(state)
	house.routine.set_activity(house, state.activity(), true)


func commit(next_screen := "play"):
	hint_time = 0
	sync_house()
	if state.reaction >= 2:
		move_tenant()
	save_game()
	message_time = 6.0
	if state.ending != "":
		show_screen("ending")
		sound.play(
			(
				"arrest"
				if state.ending == Lease.Stories.ARREST
				else "dark" if state.hp * state.calm == 0 else "start"
			)
		)
	elif state.decision:
		show_screen("choice")
	else:
		show_screen(next_screen)


func show_screen(name_: String):
	var chatting := name_ in CHAT
	if house.people.answering >= 0 and name_ not in ["knock", "tenant", "leak"] and not chatting:
		camera.global_transform = return_view
		var door: int = house.people.answering
		house.people.finish_knock(state)
		sound.play("open" if house.people.is_open(door) else "shut")
	elif screen in CHAT and not chatting:
		camera.global_transform = return_view
	if name_ in ["knock", "neighbor"]:
		speaker = house.people.answering if name_ == "knock" else house.people.common_tenant(state)
		if name_ == "neighbor":
			return_view = camera.global_transform
			var person = house.people.residents[speaker]
			camera.look_at(person.position + Vector3.UP * 1.32)
		if hud.wide():
			camera.rotate_object_local(Vector3.UP, -0.50)
	house.people.talking = speaker if chatting else -1
	house.people.listener = camera.global_position
	if name_ == "phone":
		hud.phone.offset = 0
		state.chat.unread = 0
		announced = 0
		save_game()
	if name_ == "pause":
		save_game()
	screen = name_
	hint_time = 0
	holding = false
	progress = 0
	if not testing:
		Input.mouse_mode = (
			Input.MOUSE_MODE_CAPTURED if screen in ["play", "ac", "plunge"] else Input.MOUSE_MODE_VISIBLE
		)
	hud.refresh()


func notify(s: String):
	hint = s
	hint_time = 3.2


func _notification(what):
	if what != NOTIFICATION_APPLICATION_FOCUS_OUT or testing:
		return
	if screen == "pickup":
		pickup.restore_view(self)
		pickup = null
		show_screen("pause")
	elif screen == "cover" and state.guarding():
		# Leaving the application during the signal should never burn a favor.
		restore_cover_view()
		show_screen("pause")
	elif screen in ["play", "ac", "plunge"]:
		show_screen("pause")


func _input(event):
	if testing:
		return
	handle_input(event)


func handle_input(event):
	if screen == "pickup":
		if event is InputEventKey and not event.echo:
			if event.keycode == KEY_ESCAPE and event.pressed:
				pickup.outcome = "abort"
			elif event.keycode == KEY_E:
				pickup.press(event.pressed)
		elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			pickup.press(event.pressed)
		return
	if screen == "phone" and hud.phone.scroll(event, state):
		hud.queue_redraw()
		return
	if screen in ["story", "cover"]:
		var pressed: bool = event is InputEventKey and event.pressed and not event.echo
		if screen == "cover":
			if pressed and event.keycode == KEY_ESCAPE:
				finish_cover(not state.guarding())
			elif state.guarding():
				if cover_time < SIGNAL:
					if (
						(pressed and event.keycode == KEY_E)
						or (event is InputEventMouseButton and event.pressed)
					):
						notify(Lang.t("等提示亮起，松手再按。"))
					return
				if event is InputEventKey and event.keycode == KEY_E and not event.echo:
					holding = event.pressed
				elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
					holding = event.pressed
				if not holding:
					progress = 0.0
		elif pressed and event.keycode == KEY_ESCAPE:
			next_line(true)
		elif (
			(pressed and event.keycode in [KEY_ENTER, KEY_SPACE, KEY_E, KEY_1])
			or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT)
		):
			next_line()
		return
	if event is InputEventMouseMotion and screen == "play":
		aim_at_art = false
		player.rotation.y -= event.screen_relative.x * 0.0024
		pitch = clampf(pitch - event.screen_relative.y * 0.0024, -1.36, 1.26)
		camera.rotation.x = pitch
	if screen == "guide" and event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			hud.floor_map.step(1)
		if event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			hud.floor_map.step(-1)
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if screen == "ac":
			reach(event.pressed)
		elif event.pressed:
			if screen == "play":
				interact()
			elif screen == "plunge":
				hit()
			else:
				hud.click(event.position)
	if event is InputEventKey and not event.echo:
		if not event.pressed:
			if screen == "ac" and event.keycode == KEY_E:
				reach(false)
			return
		var k = event.keycode
		if screen == "guide":
			match k:
				KEY_LEFT, KEY_Q:
					hud.floor_map.step(-1)
				KEY_RIGHT, KEY_E:
					hud.floor_map.step(1)
				KEY_H:
					hud.floor_map.labels = not hud.floor_map.labels
		if screen == "pack":
			match k:
				KEY_ESCAPE:
					show_screen("meal")
				KEY_LEFT, KEY_A:
					move_box(-1, 0)
				KEY_RIGHT, KEY_D:
					move_box(1, 0)
				KEY_UP, KEY_W:
					move_box(0, -1)
				KEY_DOWN, KEY_S:
					move_box(0, 1)
				KEY_R:
					rotate_box()
				KEY_SPACE, KEY_ENTER:
					store_box()
			return
		if k == KEY_ESCAPE:
			match screen:
				"play":
					show_screen("pause")
				"ac":
					if holding:
						pretend()
					else:
						show_screen("play")
				"confirm":
					show_screen("title")
				"playagain":
					show_screen("pause")
				"rooms":
					show_screen(room_return)
				"settings":
					show_screen(settings_return)
				"rally":
					show_screen("ac")
				"badges":
					show_screen("pause" if state.ending.is_empty() else "ending")
				"coord":
					show_screen("phone")
				"report":
					show_screen("pause" if state.ending.is_empty() else "ending")
				"title", "choice", "ending":
					pass
				_:
					show_screen("play")
		elif screen == "play":
			match k:
				KEY_E:
					interact()
				KEY_B:
					show_screen("shop")
				KEY_P:
					show_screen("phone")
				KEY_TAB, KEY_M:
					show_screen("guide")
		elif screen == "ac":
			if k == KEY_P:
				show_screen("phone")
				return
			if k == KEY_E:
				reach(true)
			if k == KEY_R and can_rally():
				show_screen("rally")
			if k == KEY_Q and state.aunt_present():
				if state.guarding() and "booked" not in state.used:
					show_screen("coord")
				elif not state.available("assist"):
					notify(Lang.t("掩护需要 1 人情。帮忙挪车就能赚到。"))
				elif not house.routine.route.is_empty():
					notify(Lang.t("等她站定，室友才能过去搭话。"))
				else:
					start_cover()
		elif screen == "rally" and k == KEY_P and state.available("lookout"):
			select("lookout")
		elif screen == "plunge":
			if k in [KEY_SPACE, KEY_E]:
				hit()
		elif k in [KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7, KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
			hud.choose(k - KEY_1 if k >= KEY_1 and k <= KEY_7 else 0)
		elif screen in ["coord", "phone"] and k == KEY_P:
			show_screen("play")
		elif screen == "guide" and k in [KEY_TAB, KEY_M]:
			show_screen("play")
		elif screen == "shop" and k == KEY_B:
			show_screen("play")


func find_target() -> String:
	var origin := camera.global_position
	var dir := -camera.global_basis.z
	var best := 0.89
	var result := ""
	if state.reaction >= 2:
		house.targets.tenant = house.roommate.position + Vector3.UP * 1.36
	else:
		house.targets.erase("tenant")
	# A person can be addressed in the shared rooms without knocking.
	var neighbor := house.people.common_tenant(state)
	if neighbor >= 0:
		house.targets.neighbor = house.people.residents[neighbor].position + Vector3.UP * 1.31
	else:
		house.targets.erase("neighbor")
	for key in house.targets:
		var p: Vector3 = house.targets[key]
		var distance := origin.distance_to(p)
		if distance < 0.01:
			continue
		if distance > 2.32:
			continue
		var alignment := dir.dot((p - origin).normalized())
		if alignment <= best:
			continue
		var ray := PhysicsRayQueryParameters3D.create(origin, p, 1, [player.get_rid()])
		var hit_info := get_world_3d().direct_space_state.intersect_ray(ray)
		if hit_info:
			if (
				not key.begins_with("door")
				or hit_info.collider.get_parent() != house.people.doors[key.right(1).to_int()]
			):
				continue
		result = key
		best = alignment
	return result


func _physics_process(dt):
	if screen != "play":
		return
	var move := Vector3(Input.get_axis("ui_left", "ui_right"), 0, Input.get_axis("ui_up", "ui_down"))
	move.x += int(Input.is_physical_key_pressed(KEY_D)) - int(Input.is_physical_key_pressed(KEY_A))
	move.z += int(Input.is_physical_key_pressed(KEY_S)) - int(Input.is_physical_key_pressed(KEY_W))
	if aim_at_art:
		var dir := Vector3(-1.34, 1.69, 0.2) - camera.global_position
		player.rotation.y = lerp_angle(player.rotation.y, atan2(-dir.x, -dir.z), minf(1, 10 * dt))
		pitch = lerpf(pitch, asin(dir.normalized().y), minf(1, 10 * dt))
		camera.rotation.x = pitch
	player.velocity = player.basis * move.normalized() * state.speed()
	player.velocity.y = -2.5
	player.move_and_slide()
	if move.length() > 0:
		aim_at_art = false
		var old := int(walk / PI)
		walk += dt * state.speed() * 2.65
		if int(walk / PI) > old:
			sound.play("step")
	camera.position.y = lerpf(
		camera.position.y, 1.54 + sin(walk) * 0.024 * minf(1, move.length()), minf(1, dt * 15)
	)
	focus = find_target()


func begin_story(welcome: bool):
	dialogue = WELCOME if welcome else state.first_night()
	line = 0
	return_view = camera.global_transform
	if welcome:
		house.routine.set_activity(house, "welcome", true)
		house.animate(time, false, false, 0, 1.0)
		camera.global_transform = Transform3D(Basis.IDENTITY, Vector3(0, 1.59, 9.18)).looking_at(
			Vector3(0, 1.18, 6.89)
		)
		sound.play("keyring")
	else:
		var window: Vector3 = house.targets["window%d" % state.room]
		var eye := Vector3(window.x + 0.55, Lease.LEVELS[state.room] * House.H + 1.51, 6.63)
		camera.global_transform = Transform3D(Basis.IDENTITY, eye).looking_at(window)
		house.evening(22)
		sound.play("knock")
	show_screen("story")


func next_line(skip := false):
	line += 1
	if not skip and line < dialogue.size():
		sound.play("keyring" if line == 2 else "ok")
		return
	camera.global_transform = return_view
	if house.routine.activity == "welcome":
		house.routine.set_activity(house, state.activity(), true)
		show_screen("play")
		message_time = 4 if state.room == 4 else 0
	else:
		finish_sleep()


func request_sleep():
	if state.reaction in [1, 2]:
		state.tick((Lease.WALK_TIME - state.elapsed) * Lease.CLOCK_RATE)
		state.advance(Lease.WALK_TIME)
		if state.minute < Lease.MIDNIGHT:
			commit()
			sound.play("look")
			return
	if state.day == 1:
		begin_story(false)
	else:
		finish_sleep()


func finish_sleep():
	var previous := Vector2i(state.hp, state.calm)
	slept_at_midnight = state.minute >= Lease.MIDNIGHT
	state.sleep_night()
	recap_change = Vector2i(state.hp, state.calm) - previous
	recap_time = 4.2 if not state.decision and state.ending.is_empty() else 0.0
	start_evening()
	commit()
	if screen == "play":
		sound.play("start")


func can_rally() -> bool:
	return state.crew.available(state) and house.routine.route.is_empty() and not holding


func start_play(volunteer: bool):
	if screen != "rally" or not can_rally():
		return
	pickup = ScreenPlay.new(self, volunteer)
	show_screen("pickup")
	pickup.stage(self, 0, false, false)
	sound.play("knock")


func advance_play(dt: float):
	pickup.tick(self, dt)
	if pickup.outcome.is_empty():
		return
	var earned := state.crew.badges.size()
	pickup.restore_view(self)
	state.crew.settle(state, pickup)
	var result := pickup.outcome
	pickup = null
	reset_glance()
	commit()
	sound.play("switch" if result == "on" else "dark" if result == "caught" else "shut")
	if screen == "play":
		var summary := Lang.t("本次出力 %d/5   ·   暂停查看配合记录") % state.crew.last.size()
		var awards := new_badges(earned)
		notify(summary if awards.is_empty() else awards)


func new_badges(before: int) -> String:
	var names := PackedStringArray()
	for id in state.crew.badges.slice(before):
		names.append(Lang.t(Lease.Crew.BADGES[id]))
	return "    /    ".join(names)


func yoga_blind() -> bool:
	return (
		state.activity() == "yoga"
		and house.routine.route.is_empty()
		and not alert
		and not watching
		and house.routine.stretch > 0.82
	)


func start_cover():
	cover_time = 0
	return_view = camera.global_transform
	show_screen("cover")
	sound.play("knock")
	animate_cover(0.0)


func animate_cover(dt: float):
	var before := cover_time
	cover_time += dt
	var kitchen := state.activity() == "kitchen"
	house.routine.attention = house.people.cover(state, cover_time, kitchen)
	var eye := Vector3(-1.98, 1.61, 4.68) if kitchen else Vector3(-0.08, 1.66, 3.64)
	var subject := house.aunt.position.lerp(house.routine.attention, 0.4) + Vector3.UP * 0.65
	if state.guarding():
		eye = Vector3(0.06, 1.53, 1.36)
		subject = Vector3(0.35, 1.22, 3.46)
	var shot := Transform3D(Basis.IDENTITY, eye).looking_at(subject)
	var guarding := state.guarding()
	var end := SIGNAL if guarding else 2.65
	camera.global_transform = shot.interpolate_with(return_view, smoothstep(end - 0.62, end, cover_time))
	house.animate(time, false, false, state.tension(), dt)
	if not guarding:
		if cover_time >= end:
			finish_cover()
		return
	if before < SIGNAL and cover_time >= SIGNAL:
		hint_time = 0
		sound.play("signal")
	if holding:
		progress += maxf(0, minf(cover_time, SIGNAL + WINDOW) - maxf(before, SIGNAL))
	if progress >= HOLD:
		finish_cover()
	elif cover_time >= SIGNAL + WINDOW:
		finish_cover(false)


func restore_cover_view():
	camera.global_transform = return_view
	house.routine.attention = Vector3.ZERO
	house.people.visitor = -1
	house.people.arrange(state, time)


func finish_cover(success := true):
	restore_cover_view()
	execute("assist" if success else "miss_cover")


func reset_glance():
	glance = 0
	watching = false
	alert = false


func sync_house():
	if house.routine.activity != state.activity():
		reset_glance()
	house.sync(state)


func advance_clock(dt: float):
	var old_hour := state.hour()
	var was_on := state.ac
	var old_message := state.message
	var before := floori(state.minute / 15)
	state.tick(dt * Lease.CLOCK_RATE)
	house.clocks.update(state.minute)
	if state.hour() != old_hour or state.message != old_message:
		sync_house()
		if state.message != old_message:
			message_time = 6.0
			sound.play("switch" if was_on != state.ac else "drip")
	if screen == "ac" and state.ac:
		show_screen("play")
	if screen == "plunge" and not state.available("plunge"):
		show_screen("play")
		notify(Lang.t("今晚来不及疏通了，还能付值日费。"))
	if state.minute >= Lease.MIDNIGHT:
		request_sleep()
	elif before != floori(state.minute / 15) or old_message != state.message:
		save_game()


func _process(dt):
	hint_time -= dt
	var live := screen in ["play", "ac", "plunge"]
	sound.soundtrack(
		dt, state.tension(), live or screen in ["title", "story", "cover", "pickup"], screen == "ac"
	)
	var routine := house.routine
	sound.listen(
		dt, house.aunt, "walk" if not routine.route.is_empty() else routine.activity, alert, watching, live
	)
	if state.chat.unread > announced and screen == "play":
		sound.play("notify")
		announced = state.chat.unread
	if live or house.people.answering >= 0 or screen == "cover" or screen in CHAT:
		house.people.tick_doors(dt, player.position, state)
		if house.people.answering >= 0 or screen in CHAT:
			time += dt
		house.people.arrange(state, time)
	if screen == "pickup":
		advance_play(dt)
	elif screen == "cover":
		time += dt
		animate_cover(dt)
	elif screen == "story" and routine.activity == "welcome":
		time += dt
		house.animate(time, false, false, 0, dt)
	sound.hum(state.ac and screen not in ["title", "rooms", "confirm"], player.position.y, screen == "play")
	if screen in ["title", "confirm"]:
		time += dt
		house.animate(time, true, false, 0, dt)
	elif live:
		time += dt
		recap_time = maxf(0, recap_time - dt)
		elapsed_hint_time = maxf(0, elapsed_hint_time - dt)
		var day := state.day
		advance_clock(dt)
		if day != state.day or screen not in ["play", "ac", "plunge"]:
			hud.queue_redraw()
			return
		message_time -= dt
		if state.reaction:
			move_tenant()
			if state.advance(dt, can_see_switch()):
				sync_house()
				message_time = 6.0
				save_game()
				sound.play("switch" if state.reaction == 3 else "look")
		house.ambience(state, time, dt)
		if house.drip.visible and current_room() == 4 and fmod(time * 2.4, 1.89) < dt * 2.4:
			sound.play("drip")
		advance_glance(dt)
		var opening := house.front_hinge.rotation.y > 0.0
		house.animate(time, watching, alert, state.tension(), dt)
		if opening != (house.front_hinge.rotation.y > 0.0) and floor_id() == 0 and player.position.z > 0.0:
			sound.play("shut" if opening else "keyring")
		if screen == "plunge":
			angle += dt * 3.2
		if screen == "ac" and holding:
			yoga_hold = yoga_hold and yoga_blind()
			progress += dt
			if watching:
				execute("caught")
			elif progress >= HOLD:
				execute("ac")
	hud.queue_redraw()


func advance_glance(dt: float):
	if state.guarding():
		watching = true
		alert = false
		return
	if not state.aunt_present() or not house.routine.route.is_empty():
		return
	glance += dt
	if glance > glance_period + 1.8:
		glance = 0
		glance_period = randf_range(6.3, 9.2) - state.tension() * 1.5 - 0.36 * state.meter.level
		alert = false
		watching = false
	if not watching and glance >= glance_period:
		watching = true
		alert = false
	elif not watching and not alert and glance >= glance_period - state.warning():
		alert = true
		if state.has_lookout() and screen == "ac":
			sound.play("signal")


func interact():
	if focus == "":
		notify(Lang.t("靠近并对准物件  ·  Tab 查看房间指引"))
		return
	aim_at_art = false
	hint_time = 0
	if focus in Lease.Stories.ITEMS:
		if state.stories.present(state, focus):
			keepsake = focus
			if focus == "badge":
				show_screen("badge")
			else:
				execute(focus, "find")
		return
	if focus == "portrait":
		show_screen("album")
		return
	if focus.begins_with("door"):
		var i := focus.right(1).to_int()
		if state.can_enter(i) or current_room() == i:
			if house.people.toggle(i, player.position):
				sound.play("open" if house.people.is_open(i) else "shut")
			else:
				notify(Lang.t("退开半步，给门留点地方。"))
		else:
			sound.play("knock")
			if not house.people.at_home(i, state):
				notify(Lang.t("敲了两下，里面没人应声。"))
				return
			house.people.knock(i)
			return_view = camera.global_transform
			var door: Vector3 = house.people.origins[i]
			var eye := Vector3(door.x * 0.24, door.y + 1.59, door.z - 0.46)
			camera.global_transform = Transform3D(Basis.IDENTITY, eye).looking_at(
				Vector3(door.x, door.y + 1.26, eye.z)
			)
			if i == 4 and state.incident:
				state.investigate()
				save_game()
			show_screen("knock")
		return
	if focus == "mat" and state.guest_nights > 0:
		show_screen("bed")
		return
	if focus.begins_with("bed") or focus.begins_with("window"):
		var index := focus.right(1).to_int()
		if index != state.room:
			if state.guest_nights and index == state.fan_host():
				notify(Lang.t("床和窗都留给房主吧。你的凉席铺在地上。"))
			elif index == 4 and state.incident:
				state.investigate()
				save_game()
				show_screen("tenant")
			else:
				notify(Lang.t("这是室友的房间。你住在 %s。") % Lang.t(Lease.ROOMS[state.room]))
		else:
			show_screen("bed" if focus.begins_with("bed") else "window")
		return
	match focus:
		"ac":
			if state.ac:
				show_screen("cooling")
			elif not state.can_touch_switch():
				if state.discovered:
					notify(Lang.t("B01 刚关了空调。按 P 跟他商量换个地方睡。"))
				else:
					notify(Lang.t("有人把开关拨回去了。去地下室听听动静吧。"))
			else:
				show_screen("ac")
		"neighbor":
			show_screen("neighbor")
		"tenant", "unit":
			if focus == "tenant" and state.reaction >= 2:
				state.talk_to_runner()
				save_game()
			elif state.incident and not state.discovered:
				state.investigate()
				save_game()
			show_screen("tenant" if state.discovered and state.room != 4 else "unit")
		"carpet":
			show_screen("carpet")
		"drive":
			if state.parking:
				show_screen("drive")
			else:
				notify(Lang.t("车道畅通，今天没人找你挪车。"))
		"wc", "wc2":
			if state.chores:
				show_screen("wc")
			else:
				notify(Lang.t("今天不用你值日。快走，别给自己找活。"))
		_:
			show_screen(focus)


func reach(pressed: bool):
	if pressed:
		if holding:
			return
		holding = true
		yoga_hold = yoga_blind()
		if watching or state.guarding():
			execute("caught")
		elif (
			state.aunt_present()
			and not alert
			and (
				randf()
				< (
					0.22
					+ 0.3 * state.tension()
					+ 0.055 * state.meter.level
					+ 0.08 * state.crew.suspicion[state.room]
				)
			)
		):
			# A click may interrupt a stretch, but always leave a warning window.
			glance_period = minf(glance_period, glance + state.warning() + 0.19)
	elif holding:
		pretend()


func pretend():
	aim_at_art = true
	show_screen("play")
	notify(Lang.t("「这画里的湖，是密歇根湖吧？」"))


func hit():
	execute("perfect" if absf(sin(angle)) <= state.tolerance() else "plunge")


func execute(id: String, after := "play"):
	var earned := state.crew.badges.size()
	var old_time := state.clock_text()
	var before_ac := state.ac
	var wet := state.carpet == Lease.Carpet.DAMP
	if state.act(id, speaker):
		recap_time = 0.0
		elapsed_hint_time = 0.0
		if state.duration(id) > 0:
			# Time has passed off camera. Start at the new station, without
			# replaying an hour-old trip across the room.
			house.routine.set_activity(house, state.activity(), true)
			reset_glance()
			elapsed_hint = old_time + "  →  " + state.clock_text()
			if before_ac != state.ac:
				elapsed_hint += "   ·   " + Lang.t("冷气开了" if state.ac else "冷气停了")
				sound.play("switch")
			if wet and state.carpet == Lease.Carpet.DRY:
				elapsed_hint += "   ·   " + Lang.t("地毯干了")
			elapsed_hint_time = 3.2
		if id == "assist":
			reset_glance()
		elif id == "ac" and screen == "ac" and holding and progress >= HOLD and yoga_hold:
			state.crew.unlock("yoga")
		commit(after)
		if screen == "ending":
			return
		if state.crew.badges.size() > earned:
			notify(new_badges(earned))
		if id in ["ac", "assist", "off"] or (id == "quiet" and before_ac):
			sound.play("switch")
		elif id == "drain":
			sound.play("mop")
		elif id in ["tape", "portrait", "order"]:
			sound.play(id)
		elif id in Lease.Stories.TALK:
			sound.play("bond" if "bond" in state.used else "talk")
		else:
			sound.play("dark" if id in ["caught", "plunge"] else "ok")
	else:
		notify(Lang.t("剩余时间、余额或人情不够。"))


func change_language(english: bool):
	Lang.english = english
	get_window().title = Lang.t("北郊 86°F")
	house.refresh_signs()
	show_screen("settings")
	if Lang.save_settings(settings_path) != OK:
		notify(Lang.t("偏好设置保存失败，下次启动需重新选择。"))


func select(id: String):
	match id:
		"take_switch", "take_call":
			start_play(id == "take_switch")
		"copy_report":
			if not testing:
				DisplayServer.clipboard_set("\n".join(hud.report_lines()))
			notify(Lang.t("试玩记录已复制。可以粘贴给朋友。"))
		"settings":
			settings_return = screen
			show_screen("settings")
		"zh", "en":
			change_language(id == "en")
		"resume":
			start_game(true)
		"new":
			room_return = "pause" if screen in ["playagain", "ending"] else "title"
			if screen == "ending":
				room_return = "ending"
			show_screen("rooms")
		"random":
			start_game(false, randi_range(0, 4))
			begin_story(true)
		"room0", "room1", "room2", "room3", "room4":
			start_game(false, id.right(1).to_int())
			begin_story(true)
		"quit":
			get_tree().quit()
		"sleep":
			request_sleep()
		"stay", "leave":
			state.choose(id == "stay")
			start_evening()
			commit()
		"minigame":
			angle = -PI / 2
			show_screen("plunge")
		"pack":
			box_pos = Vector2i(3, 0)
			pack_shape = (
				[Vector2i.ZERO, Vector2i(1, 0)]
				if state.boxes
				else [Vector2i.ZERO, Vector2i(1, 0), Vector2i(0, 1)]
			)
			show_screen("pack")
		"map":
			show_screen("guide")
		"answer_a", "answer_b":
			execute(id, "reply")
		"lookout", "book_cover", "cover_shift":
			execute(id, "rally" if screen == "rally" else "phone")
			sound.play("notify")
		"give_back", "steal", "order", "join_event":
			execute(id)
		"portrait":
			execute(id, "album")
		"read_receipt", "read_photo", "read_badge", "read_tape":
			keepsake = id.trim_prefix("read_")
			if keepsake == "tape":
				sound.play("tape")
			show_screen("find")
		"visit_one", "visit_two", "ask", "call", "join", "decline", "drain", "trade":
			execute(id)
		"rest", "pay", "fan", "robot", "move", "meal", "extra", "clean", "plugs", "boxes", "clip", "tag", "window", "blind", "off", "agree", "quiet", "wash", "swap", "borrow":
			execute(id)
		_:
			show_screen(id)


func floor_id() -> int:
	return clampi(roundi(player.position.y / House.H), -1, 1)


func current_room() -> int:
	var p := player.position
	if p.z <= 5.5 or absf(p.x) <= 1.7:
		return -1
	if floor_id() < 0:
		return 4 if p.x < 0 else -1
	return floor_id() * 2 + int(p.x > 0)


func location() -> String:
	var p := player.position
	var level := floor_id()
	if p.x < -5.55 and p.z > -2 and p.z < 3.6:
		return Lang.t("楼梯间")
	var i := current_room()
	if i >= 0:
		return Lang.t(Lease.ROOMS[i])
	if level == -1:
		return Lang.t("B1  ·  地下室")
	var prefix: String = "1F  ·  " if level == 0 else "2F  ·  "
	if p.z > 5.5:
		return prefix + Lang.t("前厅")
	if p.z > 1.92:
		return prefix + (Lang.t("卫生间") if p.x > 1.75 and p.x < 5.03 else Lang.t("走廊"))
	if level == 1:
		return prefix + Lang.t("阅览区")
	return prefix + (Lang.t("开放厨房") if p.x < 0 else Lang.t("客厅"))


func local_temp() -> int:
	return state.bedroom_temp(false) if current_room() == state.room else state.temperature(floor_id())


func focus_label() -> String:
	if focus == "ac" and state.guarding() and not state.ac:
		return Lang.t("掩护已就位") if "booked" in state.used else Lang.t("温控器  ·  阿姨正盯着")
	if focus in Lease.Stories.ITEMS:
		return Lang.t(Lease.Stories.TITLES[focus])
	if focus == "portrait":
		return Lang.t("我们的合影")
	if focus == "neighbor":
		return Lang.t(Lease.NEIGHBORS[house.people.common_tenant(state)]) + "  ·  " + Lang.t("聊一会儿")
	if focus == "mat":
		return Lang.t("我的凉席")
	if focus.begins_with("door"):
		var i := focus.right(1).to_int()
		var label := Lang.t("敲门问问")
		if state.can_enter(i) or current_room() == i:
			label = Lang.t("关门") if house.people.is_open(i) else Lang.t("开门")
		return "%s  ·  %s" % [Lease.ROOMS[i].left(3), label]
	if focus == "carpet":
		return Lang.t("积水的地毯") if state.carpet == Lease.Carpet.FLOODED else Lang.t("潮湿的地毯")
	if focus.begins_with("bed"):
		var i := focus.right(1).to_int()
		return (
			Lang.t("我的床")
			if i == state.room
			else (Lang.t("敲门问问") if i == 4 and state.incident else Lang.t(Lease.ROOMS[i]))
		)
	if focus.begins_with("window"):
		return Lang.t("窗边") if focus.right(1).to_int() == state.room else Lang.t("室友的窗")
	return Lang.t(NAMES.get(focus, "互动"))


func move_tenant():
	if state.reaction < 2:
		return
	var reverse := state.reaction == 3
	var progress_ratio := state.elapsed / Lease.WALK_TIME
	house.position_tenant(1.0 - progress_ratio if reverse else progress_ratio, reverse)
	var step := int(state.elapsed * 2.45)
	if step != runner_step and player.position.distance_to(house.roommate.position) < 6.0:
		sound.play("step")
	runner_step = step


func can_see_switch() -> bool:
	if state.reaction != 2 or state.elapsed < Lease.WALK_TIME - 0.4:
		return false
	var p: Vector3 = house.roommate.position + Vector3.UP * 1.42
	if not camera.is_position_in_frustum(p) or camera.global_position.distance_to(p) > 5.4:
		return false
	var ray := PhysicsRayQueryParameters3D.create(camera.global_position, p, 1, [player.get_rid()])
	return get_world_3d().direct_space_state.intersect_ray(ray).is_empty()


func move_box(dx: int, dy: int):
	var next := box_pos + Vector2i(dx, dy)
	for cell in pack_shape:
		if not Rect2i(0, 0, 5, 2).has_point(next + cell):
			return
	box_pos = next


func rotate_box():
	var rotated: Array = []
	var shift := Vector2i.ZERO
	for p in pack_shape:
		var v := Vector2i(-p.y, p.x)
		shift = shift.min(v)
		rotated.append(v)
	for i in rotated.size():
		rotated[i] -= shift
		if not Rect2i(0, 0, 5, 2).has_point(box_pos + rotated[i]):
			notify(Lang.t("先往里挪一格，再转。"))
			return
	pack_shape = rotated


func box_result() -> String:
	var risk := false
	for cell in pack_shape:
		var p: Vector2i = box_pos + cell
		if p in [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 0)]:
			return "blocked"
		if p.x >= 3:
			risk = true
	return "extra" if risk else "packed"


func store_box():
	if box_result() == "blocked":
		notify(Lang.t("牛奶和酸奶还占着这几个格子。"))
	else:
		execute(box_result())
