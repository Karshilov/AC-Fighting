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
	walk_route(
		[Vector2(-5, -2.61), Vector2(-5, 4.4), Vector2(0, 4.4), Vector2(0, 6.84), Vector2(4.85, 6.84)], 1
	)
	walk_route(
		[
			Vector2(0, 6.84),
			Vector2(-4.85, 6.84),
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
		[
			Vector2(0, 4.45),
			Vector2(0, 6.84),
			Vector2(-4.85, 6.84),
			Vector2(0, 6.84),
			Vector2(0, 4.45),
			Vector2(-6.75, 4.45),
			Vector2(-6.75, -2.47)
		],
		0
	)
	walk_route(
		[Vector2(-2.4, -2.47), Vector2(-2.4, 1.36), Vector2(0, 1.36), Vector2(0, 6.84), Vector2(4.85, 6.84)],
		0
	)
	game.reset_position()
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
	check(
		chart.level == -1 and game.floor_id() == 0 and game.state.actions == 3,
		"preview basement without taking a turn"
	)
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
	check(game.state.actions == 3 and game.aim_at_art, "pretend")
	game.reset_position()
	game.show_screen("ac")
	game.watching = true
	game.reach(true)
	check(game.state.caught == 1 and game.state.actions == 2, "caught")
	game.show_screen("ac")
	key(KEY_Q)
	game.state.reaction = 0
	game.save_game()
	check(game.state.ac and game.state.favors == 0 and game.state.actions == 1, "assist")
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
	check(game.house.plaques[0].text == Lang.t("你的房间"), "door plaque updates in place")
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
		"meal": Vector3(-0.88, 0, -1.01),
		"clean": Vector3(1.5, 0, 0.41),
		"unit": Vector3(-2.8, -3.4, -0.54),
		"wash": Vector3(1.5, -3.4, -0.66)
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
	key(KEY_SPACE)
	check(not game.state.chores and game.state.actions == 0, "plunge")
	game.select("sleep")
	check(game.state.day == 2 and game.state.actions == 3, "sleep")
	game.state.yoga = false
	game.show_screen("ac")
	mouse(true)
	game._process(2.15)
	check(game.state.ac and game.state.actions == 2, "hold to switch on")
	game.show_screen("guide")
	await shot("guide")
	game.state.day = 37
	game.state.ac = false
	game.state.calm = 24
	game.state.yoga = true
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
	check(game.state.carpet == 1 and game.state.actions == 2 and game.state.ac, "joint cleanup")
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
	game.state.actions = 1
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
	game.queue_free()
	await create_timer(0.55).timeout
	print("Scene checks finished: ", failures, " failures")
	quit(1 if failures else 0)
