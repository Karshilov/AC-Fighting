extends RefCounted

const Dialogue = preload("res://scripts/conversations.gd")
const ITEMS := ["receipt", "badge", "tape", "photo"]
const TITLES := {
	"receipt": "卷边的小票",
	"badge": "蓝绳工牌",
	"tape": "手写的磁带",
	"photo": "褪色的合影",
}
const DETAILS := {
	"receipt": "北岸面馆    847-555-0146\n牛肉面，加蛋，两副筷子。背面写着「送到门口就行，千万别按铃」。",
	"tape": "「去年夏天，B 面」。钥匙、挪车的喇叭、走调的琴。最后有人喊了一声「都往中间靠，定时器只有三秒！」",
	"photo": "五个陌生人在屋里挤成一排，最边上的人只剩一只耳朵。背面写着「下一拨住这儿的人，轮到你们了」。",
	"badge": "蓝绳工牌已经物归原主。现在它被系在一个特别大的钥匙圈上。",
}
const NUMBER := "847-555-0146"
const PRICE := 12
const NOODLES := Vector2i(14, 18)
const ARREST := "隐藏结局 · 三声敲门"
const TALK := ["answer_a", "answer_b"]
const DECISIONS := ["give_back", "steal"]
const ACTIONS := [
	"join_event",
	"answer_a",
	"answer_b",
	"give_back",
	"steal",
	"receipt",
	"tape",
	"photo",
	"order",
	"portrait"
]
const INVITES := [
	{
		"title": "西瓜保卫战",
		"request": "冰箱里塞不下那半个西瓜了。谁愿意来厨房，把案发现场消灭掉？",
		"action": "我来切，大家拿勺子",
		"result": "五把勺子齐刷刷碰了个杯。最后一口留给了最晚回家的人。",
		"followup": "有人把西瓜皮做成了凉拌菜，给你留了一碗。健康 +3。"
	},
	{
		"title": "纸箱集市",
		"request": "叔叔终于肯卖车库里的旧东西了。谁来帮我给这堆奇怪的东西标价？",
		"action": "给旧物写一份身世",
		"result": "你给缺腿的台灯挂上牌子。「北郊唯一会鞠躬的灯。」",
		"followup": "台灯卖掉了。买家还回了一礼。这是你的分成，$5。"
	},
	{
		"title": "纸箱里的猫",
		"request": "有只猫钻进了门口的空箱子，项圈上有地址。能陪我去隔壁敲门吗？",
		"action": "抱着箱子一起去",
		"result": "邻居接过猫。它看着你，转身又钻回箱子里。",
		"followup": "邻居发来一段呼噜声。猫今晚睡在你送去的箱子里。心态 +4。"
	},
	{
		"title": "迟到的纽扣",
		"request": "明天我得赶第一班车，外套的扣子刚掉进了沙发缝。谁有手电？",
		"action": "掀开坐垫，一起找",
		"result": "纽扣一颗，硬币七枚，还有一把没见过的钥匙。",
		"followup": "「赶上车了！下次换我帮你。」人情 +1。"
	},
	{
		"title": "多出来的碗",
		"request": "连着三晚，晾碗架上都有六只碗。有人愿意陪我等最后一个洗碗的人吗？",
		"action": "留下来，把碗都擦干",
		"result": "你们擦干五只，拍了张照。柜子关上后，里面轻轻响了一声。",
		"followup": "照片里能数出六只。有个人连夜把厨房刷了一遍。脏乱 −15。"
	},
	{
		"title": "明天的语音",
		"request": "群里有条明天发的语音。听起来像你在问，今晚能不能开空调。敢一起听完吗？",
		"action": "把音量调小，听下去",
		"result": "一阵电流声。五个人同时说了句「开窗就好」。你也听见了自己的声音。",
		"followup": "那条语音消失了。室友截了张图发来。「我也听见了。」人情 +1。"
	}
]
const NOTES := [
	["我给你留了一盆罗勒。窗户朝哪边都能活。", "下次去看房，还是你打掩护，我试空调。"],
	["《请开窗》上架了。作词那栏填的咱家地址。", "我哥给《还有人在听》补了最后两个小节。"],
	["画寄给你了。冰箱最大的那一格写着你的名字。", "画展上真有人对着便当的纪念名单默哀。"],
	["第一场星空课满座。你戳的纸板还在用。", "孩子们给咱们那排窗户起了个名字，叫夏天座。"],
	["录音的最后是我们笑的声音。那段我舍不得剪。", "关门那一下终于录到了。后面还有你说的「再见」。"]
]
const GREETINGS := [
	["你闻到薄荷味了吗？刚有人拿我的花盆当烟灰缸。", "我发现朝车道那边长的叶子比较绿。它们也想搬走吧。"],
	["你走楼梯的节奏正好四四拍。可以再走一遍吗？", "楼下说我弹错了一个音。隔音居然好到这种程度。"],
	["你先别动，光落在你肩上，像一块融化的黄油。", "刚调出墙皮的颜色。名字想好了，叫押金。"],
	["今天的云像只趴着的猫。过两分钟你再看，尾巴就没了。", "看星星得先关灯。我刚把自己的拖鞋踢到床底下了。"],
	["最近在录一首新歌。邻居的割草机坚持要参加。", "我把开门声调低了八度。听起来像鲸鱼在打招呼。"]
]
var seed_id: int = Time.get_ticks_usec()
var found := []
var answers := [[], [], [], [], []]
var portrait_day := 0


