extends RefCounted

const Lang = preload("res://scripts/i18n/language.gd")
const Plan = preload("res://scripts/map/floor_plan.gd")
const FLOORS := ["B1", "1F", "2F"]
const FLOOR_NAMES := ["地下室", "一楼", "二楼"]
const TAB_WIDTH := 118.0
const DEEP := Color("153643")
const TEAL := Color("186c67")
const PAPER := Color("fff8e7")
const CORAL := Color("ed514a")
var level := 0
var labels := true
var tabs: Array[Rect2] = []


func open(floor_id: int):
	level = floor_id
	labels = true


func step(delta: int):
	level = clampi(level + delta, -1, 1)


func click(pos: Vector2) -> bool:
	for i in tabs.size():
		if tabs[i].has_point(pos):
			level = i - 1
			return true
	return false


func draw(hud):
	var game = hud.game
	var state = game.state
	var p: Vector2 = (hud.size / 2 - Vector2(630, 377)).round()
	var corner := p + Vector2(12, 15)
	var x := p.x + 864
	var mouse: Vector2 = hud.get_local_mouse_position()
	var here: int = game.floor_id()
	hud.draw_rect(Rect2(Vector2.ZERO, hud.size), Color("071923bc"))
	hud.panel(Rect2(p, Vector2(1260, 754)), PAPER, 28)
	hud.block(Rect2(p + Vector2(2, 2), Vector2(840, 750)), DEEP, 26)
	hud.draw_rect(Rect2(p + Vector2(800, 2), Vector2(42, 750)), DEEP)
	var tex: Texture2D = game.house.plan.texture(level)
	if tex:
		hud.draw_texture_rect(tex, Rect2(corner, Plan.SIZE), false)
	if level == -1 and state.carpet != state.Carpet.DRY:
		water(hud, corner + Plan.project(game.house.stain.position), state.carpet == state.Carpet.FLOODED)
	if level == 0:
		var ac := corner + Plan.project(game.house.targets.ac)
		hud.block(Rect2(ac + Vector2(-15, -9), Vector2(30, 14)), DEEP, 3)
		hud.block(Rect2(ac + Vector2(-12, -7), Vector2(24, 8)), hud.MINT if state.ac else PAPER, 2)
		var broom := corner + Plan.project(game.house.targets.clean)
		hud.icon("broom", broom.x - 5, broom.y - 4, 28)
		if state.robot:
			var bot := corner + Plan.project(game.house.robot.position)
			hud.icon("robot", bot.x, bot.y, 39)
	if state.fan and level == state.LEVELS[state.room]:
		var fan := corner + Plan.project(game.house.dynamic.fan.position)
		hud.icon("fan", fan.x, fan.y, 32)
	var household = game.house.people
	for i in 5:
		if state.LEVELS[i] != level:
			continue
		if not household.is_open(i):
			var door := corner + Plan.project(household.origins[i])
			hud.block(Rect2(door - Vector2(3, 26), Vector2(6, 52)), Color("975732"), 2)
	if household.loan_fan.visible and state.LEVELS[state.fan_host()] == level:
		var desk := corner + Plan.project(household.loan_fan.position)
		hud.icon("fan", desk.x, desk.y, 30)
		if household.mattress.visible:
			var mat := corner + Plan.project(household.mattress.position)
			hud.block(Rect2(mat - Vector2(21, 38), Vector2(42, 76)), TEAL, 5)
			hud.block(Rect2(mat + Vector2(-16, 20), Vector2(32, 13)), hud.SUN, 5)
			hud.icon("moon", mat.x, mat.y - 7, 28)
	hud.icon("map", x + 26, p.y + 52, 51)
	hud.txt(x + 64, p.y + 63, Lang.t("合租地图"), 31, DEEP, false, true, 161)
	hud.cap(x + 243, p.y + 53, "Q", 32)
	hud.cap(x + 284, p.y + 53, "E", 32)
	hud.txt(x + 328, p.y + 59, Lang.t("切层"), 16, TEAL)
	hud.block(Rect2(x, p.y + 94, 370, 56), Color("d8e6dc"), 16)
	tabs.clear()
	for i in 3:
		var r := Rect2(x + 5 + i * 120, p.y + 99, TAB_WIDTH, 46)
		tabs.append(r)
		var active := i == level + 1
		var hovering := r.has_point(mouse)
		if active or hovering:
			hud.block(r, DEEP if active else Color("c0d7cd"), 12)
		var center := r.get_center()
		hud.txt(center.x, center.y + 7, FLOORS[i], 21, hud.SUN if active else TEAL, true, true)
		if i == here + 1:
			hud.draw_circle(center + Vector2(33, -1), 5.5, Color("ff796d"), true, -1, true)
	var temp: int = state.temperature(level)
	hud.txt(
		x + 3,
		p.y + 196,
		Lang.t(FLOOR_NAMES[level + 1]) + "  ·  " + (Lang.t("所在楼层") if here == level else Lang.t("楼层预览")),
		21,
		DEEP,
		false,
		true,
		244
	)
	hud.icon("cold" if temp <= 77 else "hot", x + 270, p.y + 188, 30)
	hud.txt(x + 290, p.y + 196, "%d°F" % temp, 21, TEAL if temp <= 77 else Color("ad4826"), false, true)
	var points := landmarks(game)
	var highlight := -1
	for i in points.size():
		var info: Array = points[i]
		var r := Rect2(x, p.y + 215 + i * 51, 370, 46)
		var target := corner + Vector2(info[0], info[1]) * Plan.UNIT + Plan.ORIGIN
		if r.has_point(mouse) or mouse.distance_to(target) < 22:
			highlight = i
			hud.block(r, Color("fce1a0"), 12)
		else:
			hud.block(r, Color("f4ead3"), 12)
		hud.icon(info[2], x + 25, r.position.y + 23, 33)
		hud.txt(x + 49, r.position.y + 30, info[3], 18, DEEP, false, true, 110)
		hud.txt(x + 167, r.position.y + 30, info[4], 17, TEAL, false, false, 193)
	if highlight != -1:
		var point: Array = points[highlight]
		var pos := corner + Plan.ORIGIN + Vector2(point[0], point[1]) * Plan.UNIT
		hud.draw_circle(pos, 38, Color("ffd45844"), true, -1, true)
		for ring in [[26, DEEP], [24, hud.SUN]]:
			hud.draw_circle(pos, ring[0], ring[1], false, 3.0, true)
	if labels:
		annotate(hud, corner)
	if here == level:
		var front: Vector3 = -game.camera.global_basis.z
		arrow(hud, corner + Plan.project(game.player.position), Vector2(front.x, front.z).normalized())
	hud.draw_dashed_line(Vector2(x, p.y + 476), Vector2(x + 370, p.y + 476), Color("c2bfa7"), 1.5, 6)
	arrow(hud, Vector2(x + 21, p.y + 507), Vector2(0.45, -0.89), 0.65)
	hud.txt(x + 51, p.y + 514, Lang.t("你在  ") + game.location(), 18, DEEP)
	hud.icon("key", x + 21, p.y + 552, 30)
	hud.txt(x + 51, p.y + 559, Lang.t("你的房间  ") + Lang.t(state.ROOMS[state.room]), 18, DEEP)
	hud.cap(x + 7, p.y + 594, "H", 30, Color("e1eadf"))
	hud.txt(x + 51, p.y + 600, Lang.t("隐藏标注") if labels else Lang.t("显示标注"), 16, TEAL)
	hud.txt(x + 173, p.y + 600, Lang.t("悬停地点查看位置"), 16, TEAL)
	hud.button(Rect2(x, p.y + 623, 370, 50), Lang.t("回到屋里   ·   Tab"), "play", true, true)
	hud.button(Rect2(x, p.y + 685, 370, 50), Lang.t("玩法说明"), "manual")


