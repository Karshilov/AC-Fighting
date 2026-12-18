extends RefCounted

# All lasting effects are committed through act() or sleep_night().
const FAN := 25
const ROBOT := 55
const ROBOT_POWER := 7
const MEAL := Vector2i(3, 1)
const BREAKFAST := Vector2i(2, 1)
const LARGE_BREAKFAST := Vector2i(4, 2)
const TOSS_PENALTY := 7
const EARLY := 2
const REST := Vector2i(1, 4)
const COOL := Vector2i(1, 2)
const WASH := Vector2i(0, 2)
const PERFECT := Vector2i(-1, 2)
const PLUNGE := Vector2i(-3, -3)
const CAUGHT := 8
const ROOMS := ["101  花房", "102  琴房", "201  画室", "202  星空房", "B01  录音间"]
const LEVELS := [0, 0, 1, 1, -1]
const WEATHER := ["晚风", "闷热", "邻居聚会", "阵雨", "暴雨"]
enum Carpet { DRY, DAMP, FLOODED }
# Saves keep the original message text. Translate it only when displayed.
const HISTORY_ENTRY := "第 %02d 天   %s"
const WINDOW_MESSAGE := "推开窗，今晚是%s。"
const ROBOT_MESSAGE := "扫地机器人开始巡逻。每晚清走 %d 点脏乱。"
const TRIP_MESSAGE := "叔叔  ·  她去澳洲了。家里你们随意哈。还剩 %d 天。"
const BREAKFAST_MESSAGE := "加餐还在！早餐让健康 +%d，心态 +%d。"
const BUDGET_MESSAGE := "  周预算 +$12。"
const WALK_TIME := 10.0
const LEASE_FIELDS := [
	"day",
	"hp",
	"calm",
	"money",
	"dirt",
	"favors",
	"fan",
	"robot",
	"heat",
	"away_start",
	"yoga",
	"parking",
	"chores",
	"ac",
	"actions",
	"used",
	"message",
	"ending",
	"decision",
	"caught",
	"score",
	"stock"
]
const ROOM_FIELDS := [
	"room",
	"weather",
	"blind",
	"window_open",
	"plugs",
	"boxes",
	"reaction",
	"elapsed",
	"discovered",
	"incident",
	"agreed",
	"switches",
	"history",
	"wash_due",
	"laundry",
	"promise",
	"shirt",
	"silenced",
	"clip",
	"tag",
	"carpet",
	"damp_nights",
	"helper",
	"debt",
	"can_help",
	"dry_days"
]
const SAVE_FIELDS := LEASE_FIELDS + ROOM_FIELDS
var carpet := Carpet.DRY
var damp_nights := 0
var helper := false
var debt := false
var can_help := false
var dry_days := 0
var room := 0
var weather := 0
var blind := false
var window_open := false
var plugs := false
var boxes := false
var clip := false
var tag := false
var laundry := false
var wash_due := false
var promise := false
var shirt := false
var silenced := false
var history := []
# 1 = anonymous complaint, 2 = on the way, 3 = returning downstairs.
var reaction := 0
var elapsed := 0.0
var discovered := false
var incident := false
var agreed := false
var switches := 0
var day := 1
var hp := 84
var calm := 78
var money := 20
var dirt := 15
var favors := 1
var fan := false
var robot := false
var heat := 86
var away_start := randi_range(9, 19)
var yoga := true
var parking := true
var chores := true
var ac := false
var actions := 3
var used := []
var message := "阿姨  ·  热了就开窗呀，外头还有风呢。"
var ending := ""
var decision := false
var caught := 0
var score := 0
var stock := false


func away() -> bool:
	return day >= away_start and day < away_start + 7


func toss_percent() -> int:
	return 0 if away() else (20 if tag else 45)


func breakfast_gain() -> Vector2i:
	return BREAKFAST if "safe" in used and "borrow" not in used else LARGE_BREAKFAST


func move_in(id: int):
	room = id
	discovered = room == 4
	if room == 4:
		message = "B01  ·  风机就在隔壁。楼上开冷气，这里又冷又响。"
	record()


func record():
	var entry := HISTORY_ENTRY % [day, message]
	if history.is_empty() or history.back() != entry:
		history.append(entry)
	if history.size() > 20:
		history.pop_front()