func snapshot() -> Dictionary:
	return {"seed": seed_id, "found": found, "answers": answers, "portrait_day": portrait_day}


func restore(data) -> bool:
	if not data is Dictionary or not data.get("seed") is int or not data.get("found") is Array:
		return false
	if not data.get("answers") is Array or data.answers.size() != 5 or not data.get("portrait_day") is int:
		return false
	if data.portrait_day < 0 or data.portrait_day > 40:
		return false
	for item in data.found:
		if item not in ITEMS or data.found.count(item) != 1:
			return false
	for path in data.answers:
		if not path is Array or path.size() > 40:
			return false
		for choice in path:
			if choice not in [0, 1]:
				return false
	seed_id = data.seed
	found = data.found.duplicate()
	answers = data.answers.duplicate(true)
	portrait_day = data.portrait_day
	return true


# Separate streams keep the evening cast and finds stable through saves, time
# skips and menu previews without drawing from the weather or AC random stream.
func roll(key: String, day := 0) -> int:
	return hash([seed_id, key, day])


func lounge(s) -> int:
	var pool := [0, 1, 2, 3]
	pool.erase(s.room)
	pool.erase(s.fan_host())
	if s.room == 4:
		pool.erase(1)  # 102 may be called downstairs to help with a flood.
	return pool[(roll("lounge") + s.day) % pool.size()]


func owner(s) -> int:
	return (s.room + 1 + roll("owner") % 4) % 5


func appears(item: String) -> int:
	match item:
		"receipt":
			return 1
		"badge":
			return 3 + roll(item) % 4
		"photo":
			return 2 + roll(item) % 3
		"tape":
			return 5 + roll(item) % 5
	return 41


func present(s, item: String) -> bool:
	return item in ITEMS and item not in found and s.day >= appears(item)


func farewell(i: int) -> String:
	var last: int = Dialogue.CHAPTERS[i].size() - 1
	return NOTES[i][answers[i][last]] if answers[i].size() > last else ""


func friends() -> int:
	var n := 0
	for path in answers:
		if not path.is_empty():
			n += 1
	return n


func clue(s) -> String:
	if present(s, "receipt"):
		return "常去的那家面馆能送餐。电话在厨房水果碗旁的小票上。"
	if present(s, "badge"):
		return "有人见过一条蓝挂绳吗？上次好像放在客厅了。"
	if present(s, "photo"):
		return "二楼棋盘上有张老照片，拍的好像是咱们家。"
	if present(s, "tape"):
		return "地下室那堆纸箱旁边，谁落了盘磁带？"
	if "tape" in found and "photo" in found and portrait_day == 0:
		return "去年那群人留了个约定。找两位不同的室友聊聊，再用手机约大家合影。"
	return ""