func landmarks(game) -> Array:
	var s = game.state
	var up := [game.house.plan.stair_x, 4.53, "home", Lang.t("上楼口"), Lang.t("往 1F  ·  一楼")]
	var down := [game.house.plan.stair_x, -2.97, "home", Lang.t("下楼口"), Lang.t("往 1F  ·  一楼")]
	var targets: Dictionary = game.house.targets
	var toilet := [
		targets.wc.x, targets.wc.z, "wc", Lang.t("卫生间"), Lang.t("今天轮到你值日") if s.chores else Lang.t("今天不用值日")
	]
	if level == 0:
		return [
			[targets.ac.x, targets.ac.z, "snow", Lang.t("温控器"), Lang.t("正在制冷") if s.ac else Lang.t("空调已关闭")],
			[targets.meal.x, -5.27, "box", Lang.t("冰箱"), Lang.t("已存好早餐") if s.stock else Lang.t("可以在这里备餐")],
			toilet,
			[targets.clean.x, targets.clean.z, "broom", Lang.t("扫帚"), Lang.t("屋内脏乱  %d") % s.dirt],
			[
				targets.drive.x,
				targets.drive.z,
				"car",
				Lang.t("前门"),
				Lang.t("车道需要挪车") if s.parking else Lang.t("车道已腾空")
			]
		]
	if level == 1:
		return [
			[1, -1, "list", Lang.t("阅览区"), Lang.t("书架和棋桌")],
			toilet,
			[-4.85, 7.1, "palette", Lang.t("201 画室"), Lang.t("西侧卧室")],
			[4.85, 7.1, "orbit", Lang.t("202 星空房"), Lang.t("东侧卧室")],
			down
		]
	return [
		[-2.95, -5.08, "fan", Lang.t("中央风机"), Lang.t("正在运转") if s.ac else Lang.t("已停机")],
		[1.8, -5.1, "wash", Lang.t("洗衣房"), Lang.t("衬衫洗好了") if s.shirt else Lang.t("洗衣机与烘干机")],
		[
			-4.41,
			7.1,
			"drop",
			Lang.t("B01 地毯"),
			[Lang.t("干燥"), Lang.t("潮湿，等风吹干"), Lang.t("积水，需要两人")][s.carpet]
		],
		[4.4, 7.65, "box", Lang.t("杂物间"), Lang.t("堆满纸箱")],
		up
	]


