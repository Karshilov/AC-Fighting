extends SceneTree

const Lang = preload("res://scripts/i18n/language.gd")
const Lease = preload("res://scripts/lease.gd")
var game
var capture := false
var english := false
var han := RegEx.create_from_string("[一-鿿]")
var failures := 0


func _initialize():
	call_deferred("run")


func check(condition: bool, msg: String):
	if not condition:
		push_error(msg)
		failures += 1


func shot(id: String):
	await process_frame
	await process_frame
	if Lang.english and game.screen not in ["settings", "pause"]:
		var menu := str([game.hud.heading, game.hud.lines, game.hud.options, game.hud.stats])
		check(han.search(menu) == null, "untranslated menu: " + id + " " + menu)
		check(han.search(Lang.message(game.state.message)) == null, "untranslated message: " + id)
		if game.screen == "phone":
			for row in game.state.chat.posts:
				check(han.search(Lang.message(row[2])) == null, "untranslated chat: " + row[2])
	if game.screen not in ["title", "guide", "play", "pack", "plunge", "ac"]:
		for line in game.hud.lines:
			check(
				game.hud.font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x <= 616,
				"text too wide: " + line
			)
		for button in game.hud.buttons:
			check(button[0].end.y <= game.hud.size.y, "menu too tall: " + id)
	if capture:
		await RenderingServer.frame_post_draw
		var img := root.get_texture().get_image()
		var prefix := "en_" if english else ""
		check(img.save_png("res://test-results/" + prefix + id + ".png") == OK, "save " + id)


func check_language():
	check(not Lang.english, "default to Chinese")
	var placeholders := RegEx.create_from_string("%[+0-9.]*[dsf%]")
	for source in Lang.EN:
		var translated_text: String = Lang.EN[source]
		var original := placeholders.search_all(source).map(func(m): return m.get_string())
		var translated_format := placeholders.search_all(translated_text).map(func(m): return m.get_string())
		check(original == translated_format, "format placeholders: " + source)
		check(not translated_text.is_empty(), "empty translation: " + source)
	key(KEY_2)
	await shot("settings_zh")
	check(game.screen == "settings", "open settings from title")
	key(KEY_2)
	await shot("settings_en")
	check(Lang.english and game.hud.heading == "Settings   /   Language", "live translation")
	Lang.load_settings("")
	Lang.load_settings(game.settings_path)
	check(Lang.english, "remember language across launches")
	var message := Lease.TRIP_MESSAGE % 3 + Lease.BUDGET_MESSAGE
	var entry := Lease.HISTORY_ENTRY % [18, message]
	var translated := Lang.history(entry)
	check(
		translated.begins_with("Day 18   Uncle") and translated.ends_with("+$12."), "saved chat with budget"
	)
	for template in Lang.formatted_messages:
		check(han.search(Lang.message(template)) == null, "dynamic chat: " + template)
	for node in game.house.find_children("*", "Label3D", true, false):
		check(han.search(node.text) == null, "untranslated sign: " + node.text)
	if not english:
		key(KEY_1)
		check(Lang.history(entry) == entry, "original chat restored")
	key(KEY_ESCAPE)
	check(game.screen == "title", "settings return to title")


func pose(p: Vector3, target: Vector3):
	game.player.position = p + Vector3.UP * 0.04
	game.camera.look_at(target)
	await physics_frame
	await physics_frame


func key(code: Key):
	var e := InputEventKey.new()
	e.pressed = true
	e.keycode = code
	game.handle_input(e)


func mouse(down: bool):
	var e := InputEventMouseButton.new()
	e.pressed = down
	e.button_index = MOUSE_BUTTON_LEFT
	game.handle_input(e)


# Exercise the real capsule against stairs, lintels and room furniture.
func walk_route(points: Array, expected_floor: int):
	var body: CharacterBody3D = game.player
	for dest: Vector2 in points:
		for step in 230:
			var d := dest - Vector2(body.position.x, body.position.z)
			if d.length() < 0.075:
				break
			var v := d.normalized() * 3
			body.velocity = Vector3(v.x, -2.5, v.y)
			body.move_and_slide()
			if step == 229:
				check(false, "blocked at %s walking to %s" % [body.position, dest])
				return
	check(absf(body.position.y - 3.4 * expected_floor) < 0.12, "landing " + str(body.position))