func temperature(level := 0, overnight := false) -> int:
	if level < 0:
		return 64 if ac else 72 + roundi((heat - 86) * 0.35)
	if level == 0:
		return 74 if ac else heat
	var daylight := actions >= 2 and not overnight and weather < 3
	return (74 if ac else heat) + (6 if daylight else 3)


func bedroom_temp(overnight := true) -> int:
	var level: int = LEVELS[room]
	var temp := temperature(level, overnight)
	if level >= 0 and not ac:
		if blind:
			temp -= 2 if level == 1 else 1
		if window_open and weather in [0, 2]:
			temp -= 3
	return temp


func window_noise() -> bool:
	return window_open and not ac and weather == 2 and not plugs


func respond(roll: float):
	if room == 4 or agreed or reaction != 0 or carpet != Carpet.DRY:
		return
	var chance := 0.37 if actions > 0 else 0.54
	reaction = 2 if roll < chance else (1 if roll < chance + 0.21 else 0)
	elapsed = 0.0


func advance(dt: float, witnessed := false) -> bool:
	if reaction == 0 or decision or ending != "":
		return false
	elapsed += dt
	if reaction == 3:
		if elapsed >= WALK_TIME:
			reaction = 0
			elapsed = 0
		return false
	if elapsed < WALK_TIME:
		return false
	incident = true
	elapsed = 0
	if reaction == 2:
		ac = false
		used.append("cutoff")
		switches += 1
		discovered = discovered or witnessed
		reaction = 3
		message = "B01  ·  对不起，风机就在我床头。今晚能关了吗？" if discovered else "咔哒。出风口没动静了。刚才谁经过客厅？"
	else:
		reaction = 0
		message = "B01  ·  风管响得睡不着，能少开一会儿吗？" if discovered else "合租群  ·  有人听见那阵嗡嗡声吗？可以关一会儿吗？"
	record()
	return true


func investigate():
	if room != 4 and incident and not discovered:
		discovered = true
		message = "B01  ·  刚才是我。你站在这儿听听，床头比这儿还响。"
		record()


func tension() -> float:
	return clampf((day - 1) / 65.0 + maxf(0.0, 75.0 - calm) / 100.0, 0, 1)


func warning() -> float:
	return 0.35 + hp * 0.015


func tolerance() -> float:
	return 0.06 + calm * 0.002


func speed() -> float:
	return 1.75 + hp * 0.016


func snapshot() -> Dictionary:
	var result := {}
	for key in SAVE_FIELDS:
		result[key] = get(key)
	return result.duplicate(true)


func restore(data: Dictionary) -> bool:
	# Housing data is optional as a group. Never apply a partial room state.
	var keys := SAVE_FIELDS if data.has("room") else LEASE_FIELDS
	if not data.has("room"):
		for key in ROOM_FIELDS:
			if data.has(key):
				return false
	for key in keys:
		if not data.has(key) or typeof(data[key]) != typeof(get(key)):
			return false
	if (
		data.has("room")
		and (data.room < 0 or data.room >= ROOMS.size() or data.weather not in [0, 1, 2, 3, 4])
	):
		return false
	for key in keys:
		set(key, data[key])
	if history.is_empty():
		record()
	return true


func change(body: int, mood: int) -> void:
	hp = clampi(hp + body, 0, 100)
	calm = clampi(calm + mood, 0, 100)
	if hp == 0:
		ending = "潮湿的长夜" if room == 4 and carpet != Carpet.DRY else "热浪尽头"
	elif calm == 0:
		ending = "群聊已静音"


func apply_delta(delta: Vector2i):
	change(delta.x, delta.y)


