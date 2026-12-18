extends RefCounted

# Illustrated silhouettes in plan units, centred on the real furniture pivots.
const GRADIENTS := """<defs>
<linearGradient id="daylight" x2="0.45" y2="1"><stop stop-color="#713a2a" stop-opacity=".25"/><stop offset=".55" stop-color="#ffeab5" stop-opacity=".45"/><stop offset="1" stop-color="#ffe8ac" stop-opacity=".05"/></linearGradient>
<linearGradient id="stairShade" x2="0" y2="1"><stop stop-color="#462430" stop-opacity=".6"/><stop offset=".6" stop-color="#552331" stop-opacity=".14"/><stop offset="1" stop-color="#402738" stop-opacity="0"/></linearGradient>
<linearGradient id="linen" x2=".22" y2="1"><stop stop-color="#ffffff" stop-opacity=".22"/><stop offset=".72" stop-color="#ffffff" stop-opacity="0"/><stop offset="1" stop-color="#402030" stop-opacity=".22"/></linearGradient>
<radialGradient id="ceramic"><stop stop-color="#abc4c2"/><stop offset=".7" stop-color="#e4e8d9"/><stop offset="1" stop-color="#fffce9"/></radialGradient>
<radialGradient id="utilityLight"><stop stop-color="#d5fcff" stop-opacity=".44"/><stop offset="1" stop-color="#bcf3ff" stop-opacity="0"/></radialGradient>
</defs>"""
const CREAM := "#fff6db"
const WOOD := "#945236"
const OAK := "#e8a45d"
const INK := "#354651"
var accents: Array
var fabrics: Array


func rect(x: float, y: float, w: float, h: float, r: float, c: String, alpha := 1.0) -> String:
	return (
		'<rect x="%.2f" y="%.2f" width="%.2f" height="%.2f" rx="%.2f" fill="%s" opacity="%.2f"/>'
		% [x, y, w, h, r, c, alpha]
	)


func oval(x: float, y: float, rx: float, ry: float, c: String, alpha := 1.0) -> String:
	return (
		'<ellipse cx="%.2f" cy="%.2f" rx="%.2f" ry="%.2f" fill="%s" opacity="%.2f"/>'
		% [x, y, rx, ry, c, alpha]
	)


func raised(
	x: float, y: float, w: float, h: float, r: float, c: String, edge: String, depth := 4.0
) -> String:
	return (
		rect(x - 2, y + depth, w + 6, h + 5, r + 2, "#42232f", 0.17)
		+ rect(x - 1.5, y - 1.5, w + 3, h + 3 + depth, r + 1, edge)
		+ rect(x, y, w, h, r, c)
		+ rect(x, y, w, h, r, "url(#linen)")
		+ rect(x + r * 0.6, y + 1, w - r * 1.2, 2, 1, "#fffbe6", 0.43)
	)


func disc(x: float, y: float, r: float, c: String, edge: String) -> String:
	return (
		oval(x + 1, y + 4, r + 2, r + 1, "#382734", 0.22)
		+ oval(x, y + 1, r + 1, r + 2, edge)
		+ oval(x, y, r, r, c)
		+ oval(x, y, r, r, "url(#linen)")
	)