func run():
	if not OS.get_cmdline_user_args().has("--test"):
		quit(2)
		return
	capture = OS.get_cmdline_user_args().has("--capture")
	english = OS.get_cmdline_user_args().has("--english")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://test-results"))
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	check(game.hud.stickers.atlas.size() == game.hud.StickerLibrary.ART.size(), "all status icons loaded")
	game.save_path = "res://test-results/simulation.save"
	game.settings_path = "res://test-results/settings.cfg"
	await shot("initial")
	await check_language()
	await shot("title")
	key(KEY_1)
	await shot("keys")
	check(game.screen == "rooms", "select a room")
	key(KEY_2)
	await shot("welcome")
	check(game.screen == "story" and game.house.routine.activity == "welcome", "warm welcome")
	for i in 3:
		key(KEY_E)
	check(game.screen == "play", "title selection")
	await physics_frame
	await physics_frame
	for i in 5:
		game.start_game(false, i)
		await physics_frame
		await physics_frame
		check(game.current_room() == i, "spawn in bedroom " + str(i))
		await shot("room%d" % i)
		var bed: Vector3 = game.house.targets["bed%d" % i]
		var window: Vector3 = game.house.targets["window%d" % i]
		await pose(Vector3(bed.x, bed.y - 1.01, 6.98), bed)
		check(game.focus == "bed%d" % i, "bed target %d was %s" % [i, game.focus])
		await pose(Vector3(window.x, bed.y - 1.01, 8.55), window)
		check(game.focus == "window%d" % i, "window target %d was %s" % [i, game.focus])
		game.interact()
		check(game.screen == "window", "window menu")
		await shot("window%d" % i)
		key(KEY_ESCAPE)
	game.start_game(false, 0)
	await physics_frame
	walk_route(
		[
			Vector2(-4.85, 6.84),
			Vector2(0, 6.84),
			Vector2(0, 4.45),
			Vector2(-6.75, 4.45),
			Vector2(-6.75, -2.82)
		],
		1
	)
	walk_route([Vector2(-5, -2.61), Vector2(-5, 4.4), Vector2(0, 4.4), Vector2(0, 6.84)], 1)
	walk_route(
		[
			Vector2(0, 6.84),
			Vector2(0, 4.4),
			Vector2(-5, 4.4),
			Vector2(-5, -2.61),
			Vector2(-6.75, -2.61),
			Vector2(-6.75, 4.45)
		],
		0
	)
	walk_route(
		[
			Vector2(-1.92, 4.45),
			Vector2(-1.92, 1.48),
			Vector2(-2.4, -2.47),
			Vector2(-6.75, -2.47),
			Vector2(-6.75, 4.45)
		],
		-1
	)
	walk_route(
		[Vector2(0, 4.45), Vector2(0, 6.84), Vector2(0, 4.45), Vector2(-6.75, 4.45), Vector2(-6.75, -2.47)], 0
	)
	walk_route([Vector2(-2.4, -2.47), Vector2(-2.4, 1.36), Vector2(0, 1.36), Vector2(0, 6.84)], 0)
	game.reset_position()
	var frozen: float = game.state.minute
	key(KEY_TAB)
	await shot("map")
	var chart = game.hud.floor_map
	check(chart.level == 0, "map opens at player floor")
	key(KEY_H)
	await shot("map_clear")
	key(KEY_H)
	key(KEY_E)
	await shot("map_2f")
	check(chart.level == 1, "preview upper floor")
	key(KEY_H)
	await shot("map_2f_clear")
	check(not chart.labels, "map labels toggle")
	key(KEY_H)
	key(KEY_Q)
	key(KEY_Q)
	await shot("map_b1")
	check(chart.level == -1 and game.floor_id() == 0 and game.state.minute == frozen, "map pauses the clock")
	key(KEY_Q)
	check(chart.level == -1, "map stops at basement")
	var plan = game.house.plan
	check(plan.cache.size() == 3, "rendered a texture for every floor")
	for level in [-1, 0, 1]:
		check(plan.texture(level) != null, "map texture on floor " + str(level))
		var count := 0
		for prop in plan.props[level][1]:
			if prop[0] == "bed":
				count += 1
				var bed_node: Node3D = game.house.beds[prop[4]]
				check(
					prop[1].is_equal_approx(plan.project(bed_node.global_position)), "map bed matches 3D bed"
				)
		check(count == (1 if level == -1 else 2), "correct bed count on floor " + str(level))
	check(chart.tabs.size() == 3, "map floor tabs present")
	if chart.tabs.size() == 3:
		game.hud.click(chart.tabs[1].get_center())
		check(chart.level == 0, "click map floor")
	key(KEY_TAB)
	await pose(Vector3(-6.75, 0, 4.73), Vector3(-6.75, 3.65, -1.5))
	await shot("stairs")
	await pose(Vector3(0.42, 3.4, 2.1), Vector3(0, 4.33, -2.4))
	await shot("loft")
	await pose(Vector3(-0.46, -3.4, 2.0), Vector3(-0.16, -2.03, -2))
	await shot("laundry")
	await pose(Vector3(-0.34, 0, 2.34), Vector3(0.14, 1.47, 0.13))
	await shot("game")
	check(game.focus == "ac", "initial target " + game.focus)
	key(KEY_E)
	check(game.screen == "ac", "approach switch")
	await shot("ac")
	mouse(true)
	mouse(false)
	check(not game.state.ac and game.aim_at_art, "pretend")
	game.reset_position()
	game.show_screen("ac")
	game.watching = true
	game.reach(true)
	check(game.state.caught == 1 and not game.state.ac, "caught")
	game.show_screen("ac")
	key(KEY_Q)
	game._process(1.42)
	check(
		game.screen == "cover" and game.house.people.visitor >= 0 and game.state.favors == 1, "animated cover"
	)
	await shot("cover")
	game._process(1.35)
	game.state.reaction = 0
	game.save_game()
	check(game.state.ac and game.state.favors == 0 and game.house.people.visitor == -1, "assist")
	game.state.day = 5
	game.start_game(true)
	check(game.state.day == 1 and game.state.ac and game.state.favors == 0, "resume from disk")
	key(KEY_ESCAPE)
	check(game.screen == "pause", "pause")
	await shot("pause")
	var snapshot: Dictionary = game.state.snapshot()
	game.hud.click(game.hud.buttons[1][0].get_center())
	await shot("pause_settings")
	key(KEY_1 if english else KEY_2)
	await process_frame
	await process_frame
	check(Lang.english != english, "pause menu switches language")
	check(game.house.plaques[0].get_child(1).text == "101", "subtle door number")
	key(KEY_2 if english else KEY_1)
	key(KEY_ESCAPE)
	check(game.screen == "pause" and Lang.english == english, "return to pause in selected language")
	check(game.state.snapshot() == snapshot, "changing language preserves lease")
	key(KEY_ESCAPE)
	key(KEY_B)
	check(game.screen == "shop", "shop")
	await shot("shop")
	key(KEY_ESCAPE)
	game.show_screen("bed")
	await shot("overnight")
	key(KEY_ESCAPE)
	game.show_screen("drive")
	await shot("move_car")
	key(KEY_ESCAPE)
	var poses := {
		"wc": Vector3(2.55, 0, 2.99),
		"wc2": Vector3(2.55, 3.4, 2.99),
		"drive": Vector3(0, 0, 8.42),
		"meal": Vector3(-0.88, 0, -3.01),
		"clean": Vector3(1.5, 0, 0.41),
		"unit": Vector3(-2.8, -3.4, -2.54),
		"wash": Vector3(1.5, -3.4, -2.66)
	}
	for id in poses:
		await pose(poses[id], game.house.targets[id])
		check(game.focus == id, "target " + id + " was " + game.focus)
		await shot(id)
	await pose(Vector3(0.01, 0, -0.69), game.house.targets.ac)
	check(game.focus != "ac", "wall must block interaction")
	game.show_screen("wc")
	await shot("toilet")
	key(KEY_1)
	await shot("plunge")
	game.angle = 0
	var before: float = game.state.minute
	key(KEY_SPACE)
	check(not game.state.chores and game.state.minute == before + game.state.duration("perfect"), "plunge")
	game.select("sleep")
	check(game.screen == "story", "first night question")
	key(KEY_E)
	await shot("reply")
	key(KEY_E)
	check(game.state.day == 2 and game.state.minute == Lease.START, "sleep")
	game.state.aunt_home = false
	game.show_screen("ac")
	mouse(true)
	game._process(2.15)
	check(
		game.state.ac and is_equal_approx(game.state.minute, Lease.START + 2.15 * Lease.CLOCK_RATE),
		"hold to switch on"
	)
	game.show_screen("guide")
	await shot("guide")
	game.state.day = 37
	game.state.ac = false
	game.state.calm = 24
	game.state.aunt_home = true
	game.commit()
	await pose(Vector3(0.92, 0, 1.36), Vector3(1.32, 1.31, -0.71))
	await shot("late")
	game.start_game(false, 2)
	game.show_screen("meal")
	await shot("meal_menu")
	key(KEY_2)
	await shot("pack")
	check(game.box_result() == "extra", "initial box position")
	key(KEY_R)
	key(KEY_R)
	key(KEY_LEFT)
	key(KEY_LEFT)
	check(game.box_result() == "packed", "rotate to fit")
	key(KEY_SPACE)
	check(game.state.stock and "safe" in game.state.used, "breakfast saved")
	await pose(Vector3(-0.34, 0, 2.34), game.house.targets.ac)
	game.state.act("ac")
	game.state.reaction = 2
	game.state.elapsed = 9.81
	game.commit()
	await shot("visitor")
	game._process(0.22)
	check(game.state.discovered and not game.state.ac, "witnessed cutoff")
	game.start_game(false, 4)
	game.state.apply_weather(4)
	game.commit()
	await shot("storm")
	key(KEY_TAB)
	await shot("map_storm")
	check(game.hud.floor_map.level == -1, "basement map at spawn")
	key(KEY_TAB)
	key(KEY_P)
	await shot("chat")
	key(KEY_1)
	await shot("request")
	key(KEY_2)
	check(game.state.helper and game.state.favors == 0, "group assistance")
	await pose(Vector3(-3.27, -3.4, 6.65), game.house.targets.carpet)
	await shot("water")
	check(game.focus == "carpet", "carpet selectable")
	key(KEY_E)
	await shot("drain")
	key(KEY_1)
	check(game.state.carpet == 1 and game.state.hour() == 17 and game.state.ac, "joint cleanup")
	key(KEY_M)
	await shot("map_damp")
	key(KEY_M)
	key(KEY_P)
	await shot("messages")
	key(KEY_ESCAPE)
	game.execute("rest")
	check(game.state.carpet == 0 and not game.house.stain.visible, "actual AC drying")
	await shot("rested")
	game.state.money = 100
	game.execute("fan")
	game.execute("robot")
	check(game.state.fan and game.state.robot, "purchased fan and robot")
	key(KEY_TAB)
	await shot("map_dry")
	key(KEY_E)
	await shot("map_robot")
	key(KEY_TAB)
	game.state.hp = 16
	game.state.calm = 21
	game.state.dirt = 86
	game.state.money = 130
	game.state.favors = 12
	game.state.wash_due = true
	game.state.weather = 2
	game.state.debt = true
	game.state.window_open = true
	game.state.carpet = game.state.Carpet.FLOODED
	game.commit()
	await shot("critical")
	game.show_screen("bed")
	await shot("overnight_storm")
	game.state.day = 31
	game.state.minute = 1320
	game.state.ac = false
	game.state.used = ["blower", "meal"]
	game.state.stock = true
	game.state.chores = true
	game.state.plugs = false
	game.state.damp_nights = 3
	game.state.shirt = false
	game.show_screen("bed")
	await shot("bed_warning")
	check(
		game.state.calm + game.state.night_cost().y <= 0 and Lang.t("注意！") in str(game.hud.lines),
		"warn before a fatal night"
	)
	game.state.score = 154
	game.show_screen("choice")
	await shot("choice")
	game.state.day = 40
	game.state.ending = "四十夜 · 盛夏退房"
	game.state.score = game.state.hp + game.state.calm
	game.show_screen("ending")
	await shot("end_ui")
	await check_household()
	await check_continuity()
	await check_stories()
	await check_invitations()
	await check_power_watch()
	await check_team_plays()
	game.queue_free()
	await create_timer(0.55).timeout
	print("Scene checks finished: ", failures, " failures")
	quit(1 if failures else 0)


