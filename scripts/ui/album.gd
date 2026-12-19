extends RefCounted

const Resident = preload("res://scripts/world/resident.gd")
const Lang = preload("res://scripts/i18n/language.gd")


# The print is drawn in local coordinates. Use the same hair, skin and shirt
# colors as the room models, with sunglasses for the person behind the camera.
static func draw(ui, game, faded: bool, x: float):
	var k: float = minf(1.0, (x * 2.0 - 70.0) / 540.0)
	ui.draw_set_transform(Vector2(x, ui.size.y * 0.5), -0.055, Vector2.ONE * k)
	ui.block(Rect2(-265, -242, 530, 484), Color("fffaee"), 5, true)
	ui.draw_rect(Rect2(-245, -221, 490, 362), Color("79cfdf"))
	ui.draw_circle(Vector2(163, -136), 54, Color("ffe598"))
	for j in 9:
		var pos := Vector2(-216 + 54 * j, -97 + 18 * cos(j))
		ui.draw_circle(pos, 28, Color("478779") if j % 2 else Color("64a56b"))
	for side in [-1, 1]:
		ui.draw_rect(Rect2(-245 if side < 0 else 196, -221, 49, 250), Color("e9955e"))
		ui.draw_rect(Rect2(side * 164 - 7, -221, 14, 184), ui.MILK)
	ui.draw_rect(Rect2(-245, -126, 490, 10), ui.MILK)
	ui.draw_rect(Rect2(-245, -82, 490, 223), Color("ebb98b"))
	ui.block(Rect2(-224, 8, 448, 121), Color("317e7c"), 28)
	ui.draw_rect(Rect2(-245, 76, 490, 65), Color("245569"))
	for j in 11:
		var p := Vector2(-240 + j * 48, -215 + 38 * sin(PI * j / 10.0))
		if j < 10:
			var q := Vector2(p.x + 48, -215 + 38 * sin(PI * (j + 1) / 10.0))
			ui.draw_line(p, q, ui.INK, 3, true)
		if j > 0 and j < 10:
			ui.draw_circle(p + Vector2.DOWN * 7, 8, ui.SUN if j % 2 else ui.MILK, true, -1, true)
	var cast := [0, 3, 1, 2, 4]
	for j in 5:
		var i: int = cast[j]
		var p := (
			[Vector2(-141, -69), Vector2(0, -85), Vector2(141, -67), Vector2(-84, 33), Vector2(84, 36)][j]
			as Vector2
		)
		var skin := Color(Resident.SKIN[i])
		var hair := Color(Resident.HAIR[i])
		if faded and j == 2:
			ui.block(Rect2(214, -7, 31, 103), Color("30566b"), 8)
			ui.draw_circle(Vector2(233, -38), 12, skin)
			ui.draw_arc(Vector2(235, -38), 6, PI * 0.5, PI * 1.5, 12, hair, 3, true)
			ui.draw_rect(Rect2(242, -86, 3, 72), hair)
			continue
		var shirt := Color(game.house.ACCENTS[i])
		ui.block(Rect2(p.x - 57, p.y + 34, 114, 68), shirt, 25)
		ui.draw_circle(p + Vector2.UP * 9, 56, hair, true, -1, true)
		for side in [-1, 1]:
			ui.draw_circle(p + Vector2(side * 48, 4), 14, ui.SUN if i == 4 else skin, true, -1, true)
		ui.draw_circle(p, 49, skin, true, -1, true)
		ui.block(Rect2(p.x - 46, p.y - 48, 92, 30), hair, 16)
		if i == 0:
			for side in [-1, 1]:
				ui.draw_circle(p + Vector2(42 * side, -36), 19, hair)
		if i == 3:
			for curl in 5:
				ui.draw_circle(p + Vector2(-44 + 22 * curl, -34 - sin(curl * PI / 4) * 16), 17, hair)
		if i in [1, 2]:
			ui.block(Rect2(p.x - 56, p.y - 66, 112, 40), ui.INK if i == 1 else ui.RED, 23)
			ui.block(Rect2(p.x - 38, p.y - 36, 112, 12), Color("346783") if i == 1 else Color("d7434e"), 6)
		for side in [-1, 1]:
			var eye: Vector2 = p + Vector2(19 * side, 0)
			ui.draw_circle(eye + Vector2(8 * side, 12), 6, Color("ef9079"))
			if i == game.state.room and not faded:
				ui.block(Rect2(eye.x - 17, eye.y - 9, 34, 20), ui.INK, 8)
				ui.draw_line(p + Vector2(-6, -4), p + Vector2(6, -4), ui.INK, 4)
			elif j % 2:
				ui.draw_arc(eye, 7, PI, TAU, 12, ui.INK, 4, true)
			else:
				ui.draw_circle(eye, 5, ui.INK, true, -1, true)
		ui.draw_arc(p + Vector2(0, 12), 13, 0.33, PI - 0.33, 18, ui.INK, 4, true)
	if faded:
		ui.draw_rect(Rect2(-245, -221, 490, 362), Color("f0c38488"))
		ui.draw_line(Vector2(-188, -221), Vector2(84, 141), Color("fff4d490"), 3)
		ui.txt(0, 206, Lang.t("去年夏天    /    轮到你们了"), 25, ui.INK, true, true)
	else:
		ui.txt(
			0,
			205,
			Lang.t("北郊 86°F") + "    /    " + Lang.t("第 %d 天") % game.state.stories.portrait_day,
			26,
			ui.INK,
			true,
			true
		)
		ui.draw_circle(Vector2(222, 175), 8, Color("df712cbc"))
		ui.draw_circle(Vector2(235, 186), 3, Color("df712cbc"))
	ui.block(Rect2(-58, -258, 116, 35), Color("ffdd73c8"), 2)
	ui.draw_set_transform(Vector2.ZERO)
