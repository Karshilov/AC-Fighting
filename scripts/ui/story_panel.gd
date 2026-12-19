extends RefCounted

const Lang = preload("res://scripts/i18n/language.gd")
const Stories = preload("res://scripts/house_stories.gd")
const SCREENS := [
	"invite",
	"neighbor",
	"deep",
	"gossip",
	"reply",
	"journal",
	"find",
	"badge",
	"confirm_theft",
	"delivery",
	"album"
]


static func talk_option(ui, s):
	if "talk" not in s.used:
		ui.options.append([Lang.t("认真聊聊近况"), "deep"])
	else:
		ui.lines.append(Lang.t("今晚已经深聊过了，明天再续。"))


static func gossip(s) -> String:
	var clue: String = s.stories.clue(s)
	if not clue.is_empty():
		return clue
	if s.parking:
		return "我等会儿得用车，能去前门帮我挪一下吗？"
	if "move" in s.used:
		return "挪完车了？谢谢，油钱收到了吧？"
	if s.wash_due and not s.shirt:
		return "你明天面试吧？去洗衣房看看，咱俩可以换着洗。"
	if s.available("assist"):
		return "想开空调就叫我，我去跟阿姨聊两句。"
	if s.available("borrow"):
		return "冰箱里还有点空，要借格子就说一声。"
	return "阿姨出门的时候，客厅那把扫帚就归咱们管了。"


static func fill(ui, game, s):
	var book = s.stories
	var i: int = game.speaker
	if game.screen in game.CHAT:
		ui.heading = Lang.t(s.NEIGHBORS[i]) + "    /    " + Lang.t(s.ROOMS[i])
	match game.screen:
		"neighbor", "gossip":
			ui.lines = [Lang.t(book.greeting(s, i) if game.screen == "neighbor" else gossip(s))]
			talk_option(ui, s)
			if game.screen == "neighbor":
				ui.options.append([Lang.t("家里有什么新鲜事？"), "gossip"])
			ui.options.append([Lang.t("晚点再聊"), "play"])
		"deep":
			var topic: Dictionary = book.topic(i)
			var earlier: String = book.callback(i)
			if earlier != "":
				ui.lines.append(Lang.t(earlier))
			ui.lines.append(Lang.t(topic.question))
			for j in 2:
				var id: String = Stories.TALK[j]
				ui.options.append([Lang.t(topic.choices[j]), id, s.available(id, i)])
			ui.options.append([Lang.t("改天再接着聊"), "play"])
		"reply":
			ui.lines = [Lang.message(s.message).split("  ·  ", true, 1)[1]]
			if "bond" in s.used:
				ui.lines.append(Lang.t("「下次有事叫我。」    人情 +1"))
			ui.options = [[Lang.t("回头见"), "play"]]
		"invite":
			var event: Dictionary = book.invitation(s)
			ui.heading = Lang.t(event.title)
			ui.lines = [Lang.t(event.request), Lang.t("只约今晚。参加后，明天留意群里的消息。")]
			ui.options = [
				[Lang.t(event.action), "join_event", s.available("join_event")], [Lang.t("返回群聊"), "phone"]
			]
		"journal":
			ui.heading = Lang.t("合租手记    %d / 4") % book.found.size()
			var names := PackedStringArray()
			for person in 5:
				if not book.answers[person].is_empty():
					names.append(Lang.t(s.NEIGHBORS[person]) + " ×" + str(book.answers[person].size()))
			if names.is_empty():
				ui.lines.append(Lang.t("去客厅聊聊，或敲敲室友的门。每晚能深聊一次。"))
			else:
				ui.lines.append(Lang.t("聊过天的人    ") + "    ".join(names))
			var clue: String = book.clue(s)
			if clue != "":
				ui.lines.append(Lang.t(clue))
			for item in Stories.ITEMS:
				if item in book.found:
					ui.options.append([Lang.t(Stories.TITLES[item]), "read_" + item])
			if book.portrait_day:
				ui.options.append([Lang.t("我们的合影"), "album"])
			elif "photo" in book.found and "tape" in book.found:
				ui.options.append(
					[
						Lang.t("约大家重拍一张    ·    深聊 %d / 2 人") % mini(book.friends(), 2),
						"portrait",
						s.available("portrait")
					]
				)
			ui.options.append([Lang.t("返回群聊"), "phone"])
		"find":
			var item: String = game.keepsake
			ui.heading = Lang.t(Stories.TITLES[item])
			ui.lines = Array(Lang.t(Stories.DETAILS[item]).split("\n"))
			if item == "receipt":
				ui.options.append([Lang.t("拨给面馆    ") + Stories.NUMBER, "delivery"])
			ui.options.append([Lang.t("翻看合租手记"), "journal"])
			ui.options.append([Lang.t("收好"), "play"])
		"badge", "confirm_theft":
			ui.heading = Lang.t("蓝绳工牌") + "    /    " + Lang.t(s.NEIGHBORS[book.owner(s)])
			if game.screen == "badge":
				ui.lines = [Lang.t("照片底下盖着红章。「涉密区域通行证，遗失请立即报告。」")]
				ui.options = [
					[Lang.t("联系失主，亲手归还    ·    人情 +2"), "give_back"],
					[Lang.t("偷走工牌……"), "confirm_theft"],
					[Lang.t("留在原处"), "play"]
				]
			else:
				ui.lines = [Lang.t("手机震了一下。失主正在群里找它，马上就要报警。"), Lang.t("注意！偷走工牌会永久改变这份租约的结局。")]
				ui.options = [[Lang.t("再想想"), "badge"], [Lang.t("确认偷走，隐瞒下落"), "steal"]]
		"delivery":
			ui.heading = Lang.t("北岸面馆") + "    " + Stories.NUMBER
			ui.lines = [Lang.t("招牌牛肉面，送到家。算今晚的正餐，不留隔夜饭。")]
			ui.stats = [
				ui.overnight_meter("heart", Lang.t("健康"), s.hp, Stories.NOODLES.x),
				ui.overnight_meter("happy", Lang.t("心态"), s.calm, Stories.NOODLES.y),
				["coin", Lang.t("零钱"), "$%d" % s.money, ui.SUN]
			]
			if "meal" in s.used:
				ui.lines.append(Lang.t("今晚已经吃过了，明天再点吧。"))
			ui.options = [
				[Lang.t("来一碗    $%d") % Stories.PRICE, "order", s.available("order")], [Lang.t("挂断"), "phone"]
			]
		"album":
			ui.heading = Lang.t("我们的合影") + "    /    " + Lang.t("第 %d 天") % book.portrait_day
			ui.lines = [Lang.t("这次没人站在镜头外面。背面有五个签名，还有一滴不知道谁蹭上去的辣油。"), Lang.t("照片就留在客厅圆桌上，给下一拨人。")]
			ui.options = [[Lang.t("翻看合租手记"), "journal"], [Lang.t("回头见"), "play"]]