func check_household():
	game.start_game(false, 0)
	var s = game.state
	var h = game.house
	var c = h.clocks
	game._process(10.0)
	check(s.clock_text() == "16:10" and c.displayed == 970, "natural time and basement clock")
	for hand in c.minutes:
		check(is_equal_approx(sin(hand.rotation.z), sin(-TAU / 6)), "analog dial")
	await pose(Vector3(3.42, 0, -0.76), Vector3(3.46, 2.05, 1.77))
	await shot("sunburst")
	await pose(Vector3(-3.2, 3.4, 2.5), Vector3(-3.24, 4.82, 5.03))
	await shot("pendulum")
	await pose(Vector3(1.76, -3.4, -2.86), Vector3(1.76, -1.2, -5.77))
	await shot("digital")
	game._process(50.0)
	check(h.routine.activity == "kitchen" and h.routine.route.is_empty() == false, "hourly activity")
	for i in 4:
		game._process(0.86)
	await pose(Vector3(-1.15, 0, 4.34), Vector3(-3.18, 1.26, 2))
	check(h.routine.prep.visible and game.sound.last_action == "kitchen", "movement and kitchen foley")
	await shot("kitchen")
	game._process(60.0)
	for i in 5:
		game._process(1.0)
	check(h.routine.activity == "sweep", "sweeping")
	await pose(Vector3(1.08, 0, 1.56), Vector3(3.12, 1.05, 0.34))
	check(h.routine.broom.visible and game.sound.last_action == "sweep", "broom and foley")
	await shot("sweep")
	s.minute = 1439.0
	game._process(1.05)
	check(game.screen == "story", "automatic first night")
	key(KEY_ESCAPE)
	check(s.day == 2 and s.minute == Lease.START, "midnight settles once")
	await pose(Vector3(0, 0, 6.83), h.targets.door0)
	key(KEY_E)
	h.people.tick_doors(1.0, game.player.position, s)
	await physics_frame
	check(not h.people.is_open(0), "close own door")
	key(KEY_E)
	check(h.people.is_open(0), "open own door")
	var at_home := 3 if h.people.common_tenant(s) == 1 else 1
	var landing := Vector3(0, Lease.LEVELS[at_home] * 3.4, 6.83)
	var panel: String = "door%d" % at_home
	await pose(landing, h.targets[panel])
	check(game.focus == panel, "closed door target")
	for i in 40:
		game.player.velocity = Vector3(3, -2.5, 0)
		game.player.move_and_slide()
	check(game.player.position.x < 1.7, "closed panel blocks capsule")
	await pose(landing, h.targets[panel])
	key(KEY_E)
	check(game.screen == "knock" and not s.can_enter(at_home), "private room")
	game._process(0.5)
	check(h.people.residents[at_home].eyes[0].scale.y < 0.1, "blink preserves eye proportions")
	await shot("knock")
	key(KEY_ESCAPE)
	s.day = s.fan_day()
	game.commit()
	var host: int = s.fan_host()
	var y: float = Lease.LEVELS[host] * 3.4
	await pose(Vector3(0, y, 6.83), h.targets["door%d" % host])
	key(KEY_E)
	game._process(0.5)
	await shot("offer")
	key(KEY_1)
	check(s.guest_nights == 1 and s.can_enter(host) and h.people.is_open(host), "invited inside")
	h.people.tick_doors(1, game.player.position, s)
	await physics_frame
	var side: float = -1 if host % 2 == 0 else 1
	walk_route([Vector2(3.25 * side, 6.83)], Lease.LEVELS[host])
	await pose(Vector3(3.25 * side, y, 6.83), h.targets.mat)
	await shot("sleepover")
	check(game.focus == "mat", "sleeping mat target")
	game.select("sleep")
	check(not s.can_enter(host) and not h.people.is_open(host) and not h.targets.has("mat"), "visit expires")
	s.apply_weather(4)
	game.execute("join")
	await pose(Vector3(0, -3.4, 6.83), h.targets.door4)
	key(KEY_E)
	h.people.tick_doors(1, game.player.position, s)
	await physics_frame
	walk_route([Vector2(-3.25, 6.83)], -1)
	game.execute("drain")
	h.people.tick_doors(1, game.player.position, s)
	check(h.people.is_open(4) and not s.can_enter(4), "exit after cleanup")
	walk_route([Vector2(0, 6.83)], -1)
	h.people.tick_doors(1, game.player.position, s)
	check(not h.people.is_open(4), "permission ends outside")
	s.minute = 1439.0
	var d: int = s.day
	game._process(2.0)
	check(s.day == d + 1 and game.screen == "play", "normal midnight")


