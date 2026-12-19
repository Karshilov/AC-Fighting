extends RefCounted

# Each drawing has a 48-unit canvas. Rasterize just once, independently of OS fonts.
const SVG := """<svg xmlns="http://www.w3.org/2000/svg" width="48" height="48" viewBox="0 0 48 48">
<g stroke="#203a42" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round">%s</g></svg>"""
const GRIN := '<path d="M19 27 Q24 34 29 27" fill="none"/>'
const FACE := '<path d="M16 20v3m16-3v3" stroke-width="3.5"/><path d="M11 26h3m20 0h3" stroke="#ff9088" stroke-width="3"/>'
const PUFF := '<path fill="#bde6ff" d="M13 32C1 32 1 17 11 16C14 1 34 1 36 15C46 14 49 31 36 32Z"/><path stroke="none" fill="#fff" d="M7 23Q7 17 14 18C15 4 33 4 34 17Q43 16 41 24Q35 29 7 23"/>'
const SUN_FACE := '<circle cx="24" cy="24" r="15" fill="#ffb235"/><circle cx="24" cy="22" r="12" fill="#ffe37a" stroke="none"/><path stroke="#ffcd49" stroke-width="4" d="M24 3v3m0 36v3M3 24h3m36 0h3M9 9l2 2m26 26l2 2M9 39l2-2m26-26l2-2"/>'
const ART := {
	"zone":
	"""<circle cx="24" cy="24" r="20" fill="#ff9351"/>
	<path fill="none" d="M5 24h38M24 5v38M9 11c12 6 12 20 0 26M39 11c-12 6-12 20 0 26"/>
	<path stroke="#ffe7aa" stroke-width="3" d="M17 10q-5 2-7 8" fill="none"/>""",
	"freeze":
	"""<path d="M12 7h24l6 6v24l-6 6H12l-6-6V13Z" fill="#70dbed"/>
	<path d="M12 10h22l4 4v18l-5 5H13l-4-4V14Z" fill="#cefaff" stroke="none"/>
	<path d="m12 18 6 4-6 3m24-7-6 4 6 3M16 31l4-3 4 3 4-3 4 3" fill="none"/>
	<path stroke="white" d="M12 14h9M13 17h3M32 35h3"/>""",
	"broom":
	"""<path d="M23 25 38 5q4-2 5 3L28 29" fill="#e89954"/>
		<path d="M23 20Q17 27 6 28q6 12 22 16l6-15Z" fill="#ffce5c"/>
		<path d="m21 22 11 9m-5 10 2-6m-10 3 4-7m-11 2 5-4" stroke="#c27443" stroke-width="2"/>
		<path d="m21 18 15 11-3 5-16-11Z" fill="#ff8467"/>""",
	"bed":
	"""<rect x="6" y="10" width="36" height="24" rx="5" fill="#db8754"/><rect x="10" y="14" width="28" height="11" rx="4" fill="#fffbdd"/>
		<path d="M3 33v-5q0-6 6-6h30q6 0 6 6v5Z" fill="#9cb5ff"/><path d="M4 41V31h40v10h-5v-4H9v4Z" fill="#ffbc63"/>
		<path d="M11 26h7" stroke="#fff"/>""",
	"fan":
	"""<path d="M17 34h14l4 10H13Z" fill="#50baa8"/><circle cx="24" cy="21" r="18.5" fill="#c7faff"/>
		<path d="M24 21C1 9 38-6 24 21C45 7 48 43 24 21C24 46-2 23 24 21" fill="#55c9d6" stroke-width="1.7"/><circle cx="24" cy="21" r="4" fill="#ffe387"/>""",
	"robot":
	"""<rect x="3" y="18" width="42" height="22" rx="10" fill="#456279"/><ellipse cx="24" cy="20" rx="21" ry="13" fill="#c2e5f2"/>
		<ellipse cx="24" cy="18" rx="13" ry="7" fill="#f5fffa" stroke="none"/><ellipse cx="24" cy="16" rx="6" ry="4" fill="#ff8058"/><path d="M19 36h10" stroke="#91ffd8"/>""",
	"plugs":
	"""<g transform="rotate(-28 14 24)"><rect x="6" y="6" width="15" height="31" rx="7" fill="#f57d80"/><path d="M8 24h11" stroke="#ffdc80" stroke-width="5"/></g>
		<g transform="rotate(23 35 29)"><rect x="27" y="12" width="15" height="31" rx="7" fill="#ffab4d"/><path d="M29 30h11" stroke="#ffed96" stroke-width="5"/></g>""",
	"box":
	"""<rect x="5" y="14" width="38" height="26" rx="7" fill="#51c4ae"/><rect x="3" y="9" width="42" height="13" rx="6" fill="#96ede3"/>
		<rect x="16" y="18" width="16" height="10" rx="3" fill="#ffeb95"/><path d="M11 14h13" stroke="white"/>""",
	"bag":
	"""<path fill="#ff9e56" d="M8 14h32l4 29H4Z"/><path d="M16 18V12a8 8 0 0 1 16 0v6" fill="none"/>
		<path fill="#ffed98" stroke="none" d="M24 21l3 6 7 1-5 5 1 6-6-3-6 3 1-6-5-5 7-1Z"/>""",
	"wash":
	"""<rect x="6" y="4" width="36" height="40" rx="4" fill="#fcf1cb"/><path d="M8 14h32M13 9h6M33 9h2"/>
		<circle cx="24" cy="28" r="11" fill="#6db6da"/><path fill="#acede2" stroke="none" d="M15 28q4-5 9 0t9 0a9 9 0 0 1-18 0"/>""",
	"plant":
	"""<path d="M23 27C8 28 4 17 4 9q19 0 19 18ZM24 24Q21 5 43 4Q44 24 24 24" fill="#80d785"/><path d="M24 31V21l9-7" fill="none"/>
		<path d="M10 28h28l-4 15H14Z" fill="#ec8061"/><rect x="8" y="26" width="32" height="6" rx="2" fill="#ffb65e"/>""",
	"palette":
	"""<path d="M5 30C-4 9 28-6 41 14q9 14-7 15-12 0-9 8C29 50 9 43 5 30Z" fill="#ffd390"/>
		<g stroke="none"><circle cx="12" cy="24" r="5" fill="#16b993"/><circle cx="19" cy="14" r="5" fill="#ff6469"/><circle cx="31" cy="15" r="5" fill="#8673dd"/></g><circle cx="17" cy="35" r="3" fill="white"/>""",
	"orbit":
	"""<circle cx="24" cy="23" r="16" fill="#a29bee"/><path d="M12 16q3-5 9-5" stroke="#f5eeff"/>
		<path d="M9 23Q-6 37 18 28T39 13L35 10Q52 6 42 20T8 39Q-4 40 9 23Z" fill="#ffe77b" stroke-width="2"/>""",
	"phones":
	"""<path d="M7 31V21a17 17 0 0 1 34 0v10" fill="none" stroke-width="6"/><path d="M7 28V21a17 17 0 0 1 34 0v7" fill="none" stroke="#b592ff" stroke-width="2"/>
		<rect x="3" y="22" width="13" height="19" rx="5" fill="#b592ff"/><rect x="32" y="22" width="13" height="19" rx="5" fill="#b592ff"/>""",
	"dice":
	"""<g transform="rotate(-14 24 24)"><rect x="7" y="7" width="34" height="35" rx="7" fill="#ff8966"/><rect x="7" y="6" width="34" height="31" rx="7" fill="#fff8df"/>
		<path d="M15 14h.1m18 0h.1m-18 15h.1m18 0h.1" stroke-width="5"/><circle cx="24" cy="22" r="4" fill="#ff6c69" stroke="none"/></g>""",
	"map":
	"""<path d="M4 11l13-5 14 5 13-5v31l-13 5-14-5-13 5Z" fill="#9de2aa"/><path d="M17 6v31l14 5V11Z" fill="#ffe58b"/>
		<path d="M24 31Q14 21 14 16a10 10 0 1 1 20 0Q34 21 24 31" fill="#ff7865"/><circle cx="24" cy="16" r="4" fill="white" stroke="none"/>""",
	"home":
	"""<path d="M8 19H40V43H8Z" fill="#ffdeb1"/><path d="M3 21L24 3l21 18-4 5-17-14L7 26Z" fill="#ff8163"/>
		<path d="M18 42V27h12v15Z" fill="#63c0b1"/>""",
	"snow":
	"""<path d="M24 3v42M6 13l36 22M6 35l36-22M17 7l7 6 7-6M17 41l7-6 7 6M6 21l8-3-1-8M35 38l-1-8 8-3M6 27l8 3-1 8M42 21l-8-3 1-8" stroke="#7ce4ff" stroke-width="4" fill="none"/>""",
	"heart":
	"""<path fill="#d6375b" d="M24 44L8 29C-6 15 10-2 24 11C38-2 54 15 40 29Z"/>
		<path fill="#ff6572" stroke="none" d="M24 37L8 23C0 12 14 2 24 14C34 2 48 12 40 23Z"/>
		<path fill="none" stroke="#fff6ea" stroke-width="3.4" d="M10 23h8l4-7 5 14 3-7h8M11 15q1-3 5-3"/>""",
	"happy":
	(
		"""<circle cx="24" cy="24" r="21" fill="#27b9a1"/><circle cx="24" cy="21.5" r="18" stroke="none" fill="#73f1c3"/>
		<path d="M12 14Q15 10 20 10" stroke="white" fill="none" stroke-width="3"/>"""
		+ FACE
		+ GRIN
	),
	"worry":
	(
		"""<circle cx="24" cy="24" r="21" fill="#a49ae9"/><circle cx="24" cy="21.5" r="18" stroke="none" fill="#d1bfff"/>
		<path d="M12 16l5-2m14 0 5 2M19 31q5-6 10 0" fill="none"/><path fill="#8cdbff" d="M39 3q-11 14 0 14T39 3"/>"""
		+ FACE
	),
	"coin":
	"""<circle cx="24" cy="25" r="20" fill="#ed862c"/><circle cx="23" cy="22" r="18.6" fill="#ffd64c"/>
		<circle cx="23" cy="22" r="13.4" fill="#ffb732" stroke="#ffed90"/>
		<path fill="none" d="M28 16c-11-5-15 5-5 6s6 11-5 6m5-17v22" stroke="#89501b" stroke-width="3.6"/>
		<path fill="#fffbea" stroke="none" d="M37 1l2.8 7L47 11l-7.2 2.6L37 21l-2.6-7.4L27 11l7.4-3Z"/>""",
	"favor":
	"""<circle cx="33" cy="17" r="9" fill="#a886ff"/><path fill="#9d7bfd" d="M23 28q19-10 22 8v4H23Z"/>
		<path fill="#d0acff" d="M3 40Q4 24 17 24t14 16q-12 6-28 0Z"/><circle cx="17" cy="16" r="11" fill="#dec2ff"/>
		<path d="M12 12q1-3 5-3" stroke="white"/><path d="M34 44L24 34c-5-7 4-13 10-7 6-6 15 0 10 7Z" fill="#ff88a6"/>""",
	"bolt":
	"""<path fill="#ffad30" d="M26 3H39L29 18H41L16 45l3-17H7L17 3Z"/>
		<path fill="#ffed70" stroke="none" d="M19 5h16L24 21h12L20 38l3-14H11Z"/><path d="M21 9l-5 10" stroke="#fff"/>""",
	"dust":
	"""<path fill="#b27855" d="M5 25Q0 14 12 13Q16 2 26 9Q40 4 39 17Q49 24 41 31Q40 43 29 39Q20 49 13 39Q0 39 5 25Z"/>
		<path fill="#efbb7c" stroke="none" d="M7 24Q4 15 14 16Q16 5 26 13Q38 6 36 20Q45 27 35 33Q19 40 7 30Z"/>
		<path d="M15 22l5 2m12-2-5 2m-6 7 6-1M7 4l2 3m33 33 2 2" stroke-width="3"/><path stroke="#fff2bc" d="M12 19l3-1"/>""",
	"hot":
	"""<path d="M12 27V10a7 7 0 0 1 14 0v17a11 11 0 1 1-14 0Z" fill="#fff2de"/>
		<path d="M19 13v22" stroke="#ff674b" stroke-width="6"/><circle cx="19" cy="35" r="7" fill="#ff654b" stroke="none"/>
		<path stroke="#ffe7bd" d="M16 34l1-2"/><path fill="none" stroke="#ffae47" stroke-width="4" d="M34 23C27 15 39 15 33 7m9 13c-4-6 3-7 0-13"/>""",
	"cold":
	"""<path d="M12 27V10a7 7 0 0 1 14 0v17a11 11 0 1 1-14 0Z" fill="#dcf7ff"/>
		<path stroke="#3fa6ed" stroke-width="6" d="M19 23v12"/><circle cx="19" cy="35" r="7" fill="#3fa6ed" stroke="none"/>
		<path stroke="#e2ffff" d="M16 34l1-2"/><path stroke="#80e4ff" stroke-width="3" d="M37 6v17m-7-13 14 9m0-9-14 9"/>""",
	"time":
	"""<circle cx="24" cy="24" r="20" fill="#f48643"/><circle cx="24" cy="23" r="16" fill="#fff5ce"/>
		<path stroke-width="4" d="M24 12v12l8 4"/><circle cx="24" cy="24" r="2" fill="#ff8d45"/>""",
	"day":
	"""<rect x="5" y="8" width="38" height="36" rx="7" fill="#ffd580"/><rect x="5" y="7" width="38" height="33" rx="6" fill="#fff9dc"/>
		<path fill="#fe725e" d="M5 19v-6q0-6 6-6h26q6 0 6 6v6Z"/>
		<path d="M15 4v8m18-8v8" stroke-width="4"/><path d="M16 28l6 5 10-9" stroke="#18ad90" stroke-width="4" fill="none"/>""",
	"sun": SUN_FACE + FACE + GRIN,
	"moon":
	"""<path d="M28 4C5 1-5 34 17 43q21 6 27-13C26 39 13 15 28 4Z" fill="#fed66b"/>
		<path d="M13 28q4 4 7 0" fill="none"/><path d="M36 4l3 7 7 3-7 3-3 7-3-7-7-3 7-3Z" fill="#fff7a2" stroke-width="1.5"/>""",
	"wind":
	"""<path fill="none" stroke="#87e7ef" stroke-width="5" d="M5 16h19c8 0 7-13-1-10q-3 1-3 4M9 25h27c12 0 9-15 1-12M4 34h20c8 0 8 11 0 9l-2-1"/>
		<path d="M32 43q-2-15 13-13 2 14-13 13Z" fill="#94ed9b"/>""",
	"rain": PUFF + '<path stroke="#64caff" stroke-width="5" d="M13 36l-3 6m15-6-3 7m15-7-3 6"/>',
	"storm":
	(
		PUFF
		+ '<path fill="#ffcf41" d="M22 21h13l-7 9h7L18 46l4-12h-8Z"/><path stroke="#61c4ff" stroke-width="4" d="M11 36l-2 5m31-5-2 5"/>'
	),
	"pin":
	"""<path d="M24 45Q6 28 7 19a17 17 0 1 1 34 0Q42 28 24 45Z" fill="#ff8669"/>
		<circle cx="24" cy="19" r="7" fill="#fff8de"/><path d="M13 16q1-6 7-8" stroke="white" fill="none"/>""",
	"list":
	"""<rect x="6" y="7" width="36" height="38" rx="6" fill="#efa55f"/><rect x="11" y="11" width="26" height="29" rx="3" fill="#fff6d9" stroke="none"/>
		<rect x="16" y="4" width="16" height="10" rx="3" fill="#6ed8b5"/><path fill="none" stroke="#1c896c" d="M14 22l3 3 5-6M14 32l3 3 5-6"/><path d="M26 23h6m-6 10h6"/>""",
	"wc":
	"""<g transform="rotate(31 24 22)"><rect x="21" y="3" width="6" height="28" rx="3" fill="#f4af61"/>
		<path d="M10 37q1-12 14-12t14 12" fill="#ff745f"/><rect x="7" y="36" width="34" height="6" rx="3" fill="#fb5949"/>
		<path d="M16 33q1-3 5-4" stroke="#fff2ad"/></g>""",
	"car":
	"""<path fill="#7fccea" d="M7 24l5-12q1-4 5-4h14q4 0 5 4l5 12"/>
		<path d="M14 22l4-9h12l4 9" stroke="none" fill="#fff8e2"/>
		<rect x="6" y="31" width="8" height="11" rx="3" fill="#465369"/><rect x="34" y="31" width="8" height="11" rx="3" fill="#465369"/>
		<rect x="3" y="21" width="42" height="15" rx="6" fill="#ff8461"/><path d="M10 28h3m22 0h3" stroke="#fff6ac" stroke-width="5"/><path d="M20 32h8"/>""",
	"aunt":
	"""<circle cx="24" cy="8" r="6" fill="#633d3d"/><rect x="14" y="9" width="20" height="7" rx="4" fill="#ffcb4c"/>
		<circle cx="24" cy="27" r="18" fill="#ffcca0"/><path d="M5 26q0-18 19-18t19 18Q33 25 23 15 14 25 5 26" fill="#724146"/>
		<circle cx="16" cy="28" r="7" fill="#ffc58d"/><circle cx="32" cy="28" r="7" fill="#ffc58d"/>
		<path d="M16 27v2m7-1h2m7-1v2M21 38q3 2 6 0" fill="none"/><path d="M6 34v2m36-2v2" stroke="#ffcf49" stroke-width="4"/>""",
	"chat":
	"""<path fill="#36b09c" d="M23 6Q3 6 3 23q0 10 9 14l-2 8 12-5q23 0 23-17Q45 6 23 6Z"/>
		<path fill="#6ef1b5" stroke="none" d="M24 8Q6 8 6 21t18 13q18 0 18-13T24 8"/><path d="M14 22h.1m10 0h.1m10 0h.1" stroke-width="5"/>""",
	"drop":
	"""<path d="M24 3Q6 23 7 29a17 16 0 0 0 34 0Q41 21 24 3Z" fill="#409be5"/>
		<ellipse cx="24" cy="27" rx="14" ry="12" stroke="none" fill="#7ee1ff"/><path d="M14 25l5-7" stroke="white" stroke-width="3"/>
		<path d="M20 29v2m11-2v2m-9 5q3-3 6 0" fill="none"/>""",
	"check":
	'<circle cx="24" cy="24" r="20" fill="#60ddaf"/><path d="M14 24l7 7 13-14" stroke-width="5" fill="none"/>',
	"alert":
	'<path d="M20 7q4-6 8 0l17 29q3 6-4 6H7q-7 0-4-6Z" fill="#ffb746"/><path d="M24 17v10m0 7v.5" stroke-width="5"/>',
	"key":
	"""<path fill="#ffc844" d="M21 31a14 14 0 1 1 10-10l13 13v9H33v-6h-6Z"/>
		<circle cx="15" cy="15" r="5" fill="#fff4cc"/><path d="M28 26l11 11" stroke="#fff6b3" stroke-width="3"/>""",
	"music":
	"""<path d="M18 35V11L40 5v25" fill="none" stroke-width="6"/><path d="M18 35V11L40 5v25" fill="none" stroke="#ee7fb9" stroke-width="3"/>
		<ellipse cx="12" cy="36" rx="9" ry="7" fill="#ff8298"/><ellipse cx="34" cy="30" rx="9" ry="7" fill="#c090ed"/>
		<path d="M19 17l20-6" stroke="#ed76ac" stroke-width="5"/>""",
}
var atlas := {}


func _init():
	for id in ART:
		var img := Image.new()
		if img.load_svg_from_string(SVG % ART[id], 2.5) != OK:
			push_error("Bad UI drawing: " + id)
			continue
		img.generate_mipmaps()
		atlas[id] = ImageTexture.create_from_image(img)