func available(id: String) -> bool:
	if decision or ending != "":
		return false
	if id in ["ask", "call", "trade", "join", "decline", "drain"]:
		if carpet != Carpet.FLOODED:
			return false
		if id == "drain":
			return helper and actions > 0
		if helper:
			return false
		if room != 4:
			return id in ["join", "decline"] and "decline" not in used
		match id:
			"ask":
				return "ask" not in used
			"call":
				return favors > 0
			"trade":
				return not debt
		return false
	match id:
		"plugs":
			return not plugs and money >= 3
		"boxes":
			return not boxes and money >= 5
		"clip":
			return not clip and room != 4
		"tag":
			return day < 40 and not tag
		"window":
			return true
		"blind":
			return clip and room != 4
		"off":
			return ac
		"agree":
			return room != 4 and discovered and not agreed and favors > 0
		"quiet":
			return room == 4 and not silenced and favors > 0
		"restart":
			return not ac and "ac" in used and agreed
		"borrow":
			return day < 40 and favors > 0 and actions > 0 and not "meal" in used
		"packed", "extra":
			return day < 40 and actions > 0 and not "meal" in used
		"fan":
			return not fan and money >= FAN
		"robot":
			return not robot and money >= ROBOT
		"pay":
			return chores and money >= 10
	if actions <= 0:
		return false
	match id:
		"ac", "caught":
			return not ac and "ac" not in used
		"assist":
			return available("ac") and favors > 0 and yoga
		"wash", "swap":
			return not laundry
		"perfect", "plunge":
			return chores
		"move":
			return parking
		"meal":
			return not "meal" in used
		"clean":
			return dirt > 0
		"rest":
			return not id in used
	return false


func act(id: String) -> bool:
	if not available(id):
		return false
	var spends := (
		id
		not in [
			"pay",
			"fan",
			"robot",
			"plugs",
			"boxes",
			"clip",
			"tag",
			"window",
			"blind",
			"off",
			"agree",
			"quiet",
			"restart",
			"ask",
			"call",
			"trade",
			"join",
			"decline"
		]
	)
	var drying := ac and carpet == Carpet.DAMP
	if spends:
		actions -= 1
	match id:
		"ask":
			used.append(id)
			helper = can_help
			message = "102  ·  我这就下去，地毯旁见。" if helper else "102  ·  刚要出门。能帮我顶明早的班吗？"
		"trade", "call":
			if id == "call":
				favors -= 1
			else:
				debt = true
			helper = true
			message = "室友  ·  我带水桶去 B01。来地毯边搭把手。"
		"join":
			helper = true
			message = "B01  ·  多谢！我在地下室卧室的地毯边等你。"
		"decline":
			used.append(id)
			message = "B01  ·  知道了，我晚点再问问其他人。"
		"drain":
			carpet = Carpet.DAMP
			helper = false
			change(-2, 2)
			if room != 4:
				favors += 1
			message = "两个人把水挤出来了。还得开空调吹干地毯。"
		"plugs":
			money -= 3
			plugs = true
			message = "耳塞已放在枕边。睡觉时自动戴上。"
		"boxes":
			money -= 5
			boxes = true
			message = "扁饭盒到手。第二份可以压成两格了。"
		"clip":
			clip = true
			message = "从窗台捡到长尾夹。可以把窗帘夹严了。"
		"tag":
			tag = true
			message = "在饭盒上写了名字。阿姨清走它的概率降到 20%。"
		"window":
			window_open = not window_open
			message = WINDOW_MESSAGE % WEATHER[weather] if window_open else "窗户关上了。"
		"blind":
			blind = not blind
			message = "夹紧窗帘。太阳晒不进来了。" if blind else "拉开窗帘。"
		"off", "quiet":
			if id == "quiet":
				silenced = true
				favors -= 1
			ac = false
			reaction = 0
			message = "室友  ·  行，今晚用风扇。" if silenced else "关掉了中央空调。"
		"agree":
			agreed = true
			favors -= 1
			reaction = 0
			message = "B01  ·  谢谢帮忙换床位，我今晚去沙发睡。空调可以开。"
		"restart":
			ac = true
			message = "室友已经同意。冷气重新吹了起来。"
		"wash", "swap":
			laundry = true
			shirt = true
			if id == "swap":
				promise = true
				message = "室友  ·  谢谢收衣服！衬衫我替你洗，明天帮你一次。"
			else:
				apply_delta(WASH)
				message = "衬衫晾好了。今晚可以安心准备明天的面试。"
		"fan":
			fan = true
			money -= FAN
			message = "小风扇到了。今后热夜的损耗减半。"
		"robot":
			robot = true
			money -= ROBOT
			message = ROBOT_MESSAGE % ROBOT_POWER
		"pay":
			chores = false
			money -= 10
			message = "阿姨  ·  收到十块。下回记得提前说哦。"
		"ac", "assist":
			used.append("ac")
			ac = true
			if room != 4:
				apply_delta(COOL)
			if id == "assist":
				favors -= 1
				message = "室友  ·  我问了她三个垃圾分类的问题。快开！"
			else:
				message = "咔哒。客厅降到了 74°F。"
			respond(randf())
		"caught":
			caught += 1
			change(0, -CAUGHT)
			message = "阿姨  ·  你也在调时间呀？那个是空调哦。" if tension() < 0.5 else "阿姨  ·  @你  刚才站在那儿多久了？"
		"perfect", "plunge":
			chores = false
			dirt = maxi(0, dirt - 8)
			if id == "perfect":
				apply_delta(PERFECT)
				message = "一击疏通！手艺值十块，成就感另算。"
			else:
				apply_delta(PLUNGE)
				message = "终于通了。你决定把这双袜子留在今天。"
		"move":
			parking = false
			favors += 1
			money += 5
			change(-2, 0)
			message = "室友  ·  谢谢挪车！油钱转你了，下次我帮你打掩护。"
		"meal", "extra", "packed", "borrow":
			used.append("meal")
			stock = id != "meal"
			apply_delta(MEAL)
			message = "大份放在别人的格子里。明早看看它还在不在。" if stock else "饭盒刚好卡进你那格。还能塞下一根葱。"
			if id in ["packed", "borrow"]:
				used.append("safe")
				if id == "borrow":
					favors -= 1
					used.append("borrow")
				message = "借到了一格。明早有大份早餐。" if id == "borrow" else "小份刚好塞进去！没占别人的位置。"
		"clean":
			dirt = maxi(0, dirt - 35)
			change(-2, 3)
			message = "收拾完了。沙发底下竟然还有一把车钥匙。"
		"rest":
			used.append(id)
			apply_delta(REST)
			message = "戴上耳机。暂时忘了群里还有 37 条未读。"
	if drying and spends:
		carpet = Carpet.DRY
		damp_nights = 0
		record()
		message = "地毯终于干了。水霉味散了，可以关机睡觉了。"
		if room != 4:
			message = "合租群  ·  地下室地毯干了，谢谢大家！"
			respond(randf())
	record()
	if (
		room == 4
		and actions == (1 if "shift" in used else 2)
		and spends
		and not ac
		and not silenced
		and (day == 1 or randf() < 0.64)
	):
		ac = true
		used.append("blower")
		message = "楼上  ·  地毯还没干吧？我开冷气，你再忙一阵就能干。" if carpet == Carpet.DAMP else "楼上  ·  晒得像烤箱，空调我先开了哈。"
		record()
	return true