func check_continuity():
	# The history stores exactly what played at the window.
	for room in [0, 4]:
		for scenario in ["default", "window", "caught", "ac"]:
			game.start_game(false, room)
			var first = game.state
			first.ac = scenario == "ac"
			first.window_open = scenario == "window"
			first.caught = int(scenario == "caught")
			game.request_sleep()
			var chat: Array = game.dialogue.duplicate(true)
			if room == 4:
				check(chat[0][1].contains("楼上"), "basement question")
			elif scenario == "window":
				check(chat[0][1].contains("已经开了"), "window already open")
			key(KEY_ESCAPE)
			for entry in chat:
				var raw: String = "  ·  ".join(entry)
				check(first.history.has(Lease.HISTORY_ENTRY % [1, raw]), "record the actual first-night line")
				check(
					Lang.message(raw) == Lang.t(entry[0]) + "  ·  " + Lang.t(entry[1]),
					"localized conversation in history"
				)

	game.start_game(false, 0)
	var s = game.state
	var h = game.house
	s.day = 2
	s.away_start = 10
	s.aunt_home = true
	s.minute = 1079.9
	game.start_evening()
	game.commit()
	game._process(0.1)
	check(
		h.routine.activity == "out" and h.aunt.visible and not h.routine.route.is_empty(),
		"walk to the door before leaving"
	)
	var door_moved := false
	for tick in 90:
		game._process(0.1)
		door_moved = door_moved or h.front_hinge.rotation.y > 1.2
	check(door_moved and not h.aunt.visible and h.front_hinge.rotation.y == 0, "front door opens and closes")
	s.minute = 1139.9
	game._process(0.1)
	check(h.aunt.visible and h.aunt.position.z > 9.7, "return through front door")
	for tick in 108:
		game._process(0.1)
	check(h.routine.route.is_empty() and h.front_hinge.rotation.y == 0, "back at work")

	s.ac = true
	s.reaction = 2
	s.elapsed = 3.0
	game.commit()
	await pose(Vector3(0, -3.4, 6.83), h.targets.door4)
	key(KEY_E)
	check(
		game.screen == "play" and h.people.answering < 0 and not s.discovered,
		"no answer while walking upstairs"
	)
	game.focus = "tenant"
	game.interact()
	check(game.screen == "tenant" and s.discovered and not s.incident, "talk directly before the switch")
	game.select("agree")
	check(s.agreed and not h.people.at_home(4, s), "B01 stays by sofa after agreement")
	game.execute("off")
	game.focus = "ac"
	game.interact()
	check(game.screen == "ac", "manual restart still needs the thermostat")
	key(KEY_ESCAPE)
	check(not game.aim_at_art, "back out without pretending")
	s.minute = 1400.0
	s.chores = true
	game.show_screen("wc")
	await shot("late_duty")
	key(KEY_1)
	check(game.screen == "wc" and game.hint.contains("45"), "explain why duty is unavailable")
	key(KEY_ESCAPE)
	s.minute = 1439.9
	var previous := Vector2i(s.hp, s.calm)
	game._process(0.1)
	check(
		(
			game.slept_at_midnight
			and game.recap_change == Vector2i(s.hp, s.calm) - previous
			and game.recap_time > 0
		),
		"midnight receipt"
	)
	await shot("overnight_recap")

	game.start_game(false, 4)
	s = game.state
	s.act("quiet")
	game.show_screen("phone")
	check(not str(game.hud.options).contains("agree"), "basement tenant never negotiates with themselves")
	game.show_screen("play")
	s.apply_weather(3)
	game.execute("ac")
	game.execute("rest")
	check(
		game.elapsed_hint.contains("17:15") and s.carpet == Lease.Carpet.DRY, "time skip and drying summary"
	)
	await shot("chore_result")
	# Check the world-space fan target for both sides of each floor.
	for i in 5:
		game.start_game(false, i)
		s = game.state
		s.fan = true
		s.day = s.fan_day()
		s.act("visit_one")
		game.commit()
		var fan: Node3D = h.dynamic.fan
		var to_bed: Vector3 = h.beds[i].global_position - fan.global_position
		var owner: int = s.fan_host()
		var shared: Node3D = h.people.loan_fan
		var to_pair: Vector3 = (
			h.beds[owner].global_position.lerp(h.people.mattress.global_position, 0.5)
			- shared.global_position
		)
		to_bed.y = 0
		to_pair.y = 0
		check((-fan.global_basis.z).dot(to_bed.normalized()) > 0.995, "fan aimed towards bed")
		check((-shared.global_basis.z).dot(to_pair.normalized()) > 0.995, "shared fan aimed between beds")


