extends RefCounted

const Lang = preload("res://scripts/i18n/language.gd")
const HINTS := {
	"zone": "连续三次被她守住开关",
	"yoga": "趁她做瑜伽转身，独自按满全程",
	"screen": "她望向开关时，室友恰好挡住你们的动作",
	"volunteer": "在小群主动接下开关，替大家开机",
	"team": "同一次开机，五个人都出了力"
}
const ICONS := ["zone", "sun", "favor", "freeze", "chat"]


static func name_of(s, i: int) -> String:
	return Lang.t("我") if i == s.room else Lang.t(s.NEIGHBORS[i])


static func plan(ui, s):
	var friend: int = s.stories.lounge(s)
	var who := name_of(s, friend)
	ui.heading = Lang.t("室友小群   /   挡拆一波")
	var tip := Lang.t("今晚的望风机会已经用掉了。")
	if s.has_lookout():
		tip = Lang.t("望风的人会提前 0.65 秒给暗号。")
	elif s.available("lookout"):
		tip = Lang.t("第一次动手前，可以先按 P 请人望风。")
	ui.lines = [
		who + "  ·  " + Lang.t("谁来按？另一个人喊她一声。"),
		Lang.t("今晚有两个人接力挡视线。") if s.crew.second_screen(s) else Lang.t("今晚只有一个人能挡视线。"),
		tip,
		Lang.t("阿姨正盯着谁？越眼熟，越容易把她引开。"),
		Lang.t("我") + "   %d/3       %s   %d/3" % [s.crew.suspicion[s.room], who, s.crew.suspicion[friend]],
		Lang.t("每晚一次，免费。开始后按 Esc 撤退也算一次。")
	]
	ui.options = [
		[Lang.t("我去当坏人"), "take_switch", true, Lang.t("听到暗号，按住 E 或左键 2.1 秒")],
		[Lang.t("我来引开她，让%s按") % who, "take_call", true, Lang.t("听到暗号，点一下 E 或左键")],
	]
	if s.available("lookout"):
		ui.options.append([Lang.t("室友小群    ·    请人望风"), "lookout"])
	ui.options.append([Lang.t("回到温控器"), "ac"])


static func live(ui, game):
	var play = game.pickup
	var s = game.state
	var x: float = ui.size.x * 0.5
	var y: float = ui.size.y - 177
	ui.panel(Rect2(x - 366, y, 732, 151))
	var text := Lang.t("等暗号，再按住 E 或左键") if play.player_drives else Lang.t("等暗号，再点一下 E 或左键喊她")
	var tint: Color = ui.SUN
	if play.signaled:
		text = Lang.t("现在！按住 E 或左键") if play.player_drives else Lang.t("现在！点一下 E 或左键喊她")
		tint = ui.MINT
		if play.input:
			text = Lang.t("按住别松手…") if play.player_drives else Lang.t("阿姨，外面那辆车是您的吗？")
		elif not play.player_drives and play.clock >= play.cue() + play.CALL_WINDOW:
			text = Lang.t("没喊住她，室友已经伸手了…")
			tint = ui.RED
	if play.blocked_by >= 0:
		text = name_of(s, play.blocked_by) + "  ·  " + Lang.t("挡住了，别松手！" if play.player_drives else "挡住了！")
		if play.blocked_by == play.relay:
			text = name_of(s, play.relay) + "  ·  " + Lang.t("换我挡，快！")
	ui.icon("chat" if not play.player_drives else "snow", x - 321, y + 38, 41)
	ui.txt(x - 284, y + 46, text, 22, tint, false, true, 496)
	ui.txt(x + 275, y + 46, Lang.t("出力 %d/5") % play.credit.size(), 20, ui.SKY, true, true, 146)
	ui.block(Rect2(x - 331, y + 70, 662, 12), ui.OUTLINE, 6)
	var fill := clampf(play.progress / game.HOLD, 0, 1)
	if not play.signaled:
		ui.block(Rect2(x - 331, y + 70, 662 * play.clock / play.cue(), 12), ui.SUN, 6)
	elif fill > 0:
		ui.block(Rect2(x - 331, y + 70, 662 * fill, 12), ui.MINT, 6)
	elif not play.input:
		var until: float = (
			play.end_screen - game.HOLD if play.player_drives else play.cue() + play.CALL_WINDOW
		)
		var remaining := clampf((until - play.clock) / (until - play.cue()), 0, 1)
		if remaining > 0:
			ui.block(Rect2(x - 331, y + 70, 662 * remaining, 12), ui.SKY, 6)
	for i in 5:
		var helped: bool = play.credit.has(i)
		var p: float = x + (i - 2) * 134
		ui.block(Rect2(p - 63, y + 95, 126, 39), ui.MINT if helped else ui.OUTLINE, 11)
		ui.txt(p, y + 121, name_of(s, i), 18, ui.INK if helped else ui.MUTED, true, true)


