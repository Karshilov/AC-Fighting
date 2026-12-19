extends Control

const TeamPanel = preload("res://scripts/ui/team_panel.gd")
const Album = preload("res://scripts/ui/album.gd")
const StoryPanel = preload("res://scripts/ui/story_panel.gd")
const Lang = preload("res://scripts/i18n/language.gd")
const INK := Color("193949")
const SEA := Color("146c66")
const MILK := Color("fff9e9")
const SUN := Color("ffda61")
const RED := Color("ff7981")
const MINT := Color("66ebba")
const PANEL := Color("183944f7")
const MUTED := Color("bad4d4")
const SKY := Color("89dcff")
const LILAC := Color("dbb4ff")
const OUTLINE := Color("112d38")
const WARM := Color("ffae66")
const WEATHER_ICONS := ["wind", "sun", "music", "rain", "storm"]
const MENU_ICONS := {
	"rally": "chat",
	"report": "list",
	"coord": "chat",
	"invite": "chat",
	"deep": "chat",
	"neighbor": "chat",
	"gossip": "chat",
	"reply": "favor",
	"journal": "list",
	"find": "bag",
	"badge": "key",
	"confirm_theft": "alert",
	"delivery": "box",
	"album": "day",
	"rooms": "key",
	"knock": "chat",
	"window": "wind",
	"phone": "chat",
	"leak": "drop",
	"carpet": "drop",
	"tenant": "phones",
	"unit": "fan",
	"cooling": "snow",
	"wash": "wash",
	"pause": "moon",
	"settings": "list",
	"confirm": "alert",
	"playagain": "alert",
	"manual": "list",
	"shop": "bag",
	"wc": "wc",
	"bed": "bed",
	"meal": "box",
	"drive": "car",
	"clean": "dust",
	"choice": "key",
	"ending": "day"
}
const BUTTON_ICONS := {
	"badges": "favor",
	"take_switch": "snow",
	"take_call": "chat",
	"report": "list",
	"copy_report": "chat",
	"coord": "alert",
	"book_cover": "favor",
	"cover_shift": "time",
	"lookout": "chat",
	"invite": "chat",
	"join_event": "favor",
	"read_tape": "music",
	"read_photo": "day",
	"read_receipt": "box",
	"read_badge": "key",
	"deep": "chat",
	"gossip": "home",
	"delivery": "box",
	"order": "coin",
	"journal": "list",
	"give_back": "favor",
	"steal": "alert",
	"portrait": "day",
	"album": "day",
	"random": "dice",
	"room0": "plant",
	"room1": "music",
	"room2": "palette",
	"room3": "orbit",
	"room4": "phones",
	"fan": "fan",
	"robot": "robot",
	"boxes": "box",
	"plugs": "plugs",
	"pack": "box",
	"borrow": "favor",
	"sleep": "moon",
	"visit_one": "fan",
	"visit_two": "fan",
	"rest": "music",
	"move": "car",
	"pay": "coin",
	"minigame": "wc",
	"window": "wind",
	"leak": "drop",
	"drain": "drop",
	"ask": "chat",
	"call": "favor",
	"trade": "time",
	"join": "favor",
	"new": "key",
	"resume": "home",
	"wash": "wash",
	"swap": "favor",
	"clean": "dust",
	"quiet": "moon",
	"manual": "list",
	"settings": "list",
	"map": "map",
	"agree": "favor",
	"off": "cold",
	"stay": "day",
	"leave": "key"
}
const STATS := {"hp": "heart", "calm": "happy", "money": "coin", "favors": "favor", "dirt": "dust"}
const StickerLibrary = preload("res://scripts/ui/stickers.gd")
var stickers := StickerLibrary.new()
var floor_map := preload("res://scripts/map/map_view.gd").new()
var styles := {}
var previous := {}
var last_lease
var changes := {}
var effect_start := 0
var phone := preload("res://scripts/ui/phone.gd").new()
var game
var font: SystemFont
var buttons := []
var heading := ""
var lines := []
var options := []
var stats := []
var title_font: SystemFont
var shade := GradientTexture2D.new()
var edges := GradientTexture2D.new()


func _ready():
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	title_font = font.duplicate()
	title_font.font_weight = 950
	shade.width = 1024
	shade.gradient = Gradient.new()
	shade.gradient.colors = PackedColorArray([Color("092029f2"), Color("102b2fc9"), Color("0c242600")])
	shade.gradient.offsets = PackedFloat32Array([0, 0.34, 1])
	edges.width = 512
	edges.height = 512
	edges.fill = GradientTexture2D.FILL_RADIAL
	edges.fill_from = Vector2(0.5, 0.5)
	edges.fill_to = Vector2(1, 1)
	edges.gradient = Gradient.new()
	edges.gradient.colors = PackedColorArray([Color("1e142e00"), Color("170e2a10"), Color("140e23cf")])
	edges.gradient.offsets = PackedFloat32Array([0, 0.47, 1])


func block(rect: Rect2, c: Color, r := 16, shadow := false):
	if rect.size.x <= 0 or rect.size.y <= 0:
		return
	var key := Vector3i(c.to_rgba32(), r, int(shadow))
	if not styles.has(key):
		var style := StyleBoxFlat.new()
		style.bg_color = c
		style.set_corner_radius_all(r)
		if shadow:
			style.shadow_color = Color("0d222a55")
			style.shadow_size = 8
			style.shadow_offset = Vector2(1, 6)
		styles[key] = style
	draw_style_box(styles[key], rect)


func icon(id: String, x: float, y: float, d: float, alpha := 1.0):
	var tex: Texture2D = stickers.atlas[id]
	draw_texture_rect(tex, Rect2(roundf(x - d / 2), roundf(y - d / 2), d, d), false, Color(1, 1, 1, alpha))


func panel(rect: Rect2, fill := PANEL, r := 22, edge := OUTLINE):
	block(Rect2(rect.position + Vector2(0, 3), rect.size), edge, r, true)
	block(rect, edge, r)
	block(rect.grow(-2), fill, r - 2)
	draw_line(
		rect.position + Vector2(r, 3), rect.position + Vector2(rect.size.x - r, 3), Color("ffffff34"), 1.5
	)


func cap(x: float, y: float, key: String, w := 30.0, tint := MILK):
	block(Rect2(x, y - 12, w, 29), Color("869da1"), 7)
	block(Rect2(x, y - 14, w, 28), tint, 7)
	txt(x + w / 2, y + 6, key, 16, INK, true, true)


func track_stats():
	var state = game.state
	if state != last_lease:
		previous.clear()
		changes.clear()
		last_lease = state
	var delta_stats := {}
	for name_ in STATS:
		var value: int = state.get(name_)
		if previous.has(name_) and value != previous[name_]:
			delta_stats[name_] = value - previous[name_]
		previous[name_] = value
	if not delta_stats.is_empty():
		changes = delta_stats
		effect_start = Time.get_ticks_msec()


func txt(x: float, y: float, s: String, px := 20, c := MILK, center := false, heavy := false, limit := 0.0):
	var face := title_font if heavy else font
	var w := face.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	while limit > 0 and w > limit and px > 13:
		px -= 1
		w = face.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	draw_string(
		face,
		Vector2(roundf(x - w * 0.5 if center else x), roundf(y)),
		s,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		px,
		c
	)