func check_stories():
	game.start_game(false, 0)
	var s = game.state
	var h = game.house
	var book = s.stories
	s.minute = 1019.6
	game.commit()
	var tenant: int = h.people.common_tenant(s)
	var person = h.people.residents[tenant]
	var origin: Vector3 = person.position
	await pose(Vector3(6.54, 0, 0.59), origin + Vector3.UP * 1.4)
	var frozen: float = s.minute
	check(game.focus == "neighbor", "look directly at roommate")
	key(KEY_E)
	game._process(0.55)
	await shot("neighbor")
	key(KEY_1)
	await shot("deep")
	check(s.minute == frozen and game.screen == "deep", "conversation pauses the clock")
	key(KEY_2)
	game._process(1.1)
	await shot("reply")
	key(KEY_1)
	game._process(38.0)
	check(
		(
			person.position == origin
			and person.visible
			and h.people.common_tenant(s) == tenant
			and s.hour() == 18
		),
		"no despawn after talking and another hour"
	)
	await shot("still_here")
	s.next_day()
	game.start_evening()
	game.commit()
	var y: float = Lease.LEVELS[tenant] * h.H
	await pose(Vector3(0, y, 6.83), h.targets["door%d" % tenant])
	key(KEY_E)
	game._process(0.5)
	check(game.screen == "knock", "same friend can be found at home tomorrow")
	game.select("deep")
	check(game.speaker == tenant and game.house.people.answering == tenant, "keep conversation at door")
	await shot("callback")
	key(KEY_ESCAPE)
	check(h.people.answering == -1 and not h.people.is_open(tenant), "door closes on goodbye")
	s.day = 10
	game.commit()
	var spots := {
		"receipt": Vector3(-3.05, 0, 0.84),
		"photo": Vector3(2.49, 3.4, -1.0),
		"tape": Vector3(4.49, -3.4, 4.0)
	}
	for item in spots:
		await pose(spots[item], h.targets[item])
		check(game.focus == item, "target " + item)
		await shot("spot_" + item)
		key(KEY_E)
		await shot("find_" + item)
		check(not h.targets.has(item) and not h.keepsakes.props[item].visible, "remove " + item)
		key(KEY_ESCAPE)
	key(KEY_P)
	await shot("phone_food")
	game.select("delivery")
	await shot("delivery")
	key(KEY_1)
	check("meal" in s.used and s.money == 8, "order from saved number")
	for bench in [false, true]:
		while (book.roll("bench") % 2 == 0) != bench:
			book.seed_id += 1
		game.commit()
		var seat := Vector3(8.52, 0, -3.82) if bench else Vector3(2.7, 0, -3.04)
		await pose(seat, h.targets.badge)
		check(game.focus == "badge", "badge on either seat")
		await shot("bench_badge" if bench else "sofa_badge")
		key(KEY_E)
		await shot("badge")
		key(KEY_2)
		await shot("confirm_theft")
		key(KEY_1)
		check(game.screen == "badge" and s.ending == "", "cancel theft")
		if bench:
			var fork: Dictionary = s.snapshot()
			await shot("reconsider")
			key(KEY_2)
			await shot("theft")
			key(KEY_2)
			check(game.screen == "ending" and s.ending == Lease.Stories.ARREST, "theft ending")
			game.start_game(true)
			await shot("arrest")
			s = game.state
			check(game.screen == "ending" and s.restore(fork), "arrested on reload")
			game.commit()
			game.focus = "badge"
			game.interact()
			await shot("return_badge")
			key(KEY_1)
		else:
			key(KEY_ESCAPE)
	check(not h.targets.has("badge") and s.stories.found.size() == 4, "badge returned")
	check(s.act("answer_a", 4), "second distinct conversation")
	game.show_screen("journal")
	await shot("journal")
	key(KEY_5)
	await shot("album")
	check(
		s.stories.portrait_day == 10 and h.keepsakes.portrait.visible and not s.available("portrait"),
		"group snapshot unlock"
	)
	game.start_game(true)
	await pose(Vector3(8.55, 0, -0.77), h.targets.portrait)
	check(game.focus == "portrait", "group snapshot saved on the table")
	key(KEY_E)
	check(game.screen == "album", "reopen snapshot")
	s = game.state
	s.day = 40
	for i in range(1, 5):
		s.stories.answers[i] = [0, 1, i % 2, 0]
	game.finish_sleep()
	check(game.screen == "ending", "regular ending after the group photo")
	await shot("farewell")
	key(KEY_2)
	await shot("report_end")
	key(KEY_ESCAPE)
	check(game.screen == "ending", "return to ending from report")