func apply_weather(kind: int):
	weather = kind
	if weather < 3:
		dry_days += 1
		return
	dry_days = 0
	if weather == 4:
		carpet = Carpet.FLOODED
		message = "暴雨灌进 B01，地毯泡水了。按 P 在群里找人帮忙。" if room == 4 else "B01  ·  水漫进屋里了，谁能搭把手？按 P 回复。"
		if helper:
			message = "室友  ·  雨又大了。人手够了，在地毯旁等你。"
	elif carpet != Carpet.FLOODED:
		carpet = Carpet.DAMP
		message = "雨从窗井渗进来了。地毯湿透，要开空调吹干。" if room == 4 else "合租群  ·  雨水又渗进地下室了。"
	record()


func mildew_cost() -> Vector2i:
	if room != 4 or carpet == Carpet.DRY or (ac and carpet == Carpet.DAMP):
		return Vector2i.ZERO
	var severity := mini(3, damp_nights) + int(carpet == Carpet.FLOODED)
	return Vector2i(3 + severity, 7 + 2 * severity)


func fatigue() -> int:
	return 1 + int(day >= 8) + int(day >= 21) + 2 * int(day >= 31)


func sleep_debit() -> int:
	return maxi(0, fatigue() - EARLY * actions)


func blower_cost() -> Vector2i:
	if room != 4 or ac or "blower" not in used:
		return Vector2i.ZERO
	return Vector2i(2, 1 if plugs else 4)


func heat_cost() -> int:
	if ac or room == 4:
		return 0
	var loss := maxi(0, bedroom_temp() - 79)
	return ceili(loss * 0.5) if fan or "cutoff" in used else loss


func tomorrow_dirt() -> int:
	return clampi(dirt + (18 if away() else 7) - (ROBOT_POWER if robot else 0), 0, 100)


