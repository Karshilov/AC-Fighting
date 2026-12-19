extends RefCounted

# One record per lease. Only a settled play can write to the highlight reel.
const BADGES := {"zone": "23 联防", "yoga": "一波卡视野", "screen": "挡拆配合", "volunteer": "我去当坏人", "team": "正在呼叫狱友"}
const STICKERS := {"[全场最佳]": "zone", "[已冻成冰块]": "freeze"}
const JOBS := {"switch": "按开关", "call": "引开阿姨", "scout": "提前报信", "first": "挡住视线", "relay": "接力补位"}
var suspicion := [0, 0, 0, 0, 0]
var streak := 0
var badges := []
var last := {}
var last_day := 0
var won := false


func snapshot() -> Dictionary:
	return {
		"suspicion": suspicion, "streak": streak, "badges": badges, "last": last, "day": last_day, "won": won
	}


func restore(data) -> bool:
	if (
		not data is Dictionary
		or not data.get("suspicion") is Array
		or data.suspicion.size() != 5
		or not data.get("badges") is Array
		or not data.get("last") is Dictionary
		or not data.get("day") is int
		or data.day < 0
		or data.day > 40
		or not data.get("won") is bool
		or not data.get("streak") is int
		or data.streak not in [0, 1, 2, 3]
	):
		return false
	for points in data.suspicion:
		if not points is int or points not in [0, 1, 2, 3]:
			return false
	for key in data.badges:
		if not BADGES.has(key) or data.badges.count(key) > 1:
			return false
	var roles: Array = data.last.values()
	for who in data.last:
		if (
			not who is int
			or who not in [0, 1, 2, 3, 4]
			or not JOBS.has(data.last[who])
			or roles.count(data.last[who]) > 1
		):
			return false
	if (data.day == 0 and not roles.is_empty()) or (data.won and "switch" not in roles):
		return false
	suspicion = data.suspicion.duplicate()
	badges = data.badges.duplicate()
	last = data.last.duplicate()
	streak = data.streak
	last_day = data.day
	won = data.won
	return true


func unlock(id: String):
	if id not in badges:
		badges.append(id)


func caught(s, who: int):
	suspicion[who] = mini(3, suspicion[who] + 1)
	if "seen%d" % who not in s.used:
		s.used.append("seen%d" % who)
	streak = mini(3, streak + 1)
	if streak == 3:
		unlock("zone")


func cool_off(s):
	for who in suspicion.size():
		if "seen%d" % who not in s.used:
			suspicion[who] = maxi(0, suspicion[who] - 1)


func invited(s) -> bool:
	return (
		s.day == 1
		or s.carpet == s.Carpet.DAMP
		or suspicion[s.room] > 0
		or s.stories.roll("pickup", s.day) % 3 == 0
	)


func available(s) -> bool:
	return (
		s.available("ac")
		and s.aunt_present()
		and "pickup" not in s.used
		and s.reaction == 0
		and s.carpet != s.Carpet.FLOODED
		and invited(s)
	)


func second_screen(s) -> bool:
	return s.room == 4 or s.agreed or s.carpet == s.Carpet.DAMP


func invite(s):
	if not available(s):
		return
	var name_: String = s.NEIGHBORS[s.stories.lounge(s)]
	var offer := "今晚来个挡拆？你到温控器前按 R。我去当坏人也行。"
	if suspicion[s.room] > 0:
		offer = "她现在盯防你。你叫她一声，我去按？温控器前按 R。"
	elif s.day > 24:
		offer = "先别回消息。她在数谁的手机亮了。到开关前按 R。"
	s.chat.send(s.day, int(s.minute), name_ + "  ·  " + offer)


func settle(s, play):
	if not available(s):
		return
	s.used.append("pickup")
	last_day = s.day
	last = play.credit.duplicate()
	won = play.outcome == "on"
	var operator_name: String = "我" if play.driver == s.room else s.NEIGHBORS[play.driver]
	var friend: String = s.NEIGHBORS[s.stories.lounge(s)]
	s.chat.send(s.day, int(s.minute), operator_name + "  ·  " + "算了，我去当坏人。你们看我手势。")
	if "tried" not in s.used and not last.is_empty():
		s.used.append("tried")
	if "scout" in last.values():
		s.chat.send(s.day, int(s.minute), s.NEIGHBORS[play.scout] + "  ·  " + "她要转头了。三、二……快！")
	if won:
		s.act("ac")
		if "first" in last.values() or "relay" in last.values():
			unlock("screen")
		if play.driver == s.room:
			unlock("volunteer")
		if last.size() == s.NEIGHBORS.size():
			unlock("team")
		var reply: String = ["凉了凉了。谁在出风口放了双袜子？", "别动，等我把枕头举到出风口下吹一会儿。", "咱们这配合，打球的时候怎么就没有呢？"][
			s.stories.roll("win", s.day) % 3
		]
		if s.day >= 25:
			reply = "有风了。她还在看刚才站人的地方。" if s.day % 2 else "她刚才在对着我们站过的位置点名。"
		elif last.size() == 5:
			s.chat.send(s.day, int(s.minute), s.NEIGHBORS[play.relay] + "  ·  " + "[已冻成冰块]")
		s.chat.send(s.day, int(s.minute), friend + "  ·  " + reply)
	elif play.outcome == "caught":
		s.act("caught" if play.driver == s.room else "teammate_caught", play.driver)
		var reply: String = ["她这防守得打 23 联防吧。", "下次谁来防守一下阿姨？", "三次了。要不给她发个最佳防守球员？"][streak - 1]
		s.chat.send(s.day, int(s.minute), s.NEIGHBORS[play.first] + "  ·  " + "[全场最佳]")
		s.chat.send(s.day, int(s.minute), friend + "  ·  " + reply)
	else:
		s.message = "室友  ·  你们倒是按啊。我已经假装找了三遍眼镜了。"
		s.record()