func check_invitations():
	game.start_game(false, 0)
	var s = game.state
	var count := 0
	for day in range(2, 38):
		s.day = day
		s.used.clear()
		var index: int = s.stories.event_index(day)
		if index < 0:
			continue
		count += 1
		game.commit()
		key(KEY_P)
		await shot("invite_chat%d" % index)
		var option: int = game.hud.options.find_custom(func(op): return op[1] == "invite")
		check(option >= 0, "invitation on phone")
		game.hud.choose(option)
		await shot("invite%d" % index)
		key(KEY_1)
		check(game.screen == "play" and not s.available("join_event"), "invitation played")
		s.next_day()
		game.start_evening()
		game.commit()
		await shot("news%d" % index)
	check(count == 6, "full season of invitations")


func check_power_watch():
	game.start_game(false, 0)
	var s = game.state
	var h = game.house
	key(KEY_P)
	await shot("phone_new")
	game.select("lookout")
	await shot("phone_lookout")
	check(s.has_lookout() and s.chat.unread == 0 and not s.available("lookout"), "ask for early signal")
	key(KEY_P)
	for i in 3:
		s.agreed = true
		check(s.act("ac"), "ordinary startup")
		s.next_day()
		if i == 1:
			game.start_evening()
			game.commit()
			key(KEY_P)
			await shot("meter_warning")
			key(KEY_P)
	game.start_evening()
	game.commit()
	game._process(0.2)
	check(
		s.guarding() and s.day == 4 and h.routine.chair.visible and game.watching,
		"chair watch after three nights"
	)
	await pose(Vector3(-0.46, 0, 1.12), Vector3(-0.51, 1.12, 3.52))
	await shot("guard_chair")
	check(s.chat.unread > 0 and game.sound.last_action == "guard", "guard cues")
	key(KEY_P)
	await shot("guard_phone")
	var frozen: float = s.minute
	key(KEY_UP)
	await shot("phone_scroll")
	check(game.hud.phone.offset > 0 and s.chat.unread == 0 and s.minute == frozen, "history and paused phone")
	key(KEY_ESCAPE)
	await pose(Vector3(-0.51, 0, 1.74), h.targets.ac)
	check(game.focus == "ac", "guarded switch reachable")
	key(KEY_E)
	await shot("guard_switch")
	game._process(66.0)
	check(s.activity() == "guard" and game.watching and h.routine.route.is_empty(), "hour cannot end watch")
	mouse(true)
	mouse(false)
	check(s.caught == 1 and not s.ac and game.screen == "play", "caught reaching directly")
	key(KEY_E)
	key(KEY_Q)
	await shot("guard_book")
	check(game.screen == "coord", "Q without a plan opens chat")
	key(KEY_1)
	await shot("guard_ready")
	check(s.available("assist") and s.favors == 0 and not s.ac, "favor spent only at booking")
	key(KEY_P)
	key(KEY_E)
	key(KEY_Q)
	game._process(1.38)
	await shot("guard_cover")
	check(game.screen == "cover" and h.people.visitor == s.cover_person(), "roommate from chat distracts")
	key(KEY_ESCAPE)
	check(not s.ac and not s.available("assist") and game.screen == "play", "Escape cannot skip timing")
	key(KEY_E)
	key(KEY_Q)
	await shot("guard_shift")
	key(KEY_2)
	check(s.debt and s.available("assist"), "arrange with no favors")
	game.start_game(true)
	s = game.state
	check(s.guarding() and s.debt and s.available("assist") and s.chat.unread == 0, "resume booked watch")
	await pose(Vector3(-0.51, 0, 1.77), h.targets.ac)
	key(KEY_E)
	key(KEY_Q)
	mouse(true)
	game._process(2.18)
	mouse(false)
	check(game.screen == "cover" and game.progress == 0, "no progress before signal")
	mouse(true)
	game._process(1.2)
	await shot("guard_signal")
	mouse(false)
	check(game.progress == 0 and not s.ac, "release interrupts hold")
	key(KEY_E)
	game._process(2.16)
	check(
		s.ac and not s.available("assist") and game.screen == "play" and h.people.visitor < 0,
		"timed cover success"
	)
	game.execute("off")
	s.favors = 2
	game.execute("book_cover")
	game.show_screen("ac")
	key(KEY_Q)
	game._process(8.0)
	check(
		not s.ac and not s.available("assist") and s.favors == 1, "timeout closes window without a free start"
	)
	game.finish_sleep()
	check(
		s.day == 5 and s.minute == 1080 and not s.guarding() and not h.routine.chair.visible,
		"watch ends and shift honored"
	)
	check(s.meter.watches == 1 and s.meter.wins == 1 and s.meter.misses == 2, "record guard results")
	s.chat.send(s.day, int(s.minute), "Roommate  ·  private test message")
	key(KEY_ESCAPE)
	await shot("pause_report")
	key(KEY_3)
	await shot("report")
	check(
		game.screen == "report" and not str(game.hud.report_lines()).contains("private test message"),
		"report opens"
	)
	var before: Dictionary = s.snapshot()
	key(KEY_1)
	check(game.hint_time > 0 and s.snapshot() == before, "copy report without changing lease")
	key(KEY_ESCAPE)
	key(KEY_ESCAPE)
	s.day = 15
	s.discovered = true
	s.stories.found = ["receipt"]
	while s.day < 40 and s.stories.invitation(s).is_empty():
		s.day += 1
	s.apply_weather(4)
	s.aunt_home = true
	game.commit()
	key(KEY_P)
	await shot("phone_busy")
	check(game.hud.options.size() == 7, "all phone actions accessible by keyboard")
	key(KEY_P)