# The bedtime receipt and the actual settlement use the same signed deltas.
func night_terms() -> Dictionary:
	var terms: Dictionary = {}
	var fatigue_loss := sleep_debit()
	if fatigue_loss:
		terms["疲劳"] = -Vector2i.ONE * fatigue_loss
	if room == 4:
		if ac:
			terms["冷气风机"] = Vector2i(-3, -3 if plugs else -9)
		elif blower_cost() != Vector2i.ZERO:
			terms["白天风机"] = -blower_cost()
		if mildew_cost() != Vector2i.ZERO:
			terms["水霉味"] = -mildew_cost()
	elif ac:
		terms["制冷"] = Vector2i.ONE
	elif heat_cost():
		var label := "风扇后余热" if fan else "停机后余热" if "cutoff" in used else "闷热"
		terms[label] = -Vector2i.ONE * heat_cost()
	if window_noise():
		terms["邻居音乐"] = Vector2i(0, -3)
	if wash_due:
		terms["衬衫"] = Vector2i(0, 5 if shirt else -4)
	if dirt >= 45:
		terms["脏乱"] = Vector2i(-4, -2) if dirt < 75 else Vector2i(-8, -4)
	if chores:
		terms["欠值日"] = Vector2i(0, -10)
	return terms


func night_cost() -> Vector2i:
	var total := Vector2i.ZERO
	for delta: Vector2i in night_terms().values():
		total += delta
	return total


func sleep_night() -> void:
	if decision or ending != "":
		return
	if reaction in [1, 2]:
		advance(WALK_TIME)
		return
	var cost := night_cost()
	change(cost.x, cost.y)
	if ending != "":
		return
	if ac and carpet == Carpet.DAMP:
		carpet = Carpet.DRY
		damp_nights = 0
	elif carpet != Carpet.DRY:
		damp_nights += 1
		# If the player lives upstairs, two other tenants can eventually deal with standing water.
		if room != 4 and carpet == Carpet.FLOODED and ("decline" in used or damp_nights >= 2):
			carpet = Carpet.DAMP
			helper = false
			message = "B01  ·  我和隔壁一起把水清掉了。地毯还是潮的。"
			record()
	dirt = tomorrow_dirt()
	score = hp + calm
	if day == 40:
		ending = "四十夜 · 盛夏退房"
	elif day == 30:
		decision = true
	else:
		next_day()


func choose(stay: bool) -> void:
	if not decision:
		return
	decision = false
	if stay:
		next_day()
	else:
		ending = "三十夜 · 自由搬走"


func next_day() -> void:
	var tossed := stock and "safe" not in used and not away() and randf() < toss_percent() / 100.0
	var breakfast := breakfast_gain()
	day += 1
	actions = 2 if debt else 3
	var owed := debt
	debt = false
	used.clear()
	if owed:
		used.append("shift")
	ac = false
	elapsed = 0
	reaction = 0
	agreed = false
	silenced = false
	can_help = randf() < 0.55
	laundry = false
	shirt = false
	wash_due = day % 6 == 2
	chores = (day - 1) % 3 == 0
	parking = randf() < 0.48
	yoga = not away() and randf() < 0.74
	heat = randi_range(83, 89)
	message = "阿姨  ·  今天在家练瑜伽。请大家轻一点。" if yoga else "阿姨  ·  出门买菜。窗户开着就好。"
	if tension() > 0.5 and yoga:
		message = "阿姨  ·  @你  昨晚听到的声音，是你吗？"
	if away():
		message = TRIP_MESSAGE % (away_start + 7 - day)
	record()
	if stock:
		if tossed:
			message = "阿姨  ·  @你  写了名字也得放回自己格子呀。" if tag else "阿姨  ·  @你  那盒没写名字的我帮你处理了。"
			change(0, -TOSS_PENALTY)
		else:
			apply_delta(breakfast)
			message = BREAKFAST_MESSAGE % [breakfast.x, breakfast.y]
	stock = false
	if promise:
		promise = false
		favors += 1
		record()
		message = "室友  ·  衣服洗好了，欠你一次。人情 +1。"
	if day % 7 == 1:
		money += 12
		message += BUDGET_MESSAGE
	record()
	if owed:
		message = "昨晚说好了帮室友顶班，今天还剩两个时段。"
		record()
	var kind := randi_range(0, 2)
	if day == 2:
		kind = 3
	elif day == 5:
		kind = 4
	elif day > 5 and dry_days > 0 and randf() < 0.34:
		kind = 4 if randf() < 0.38 else 3
	apply_weather(kind)
