extends Node3D

const Lang = preload("res://scripts/i18n/language.gd")
const Lease = preload("res://scripts/lease.gd")
const House = preload("res://scripts/world/house.gd")
const HUD = preload("res://scripts/ui/hud.gd")
const Sound = preload("res://scripts/sound.gd")
const SAVE_PATH := "user://lease_v1.save"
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
const HOLD := 2.1
var state := Lease.new()
var house := House.new()
var hud := HUD.new()
var save_path := SAVE_PATH
var sound := Sound.new()
var player := CharacterBody3D.new()
var camera := Camera3D.new()
var screen := "title"
var focus := ""
var time := 0.0
var glance := 0.0
var alert := false
var watching := false
var holding := false
var progress := 0.0
var angle := 0.0
var message_time := 0.0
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
	glance_period = randf_range(7.1, 9.6) - state.tension() * 1.5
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
	reset_position()
	time = 0
	hint_time = 0
	commit()
	sound.play("start")


func commit():
	hint_time = 0
	house.sync(state)
	house.roommate.visible = state.reaction >= 2
	if house.roommate.visible:
		move_tenant()
	save_game()
	message_time = 6.0
	if state.ending != "":
		show_screen("ending")
		sound.play("dark" if state.hp * state.calm == 0 else "start")
	elif state.decision:
		show_screen("choice")
	else:
		show_screen("play")


func show_screen(name_: String):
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
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and screen in ["play", "ac", "plunge"] and not testing:
		show_screen("pause")


func _input(event):
	if testing:
		return
	handle_input(event)


func handle_input(event):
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
					pretend()
				"confirm":
					show_screen("title")
				"playagain":
					show_screen("pause")
				"rooms":
					show_screen(room_return)
				"settings":
					show_screen(settings_return)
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
			if k == KEY_E:
				reach(true)
			if k == KEY_Q:
				execute("assist")
		elif screen == "plunge":
			if k in [KEY_SPACE, KEY_E]:
				hit()
		elif k in [KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7, KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
			hud.choose(k - KEY_1 if k >= KEY_1 and k <= KEY_7 else 0)
		elif screen == "phone" and k == KEY_P:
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
	if house.roommate.visible:
		house.targets.tenant = house.roommate.position + Vector3.UP * 1.36
	else:
		house.targets.erase("tenant")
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


func _process(dt):
	hint_time -= dt
	sound.hum(state.ac and screen not in ["title", "rooms", "confirm"], player.position.y, screen == "play")
	if screen in ["title", "confirm"]:
		time += dt
		house.animate(time, true, false, 0, dt)
	elif screen in ["play", "ac", "plunge"]:
		time += dt
		message_time -= dt
		if screen == "play" and state.reaction:
			move_tenant()
			if state.advance(dt, can_see_switch()):
				commit()
				sound.play("look")
			if not state.reaction:
				house.roommate.visible = false
		house.ambience(state, time, dt)
		if house.drip.visible and current_room() == 4 and fmod(time * 2.4, 1.89) < dt * 2.4:
			sound.play("drip")
		if screen != "plunge":
			advance_glance(dt)
		house.animate(time, watching, alert, state.tension(), dt)
		if screen == "plunge":
			angle += dt * 3.2
		if screen == "ac" and holding:
			progress += dt
			if watching:
				execute("caught")
			elif progress >= HOLD:
				execute("ac")
	hud.queue_redraw()


func advance_glance(dt: float):
	if not state.yoga:
		return
	glance += dt
	if glance > glance_period + 1.8:
		glance = 0
		glance_period = randf_range(6.3, 9.2) - state.tension() * 1.5
		alert = false
		watching = false
	var close := player.position.distance_to(house.aunt.position) < 4.6
	if not watching and glance >= glance_period:
		watching = true
		alert = false
		if close:
			sound.play("dark" if state.tension() > 0.48 else "look")
	elif not watching and not alert and glance >= glance_period - state.warning():
		alert = true
		if close:
			sound.play("rustle")


func interact():
	if focus == "":
		notify(Lang.t("靠近并对准物件  ·  Tab 查看房间指引"))
		return
	aim_at_art = false
	hint_time = 0
	if focus.begins_with("bed") or focus.begins_with("window"):
		var index := focus.right(1).to_int()
		if index != state.room:
			if index == 4 and state.incident:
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
			elif state.available("restart"):
				execute("restart")
			elif "ac" in state.used:
				notify(Lang.t("开关跳回了 OFF。先弄清楚怎么回事吧。"))
			elif state.actions <= 0:
				notify(Lang.t("今天没时段了，去卧室睡吧。"))
			else:
				show_screen("ac")
		"tenant", "unit":
			if state.incident and not state.discovered:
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
		if watching:
			execute("caught")
		elif state.yoga and not alert and randf() < 0.22 + 0.3 * state.tension():
			# A click may interrupt a stretch, but always leave a warning window.
			glance_period = minf(glance_period, glance + state.warning() + 0.19)
	elif holding:
		pretend()


func pretend():
	aim_at_art = true
	show_screen("play")
	notify(Lang.t("「这画里的湖，是密歇根湖吧？」  ·  没花时段"))


func hit():
	execute("perfect" if absf(sin(angle)) <= state.tolerance() else "plunge")


func execute(id: String):
	if state.act(id):
		if id == "assist":
			glance = 0
			alert = false
			watching = false
		commit()
		if id == "drain":
			sound.play("mop")
		else:
			sound.play("dark" if id in ["caught", "plunge"] else "ok")
	else:
		notify(Lang.t("时段、余额或人情不够。"))


func change_language(english: bool):
	Lang.english = english
	get_window().title = Lang.t("北郊 86°F")
	house.refresh_signs()
	show_screen("settings")
	if Lang.save_settings(settings_path) != OK:
		notify(Lang.t("偏好设置保存失败，下次启动需重新选择。"))


func select(id: String):
	match id:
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
		"room0", "room1", "room2", "room3", "room4":
			start_game(false, id.right(1).to_int())
		"quit":
			get_tree().quit()
		"sleep":
			var previous_day := state.day
			state.sleep_night()
			if state.day != previous_day:
				reset_position()
			commit()
			if screen == "play":
				sound.play("start" if state.day != previous_day else "look")
		"stay", "leave":
			state.choose(id == "stay")
			reset_position()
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
		"ask", "call", "join", "decline", "drain", "trade":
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