func button(rect: Rect2, title: String, id: String, enabled := true, primary := false, detail := ""):
	var hover := rect.has_point(get_local_mouse_position())
	buttons.append([rect, id, enabled])
	var active := hover and enabled
	var selected: bool = game.screen == "settings" and id == ("en" if Lang.english else "zh")
	var fill := (SUN if primary or selected else Color("e0efe7")) if enabled else Color("eae6db")
	if active:
		fill = MINT
	var text_color := INK if enabled else Color("76756d")
	if active:
		rect.position.y -= 2
	block(
		Rect2(rect.position + Vector2(0, 3), rect.size),
		(
			Color("c29439")
			if (primary or selected) and enabled and not active
			else Color("a0bbae") if enabled else Color("dbd3c6")
		),
		14
	)
	block(rect, fill, 14)
	var p := rect.position
	block(Rect2(p.x + 12, p.y + 10, 30, 30), INK if enabled else text_color, 9)
	txt(p.x + 27, p.y + 31, str(buttons.size()), 17, MILK, true)
	var tx := p.x + 56
	if id in BUTTON_ICONS:
		icon(BUTTON_ICONS[id], p.x + 72, p.y + 25, 37, 1.0 if enabled or game.screen == "shop" else 0.58)
		tx += 43
	if game.screen == "rally" and not detail.is_empty():
		txt(tx, p.y + 32, title, 19, text_color, false, true, 214)
		txt(tx + 222, p.y + 32, detail, 16, SEA, false, false, rect.end.x - tx - 264)
	elif game.screen == "rooms" and id != "random":
		txt(tx, p.y + 33, title, 20, text_color, false, true, 139)
		txt(tx + 145, p.y + 32, detail, 17, SEA, false, false, rect.end.x - tx - 188)
	elif game.screen == "shop" and id != "play":
		txt(tx, p.y + 32, title, 19, text_color, false, false, rect.end.x - tx - 150)
		var right := rect.end.x - 90
		var owned := detail == Lang.t("已购买")
		block(Rect2(right - 48, p.y + 9, 96, 32), INK if enabled else Color("d6d1c5"), 16)
		if owned:
			txt(right, p.y + 31, Lang.t("已购买"), 16, SEA, true)
		else:
			icon("coin", right - 27, p.y + 25, 25)
			txt(right + 12, p.y + 32, detail, 18, SUN if enabled else Color("98482c"), true, true)
	else:
		var cost := option_duration(id)
		txt(tx, p.y + 32, title, 20, text_color, false, false, rect.end.x - tx - (158 if cost else 55))
		if cost:
			txt(
				rect.end.x - 98,
				p.y + 32,
				Lang.t("%d 分钟") % cost,
				17,
				SEA if enabled else text_color,
				true,
				true
			)
	if selected:
		icon("check", rect.end.x - 31, p.y + 25, 32)
	elif enabled:
		draw_polyline(
			PackedVector2Array(
				[
					p + Vector2(rect.size.x - 31, 19),
					p + Vector2(rect.size.x - 25, 25),
					p + Vector2(rect.size.x - 31, 31)
				]
			),
			INK,
			2.5,
			true
		)


func click(pos: Vector2):
	if game.screen == "guide" and floor_map.click(pos):
		return
	for i in buttons.size():
		if buttons[i][0].has_point(pos):
			choose(i)
			return


func option_duration(id: String) -> int:
	return game.state.duration({"minigame": "plunge", "pack": "packed"}.get(id, id))


func choose(i: int):
	if i < 0 or i >= buttons.size():
		return
	if buttons[i][2]:
		game.select(buttons[i][1])
		return
	var s = game.state
	var id: String = buttons[i][1]
	var cost := option_duration(id)
	if id in s.Watch.BOOKING and s.minute + cost >= s.MIDNIGHT:
		game.notify(Lang.t("要留 15 分钟约人，还得来得及走到开关前。"))
	elif id == "cover_shift":
		game.notify(Lang.t("明早已经答应替班了。"))
	elif cost > 0 and s.minute + cost > s.MIDNIGHT:
		game.notify(Lang.t("这件事要 %d 分钟，今晚来不及了。") % cost)
	elif id in ["book_cover", "visit_one", "visit_two", "agree", "quiet", "call", "borrow"]:
		game.notify(Lang.t("这得花 %d 人情。你现在有 %d。") % [2 if id == "visit_two" else 1, s.favors])
	elif id == "portrait":
		game.notify(Lang.t("再认识一位室友吧。得和两位不同的人深聊过。"))
	elif id == "order" and "meal" in s.used:
		game.notify(Lang.t("今晚已经吃过了，明天再点吧。"))
	elif id in ["pay", "order"] or (id in ["fan", "robot", "plugs", "boxes"] and not s.get(id)):
		game.notify(Lang.t("零钱不够。帮忙挪车能赚 $5。"))


func delta_label(amount: Vector2i) -> String:
	if amount.x == 0:
		return Lang.t("心态 %+d") % amount.y
	if amount.y == 0:
		return Lang.t("健康 %+d") % amount.x
	return Lang.t("健康 %+d  心态 %+d") % [amount.x, amount.y]


func overnight_meter(id: String, label: String, value: int, change: int) -> Array:
	var after := clampi(value + change, 0, 100)
	var tint := RED if after < value else MINT if after > value else MILK
	return [id, label, "%d→%d" % [value, after], tint]


func bed_receipt(s, cost: Vector2i) -> Array:
	var result: Array = [
		Lang.t("合租疲劳 %d 点，早睡抵 %d 点。比 22:00 每早睡一小时抵一点。") % [s.fatigue(), s.fatigue() - s.sleep_debit()]
	]
	if s.guest_nights:
		result.append(Lang.t("今晚睡在 %s，和室友共用风扇。") % Lang.t(s.ROOMS[s.sleeping_room()]))
	var details: Array[String] = []
	var terms: Dictionary = s.night_terms()
	for name_ in terms:
		var delta := delta_label(terms[name_])
		if Lang.english:
			delta = delta.replace("Health", "HP")
		details.append(Lang.t(name_) + "  " + delta)
	for i in range(0, details.size(), 2):
		result.append("   ·   ".join(details.slice(i, i + 2)))
	if s.reaction in [1, 2]:
		result.append(Lang.t("客厅传来一点动静。先听听，今晚的温度可能会变。"))
	elif s.hp + cost.x <= 0 or s.calm + cost.y <= 0:
		var loss := (
			Lang.t("健康和心态")
			if s.hp + cost.x <= 0 and s.calm + cost.y <= 0
			else (Lang.t("健康") if s.hp + cost.x <= 0 else Lang.t("心态"))
		)
		result.append(Lang.t("注意！现在入睡，%s会归零，会提前退租。") % loss)
	if s.sleeping_room() == 4:
		if s.carpet == s.Carpet.FLOODED:
			result.append(Lang.t("帮手已经到了，还得一起把积水清掉。") if s.helper else Lang.t("积水还在。按 P 找人搭手，再来地毯旁清理。"))
		elif s.carpet == s.Carpet.DAMP:
			result.append(
				(
					Lang.t("冷气开到明早，地毯就干了。")
					if s.ac
					else Lang.t("还要开 %d 分钟冷气，或开着过夜。") % ceili(s.DRY_MINUTES - s.drying_minutes)
				)
			)
		elif "blower" in s.used and not s.ac:
			result.append(Lang.t("刚才那阵风机声还在耳边。明天可以提前跟楼上商量。"))
	if s.day < 40:
		if s.stock and s.hp + cost.x > 0 and s.calm + cost.y > 0:
			var safe: bool = "safe" in s.used or s.away()
			result.append(
				(
					Lang.t("次日早餐另算  ")
					+ delta_label(s.breakfast_gain())
					+ (Lang.t("，已放好。") if safe else Lang.t("，有 %d%% 被扔。") % s.toss_percent())
				)
			)
			if not safe and s.calm + cost.y <= s.TOSS_PENALTY:
				result.append(Lang.t("注意！如果早餐被扔，心态会归零。"))
		if s.debt:
			result.append(Lang.t("明天替班，18:00 才能回家。"))
	return result