func annotate(hud, corner: Vector2):
	var o := corner + Plan.ORIGIN
	var s = hud.game.state
	var stairs: float = hud.game.house.plan.stair_x
	if level < 1:
		tag(hud, o, stairs, 4.54, "↑  " + FLOORS[level + 2])
	if level >= 0:
		tag(hud, o, stairs, -2.96, "↓  " + FLOORS[level])
	if level == 0:
		tag(hud, o, -3.68, -2.22, Lang.t("厨房"))
		tag(hud, o, 2.5, -1.1, Lang.t("客厅"))
		tag(hud, o, -0.84, -4.13, Lang.t("冰箱"), "box")
		tag(hud, o, -0.78, 0.86, Lang.t("温控器"), "snow")
		tag(hud, o, 4.07, 1.28, Lang.t("扫帚"))
		tag(hud, o, -0.4, 9.06, Lang.t("车道"), "car")
	elif level == 1:
		tag(hud, o, -2.42, -2.55, Lang.t("阅览区"))
		tag(hud, o, 3.07, 0.6, Lang.t("棋桌"))
	else:
		tag(hud, o, -2.95, -3.68, Lang.t("风机"), "fan")
		tag(hud, o, 1.8, -3.68, Lang.t("洗衣房"), "wash")
		tag(hud, o, 4.43, 7.84, Lang.t("杂物间"), "box")
	if level >= 0:
		tag(hud, o, 3.36, 3.04, Lang.t("卫生间"), "wc")
	for side in 2:
		if level < 0 and side == 1:
			continue
		var room := 4 if level < 0 else level * 2 + side
		var center: Vector2 = [
			Vector2(-4.51, 8.42),
			Vector2(3.81, 8.32),
			Vector2(-4.12, 9.22),
			Vector2(4.26, 6.12),
			Vector2(-3.88, 8.43)
		][room]
		tag(
			hud, o, center.x, center.y, Lang.t(s.ROOMS[room]), "key" if s.room == room else "", s.room == room
		)


func tag(hud, o: Vector2, x: float, y: float, title: String, symbol := "", own := false):
	var pos := (o + Vector2(x, y) * Plan.UNIT).round()
	var with_icon := not symbol.is_empty()
	var w: float = (
		hud.title_font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x + (46 if with_icon else 22)
	)
	var r := Rect2(pos - Vector2(w / 2, 15), Vector2(w, 30))
	if level == hud.game.floor_id():
		var player: Vector3 = hud.game.player.position
		if r.grow(15).has_point(o + Vector2(player.x, player.z) * Plan.UNIT):
			return
	var dark := not with_icon or symbol == "box" and level < 0
	var fill: Color = hud.SUN if own else DEEP if dark else PAPER
	var ink: Color = DEEP if own or not dark else PAPER
	hud.block(r.grow(1.5), Color("482e2c7f"), 12)
	hud.block(r, fill, 11)
	if with_icon:
		hud.icon(symbol, r.position.x + 17, pos.y, 25)
	hud.txt(pos.x + (12 if with_icon else 0), pos.y + 6, title, 17, ink, true, true)


func arrow(hud, at: Vector2, d: Vector2, scale := 1.0):
	hud.draw_circle(at, 28 * scale, Color("e7333850"), true, -1, true)
	hud.draw_circle(at, 21 * scale, DEEP, true, -1, true)
	hud.draw_circle(at, 19.5 * scale, PAPER, true, -1, true)
	hud.draw_circle(at, 17 * scale, CORAL, true, -1, true)
	var side := d.orthogonal()
	var shape := PackedVector2Array(
		[
			at + d * 13 * scale,
			at + (-d * 9 + side * 10) * scale,
			at - d * 4 * scale,
			at + (-d * 9 - side * 10) * scale
		]
	)
	hud.draw_colored_polygon(shape, PAPER)


func water(hud, pos: Vector2, flooded: bool):
	for i in 8:
		var offset := Vector2(cos(i * 1.9) * 39, sin(i * 1.9) * 21)
		hud.draw_circle(pos + offset, 27, Color("359edbda") if flooded else Color("34375c9e"), true, -1, true)
		if flooded:
			hud.block(Rect2(pos + offset + Vector2(5, 10), Vector2(14, 3)), Color("c0efff"), 2)
	hud.icon("drop", pos.x, pos.y, 33)