static func record(ui, s):
	var x: float = roundf(ui.size.x * 0.5 - 366)
	var y: float = roundf(ui.size.y * 0.5 - 322)
	var crew = s.crew
	ui.draw_rect(Rect2(Vector2.ZERO, ui.size), Color("09233298"))
	ui.panel(Rect2(x, y, 732, 644), ui.PANEL, 25)
	ui.icon("favor", x + 53, y + 43, 53)
	ui.txt(x + 94, y + 54, Lang.t("这趟租约   /   配合记录"), 28, ui.MILK, false, true)
	ui.txt(x + 658, y + 54, "%d / 5" % crew.badges.size(), 24, ui.SUN, true, true)
	var recap := Lang.t("等小群约挡拆，在温控器前按 R。")
	if crew.last_day:
		var result := Lang.t("成功开机") if crew.won else Lang.t("没开成")
		recap = (
			Lang.t("第 %d 天") % crew.last_day
			+ "    /    "
			+ result
			+ "    /    "
			+ Lang.t("出力 %d/5") % crew.last.size()
		)
	ui.txt(x + 34, y + 100, recap, 19, ui.SKY)
	for i in 5:
		var p: float = x + 100 + 133 * i
		var joined: bool = crew.last.has(i)
		ui.block(Rect2(p - 61, y + 119, 122, 87), ui.MINT if joined else ui.OUTLINE, 13)
		var tint: Color = ui.INK if joined else ui.MUTED
		ui.txt(p, y + 149, name_of(s, i), 19, tint, true, true)
		var role := Lang.t(crew.JOBS[crew.last[i]]) if joined else "—"
		ui.txt(p, y + 174, role, 16, tint, true, false, 115)
		for j in 3:
			ui.block(
				Rect2(p - 36 + j * 25, y + 187, 21, 6),
				Color("dd5650") if crew.suspicion[i] > j else Color("819b99"),
				3
			)
	ui.txt(x + 39, y + 239, Lang.t("红格是当前被盯防的程度。整晚没被抓，消一格。"), 17, ui.MUTED)
	for i in 5:
		var key: String = crew.BADGES.keys()[i]
		var earned: bool = key in crew.badges
		var row: float = y + 259 + i * 60
		ui.block(Rect2(x + 39, row, 654, 53), ui.MILK if earned else ui.OUTLINE, 12)
		ui.icon(ICONS[i], x + 71, row + 26, 38, 1.0 if earned else 0.37)
		ui.txt(
			x + 102,
			row + 34,
			Lang.t(crew.BADGES[key]) if earned else "???",
			20,
			ui.SEA if earned else ui.MUTED,
			false,
			true,
			196
		)
		ui.txt(x + 310, row + 33, Lang.t(HINTS[key]), 17, ui.INK if earned else ui.MUTED, false, false, 360)
	ui.button(
		Rect2(x + 39, y + 569, 654, 49),
		Lang.t("返回"),
		"pause" if s.ending.is_empty() else "ending",
		true,
		true
	)
