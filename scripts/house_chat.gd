extends RefCounted

# Keep phone messages separate from the single-player activity log. The last
# field marks a tenants-only message. The landlady never receives those.
const LIMIT := 60
const PEOPLE := ["阿姨", "叔叔", "室友", "合租群", "楼上", "B01", "102", "我"]
var posts := []
var unread := 0


func snapshot() -> Dictionary:
	return {"posts": posts, "unread": unread}


func restore(data) -> bool:
	if not data is Dictionary or not data.get("posts") is Array or not data.get("unread") is int:
		return false
	if data.posts.size() > LIMIT or data.unread < 0 or data.unread > data.posts.size():
		return false
	for row in data.posts:
		if (
			not row is Array
			or row.size() != 4
			or not row[0] is int
			or not row[1] is int
			or not row[2] is String
			or not row[3] is bool
		):
			return false
		if row[0] < 1 or row[0] > 40 or row[1] < -1 or row[1] > 1440:
			return false
	posts = data.posts.duplicate(true)
	unread = data.unread
	return true


func migrate(history: Array):
	for entry in history:
		if entry is String:
			var parts: PackedStringArray = entry.split("   ", true, 1)
			if parts.size() == 2:
				var day := parts[0].to_int()
				if day >= 1 and day <= 40:
					relay(day, -1, parts[1])
	unread = 0


func relay(day: int, minute: int, raw: String):
	# Chores, meals, face-to-face conversations and private favors stay in
	# the diary. Named roommates post their own lines via send().
	var parts := raw.split("  ·  ", true, 1)
	if parts.size() == 2 and parts[0] in PEOPLE:
		send(day, minute, raw, parts[0] in ["B01", "102", "室友", "楼上"])


func send(day: int, minute: int, raw: String, private := true):
	var row := [day, minute, raw, private]
	if not posts.is_empty() and posts.back() == row:
		return
	posts.append(row)
	if posts.size() > LIMIT:
		posts.pop_front()
	if not raw.begins_with("我  ·  "):
		unread = mini(LIMIT, unread + 1)


func welcome(s):
	var name_: String = s.NEIGHBORS[s.stories.lounge(s)]
	send(s.day, int(s.minute), name_ + "  ·  " + "欢迎！紫色气泡是室友小群。关于空调的事，千万别发大群。")
	send(s.day, int(s.minute), "室友  ·  她会查电表。开过加一格，满两小时或开着过夜再加一格。")


func check_in(s, before: float):
	# Crossing the threshold in a chore or in free play delivers the same post.
	var at: int = 18 * 60 + 20 + s.stories.roll("chat", s.day) % 100
	if before >= at or s.minute < at:
		return
	var line := ""
	if s.guarding():
		line = "她说只坐五分钟。这都翻了十遍账单了。" if not s.ac else "都别再碰开关。她还在数那几格电。"
	elif s.wash_due and not s.shirt:
		line = "@你  明天面试穿哪件？我刚把洗衣机腾出来。"
	elif s.parking and s.stories.roll("parking", s.day) % 2 == 0:
		line = "@你  车道能腾一下吗？油钱我出，还欠你个人情。"
	elif s.weather >= 3 and s.carpet != s.Carpet.DRY:
		line = "雨声盖住了风机声。楼下地毯干了记得说一声。"
	elif s.away():
		line = "厨房水槽里的碗已经能叠到水龙头了。谁先回家谁救一下。"
	elif s.meter.forecast(s) == s.Watch.LIMIT:
		line = "照这个用电量，她下次在家肯定会搬椅子。要不要省着点？"
	elif s.day > 25:
		line = "刚才群里有六个人正在输入。咱们小群明明只有五个人。"
	else:
		line = ["谁把冰块冻成了一整块？切西瓜的刀还在吗？", "今晚谁先到家，麻烦把沙发上那件衬衫叫醒。", "有人想拼单吗？上次点的牛肉面还送了冰汽水。"][
			s.stories.roll("banter", s.day) % 3
		]
	send(s.day, at, s.NEIGHBORS[s.stories.lounge(s)] + "  ·  " + line)