func draw(kind: String, room: int, level: int) -> String:
	var s := ""
	match kind:
		"utility_light":
			s += oval(0, 0, 129, 157, "url(#utilityLight)")
		"rug":
			var c: String = "#" + accents[room]
			s += rect(-64, -40, 130, 85, 4, "#573142", 0.32)
			for i in 29:
				for dy in [-47, 40]:
					s += rect(i * 4.3 - 61, dy, 2.3, 7, 1, CREAM)
			s += rect(-63, -42, 126, 84, 3, c)
			s += rect(-60, -39, 120, 78, 2, "#ffddaa")
			s += rect(-58, -37, 116, 74, 1, c)
			for k in 5:
				s += oval(23 * (k - 2), 0, 9, 28, "#ffe3b4")
			for dy in [-33, 32]:
				for k in 20:
					s += rect(k * 5.6 - 55, dy, 3, 1.6, 0, CREAM)
		"bed":
			var c: String = "#" + accents[room]
			s += raised(-43, -59, 86, 118, 6, OAK, WOOD)
			s += raised(-41, -57, 82, 112, 6, CREAM, "#bd8964", 2)
			s += raised(-44, -62, 88, 8, 3, c, INK, 1)
			for dx in [-20, 20]:
				s += raised(dx - 17, -51, 34, 25, 7, "#fffbea", "#d6bfa3", 2)
				s += rect(dx - 13, -47, 26, 17, 5, "#f4ebd7")
				s += rect(dx - 11, -46, 22, 14, 5, "#fffdf4")
			s += raised(-42, -20, 84, 78, 5, "#" + fabrics[room], c, 2)
			s += rect(-41, -14, 82, 10, 3, "#502633", 0.19)
			s += raised(-43, -24, 86, 15, 3, "#" + fabrics[room], c, 1)
			for k in 3:
				s += rect(-42, 39 + 5 * k, 84, 2.5, 1, CREAM)
			for dx in [-38, 34]:
				s += rect(dx, -5, 4, 59, 2, c, 0.28)
			s += '<path d="M-25 -8l5 16 2-16M18 57l4-28 3 28" fill="#6d3746" opacity=".15"/>'
		"desk":
			s += raised(-43, -20, 86, 40, 3, OAK, WOOD)
			s += rect(-42, 12, 84, 2, 1, "#b86439", 0.5)
			var side := 1 if room % 2 == 0 else -1
			s += disc(side * 30, -1, 12, "#" + accents[room], INK)
			s += oval(side * 30, -1, 7, 7, "#ffe8a7")
			s += oval(side * 30 - 1, -2, 4, 4, "#fffbd7")
			if room == 4:
				for x in [-19, 1]:
					s += raised(x, -8, 18, 5, 1, "#81e6ed", INK, 1)
				s += raised(-16, 4, 32, 8, 1, INK, "#426975", 1)
				for k in 8:
					s += rect(-15 + k * 4, 5, 2, 5, 1, "#73b8cf")
			else:
				s += '<g transform="rotate(-8)">'
				s += raised(-11, -14, 19, 24, 1, CREAM, "#bd8a62", 1)
				for i in 4:
					s += rect(-8, -10 + 4 * i, 11, 1, 0, "#729193")
				s += rect(5, -7, 2, 18, 1, "#d45138") + "</g>"
		"shelf", "library":
			s += raised(-51, -15, 102, 30, 2, OAK, WOOD)
			if room == 1:
				s += raised(-46, -12, 92, 24, 2, INK, "#372e38", 2)
				for k in 17:
					s += rect(k * 5.2 - 44, -7, 4.6, 17, 0, CREAM)
					if k % 7 in [0, 1, 3, 4, 5]:
						s += rect(k * 5.2 - 41, -8, 3.3, 9, 0, INK)
			elif room == 2:
				for k in 5:
					s += disc(k * 17 - 34, 0, 7, "#" + fabrics[k], "#885549")
					s += oval(k * 17 - 35, -2, 3, 2, CREAM, 0.65)
			elif room == 3 or kind == "library":
				for k in 14:
					var h := 13 + k % 3 * 3
					s += raised(-47 + 6.8 * k, -8, 5, h, 1, "#" + fabrics[k % 5], "#745243", 0.0)
					s += rect(-47 + 6.8 * k, -5, 5, 2, 0, CREAM)
			elif room == 4:
				for dx in [-29, 29]:
					s += raised(dx - 12, -12, 24, 24, 2, INK, "#222c41", 2)
					s += disc(dx, 0, 8, "#232a39", "#ffbe62")
					s += oval(dx, 0, 3, 3, "#ffbe62")
		"plant":
			s += disc(0, 0, 15, "#70453a", "#dd7740")
			for k in 11:
				var r := 22 - k
				s += '<g transform="rotate(%d)">' % (k * 137)
				s += oval(0, r, 6, 12, "#1e443f", 0.28)
				s += oval(0, r - 2, 5.5, 11, ["#297553", "#55a64c", "#92c64b", "#4a9747"][k % 4])
				s += rect(-0.7, r - 11, 1.4, 15, 1, "#d4ef86", 0.66) + "</g>"
			s += oval(0, 0, 5, 5, "#94d065")
		"guitar":
			s += '<g transform="rotate(-12)">'
			s += oval(0, 2, 15, 10, WOOD) + rect(-4, -27, 8, 28, 2, INK) + oval(0, 4, 6, 5, INK) + "</g>"
		"easel":
			s += rect(-30, -4, 60, 14, 2, WOOD) + rect(-28, -3, 56, 9, 1, CREAM)
			for i in 5:
				s += rect(-20 + 8 * i, 4, 7, 4, 1, "#" + fabrics[i])
		"scope":
			s += '<path d="M0 0L0 24M0 0L20-12M0 0L-20-12" stroke="#54464b" stroke-width="4"/><g transform="rotate(-22)">'
			s += raised(-7, -26, 14, 48, 2, CREAM, INK, 2)
			s += (
				rect(-9, -25, 18, 6, 1, INK)
				+ rect(-9, 17, 18, 6, 1, INK)
				+ rect(-3, 21, 6, 11, 2, INK)
				+ "</g>"
			)
		"sofa":
			s += raised(-86, -31, 172, 61, 8, "#38776a", "#2b5857", 6)
			for i in 3:
				var x := i * 48 - 71
				s += raised(x, -12, 46, 39, 6, "#79c3a5", "#468978", 2)
				s += raised(x, -29, 46, 17, 5, "#61ae90", "#276357", 1)
			for d in [-1, 1]:
				s += raised(78 * d - 7, -27, 14, 52, 6, "#509d82", "#2e645b", 2)
				s += '<g transform="translate(%d 2) rotate(%d)">' % [d * 52, d * 19]
				s += raised(-14, -13, 28, 26, 6, "#ffc746" if d > 0 else "#f77b52", "#9f6843", 2) + "</g>"
		"lamp":
			s += disc(0, 0, 21, "#ffc149", "#a26139")
			s += oval(0, 0, 13, 13, "#ffdf78") + oval(0, 0, 8, 8, "#fff7b7")
		"yoga":
			for i in 40:
				for dx in [-100, 96]:
					s += rect(dx, -73 + i * 3.7, 5, 2, 0, "#fff0ce")
			s += rect(-96, -75, 192, 151, 4, "#cb7d55")
			s += rect(-94, -73, 188, 147, 3, "#ffe3b0")
			for i in 13:
				s += rect(-94, -69 + 11.5 * i, 188, 2, 0, "#ecac76")
			for dx in [-89, 85]:
				s += rect(dx, -73, 4, 147, 0, "#e49d64")
			s += raised(-66, -42, 105, 44, 3, "#da86ac", "#924973", 2)
			s += raised(35, -43, 11, 46, 3, "#bb6493", "#914476", 2)
			s += oval(-16, -20, 15, 15, "#f2aecc") + oval(-16, -20, 12, 12, "#da86ac")
		"kitchen":
			s += raised(-81, -22, 162, 45, 3, CREAM, "#73664c", 5)
			s += raised(-46, -16, 52, 29, 4, "#72aab4", "#477885", 2)
			s += rect(-43, -13, 46, 23, 5, "#548389") + oval(-17, 0, 4, 4, "#c5e3dc")
			s += raised(-23, -19, 4, 20, 1, CREAM, INK, 2)
			s += disc(31, 2, 12, CREAM, "#bca886") + oval(31, 2, 8, 8, "#e3d2ac")
		"fridge":
			s += raised(-29, -24, 58, 55, 6, "#ed6551", "#91393b", 6)
			s += raised(-29, 21, 58, 10, 4, "#ff8864", "#af423a", 2)
			s += rect(-21, 24, 19, 4, 2, "#fff7d8")
			s += rect(-22, -16, 5, 29, 2, "#ff9e7c")
		"tv":
			s += raised(-48, 7, 96, 31, 3, OAK, WOOD)
			s += rect(-17, 11, 34, 19, 3, INK) + raised(-44, 19, 88, 7, 2, "#438392", "#203541", 1)
			s += rect(-41, 19, 82, 2, 1, "#92d9d7")
		"cabinet":
			s += raised(-15, -12, 30, 24, 2, OAK, WOOD)
			s += rect(-12, -13, 24, 4, 1, CREAM)
		"island":
			s += raised(-56, -22, 112, 44, 4, CREAM, "#4d766c", 6)
			s += rect(-52, 14, 104, 3, 1, "#d8b784")
			for i in 3:
				s += disc(3 + i * 14, -1, 5.8, "#" + fabrics[i], WOOD)
				s += oval(3 + i * 14, -1, 3, 3, CREAM)
		"dining":
			s += disc(0, 0, 38, OAK, WOOD)
			s += oval(0, 0, 32, 32, "#d8904d") + oval(0, 0, 30, 30, "#ecad64")
			s += disc(0, 0, 14, "#336d78", INK)
			for k in 4:
				s += disc(7 * cos(k * 1.6), 7 * sin(k * 1.6), 5, "#e95c36" if k % 2 else "#ffcd40", "#9a5331")
		"front":
			s += raised(-39, 1, 78, 13, 2, "#378082", INK, 3)
			s += oval(-24, 3, 4, 4, "#ffcf58")
		"tiles":
			for i in 8:
				for j in 8:
					var color := "#b2dcd3" if level == 0 else "#f0b7a1"
					s += rect(
						85 + i * 18.72, 94.6 + j * 20.93, 18.52, 20.73, 0, color if (i + j) % 2 else CREAM
					)
		"wc":
			s += oval(1, 4, 20, 26, "#37504c", 0.42) + oval(0, 0, 19, 24, "#fffbee")
			s += oval(0, 1, 14, 17, "#c4ccc3") + oval(0, 3, 12, 14, "#74bbd1")
			s += raised(-18, -32, 36, 17, 3, "#fffdf0", "#8b9183", 2) + oval(0, -24, 4, 4, "#548a9b")
			s += disc(32, 8, 9, "#bd4533", "#873127") + oval(32, 8, 3, 3, OAK)
		"sink":
			s += raised(-37, -15, 74, 30, 3, "#3a7983", INK, 3)
			s += oval(0, -2, 31, 16, "url(#ceramic)") + oval(0, -4, 3, 3, "#5f848c")
			s += raised(-3, 1, 6, 11, 1, CREAM, INK, 1)
		"round_rug":
			for i in 6:
				var d: int = [0, 3, 9, 12, 14, 17][i]
				s += oval(
					0,
					0,
					120 - d,
					106 - d,
					["#437483", "#76aeb9", "#ffe1aa", "#76aeb9", "#f4d292", "#6ba1af"][i]
				)
		"chess":
			s += raised(-43, -43, 86, 86, 3, OAK, WOOD, 4)
			for i in 8:
				for j in 8:
					var x := i * 9.6 - 38.4
					var y := j * 9.6 - 38.4
					s += rect(x, y, 9.7, 9.7, 0, "#604442" if (i + j) % 2 else CREAM)
					if (i + j) % 2 and (j < 2 or j > 5):
						s += oval(x + 5, y + 5, 3.6, 3.6, "#ff7952" if j < 2 else "#57d4a2")
		"pouf":
			s += oval(2, 4, 44, 29, "#543134", 0.41) + oval(0, 0, 44, 29, "#bd513f")
			s += oval(0, -2, 42, 26, "#f37c4f") + oval(0, -3, 40, 25, "url(#linen)")
			for k in 3:
				s += oval((k - 1) * 21, -2, 3, 3, "#ca563e")
		"washer":
			s += raised(-34, -32, 68, 64, 5, "#f4f0d7", "#446573", 6)
			s += disc(0, -7, 21, "#75b7cb", "#415c72")
			s += oval(-6, -11, 10, 8, "#abe3e9")
			s += rect(-31, 18, 62, 12, 2, "#4a6d79") + rect(-26, 21, 24, 6, 1, "#75dad0")
			for x in [10, 22]:
				s += oval(x, 24, 4, 4, CREAM)
		"unit":
			s += raised(-62, -39, 124, 78, 5, "#476f82", "#253c4c", 6)
			s += disc(-18, -2, 32, "#293e55", "#91b2bd")
			for k in 5:
				s += '<g transform="translate(-18 -2) rotate(%d)">' % (72 * k)
				s += oval(0, 15, 7, 14, "#83adba") + "</g>"
			s += oval(-18, -2, 6, 6, CREAM)
			for k in 9:
				s += rect(25, k * 6 - 27, 25, 3, 1, INK)
		"crate":
			s += raised(-30, -30, 60, 60, 2, "#cb905b", "#835237", 3)
			s += rect(-29, -2, 58, 3, 0, "#9b633c") + rect(-4, -30, 8, 60, 0, "#efd08a")
			s += rect(10, 8, 14, 16, 1, CREAM)
			for k in 3:
				s += rect(12, k * 3 + 11, 10, 1, 0, "#b97e54")
		_:
			push_error("Unknown map item: " + kind)
	return s
