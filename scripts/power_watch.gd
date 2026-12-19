extends RefCounted

const LIMIT := 5
const LONG_RUN := 120.0
const BOOKING := ["book_cover", "cover_shift"]
const GUARD_POST := "阿姨  ·  @所有人  电表转得有点快。今天我就坐在开关对面，陪大家吹自然风。"
const CHECK := "阿姨  ·  这几天电表走得快。下次再涨，我就搬把椅子过来。"
const RETURN := "叔叔  ·  她从澳洲打电话回来问电表了。回来那天，你们自己跟她说哈。"
var level := 0
var minutes := 0.0
var since := 1
var watches := 0
var wins := 0
var misses := 0
var shaded := 0


func snapshot() -> Dictionary:
	return {
		"level": level,
		"minutes": minutes,
		"since": since,
		"watches": watches,
		"wins": wins,
		"misses": misses,
		"shaded": shaded
	}


func restore(data) -> bool:
	if not data is Dictionary or not data.get("level") is int or not data.get("minutes") is float:
		return false
	if (
		data.level < 0
		or data.level > LIMIT
		or not is_finite(data.minutes)
		or data.minutes < 0
		or data.minutes > 480
	):
		return false
	for key in ["since", "watches", "wins", "misses", "shaded"]:
		if not data.get(key) is int or data[key] < 0:
			return false
	if data.since < 1 or data.since > 40 or data.watches > 40 or data.wins > data.watches or data.shaded > 40:
		return false
	since = data.since
	watches = data.watches
	wins = data.wins
	misses = data.misses
	shaded = data.shaded
	level = data.level
	minutes = data.minutes
	return true


func guarding(s) -> bool:
	return level == LIMIT and not s.away()


# Score one evening once, including AC started by another tenant. Cycling the
# switch neither erases the run time nor multiplies the start cost.
func forecast(s) -> int:
	if guarding(s):
		return 0
	if level == LIMIT:
		return LIMIT
	var ran: bool = s.ac or minutes > 0 or "ac" in s.used or "blower" in s.used
	var rise := int(ran) + int(s.ac or minutes >= LONG_RUN) + int("spotted" in s.used)
	return clampi(level + (rise if rise > 0 else -1), 0, LIMIT)


func rollover(s):
	watches += int(guarding(s))
	wins += int(guarding(s) and "ac" in s.used)
	shaded += int(s.blind)
	level = forecast(s)
	minutes = 0.0


func brief(s):
	var who: String = s.NEIGHBORS[s.cover_person()]
	if guarding(s):
		s.chat.send(s.day, int(s.minute), who + "  ·  " + "她把椅子搬来了。我能把她引开五秒，动手前在小群里约我。")
		s.message = GUARD_POST
		return
	elif level == LIMIT and s.away() and s.day == s.away_start + 6:
		s.message = RETURN
	elif level >= 3 and s.aunt_present():
		s.message = CHECK
	else:
		return
	s.record()


func lookout(s) -> String:
	if s.away():
		return "她还在澳洲。记得回来前看一眼电表。"
	if not s.aunt_home:
		return "今晚她不回来。楼上想凉快的抓紧了。"
	if not s.aunt_present():
		return "她买菜去了，整点回来。开关那边现在没人。"
	return "我帮你盯着。第一次动开关时，我会提前给你信号。"


func arrange(s, id: String):
	var who: String = s.NEIGHBORS[s.cover_person()]
	var reply: String
	if id == "lookout":
		s.chat.send(s.day, int(s.minute), "我  ·  谁能帮我看看客厅？")
		s.used.append("lookout")
		reply = lookout(s)
	else:
		if id == "book_cover":
			s.favors -= 1
			s.chat.send(s.day, int(s.minute), "我  ·  能来帮忙引开阿姨吗？上次那个人情抵了。")
		else:
			s.debt = true
			s.chat.send(s.day, int(s.minute), "我  ·  明早我替你上班，今晚帮我把阿姨引开一会儿？")
		s.used.append("booked")
		reply = "成交。在温控器前按 Q 叫我。我一招手，你就按住开关！"
	s.message = who + "  ·  " + reply
	s.chat.send(s.day, int(s.minute), s.message)