func setup_rally(room: int, hour: int, scout: bool, damp: bool):
	game.start_game(false, room)
	var s = game.state
	s.minute = hour * 60.0
	if damp:
		s.apply_weather(3)
	if scout:
		s.act("lookout")
	game.start_evening()
	game.commit()
	game.player.position = Vector3(-0.51, 0.04, 1.84)
	game.camera.look_at(game.house.targets.ac)
	game.show_screen("ac")
	key(KEY_R)
	check(game.screen == "rally", "rally from switch")
	return s


func check_team_plays():
	# Step the cutaway explicitly so captures do not change timing.
	game.set_process(false)
	var s = setup_rally(0, 16, false, true)
	key(KEY_P)
	check(game.screen == "rally" and s.has_lookout(), "recruit lookout without leaving planning")
	await shot("rally")
	key(KEY_ESCAPE)
	check(game.screen == "ac" and "pickup" not in s.used, "planning is free")
	key(KEY_R)
	await process_frame
	await process_frame
	key(KEY_1)
	check(game.screen == "pickup", "join the play")
	var play = game.pickup
	mouse(true)
	game._process(1.81)
	check(play.credit.is_empty() and play.progress == 0.0, "no credit for booking or holding early")
	mouse(false)
	mouse(true)
	game._process(1.24)
	await shot("screen")
	check(play.credit.size() == 4, "the second screen has not yet helped " + str(play.credit))
	game._process(0.67)
	await shot("relay")
	game._process(0.3)
	check(s.ac and s.crew.won and s.crew.last.size() == 5, "all five contributed " + str(s.crew.last))
	check(s.crew.badges == ["screen", "volunteer", "team"], "team badges")
	check(not game.house.people.residents[s.room].visible, "return to first person")
	game.start_game(true)
	s = game.state
	check(s.crew.last.size() == 5 and s.crew.won, "load settled play from disk")
	key(KEY_ESCAPE)
	await process_frame
	await process_frame
	key(KEY_4)
	await shot("team")
	check(game.screen == "badges", "pause opens team plays")
	key(KEY_ESCAPE)
	key(KEY_ESCAPE)
	key(KEY_P)
	await shot("team_chat")
	key(KEY_P)
	s.act("off")
	check(not s.crew.available(s), "no replay this evening")

	for room in 5:
		for hour in [16, 17, 18]:
			for volunteer in [true, false]:
				s = setup_rally(room, hour, true, true)
				game.select("take_switch" if volunteer else "take_call")
				play = game.pickup
				game._process(1.9)
				key(KEY_E)
				game._process(1.26)
				if room == 0 and hour == 17 and not volunteer:
					await shot("call")
				if room == 2 and hour == 18 and volunteer:
					await shot("sweep_screen")
				game._process(2.0)
				var label := "%d %d %s " % [room, hour, str(volunteer)]
				check(s.ac and s.crew.last.size() == 5, "relay " + label + str(s.crew.last) + play.outcome)
				check(("volunteer" in s.crew.badges) == volunteer, "correct volunteer " + label)

	s = setup_rally(1, 16, false, false)
	game.select("take_switch")
	game._process(2.42)
	mouse(true)
	game._process(2.2)
	check(s.ac and s.crew.last.size() == 3 and "team" not in s.crew.badges, "one screen, no scout")

	s = setup_rally(2, 17, true, true)
	game.select("take_switch")
	game._process(2.69)
	mouse(true)
	game._process(2.2)
	check(s.ac and not s.crew.last.has(s.cover_person()), "missed the advance warning")
	check("call" not in s.crew.last.values() and not "team" in s.crew.badges, "too late for a call")

	s = setup_rally(0, 16, true, true)
	game.select("take_call")
	play = game.pickup
	game._process(6.0)
	check(not s.ac and s.crew.suspicion[play.driver] == 1 and s.caught == 0, "missed call costs driver")
	check(not s.crew.last.has(s.room) and not s.crew.won, "passive player gets no credit")

	# A late arrival cannot inherit the scout or the last screen from a prior play.
	s = setup_rally(0, 18, true, true)
	game.select("take_switch")
	play = game.pickup
	game._process(3.9)
	key(KEY_E)
	game._process(2.4)
	check(not s.ac and s.caught == 1 and s.crew.last.size() == 2, "late hold runs out of cover")
	check(not "team" in s.crew.badges and "relay" in s.crew.last.values(), "only the relay was needed")

	s = setup_rally(4, 18, true, true)
	game.select("take_switch")
	play = game.pickup
	game._process(1.93)
	key(KEY_E)
	game._process(1.02)
	key(KEY_ESCAPE)
	game._process(0.1)
	check(not s.ac and s.crew.badges.is_empty() and not s.crew.available(s), "no win on escape")
	check(not s.has_lookout(), "attempt spent the early warning")
	var person = game.house.people.residents[play.first]
	person.visible = true
	person.position = Vector3(0, 0, 1)
	var eye := Vector3(0, 1.58, 0)
	var target := Vector3(0, 1.58, 2)
	check(play.blocking(game.house, eye, target) == play.first, "real 3D intersection")
	person.position.x = 0.7
	check(play.blocking(game.house, eye, target) == -1, "screen moved sideways")
	person.position = Vector3(0, 0, 3)
	check(play.blocking(game.house, eye, target) == -1, "behind operator")

	s = setup_rally(1, 16, true, true)
	s.crew.suspicion[s.room] = 3
	game.select("take_call")
	play = game.pickup
	game._process(1.95)
	key(KEY_E)
	game._process(1.05)
	await shot("decoy")
	check(play.end_call > 3.1 and play.credit.has(s.room), "familiar face holds attention")
	game._process(2.1)
	check(s.ac, "successful distraction")

	game.start_game(false, 0)
	game.show_screen("ac")
	game.time = 0.65
	game._process(0.1)
	check(game.yoga_blind(), "actual yoga stretch")
	mouse(true)
	game.glance_period = 8.0
	for i in 65:
		game._process(1.0 / 30.0)
	check(game.state.ac and "yoga" in game.state.crew.badges, "sustained blind spot")
	game.set_process(true)