func greeting(s, i: int) -> String:
	if "badge" in found and i == owner(s) and "give_back" in s.used:
		return "工牌我已经系在钥匙圈上了。刚才真吓了一跳，谢谢你。"
	if s.day == 1 and i == lounge(s) and "receipt" not in found:
		return clue(s)
	return GREETINGS[i][(roll("greet", i) + floori(s.day * 0.5)) % 2]


func topic(i: int) -> Dictionary:
	var n: int = answers[i].size()
	var chapters: Array = Dialogue.CHAPTERS[i]
	if n < chapters.size():
		return chapters[n]
	return Dialogue.ENCORES[(roll("encore", i) + n) % Dialogue.ENCORES.size()]


func callback(i: int) -> String:
	var n: int = answers[i].size()
	if n == 0 or n >= Dialogue.CHAPTERS[i].size():
		return ""
	return Dialogue.CHAPTERS[i][n - 1].followup[answers[i].back()]


# One surprise per six-day window. Swap the order within each pair, keeping
# the last pair for the unsettling stretch of the lease.
func event_index(day: int) -> int:
	if day < 2 or day > 36:
		return -1
	var slot := floori((day - 2) / 6.0)
	if (day - 2) % 6 != roll("invite", slot) % 5:  # Final possible date is day 36.
		return -1
	return slot ^ (roll("pair", slot >> 1) % 2)


func invitation(s) -> Dictionary:
	var index := event_index(s.day)
	return INVITES[index] if index >= 0 and "join_event" not in s.used else {}


func morning(s, joined: bool):
	if joined:
		var index := event_index(s.day - 1)
		if index >= 0:
			match index:
				0:
					s.change(3, 0)
				1:
					s.money += 5
				2:
					s.change(0, 4)
				3, 5:
					s.favors += 1
				4:
					s.dirt = maxi(0, s.dirt - 15)
			s.message = INVITES[index].followup
			s.record()
	if not invitation(s).is_empty():
		s.message = "合租群  ·  今晚有人想找个伴。按 P 看看。"
		s.record()


func available(s, id: String, i: int) -> bool:
	if id == "join_event":
		return not invitation(s).is_empty()
	if id in TALK:
		return i >= 0 and i < answers.size() and i != s.room and "talk" not in s.used
	if id in DECISIONS:
		return present(s, "badge")
	if id == "order":
		return "receipt" in found and s.money >= PRICE and "meal" not in s.used
	if id == "portrait":
		return portrait_day == 0 and "tape" in found and "photo" in found and friends() >= 2
	return present(s, id)


func resolve(s, id: String, i: int):
	if id in TALK:
		var choice := TALK.find(id)
		var reply: String = topic(i).replies[choice]
		var chance := mini(70, 40 + 15 * answers[i].size())
		answers[i].append(choice)
		s.used.append("talk")
		s.change(0, 2)
		s.message = s.NEIGHBORS[i] + "  ·  " + reply
		if roll("talk", s.day) % 100 < chance:
			s.favors += 1
			s.used.append("bond")
		return
	match id:
		"join_event":
			s.message = invitation(s).result
			s.used.append(id)
		"give_back":
			found.append("badge")
			s.used.append(id)
			s.favors += 2
			s.message = s.NEIGHBORS[owner(s)] + "  ·  " + "你救了我！这可是涉密实验室的门禁卡。欠你两个人情。"
		"steal":
			s.ending = ARREST
			s.message = "门外传来三声敲门声。猫眼里闪过一片蓝光。"
		"order":
			s.money -= PRICE
			s.used.append("meal")
			s.apply_delta(NOODLES)
			s.message = "热汤里躺着两颗溏心蛋。纸袋底下还有一小罐冰汽水。"
		"portrait":
			portrait_day = s.day
			s.change(0, 5)
			s.message = "这次五个人都在画面里。大家把新照片留在了客厅的圆桌上。"
		_:
			found.append(id)
			s.message = {
				"receipt": "面馆电话存好了。按 P 就能点外卖。", "photo": "收好老照片。背面还有一行小字。", "tape": "磁带转起来，整栋房子也跟着唱了起来。"
			}[id]