func append_wrapped(line: String):
	var continuation := ""
	while not line.is_empty():
		var split_at := line.length()
		while (
			split_at > 1
			and (
				font.get_string_size(continuation + line.left(split_at), HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x
				> 604
			)
		):
			split_at -= 1
		if split_at < line.length():
			if Lang.english:
				var space := line.rfind(" ", split_at)
				if space > 0:
					split_at = space
			elif line[split_at] in ["，", "。", "！", "？", "、"]:
				split_at -= 1
		lines.append(continuation + line.left(split_at))
		line = line.substr(split_at).strip_edges()
		continuation = "        "


func report_lines() -> Array:
	var s = game.state
	var meter = s.meter
	var count: int = meter.watches + int(s.guarding())
	var wins: int = meter.wins + int(s.guarding() and "ac" in s.used)
	var shaded: int = meter.shaded + int(s.blind)
	var version := str(ProjectSettings.get_setting("application/config/version"))
	var outcome := Lang.t(s.ending) if not s.ending.is_empty() else Lang.t("租约进行中")
	return [
		Lang.t("北郊 86°F") + "   v" + version + "    /    " + Lang.t(s.ROOMS[s.room]),
		Lang.t("第 %d 天") % s.day + "   " + s.clock_text() + "    /    " + outcome,
		Lang.t("健康 %d    心态 %d    被抓 %d 次") % [s.hp, s.calm, s.caught],
		Lang.t("从第 %d 天起，含今天，拉窗帘 %d 天。") % [meter.since, shaded],
		Lang.t("守开关 %d 天，成功掩护开机 %d 天，错过掩护 %d 次。") % [count, wins, meter.misses],
		Lang.t("最有意思的一刻是什么？"),
		Lang.t("哪一步没看懂，或觉得不公平？当时你想怎么做？")
	]


func refresh():
	track_stats()
	buttons.clear()
	options.clear()
	lines.clear()
	stats.clear()
	var s = game.state
	if game.screen in StoryPanel.SCREENS:
		StoryPanel.fill(self, game, s)
	match game.screen:
		"rally":
			TeamPanel.plan(self, s)
		"guide":
			floor_map.open(game.floor_id())
		"rooms":
			heading = Lang.t("选一把房间钥匙")
			lines = [Lang.t("每天回家从这间房开始。按 Esc 返回。")]
			options = [[Lang.t("抽签入住     ·     随机一间"), "random"]]
			var descriptions := [
				Lang.t("面向花园，靠厨房"),
				Lang.t("能看到车道，靠卫生间"),
				Lang.t("日照很足，画架旁晒得到太阳"),
				Lang.t("阁楼视野，正对树梢"),
				Lang.t("独住一层，旁边是洗衣房")
			]
			for i in 5:
				options.append([Lang.t(s.ROOMS[i]), "room%d" % i, true, descriptions[i]])
		"window":
			heading = Lang.t("推开窗看看   /   ") + Lang.t(s.WEATHER[s.weather])
			lines = [
				[
					Lang.t("树叶在动。开窗可缓解 3°F 的闷热。"),
					Lang.t("一丝风都没有。开窗也不会凉快。"),
					Lang.t("风很凉，隔壁在唱歌。开窗降 3°F，噪声 −3 心态。"),
					Lang.t("雨打在窗上。开窗不能降温。"),
					Lang.t("外面下着暴雨。开窗不能降温。")
				][s.weather],
				Lang.t("这间房夜里预计 %d°F。制冷时窗户的效果暂停。") % s.own_room_temp(true)
			]
			if s.room == 4:
				lines = [Lang.t("小窗正对车道。开窗能听见外面的动静。"), Lang.t("地下室本来就凉快。风机启动后，这里会很吵。")]
			if s.guest_nights:
				lines.append(Lang.t("今晚借宿。这里的窗户和窗帘只影响自己的房间。"))
			options = [[Lang.t("关上窗户") if s.window_open else Lang.t("打开窗户"), "window"]]
			if s.room != 4:
				options.append(
					(
						[Lang.t("拉开窗帘") if s.blind else Lang.t("用长尾夹夹紧窗帘"), "blind"]
						if s.clip
						else [Lang.t("捡起窗台上的长尾夹"), "clip"]
					)
				)
			options.append([Lang.t("离开窗边"), "play"])
		"knock":
			var i: int = game.house.people.answering
			heading = Lang.t(s.ROOMS[i]) + "    /    " + Lang.t(s.NEIGHBORS[i])
			if s.has_offer() and i == s.fan_host():
				lines = [Lang.t("风扇到了！凉席铺在这儿，要不要凑合一两晚？"), Lang.t("每晚 1 人情。只能约一次，今晚开始。")]
				options = [
					[Lang.t("借住一晚"), "visit_one", s.available("visit_one")],
					[Lang.t("借住两晚"), "visit_two", s.available("visit_two")]
				]
				if s.day == 40:
					options.pop_back()
					lines = [Lang.t("最后一晚了，要来吹吹风扇吗？只要 1 人情。")]
			elif i == 4 and (s.discovered or s.carpet == s.Carpet.FLOODED):
				lines = [Lang.t("怎么啦？在门口说就行。")]
				if s.carpet == s.Carpet.FLOODED:
					options.append([Lang.t("暴雨积水，查看求助"), "leak"])
				if s.discovered:
					options.append([Lang.t("聊聊空调"), "tenant"])
			else:
				lines = [Lang.t(s.stories.greeting(s, i))]
			StoryPanel.talk_option(self, s)
			options.append([Lang.t("晚点再聊"), "play"])
		"coord":
			var ally := Lang.t(s.NEIGHBORS[s.cover_person()])
			heading = Lang.t("室友小群") + "    /    " + ally
			lines = [
				Lang.t("我拿电费单去找她。你在温控器前按 Q，听到信号再动手。"),
				Lang.t("她只会转开 5 秒。连续按住左键或 E 满 2.1 秒。"),
				Lang.t("只掩护一次，取消或超时都要重新约。")
			]
			if "booked" in s.used:
				options = [[Lang.t("去找温控器"), "play"]]
			else:
				options = [[Lang.t("请室友帮忙    ·    1 人情"), "book_cover", s.available("book_cover")]]
				if s.day < 40:
					options.append(
						[Lang.t("明早替班    ·    明天 18:00 回家"), "cover_shift", s.available("cover_shift")]
					)
			options.append([Lang.t("返回群聊"), "phone"])
		"phone":
			heading = Lang.t("北郊温馨大家庭   /   群聊")
			lines = [
				(
					Lang.t("今晚  ·  ")
					+ Lang.t(s.WEATHER[s.weather])
					+ (Lang.t("    /    明早面试，记得洗衬衫") if s.wash_due else "")
				)
			]
			if s.has_offer():
				lines.append(Lang.t("借宿  ·  去 %s 敲门，问问能不能一起吹风扇。") % Lang.t(s.ROOMS[s.fan_host()]))
			elif s.guest_nights:
				lines.append(Lang.t("借宿  ·  %s，还能住 %d 晚。") % [Lang.t(s.ROOMS[s.fan_host()]), s.guest_nights])
			if s.guarding() and s.can_touch_switch():
				options.append(
					[Lang.t("查看掩护约定") if "booked" in s.used else Lang.t("室友小群    ·    约人打掩护"), "coord"]
				)
			if s.carpet != s.Carpet.DRY:
				options.append(
					[
						(
							"B01   ·   "
							+ (Lang.t("暴雨积水，查看求助") if s.carpet == s.Carpet.FLOODED else Lang.t("查看地毯情况"))
						),
						"leak"
					]
				)
			if s.quiet_request_possible():
				options.append(
					[
						Lang.t("请楼上关掉空调    ·    1 人情") if s.ac else Lang.t("请楼上今晚别开空调    ·    1 人情"),
						"quiet",
						s.available("quiet")
					]
				)
			elif s.room != 4 and s.discovered and not s.agreed:
				options.append([Lang.t("跟 B01 商量今晚的空调    ·    1 人情"), "agree", s.available("agree")])
			if s.available("lookout"):
				options.append([Lang.t("室友小群    ·    请人望风"), "lookout"])
			var invite: Dictionary = s.stories.invitation(s)
			if not invite.is_empty():
				options.append([Lang.t("今晚限定    ") + Lang.t(invite.title), "invite"])
			if "receipt" in s.stories.found:
				options.append([Lang.t("北岸面馆") + "    " + s.stories.NUMBER, "delivery"])
			options.append([Lang.t("合租手记    %d / 4") % s.stories.found.size(), "journal"])
			options.append([Lang.t("收起手机"), "play"])
		"leak", "carpet":
			heading = "B01   /   " + (Lang.t("窗井又漫水了") if s.carpet == s.Carpet.FLOODED else Lang.t("地毯还没干"))
			lines = [
				(
					Lang.t("窗井渗进来的水泡透了地毯。拖得越久，越难睡着。")
					if s.damp_nights == 0
					else Lang.t("地毯已经湿了 %d 晚。潮气越重，住在这里越难睡。") % s.damp_nights
				)
			]
			if s.carpet == s.Carpet.FLOODED:
				lines.append(Lang.t("得两个人一起把水挤掉。光开空调没有用。"))
				if s.helper:
					lines.append(Lang.t("人已经到了。去 B01 对准地毯按 E，一起清积水。"))
					if game.screen == "carpet":
						options.append(
							[
								Lang.t("一起清积水") + (Lang.t("，获得 1 人情") if s.room != 4 else ""),
								"drain",
								s.available("drain")
							]
						)
				elif s.room == 4:
					lines.append(Lang.t("你有 %d 次人情。也可以替别人顶班，明天晚回家两小时。") % s.favors)
					options = [
						[Lang.t("在群里问谁有空     免费"), "ask", s.available("ask")],
						[Lang.t("请室友来帮忙     1 人情"), "call", s.available("call")],
						[Lang.t("答应明早替班     明天 18:00 回家"), "trade", s.available("trade")]
					]
					if s.day == 40 or s.debt:
						options.pop_back()
						lines[-1] = Lang.t("你有 %d 次人情。") % s.favors
				elif "decline" not in s.used:
					options = [[Lang.t("我去帮忙     清完 +1 人情"), "join"], [Lang.t("今天来不了"), "decline"]]
				else:
					lines.append(Lang.t("B01 正在联系其他室友。"))
			else:
				lines.append(Lang.t("还要开 %d 分钟冷气，或开着过夜。") % ceili(s.DRY_MINUTES - s.drying_minutes))
				lines.append(Lang.t("趁睡前吹干，就能早点关机。小风扇和开窗不管用。"))
			options.append([Lang.t("回到屋里"), "play"])
		"tenant":
			heading = Lang.t("B01   /   住在风机旁的人")
			lines = [
				Lang.t("「你们那儿是微风，我那儿是飞机起飞。」"),
				Lang.t("花 1 人情帮他换到沙发，今晚他就不动开关了。"),
				Lang.t("如果空调已经停了，可以回一楼温控器重新启动。")
			]
			options = [[Lang.t("帮他换个地方睡     1 人情"), "agree", s.available("agree")], [Lang.t("先回去"), "play"]]
			if s.agreed:
				lines = [Lang.t("「我去沙发睡，今晚开关归你。」")]
				options = [[Lang.t("先回去"), "play"]]
		"unit":
			heading = Lang.t("地下室   /   中央风机")
			lines = [
				Lang.t("金属风管一直通到 B01 床头。"), Lang.t("叶轮轰隆隆地转，站在这里连脚步声都听不清。") if s.ac else Lang.t("机器安静得像个旧柜子。")
			]
			if s.quiet_request_possible():
				options.append(
					[
						Lang.t("请楼上关掉空调    ·    1 人情") if s.ac else Lang.t("请楼上今晚别开空调    ·    1 人情"),
						"quiet",
						s.available("quiet")
					]
				)
			options.append([Lang.t("离开"), "play"])
		"cooling":
			heading = Lang.t("温控器   /   74°F")
			lines = [Lang.t("一楼正在制冷。关掉后，整栋房子都会停机。")]
			options = [[Lang.t("保持制冷"), "play"], [Lang.t("关闭中央空调"), "off"]]
		"wash":
			heading = Lang.t("洗衣房   /   还有一筐衣服")
			lines = [
				Lang.t("明早面试。洗好衬衫过夜心态 +5，没洗则 −4。") if s.wash_due else Lang.t("明天没有特别的安排。"),
				Lang.t("室友想请你收衣服。作为交换，他帮你洗衬衫。")
			]
			options = [
				[Lang.t("自己洗     ") + delta_label(s.WASH), "wash", s.available("wash")],
				[Lang.t("互相帮忙     明天 +1 人情") if s.day < 40 else Lang.t("互相收衣服"), "swap", s.available("swap")],
				[Lang.t("先放着"), "play"]
			]
			if s.laundry:
				lines = [Lang.t("衬衫已经洗好了。")]
				options = [[Lang.t("离开"), "play"]]
		"settings":
			heading = Lang.t("设置") + "   /   " + Lang.t("语言")
			lines = [Lang.t("切换后立即生效，自动记住你的选择。")]
			options = [["简体中文", "zh"], ["English", "en"], [Lang.t("返回"), game.settings_return]]
		"report":
			heading = Lang.t("试玩记录")
			lines = report_lines()
			lines.append(Lang.t("只复制上面的文字，不含群聊内容。游戏不会自动发送。"))
			options = [
				[Lang.t("复制试玩记录"), "copy_report"],
				[Lang.t("返回"), "pause" if s.ending.is_empty() else "ending"]
			]
		"pause":
			heading = Lang.t("休息一下")
			lines = [
				Lang.t("已自动保存每次行动。探索时可以随时按 Esc 暂停。"), Lang.t("使用 Godot Engine  ·  godotengine.org/license")
			]
			options = [
				[Lang.t("继续游戏"), "play"],
				[Lang.t("设置  /  Settings"), "settings"],
				[Lang.t("试玩记录"), "report"],
				[Lang.t("配合记录"), "badges"],
				[Lang.t("重新入住"), "playagain"],
				[Lang.t("保存并退出"), "quit"]
			]
		"confirm", "playagain":
			heading = Lang.t("重新入住？")
			lines = [Lang.t("开始新租约会覆盖当前存档。")]
			options = [
				[Lang.t("保留存档，返回"), "title" if game.screen == "confirm" else "pause"],
				[Lang.t("确认从第 1 天开始"), "new"]
			]
		"manual":
			heading = Lang.t("合租手册   /   第 %d 天") % s.day
			lines = [
				Lang.t("16:00 回家。现实 1 秒过 1 分钟，地图和菜单暂停。"),
				Lang.t("亮闪闪的小物件可以拾取。按 P 翻手记、查线索。"),
				Lang.t("和室友深聊有机会获得人情，每晚一次。"),
				Lang.t("按 P 看电表。疑点满格后，先在小群约人，再去开关前按 Q。"),
				Lang.t("健康影响脚步和预警，心态决定疏通绿区。"),
				Lang.t("任一项归零就得提前退房。"),
				Lang.t("午夜自动入睡。早睡能抵疲劳，床边按 E 可预览。"),
				Lang.t("一楼温控器影响全屋。晴天下午二楼最晒。"),
				Lang.t("第 30 晚可以搬走，住满 40 晚有额外结局。"),
				Lang.t("WASD 移动    E 互动    Tab 地图    P 群聊    B 购物")
			]
			options = [[Lang.t("回地图"), "map"], [Lang.t("继续游戏"), "play"]]
		"shop":
			heading = Lang.t("室友代购")
			lines = [
				Lang.t("购物随时都行。每周收到 $12，帮室友挪车赚 $5。"),
				Lang.t("风扇和停机余凉都能减半热损耗，不能叠加。"),
				Lang.t("机器人每晚清理 %d 点脏乱。阿姨出门旅行时仍要打扫。") % s.ROBOT_POWER
			]
			options = [
				[Lang.t("小风扇"), "fan", s.available("fan"), Lang.t("已购买") if s.fan else "$%d" % s.FAN],
				[
					Lang.t("扫地机器人"),
					"robot",
					s.available("robot"),
					Lang.t("已购买") if s.robot else "$%d" % s.ROBOT
				],
				[Lang.t("耳塞   ·   减轻噪声"), "plugs", s.available("plugs"), Lang.t("已购买") if s.plugs else "$3"],
				[
					Lang.t("扁饭盒   ·   把三格变两格"),
					"boxes",
					s.available("boxes"),
					Lang.t("已购买") if s.boxes else "$5"
				],
				[Lang.t("再想想"), "play"]
			]
		"wc":
			heading = Lang.t("今天轮到你了")
			lines = [
				Lang.t("指针进入绿区时按空格。心态越低，绿区越窄。"),
				Lang.t("完美疏通  ") + delta_label(s.PERFECT) + Lang.t("      普通  ") + delta_label(s.PLUNGE),
				Lang.t("没处理就睡觉，群里的催促会让心态 -10。")
			]
			options = [
				[Lang.t("拿起马桶塞"), "minigame", s.available("plunge")],
				[Lang.t("转给阿姨 $10"), "pay", s.available("pay")],
				[Lang.t("先撤"), "play"]
			]
		"bed":
			heading = Lang.t("今晚能睡个好觉吗？")
			var cost: Vector2i = s.night_cost()
			stats = [
				[
					"cold" if s.bedroom_temp() <= 77 else "hot",
					Lang.t("卧室夜温"),
					"%d°F" % s.bedroom_temp(),
					SKY if s.bedroom_temp() <= 77 else WARM
				],
				overnight_meter("heart", Lang.t("健康"), s.hp, cost.x),
				overnight_meter("happy" if cost.y >= 0 else "worry", Lang.t("心态"), s.calm, cost.y),
				["dust", Lang.t("脏乱"), str(s.dirt), WARM]
			]
			lines = bed_receipt(s, cost)
			var sleep_text := Lang.t("睡到明天") if s.day not in [30, 40] else Lang.t("睡觉并结算租约")
			if s.guest_nights:
				sleep_text = Lang.t("去 %s 睡凉席") % Lang.t(s.ROOMS[s.fan_host()])
			if s.reaction in [1, 2]:
				sleep_text = Lang.t("听听客厅的动静")
			elif s.hp + cost.x <= 0 or s.calm + cost.y <= 0:
				sleep_text = Lang.t("仍然入睡     将提前退租")
			options = [
				[sleep_text, "sleep"],
				[Lang.t("听歌休息     ") + delta_label(s.REST), "rest", s.available("rest")],
				[Lang.t("先起来"), "play"]
			]
		"meal":
			heading = Lang.t("冰箱里的一小格")
			lines = [Lang.t("这顿饭  ") + delta_label(s.MEAL) + Lang.t("。每天做一次。")]
			if s.day < 40:
				lines.append(
					(
						Lang.t("明早小份  ")
						+ delta_label(s.BREAKFAST)
						+ Lang.t("     大份  ")
						+ delta_label(s.LARGE_BREAKFAST)
					)
				)
				lines.append(
					(
						Lang.t("阿姨在澳洲，没人清冰箱。")
						if s.away()
						else Lang.t("大份越界有 %d%% 被扔，心态 −%d。借位能保住大份。") % [s.toss_percent(), s.TOSS_PENALTY]
					)
				)
			else:
				lines.append(Lang.t("今晚就退房，不用再留早餐了。"))
			options = [[Lang.t("只吃这顿"), "meal", s.available("meal")]]
			if s.day < 40:
				options.append([Lang.t("再装一份，试着放进冰箱"), "pack", s.available("extra")])
				options.append([Lang.t("借格子放大份     1 人情"), "borrow", s.available("borrow")])
				options.append([Lang.t("给饭盒贴上名字     免费"), "tag", s.available("tag")])
			options.append([Lang.t("关上冰箱"), "play"])
			if "meal" in s.used:
				lines = [Lang.t("早餐已经装好了。") if s.stock else Lang.t("今天吃过了，明天再做吧。")]
				var can_label: bool = s.stock and "safe" not in s.used and not s.tag
				options = options.slice(-2 if can_label else -1)
		"drive":
			heading = Lang.t("又要挪车了")
			stats = [
				["heart", Lang.t("健康"), "−2", RED],
				["coin", Lang.t("油钱"), "+$5", SUN],
				["favor", Lang.t("人情"), "+1", LILAC]
			]
			lines = [Lang.t("室友  ·  哥们，能把车往前开两米吗？"), Lang.t("在温控器前按 Q 可以用人情换掩护。")]
			options = [[Lang.t("拿钥匙"), "move", s.available("move")], [Lang.t("假装没看见"), "play"]]
		"clean":
			heading = Lang.t("打扫客厅")
			stats = [
				["dust", Lang.t("脏乱"), "%d → %d" % [s.dirt, maxi(0, s.dirt - 35)], WARM],
				["heart", Lang.t("健康"), "−2", RED],
				["happy", Lang.t("心态"), "+3", MINT]
			]
			lines = [Lang.t("一扫能清掉 35 点脏乱，达到 45 就会影响休息。"), Lang.t("按现在的状态，明早脏乱会变成 %d。") % s.tomorrow_dirt()]
			if "clean" in s.used:
				lines[1] = Lang.t("今天已经扫过一遍了，明天再来吧。")
			options = [[Lang.t("打扫客厅"), "clean", s.available("clean")], [Lang.t("放回原位"), "play"]]
		"choice":
			heading = Lang.t("第 30 夜   /   钥匙可以还了")
			lines = [
				Lang.t("你已经可以自由搬走。再住十天，也许能看到不一样的夏天。"),
				Lang.t("今晚的分数   %d / 200。留下后，新的结算会取代它。") % s.score,
				Lang.t("第 31 天起，每晚合租疲劳升到 5 点。早点睡能抵消疲劳。")
			]
			options = [[Lang.t("再住十天"), "stay"], [Lang.t("现在退房，保留分数"), "leave"]]
		"ending":
			heading = Lang.t(s.ending)
			var arrested: bool = s.ending == s.stories.ARREST
			var bad: bool = s.hp == 0 or s.calm == 0 or arrested
			var story := Lang.t("你搬走那天，阿姨问新租客：「你怕热吗？」")
			if s.day == 40:
				story = Lang.t("新家第一晚。你把空调调到 74°F，第一次没回头。")
			if bad:
				story = Lang.t("群里最后一条消息是：「怎么不回话呢？」") if s.calm == 0 else Lang.t("这个夏天太难熬了。室友帮你收拾好了行李。")
			if s.ending == "潮湿的长夜":
				story = Lang.t("搬走那天，你还是没能把箱子里那股水霉味晾掉。")
			stats = [
				["day", Lang.t("入住"), Lang.t("%d 天") % s.day, SUN],
				["heart", Lang.t("健康"), str(s.hp), RED],
				["happy" if s.calm > 30 else "worry", Lang.t("心态"), str(s.calm), MINT],
				["aunt", Lang.t("被抓"), Lang.t("%d 次") % s.caught, WARM]
			]
			lines = [story, Lang.t("BAD END   /   提前离开") if bad else Lang.t("退房评分    %d / 200") % s.score]
			if arrested:
				lines = [
					Lang.t("猫眼外，蓝光照亮了走廊。室友报了警，工牌是涉密实验室的通行证。"),
					Lang.t("警察从你口袋里找到了那张卡。你因盗窃被捕了。"),
					Lang.t("BAD END   /   提前离开")
				]
			elif not bad and s.stories.portrait_day > 0:
				lines.insert(1, Lang.t("新租客发来一张照片。你们的合影旁边，又多了五张笑脸。"))
			if not bad:
				for i in s.NEIGHBORS.size():
					var note: String = s.stories.farewell(i)
					if note != "":
						lines.append(Lang.t(s.NEIGHBORS[i]) + "  ·  " + Lang.t(note))
			options = [
				[Lang.t("重新入住"), "new"],
				[Lang.t("试玩记录"), "report"],
				[Lang.t("配合记录"), "badges"],
				[Lang.t("退出游戏"), "quit"]
			]
	var raw_lines := lines
	lines = []
	for line in raw_lines:
		append_wrapped(line)
	queue_redraw()


func title():
	var x := size.x * 0.061
	var y := size.y * 0.5 - 215
	draw_texture_rect(shade, Rect2(0, 0, size.x * 0.65, size.y), false)
	block(Rect2(x, y, 320 if Lang.english else 263, 40), SUN, 20)
	icon("sun", x + 26, y + 20, 34)
	txt(x + 49, y + 27, Lang.t("芝加哥北郊   /   盛夏"), 19, INK)
	txt(x + 2, y - 26, Lang.t("根据真实事件改编。为使剧情合理，我们降低了现实的荒诞程度。"), 17, MILK, false, false, 736)
	var title_size := 76 if Lang.english else 96
	var title_width := title_font.get_string_size(Lang.t("北郊"), HORIZONTAL_ALIGNMENT_LEFT, -1, title_size).x
	for i in [1, 0]:
		var offset: int = i * 5
		txt(x - 4 + offset, y + 146 + offset, Lang.t("北郊"), title_size, MILK if i == 0 else INK, false, true)
		txt(
			x + title_width + 12 + offset,
			y + 146 + offset,
			"86°F",
			title_size - 2,
			SUN if i == 0 else INK,
			false,
			true
		)
	txt(x + 4, y + 202, Lang.t("一间合租房，一台不能开的空调。"), 25)
	txt(x + 4, y + 243, Lang.t("住满 30 天，或是再赌 10 天？"), 21, Color("fff0c3"))
	if game.saved:
		button(Rect2(x + 3, y + 274, 330, 51), Lang.t("继续租约"), "resume", true, true)
		button(Rect2(x + 3, y + 338, 330, 51), Lang.t("重新入住"), "confirm")
	else:
		button(Rect2(x + 3, y + 274, 330, 51), Lang.t("拎包入住"), "new", true, true)
		txt(x + 5, y + 428, Lang.t("第一人称   /   单人   /   自动存档"), 17)
	button(Rect2(x + 3, y + (402 if game.saved else 338), 330, 51), Lang.t("设置  /  Settings"), "settings")
	txt(
		x,
		size.y - 39,
		(
			Lang.t("AC  FIGHTING      /      合租生存日记      ·      v")
			+ ProjectSettings.get_setting("application/config/version")
		),
		15,
		MILK
	)


func wide() -> bool:
	return size.x >= 1250


func modal():
	var chat: bool = game.screen == "knock" or game.screen in game.CHAT
	draw_rect(Rect2(Vector2.ZERO, size), Color("09233222") if chat else Color("09233298"))
	var summary_h := 0 if stats.is_empty() else 84
	var fixed_height := 158.0 + options.size() * 61 + summary_h
	var spacing := minf(34.0, (size.y - fixed_height - 20) / maxi(1, lines.size()))
	var h := fixed_height + lines.size() * spacing
	var x := roundf((size.x - 680) / 2)
	var y := roundf((size.y - h) / 2)
	if chat:
		if wide():
			x = size.x - 730
		else:
			y = size.y - h - 22
	if wide() and (game.screen == "album" or (game.screen == "find" and game.keepsake == "photo")):
		x = size.x - 730
		Album.draw(self, game, game.screen == "find", x * 0.5)
	panel(Rect2(x, y, 680, h), MILK, 27)
	block(Rect2(x + 2, y + 2, 676, 87), INK, 24)
	draw_rect(Rect2(x + 2, y + 55, 676, 34), INK)
	draw_line(Vector2(x + 20, y + 89), Vector2(x + 660, y + 89), SUN, 3)
	draw_circle(Vector2(x + 53, y + 45), 29, MILK, true, -1, true)
	icon(MENU_ICONS.get(game.screen, "home"), x + 53, y + 45, 46)
	var title_size := 29 if heading.length() < 19 else 25
	var timed: bool = (
		game.screen
		in [
			"coord",
			"invite",
			"deep",
			"journal",
			"delivery",
			"wc",
			"bed",
			"drive",
			"clean",
			"wash",
			"meal",
			"carpet",
			"leak"
		]
	)
	txt(x + 101, y + 55, heading, title_size, MILK, false, true, 366 if timed else 414)
	if timed:
		icon("time", x + 501, y + 44, 29)
		txt(x + 550, y + 52, game.state.clock_text(), 20, SUN, true, true)
	if game.screen == "shop":
		block(Rect2(x + 509, y + 24, 141, 42), OUTLINE, 21)
		icon("coin", x + 538, y + 45, 34)
		txt(x + 596, y + 53, "$%d" % game.state.money, 23, SUN, true, true)
	elif game.screen not in ["ending", "choice", "rooms", "pause", "confirm", "playagain"]:
		cap(x + 597, y + 45, "Esc", 49)
	if not stats.is_empty():
		var w := 624.0 / stats.size()
		for i in stats.size():
			var st = stats[i]
			var left := x + 32 + i * w
			block(Rect2(left, y + 107, w - 8, 69), INK, 15)
			icon(st[0], left + 28, y + 141, 39)
			txt(left + 56, y + 132, st[1], 16, MILK, false, false, w - 70)
			txt(left + 56, y + 161, st[2], 22, st[3], false, true, w - 70)
	var start := y + summary_h + 126
	for i in lines.size():
		var danger: bool = lines[i].begins_with(Lang.t("注意！"))
		txt(x + 33, start + i * spacing, lines[i], 19, Color("ac322b") if danger else INK, false, danger, 613)
	var by := start + lines.size() * spacing + 2
	draw_dashed_line(Vector2(x + 33, by - 16), Vector2(x + 647, by - 16), Color("d3cdb8"), 1.5, 6)
	for i in options.size():
		var op = options[i]
		button(
			Rect2(x + 32, by + i * 61, 616, 50),
			op[0],
			op[1],
			op.size() == 2 or op[2],
			i == 0 and game.screen != "settings",
			op[3] if op.size() > 3 else ""
		)


func meter(y: float, label: String, value: int, tint: Color, symbol: String):
	var danger := value <= 25
	var pulse := 1.6 * sin(game.time * 4.0) if danger else 0.0
	icon(symbol, 56, y, 38 + pulse)
	txt(81, y + 7, label, 18, MILK, false, false, 62)
	var w := value * 1.29
	block(Rect2(149, y - 10, 133, 20), Color("0d2630"), 10)
	block(Rect2(151, y - 8, 129, 16), Color("3b5961"), 8)
	if value > 0:
		block(Rect2(151, y - 8, w, 16), tint.darkened(0.22), 8)
		block(Rect2(151, y - 8, w, 13), tint, 7)
		if w > 12:
			block(Rect2(157, y - 6, w - 12, 3), Color("ffffff55"), 2)
	for i in range(1, 4):
		draw_line(Vector2(151 + i * 32.25, y - 7), Vector2(151 + i * 32.25, y + 7), Color("172b3b59"), 2)
	txt(311, y + 8, str(value), 23, tint, true, true)
	if danger:
		icon("alert", 340, y, 22)


func effects():
	var elapsed: float = (Time.get_ticks_msec() - effect_start) * 0.001
	if changes.is_empty() or elapsed > 2.2:
		return
	var x := 25.0
	var y := 250.0 - 9.0 * minf(elapsed * 3, 1)
	for stat in changes:
		var delta_value: int = changes[stat]
		var good: bool = (delta_value > 0) != (stat == "dirt")
		var label := "%+d" % delta_value
		var w := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x + 48
		block(Rect2(x, y, w, 36), PANEL, 16, true)
		icon("worry" if stat == "calm" and delta_value < 0 else STATS[stat], x + 19, y + 18, 25)
		txt(x + 35, y + 25, label, 18, MINT if good else RED)
		x += w + 5


func banner(s: String, y: float, color := MILK, bg := PANEL, px := 20):
	var w := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x + 46
	block(Rect2((size.x - w) / 2, y - 31, w, 47), bg, 21, true)
	txt(size.x / 2, y, s, px, color, true)


func status():
	var s = game.state
	# Keep health, mood and spendable resources in the same corner.
	panel(Rect2(23, 23, 337, 151))
	icon("day", 56, 55, 35)
	txt(82, 64, Lang.t("第 %02d 天") % s.day, 24, MILK, false, true)
	var temp: int = game.local_temp()
	var tint := SKY if temp <= 77 else (WARM if temp < 90 else RED)
	block(Rect2(210, 35, 134, 40), Color("102c39"), 20)
	icon("cold" if temp <= 77 else "hot", 235, 54, 34)
	txt(291, 64, "%d°F" % temp, 25, tint, true, true)
	draw_line(Vector2(42, 83), Vector2(340, 83), Color("48636b"), 1.5)
	meter(105, Lang.t("健康"), s.hp, RED, "heart")
	meter(146, Lang.t("心态"), s.calm, MINT, "happy" if s.calm > 30 else "worry")
	panel(Rect2(23, 184, 337, 47), PANEL, 20)
	icon("time", 54, 207, 32)
	txt(111, 215, s.clock_text(), 23, RED if s.hour() >= 23 else SUN, true, true)
	draw_line(Vector2(165, 195), Vector2(165, 220), Color("57777b"), 1)
	icon("coin", 191, 207, 32)
	txt(213, 215, "$%d" % s.money, 20, SUN, false, true)
	draw_line(Vector2(273, 195), Vector2(273, 220), Color("57777b"), 1)
	icon("favor", 298, 207, 33)
	txt(333, 215, "×%d" % s.favors, 18, LILAC, true, true)
	effects()

	var top := size.x / 2
	var title_text: String = game.location()
	var place_len := font.get_string_size(title_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
	var weather: String = Lang.t(s.WEATHER[s.weather])
	var width := (
		place_len
		+ font.get_string_size(weather, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
		+ (266 if Lang.english else 218)
	)
	var left := roundf(top - width / 2)
	panel(Rect2(left, 23, width, 50), PANEL, 24)
	icon("pin", left + 27, 48, 29)
	txt(left + 48, 55, title_text, 18)
	var cut := left + place_len + 65
	draw_line(Vector2(cut, 36), Vector2(cut, 60), Color("526f79"), 2)
	icon("moon" if not s.daylight() else "sun", cut + 28, 48, 28)
	txt(
		cut + 48,
		55,
		Lang.t("夜里") if s.hour() >= 21 else Lang.t("傍晚") if s.hour() >= 18 else Lang.t("白天"),
		18,
		SUN
	)
	var weather_x := cut + (157 if Lang.english else 109)
	icon(WEATHER_ICONS[s.weather], weather_x, 48, 28)
	txt(weather_x + 19, 55, weather, 18, SKY if s.weather != 1 else WARM)
	checklist()
	if game.failed_save:
		banner(Lang.t("存档失败，请检查可写空间"), 151, RED)


func checklist():
	var s = game.state
	var x := size.x - 265
	panel(Rect2(x, 27, 241, 167), MILK, 21)
	block(Rect2(x + 2, 29, 237, 48), Color("ffde80"), 18)
	draw_rect(Rect2(x + 2, 56, 237, 21), Color("ffde80"))
	draw_set_transform(Vector2(x + 173, 28), 0.115)
	block(Rect2(-33, -8, 66, 17), Color("75d8bced"), 2)
	for i in 5:
		draw_line(Vector2(i * 12 - 29, 8), Vector2(i * 12 - 21, -8), Color("ffffff70"), 3)
	draw_set_transform(Vector2.ZERO)
	icon("list", x + 29, 52, 34)
	txt(x + 54, 61, Lang.t("今日合租"), 22, INK, false, true)
	var todo := int(s.chores) + int(s.parking)
	txt(x + 192, 60, Lang.t("%d 件待办") % todo if todo else Lang.t("已清空"), 16, SEA, true)
	for i in 2:
		var pending: bool = s.chores if i == 0 else s.parking
		var y := 97 + i * 36
		var label: String = (
			[Lang.t("厕所值日"), Lang.t("帮忙挪车")] if pending else [Lang.t("无需值日"), Lang.t("车道畅通")]
		)[i]
		icon("wc" if i == 0 else "car", x + 28, y, 31)
		txt(x + 54, y + 7, label, 18, INK if pending else SEA, false, false, 134)
		if pending:
			block(Rect2(x + 194, y - 10, 20, 20), Color("9cafa9"), 6)
			block(Rect2(x + 196, y - 8, 16, 16), MILK, 4)
		else:
			icon("check", x + 204, y, 25)
	draw_dashed_line(Vector2(x + 15, 152), Vector2(x + 226, 152), Color("d4c6a6"), 1.5, 5)
	icon("dust", x + 28, 172, 30)
	txt(x + 54, 178, Lang.t("脏乱"), 17, INK, false, false, 44)
	var dirt_tint := Color("ce8945") if s.dirt < 45 else Color("d44a37")
	block(Rect2(x + 101, 167, 76, 10), Color("e4dac2"), 5)
	if s.dirt:
		block(Rect2(x + 101, 167, 0.76 * s.dirt, 10), dirt_tint, 5)
	txt(x + 205, 179, str(s.dirt), 19, Color("985327") if s.dirt < 45 else Color("bf352b"), true, true)
	if s.carpet != s.Carpet.DRY:
		panel(Rect2(x, 207, 241, 46), Color("214760"), 19)
		var status_text := (
			Lang.t("地毯潮湿") if s.carpet == s.Carpet.DAMP else (Lang.t("两人到齐") if s.helper else Lang.t("地面积水"))
		)
		icon("drop", x + 26, 230, 31)
		txt(x + 48, 236, "B01  ·  " + status_text, 17, SKY)
		cap(x + 192, 229, "P", 31)


func play():
	var s = game.state
	var center := size / 2
	draw_circle(center, 6, Color("102c3ba6"))
	draw_circle(center, 3.3, MILK)
	if game.focus != "":
		var label: String = game.focus_label()
		var w := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x + 92
		var p := Vector2(center.x - w / 2, size.y * 0.61 - 24)
		panel(Rect2(p, Vector2(w, 52)), SUN, 25)
		block(Rect2(p.x + 10, p.y + 8, 36, 36), INK, 17)
		txt(p.x + 28, p.y + 34, "E", 21, MILK, true, true)
		txt(p.x + 58, p.y + 34, label, 21, INK)
	if game.message_time > 0:
		message(Lang.message(s.message))
	var x := 25.0
	var y := size.y - 49
	panel(Rect2(x, y - 25, 656, 50), PANEL, 20)
	x += 15
	for item in [
		["WASD", Lang.t("移动"), 66],
		["E", Lang.t("互动"), 30],
		["Tab", Lang.t("地图"), 44],
		["P", Lang.t("群聊"), 30],
		["B", Lang.t("购物"), 30],
		["Esc", Lang.t("暂停"), 43]
	]:
		cap(x, y, item[0], item[2])
		x += item[2] + 8
		txt(x, y + 6, item[1], 17, MILK, false, false, 51)
		if item[0] == "P" and s.chat.unread > 0:
			var pill := Vector2(x + 14, y - 23)
			block(Rect2(pill - Vector2(16, 11), Vector2(32, 22)), Color("ce4044"), 11)
			txt(pill.x, pill.y + 5, str(s.chat.unread), 14, MILK, true, true)
		x += 56
	if s.minute >= 1410:
		return
	if game.recap_time > 0:
		var recap := Lang.t("午夜入睡") if game.slept_at_midnight else Lang.t("一夜过去")
		banner(
			recap + "   ·   " + Lang.t("健康 %+d  心态 %+d") % [game.recap_change.x, game.recap_change.y],
			115,
			SKY
		)
	elif game.elapsed_hint_time > 0:
		banner(game.elapsed_hint, 115, SKY)
	elif s.wash_due and not s.shirt and s.available("swap"):
		banner(Lang.t("明天面试   ·   去地下室洗衬衫"), 115, SUN)


func message(body: String):
	var parts := body.split("  ·  ", true, 1)
	var who := parts[0] if parts.size() > 1 else Lang.t("合租日记")
	var content := parts[-1]
	var id: String = (
		{
			Lang.t("阿姨"): "aunt",
			Lang.t("室友"): "favor",
			"B01": "phones",
			Lang.t("合租群"): "chat",
			Lang.t("楼上"): "home",
			Lang.t("叔叔"): "key"
		}
		. get(who, "list")
	)
	var w := clampf(
		font.get_string_size(content, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x + 106, 286, size.x - 50
	)
	var p := Vector2(25, size.y - 169 + maxf(0, game.message_time - 5.8) * 42)
	panel(Rect2(p, Vector2(w, 80)), MILK, 23)
	draw_circle(p + Vector2(43, 40), 28, Color("ffe2ac") if id == "aunt" else Color("d3efe6"))
	icon(id, p.x + 43, p.y + 40, 48)
	txt(p.x + 82, p.y + 30, who, 16, SEA, false, true)
	txt(p.x + 82, p.y + 59, content, 19, INK, false, false, w - 100)


func timing():
	var s = game.state
	var x := size.x / 2
	var y := size.y - 237
	panel(Rect2(x - 346, y, 692, 209), PANEL, 26)
	if game.screen == "ac" and s.guarding():
		icon("alert", x - 296, y + 44, 49)
		txt(x - 256, y + 51, Lang.t("她正盯着开关。直接伸手一定会被抓。"), 23, RED, false, true, 563)
		draw_dashed_line(Vector2(x - 313, y + 79), Vector2(x + 313, y + 79), Color("608291"), 2, 7)
		var ready: bool = "booked" in s.used
		cap(x - 305, y + 115, "Q", 43, SUN)
		txt(
			x - 248,
			y + 122,
			Lang.t("叫室友过来。听到信号再按住左键或 E。") if ready else Lang.t("在室友小群里约人打掩护"),
			21,
			MILK,
			false,
			true,
			542
		)
		txt(x, y + 174, Lang.t("P  查看群聊      /      Esc  离开"), 18, SKY, true)
		return
	if game.screen == "ac":
		var danger: bool = game.alert or game.watching
		var cue := Lang.t("只听见冰箱的嗡嗡声。")
		if game.house.aunt.visible and (s.aunt_present() or not game.house.routine.route.is_empty()):
			var sounds: Array = (
				{
					"yoga": ["瑜伽垫窸窸窣窣…", "垫子忽然不响了。"],
					"kitchen": ["勺子在碗里打转。", "叮。勺子搁下了。"],
					"sweep": ["扫帚在地板上沙沙作响。", "扫帚停了。"],
					"walk": ["拖鞋啪嗒啪嗒…", "脚步声停了。"]
				}
				. get("walk" if not game.house.routine.route.is_empty() else s.activity(), ["", ""])
			)
			cue = Lang.t("她往这边看了。") if game.watching else Lang.t(sounds[int(game.alert)])
		if game.yoga_blind():
			cue = Lang.t("她转身拉伸了…")
		icon("alert" if danger else ("aunt" if s.aunt_present() else "cold"), x - 299, y + 41, 48)
		txt(x - 256, y + 50, cue, 25, RED if danger else MINT, false, true)
		var remain: float = maxf(0, game.HOLD - game.progress)
		icon("time", x + 201, y + 41, 30)
		txt(x + 264, y + 49, Lang.t("%.1f 秒") % remain, 22, SUN, true, true)
		block(Rect2(x - 313, y + 75, 626, 20), OUTLINE, 10)
		var distance := 620 * clampf(game.progress / game.HOLD, 0, 1)
		if distance > 0:
			block(Rect2(x - 310, y + 78, distance, 14), RED if danger else SKY, 7)
		icon("snow", x - 310 + distance, y + 85, 27)
		txt(x, y + 132, Lang.t("按住左键 2.1 秒开空调    /    松手装作看画    /    Esc 离开"), 20, MILK, true, false, 640)
		if s.aunt_present() and game.house.routine.route.is_empty():
			cap(x - 275, y + 171, "Q")
			txt(x - 231, y + 178, Lang.t("请室友掩护并开机"), 18, MILK, false, false, 157)
			icon("favor", x - 51, y + 171, 31)
			txt(x - 30, y + 178, "×%d" % s.favors, 19, LILAC)
		if game.can_rally():
			cap(x + 59, y + 171, "R", 30, SUN)
			txt(x + 104, y + 178, Lang.t("挡拆一波"), 18, SUN)
		else:
			icon("time", x + 118, y + 170, 29)
			txt(x + 140, y + 178, s.clock_text(), 18, SUN)
		if not s.aunt_present() or not game.house.routine.route.is_empty():
			txt(x - 215, y + 178, Lang.t("客厅目标温度 74°F"), 19, SKY)
	else:
		icon("wc", x - 181, y + 42, 46)
		txt(x + 18, y + 51, Lang.t("对准角度，压下去！"), 27, MILK, true, true)
		block(Rect2(x - 281, y + 82, 562, 24), Color("bd5a50"), 10)
		block(Rect2(x - 281 * s.tolerance(), y + 82, 562 * s.tolerance(), 24), MINT, 6)
		block(Rect2(x + 281 * sin(game.angle) - 6, y + 68, 12, 52), INK, 5)
		block(Rect2(x + 281 * sin(game.angle) - 4, y + 70, 8, 48), MILK, 4)
		txt(x, y + 153, Lang.t("指针进入绿区时按空格或左键    /    Esc 取消"), 20, MILK, true)
		icon("worry" if s.calm <= 30 else "happy", x - 145, y + 182, 25)
		txt(x + 8, y + 189, Lang.t("心态 %d    ·    心态越好，绿区越宽") % s.calm, 16, MINT, true, false, 270)


func conversation():
	var story: bool = game.screen == "story"
	var who := Lang.t(game.dialogue[game.line][0]) if story else Lang.t("室友")
	var words := Lang.t(game.dialogue[game.line][1]) if story else Lang.t("阿姨，披萨盒沾了油，算纸类还是厨余啊？")
	if not story and game.state.guarding():
		who = Lang.t(game.state.NEIGHBORS[game.state.cover_person()])
		words = Lang.t("阿姨，您看这张账单！这个月是不是抄错表了？")
	var x := (size.x - 890.0) / 2
	var y := size.y - 161
	panel(Rect2(x, y, 890, 127), PANEL, 25)
	icon("aunt" if who == Lang.t("阿姨") else "chat", x + 42, y + 37, 42)
	txt(x + 74, y + 46, who, 24, SUN, false, true)
	txt(x + 33, y + 92, words, 24, MILK, false, false, 825)
	if story:
		cap(x + 754, y + 37, "E")
		txt(x + 798, y + 44, Lang.t("继续"), 17, MILK)


func _draw():
	buttons.clear()
	if game.screen == "title":
		title()
	elif game.screen == "badges":
		TeamPanel.record(self, game.state)
	elif game.screen == "pickup":
		TeamPanel.live(self, game)
	elif game.screen == "phone":
		phone.draw(self, game.state)
	elif game.screen == "cover" and game.state.guarding() and game.cover_time >= game.SIGNAL:
		var x := size.x / 2
		var y := size.y - 172
		var left: float = maxf(0, game.SIGNAL + game.WINDOW - game.cover_time)
		panel(Rect2(x - 345, y, 690, 139), PANEL)
		icon("snow", x - 293, y + 43, 45)
		txt(x - 250, y + 51, Lang.t("现在！按住左键或 E 满 2.1 秒"), 23, MINT, false, true, 455)
		txt(x + 260, y + 50, Lang.t("%.1f 秒") % left, 22, SUN if left >= game.HOLD else RED, true, true)
		block(Rect2(x - 300, y + 78, 600, 19), OUTLINE, 10)
		if game.progress > 0:
			block(Rect2(x - 300, y + 78, 600 * game.progress / game.HOLD, 19), MINT, 10)
		block(Rect2(x - 300, y + 109, 600 * left / game.WINDOW, 6), SUN, 3)
	elif game.screen in ["story", "cover"]:
		conversation()
	elif game.screen == "guide":
		floor_map.draw(self)
	elif game.screen == "pack":
		fridge()
	elif game.screen in ["play", "ac", "plunge"]:
		var t: float = game.state.tension()
		if t > 0.0:
			draw_texture_rect(edges, Rect2(Vector2.ZERO, size), false, Color(1, 1, 1, t))
		status()
		if game.state.minute >= 1410:
			banner(Lang.t("距午夜 %d 分钟，届时自动入睡。") % ceili(game.state.MIDNIGHT - game.state.minute), 115, SUN)
		if game.screen == "play":
			play()
		else:
			timing()
	else:
		modal()
	if game.hint_time > 0:
		banner(game.hint, size.y - 207 if game.screen == "play" else size.y - 47, SUN)


func fridge():
	draw_rect(Rect2(Vector2.ZERO, size), Color("0b2525ae"))
	var p := size / 2 - Vector2(336, 258)
	panel(Rect2(p, Vector2(672, 516)), MILK, 26)
	icon("box", p.x + 62, p.y + 53, 48)
	txt(p.x + 101, p.y + 65, Lang.t("冰箱   /   那一小格"), 32, INK, false, true)
	txt(p.x + 215, p.y + 127, Lang.t("我的位置"), 19, SEA, true)
	txt(p.x + 493, p.y + 127, Lang.t("别人的位置"), 19, Color("99402e"), true)
	for i in 5:
		for j in 2:
			var cell := Vector2i(i, j)
			var used := cell in [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 0)]
			var box_here: bool = cell - game.box_pos in game.pack_shape
			var c := Color("c6e8d6") if i < 3 else Color("fad4c5")
			if used:
				c = Color("74948e")
			if box_here:
				c = RED if used else SUN
			var q := p + Vector2(63 + 110 * i, 142 + 110 * j)
			block(Rect2(q, Vector2(104, 104)), c, 14)
			if box_here or used:
				txt(
					q.x + 52,
					q.y + 58,
					(
						(Lang.t("重叠") if used else Lang.t("饭盒"))
						if box_here
						else (Lang.t("牛奶") if i == 0 else Lang.t("酸奶"))
					),
					19,
					INK if box_here else MILK,
					true
				)
	var result: String = game.box_result()
	txt(
		p.x + 336,
		p.y + 399,
		{
			"packed": Lang.t("小份刚好放下，明早可以安心吃。"),
			"extra": Lang.t("大份要占别人的格子。要冒险吗？"),
			"blocked": Lang.t("先把饭盒挪开，下面还有东西。")
		}[result],
		21,
		SEA if result == "packed" else Color("b44b36"),
		true
	)
	txt(p.x + 336, p.y + 452, Lang.t("方向键移动    R 旋转    空格确认    Esc 返回"), 18, INK, true)
