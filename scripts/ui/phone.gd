extends RefCounted

const Lang = preload("res://scripts/i18n/language.gd")
const AVATARS := ["plant", "music", "palette", "orbit", "phones"]
const WRAP := TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE | TextServer.BREAK_MANDATORY
var offset := 0
var oldest_shown := 0
var older := Rect2()
var newer := Rect2()


func scroll(event, s) -> bool:
	var step := 0
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			step = 1
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			step = -1
		elif event.button_index == MOUSE_BUTTON_LEFT:
			if older.has_point(event.position):
				step = 1
			elif newer.has_point(event.position):
				step = -1
	if event is InputEventKey and event.pressed:
		if event.keycode in [KEY_UP, KEY_PAGEUP]:
			step = 1
		elif event.keycode in [KEY_DOWN, KEY_PAGEDOWN]:
			step = -1
	if step == 0:
		return false
	if step < 0 or oldest_shown > 0:
		offset = clampi(offset + step, 0, maxi(0, s.chat.posts.size() - 1))
	return true


func draw(ui, s):
	var left := roundf((ui.size.x - 1270.0) / 2.0)
	var top := roundf((ui.size.y - 706.0) / 2.0)
	ui.draw_rect(Rect2(Vector2.ZERO, ui.size), Color("092332a8"))
	ui.panel(Rect2(left, top, 624, 706), ui.PANEL, 26)
	ui.icon("chat", left + 49, top + 44, 51)
	ui.txt(left + 89, top + 51, ui.heading, 25, ui.MILK, false, true, 380)
	ui.txt(left + 587, top + 51, s.clock_text(), 20, ui.SUN, true, true)
	ui.draw_line(Vector2(left + 24, top + 81), Vector2(left + 600, top + 81), Color("57737a"), 2)
	var y := top + 640.0
	var rows: Array = s.chat.posts
	oldest_shown = rows.size() - offset
	for i in range(rows.size() - 1 - offset, -1, -1):
		var row: Array = rows[i]
		var content := Lang.message(row[2]).split("  ·  ", true, 1)
		var body := content[-1]
		var measured: Vector2 = ui.font.get_multiline_string_size(
			body, HORIZONTAL_ALIGNMENT_LEFT, 458, 18, -1, WRAP
		)
		var height := ceilf(measured.y) + 58.0
		var sticker: String = s.Crew.STICKERS.get(row[2].get_slice("  ·  ", 1), "")
		if sticker != "":
			height = 102
		if y - height < top + 92:
			break
		oldest_shown = i
		y -= height
		bubble(ui, s, Vector2(left, y), height, content[0], body, row, sticker)
		y -= 11
	if rows.is_empty():
		ui.txt(left + 312, top + 360, Lang.t("还没人发消息。"), 20, ui.MUTED, true)
	older = Rect2(left + 20, top + 653, 140, 36)
	newer = Rect2(left + 464, top + 653, 140, 36)
	for rect in [older, newer]:
		var active := oldest_shown > 0 if rect == older else offset > 0
		ui.block(rect, ui.SEA if active else ui.OUTLINE, 13)
		ui.txt(
			rect.get_center().x,
			rect.position.y + 24,
			Lang.t("↑  更早") if rect == older else Lang.t("↓  更新"),
			17,
			ui.MILK if active else ui.MUTED,
			true,
			true
		)
	ui.txt(left + 312, top + 677, Lang.t("滚轮或上下键翻阅"), 16, ui.MUTED, true)
	actions(ui, s, left + 642, top)


func bubble(ui, s, p: Vector2, height: float, sender: String, body: String, row: Array, sticker: String):
	var who: String = row[2].get_slice("  ·  ", 0)
	var mine := who == "我"
	var id: int = s.NEIGHBORS.find(who)
	var avatar: String = (
		AVATARS[id]
		if id >= 0
		else {"阿姨": "aunt", "叔叔": "key", "我": "home", "B01": "phones", "室友": "favor"}.get(who, "chat")
	)
	var tint: Color = Color("ffe1c3") if who == "阿姨" else Color("dcdff9") if row[3] else ui.MILK
	if mine:
		tint = ui.MINT
	var x := p.x + (24 if mine else 88)
	var face := Vector2(p.x + (574 if mine else 50), p.y + 24)
	ui.draw_circle(face, 23, tint, true, -1, true)
	ui.icon(avatar, face.x, face.y, 39)
	ui.block(Rect2(x, p.y, 512, height), tint, 18)
	ui.txt(x + 24, p.y + 28, sender, 17, ui.INK, false, true, 138)
	if row[3]:
		ui.txt(x + 181, p.y + 28, Lang.t("室友小群"), 15, Color("574586"), false, true)
	var stamp := Lang.t("第 %d 天") % row[0]
	if row[1] >= 0:
		stamp += "    %02d:%02d" % [floori(row[1] / 60.0), row[1] % 60]
	ui.txt(x + 415, p.y + 28, stamp, 15, ui.SEA, true)
	if not sticker.is_empty():
		ui.icon(sticker, x + 50, p.y + 65, 56)
		ui.txt(x + 86, p.y + 71, body, 19, ui.INK, false, true)
		return
	ui.draw_multiline_string(
		ui.font, Vector2(x + 24, p.y + 56), body, HORIZONTAL_ALIGNMENT_LEFT, 458, 18, -1, ui.INK, WRAP
	)


func actions(ui, s, x: float, y: float):
	ui.panel(Rect2(x, y, 628, 706), ui.MILK, 26)
	ui.icon("day", x + 43, y + 43, 41)
	ui.txt(x + 75, y + 51, Lang.t("第 %d 天") % s.day, 25, ui.INK, false, true)
	ui.icon("favor", x + 330, y + 43, 32)
	ui.txt(x + 353, y + 50, str(s.favors), 19, ui.INK, false, true)
	ui.icon("coin", x + 419, y + 43, 32)
	ui.txt(x + 440, y + 50, "$%d" % s.money, 19, ui.INK, false, true)
	ui.cap(x + 548, y + 43, "Esc", 47, ui.SUN)
	var level: int = s.meter.level
	var predicted: int = s.meter.forecast(s)
	var limit: int = s.Watch.LIMIT
	var guard: bool = s.guarding()
	ui.block(Rect2(x + 22, y + 79, 584, 108), Color("572e3c") if guard else ui.INK, 17)
	ui.icon("alert" if guard else "snow", x + 54, y + 111, 36)
	ui.txt(
		x + 83,
		y + 117,
		Lang.t("正在守开关") if guard else Lang.t("电表疑点    %d / %d") % [level, limit],
		20,
		ui.MILK,
		false,
		true,
		242
	)
	for i in limit:
		var c: Color = ui.RED if guard or level == limit else ui.SUN
		ui.block(Rect2(x + 326 + i * 51, y + 104, 45, 13), c if i < level else Color("50717b"), 5)
	var caption := Lang.t("现在睡觉，疑点将变成 %d。满格后阿姨会来守开关。") % predicted
	if s.day == 40:
		caption = Lang.t("最后一晚。明天就不用再看电表了。")
	elif predicted == limit:
		caption = Lang.t("照这样睡下，阿姨下次在家会守着开关。")
	if guard:
		caption = Lang.t("已经约好。到温控器前按 E，再按 Q 发信号。") if "booked" in s.used else Lang.t("今晚她不会离开。只能请室友打掩护。")
	ui.txt(
		x + 45, y + 161, caption, 18, ui.SUN if guard or predicted == limit else ui.MINT, false, false, 538
	)
	var by := y + 221
	for line in ui.lines:
		ui.txt(x + 31, by, line, 18, ui.INK, false, false, 563)
		by += 25
	var gap := minf(61, (y + 690 - by) / maxi(1, ui.options.size()))
	for i in ui.options.size():
		var op = ui.options[i]
		ui.button(Rect2(x + 24, by + i * gap, 580, 50), op[0], op[1], op.size() == 2 or op[2], i == 0)
