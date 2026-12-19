extends SceneTree

const Lease = preload("res://scripts/lease.gd")
var failures := 0
var checks := 0


func check(value: bool, message: String):
	checks += 1
	if not value:
		push_error(message)
		failures += 1


func _initialize():
	seed(862026)
	test_clock_and_visits()
	test_weather()
	test_housing()
	test_balance()
	test_sleep_contracts()
	test_breakfast()
	test_calendar()
	test_consistency()
	test_stories()
	test_invitations()
	test_power_watch()
	test_team_plays()
	var a := Lease.new()
	var early := a.warning()
	var tolerance := a.tolerance()
	var speed := a.speed()
	a.change(-50, -50)
	check(
		a.warning() < early and a.tolerance() < tolerance and a.speed() < speed, "health and calm modifiers"
	)
	check(a.act("move") and a.money == 25 and a.favors == 2 and not a.act("move"), "parking")
	check(a.act("fan") and a.money == 0 and a.minute == 990 and not a.act("pay"), "fan and no overdraft")
	check(a.act("assist") and a.ac and a.favors == 1 and not a.act("ac"), "assist")
	check(a.act("plunge") and not a.chores and a.act("rest") and not a.act("rest"), "one rest")
	var b := Lease.new()
	check(
		b.restore(bytes_to_var(var_to_bytes(a.snapshot()))) and b.snapshot() == a.snapshot(),
		"save round trip"
	)
	check(not b.restore({}), "reject truncated data")
	b.advance(11.0)
	b.sleep_night()
	check(not b.ac and b.minute == Lease.START and b.day == 2 and b.fan, "carry inventory")
	b = Lease.new()
	var hot := b.night_cost()
	b.fan = true
	check(b.night_cost().x > hot.x, "hot night mitigated")
	b.dirt = 80
	check(b.night_cost().x < hot.x, "dirty floor")
	b.money = 100
	check(b.act("robot") and b.act("pay") and b.minute == Lease.START and b.money == 35, "two free actions")
	b.sleep_night()
	check(b.dirt == 80, "robot offsets a normal night's mess")
	b.hp = 1
	b.sleep_night()
	check(b.ending == "热浪尽头" and b.day == 2, "health ending")
	b = Lease.new()
	b.calm = 5
	b.act("caught")
	check(b.ending == "群聊已静音" and not b.act("meal"), "calm ending")
	var leave := Lease.new()
	a = Lease.new()
	var absent := 0
	for day in range(1, 41):
		check(a.day == day and a.ending == "", "unexpected end on %d" % day)
		if a.away():
			absent += 1
			check(not a.aunt_home, "yoga during trip")
		if a.guarding():
			if not a.favors and a.parking:
				a.act("move")
			if a.act("book_cover") or a.act("cover_shift"):
				check(a.act("assist"), "cool down with a lookout")
		else:
			check(a.act("ac"), "cool down")
		if a.chores:
			check(a.act("perfect"), "toilet")
		if a.dirt >= 30:
			a.act("clean")
		if a.available("meal"):
			a.act("meal" if day == 40 else "extra")
		if a.reaction in [1, 2]:
			a.advance(11.0)
		a.sleep_night()
		if day == 30:
			check(a.decision and not a.available("meal"), "offer move out")
			check(leave.restore(a.snapshot()) and leave.decision, "restore decision")
			leave.choose(false)
			check(leave.day == 30 and leave.ending == "三十夜 · 自由搬走", "leave")
			a.choose(true)
	check(absent == 7, "Australia week")
	check(a.ending == "四十夜 · 盛夏退房" and a.score == a.hp + a.calm, "40 day score")
	print("Lease checks: ", checks, "  failures: ", failures)
	quit(1 if failures else 0)


func test_clock_and_visits():
	var s := Lease.new()
	check(s.clock_text() == "16:00" and s.activity() == "yoga", "move-in time")
	s.tick(10.0 * Lease.CLOCK_RATE)
	check(s.clock_text() == "16:10", "real time conversion")
	s.tick(50)
	check(s.activity() == "kitchen" and s.act("meal") and s.activity() == "sweep", "daily routine")
	s.tick(60)
	check(not s.daylight() and s.temperature(1) == 89, "sunset")
	s.minute = 1395.5
	check(not s.act("plunge") and s.minute == 1395.5, "reject overruns")
	s.tick(999)
	check(s.minute == Lease.MIDNIGHT and not s.act("pay"), "clock stops at midnight")
	var cut := Lease.new()
	cut.ac = true
	cut.reaction = 2
	cut.elapsed = 3.0
	cut.meter.minutes = 113
	cut.minute += 113
	cut.skip_minutes(30)
	check(
		(
			cut.meter.minutes == 120
			and cut.meter.forecast(cut) == 2
			and cut.minute == Lease.START + 143
			and not cut.ac
		),
		"meter runs until the actual cutoff during a chore"
	)
	var interrupted := Lease.new()
	interrupted.ac = true
	interrupted.respond(0.0)
	interrupted.act("meal")
	check(
		(
			interrupted.incident
			and not interrupted.ac
			and interrupted.reaction == 0
			and not interrupted.discovered
		),
		"cutoff during dinner"
	)
	var for_errands := Lease.new()
	for_errands.day = 2
	for_errands.away_start = 10
	for_errands.tick(120.0)
	check(
		(
			not for_errands.aunt_present()
			and for_errands.activity() == "out"
			and not for_errands.available("assist")
		),
		"out running errands"
	)
	for_errands.tick(60.0)
	check(for_errands.aunt_present() and for_errands.activity() != "out", "back from errands")
	var old := s.snapshot()
	for name in Lease.VISIT_FIELDS:
		old.erase(name)
	old.erase("minute")
	old.erase("aunt_home")
	old.yoga = true
	old.actions = 1
	check(s.restore(old) and s.minute == 1280 and s.aunt_home, "pre-clock save migration")
	for i in 5:
		s = Lease.new()
		s.move_in(i)
		var host := s.fan_host()
		check(i != host and not s.can_enter(host) and not s.act("visit_one"), "locked before offer")
		s.day = s.fan_day()
		s.chores = false
		check(not s.act("visit_two"), "no favor overdraft")
		s.favors = 2
		s.apply_weather(4)
		check(s.act("visit_two") and s.favors == 0 and not s.act("visit_one"), "stay booked once")
		var resumed := Lease.new()
		check(resumed.restore(s.snapshot()) and resumed.can_enter(host), "invitation restored")
		check(
			s.heat_cost() == ceili((s.bedroom_temp() - 79) / 2.0) and not s.night_terms().has("水霉味"),
			"shared fan"
		)
		s.sleep_night()
		check(s.guest_nights == 1 and s.can_enter(host) and s.carpet == Lease.Carpet.FLOODED, "second night")
		s.sleep_night()
		check(not s.can_enter(host) and not s.fan and not s.has_offer(), "invitation expires")
	s = Lease.new()
	s.apply_weather(3)
	s.ac = true
	s.tick(17.75)
	s.ac = false
	s.tick(80)
	var copy := Lease.new()
	check(copy.restore(s.snapshot()) and copy.drying_minutes == 17.75, "drying progress saved")
	copy.ac = true
	copy.tick(27.25)
	check(copy.carpet == Lease.Carpet.DRY, "natural time dries the carpet")


func test_housing():
	var s := Lease.new()
	s.move_in(3)
	check(s.bedroom_temp(false) == 92 and s.temperature() == 86 and s.temperature(-1) == 72, "zoned heat")
	check(s.bedroom_temp() == 89 and s.act("clip") and s.act("blind") and s.bedroom_temp() == 87, "shade")
	check(s.act("window") and s.bedroom_temp() == 84, "evening breeze")
	check(s.act("ac") and s.temperature(-1) == 64 and s.bedroom_temp() == 77, "zoned AC")
	s.reaction = 0
	s.respond(0.0)
	check(not s.discovered and s.reaction == 2 and s.ac, "hidden intention")
	s.advance(5)
	var save := s.snapshot()
	s = Lease.new()
	check(s.restore(save) and s.elapsed == 5.0, "restore pending decision")
	s.advance(5)
	check(not s.ac and not s.discovered and s.incident, "unwitnessed cutoff")
	s.investigate()
	check(s.discovered and s.act("agree") and s.act("ac") and s.ac, "negotiated restart")
	check(not s.act("ac"), "no healing exploit")
	s = Lease.new()
	s.move_in(0)
	s.ac = true
	s.respond(0.55)
	s.sleep_night()
	check(
		s.incident and s.ac and s.day == 1 and not s.discovered, "sleep interrupted without identity reveal"
	)
	s.sleep_night()
	check(s.day == 2, "sleep again")
	var lease_only: Dictionary = {}
	for field in Lease.LEASE_FIELDS:
		lease_only[field] = s.get(field)
	var first := Lease.new()
	check(
		first.restore(lease_only) and first.room == 0 and first.day == 2, "unassigned lease defaults to 101"
	)
	lease_only["carpet"] = Lease.Carpet.FLOODED
	check(not first.restore(lease_only), "reject partial room state")
	s = Lease.new()
	s.move_in(4)
	s.tick(60)
	check(s.ac and s.discovered and s.reaction == 0, "basement role reversal")
	var noisy := s.night_cost()
	s.act("plugs")
	check(s.night_cost().y > noisy.y and s.act("off"), "earplug and switch off")
	s = Lease.new()
	s.move_in(1)
	s.act("swap")
	s.sleep_night()
	check(s.favors == 2 and s.wash_due, "carry laundry promise")


func test_weather():
	var s := Lease.new()
	s.move_in(4)
	s.chores = false
	s.apply_weather(3)
	var first := s.mildew_cost()
	s.fan = true
	s.act("window")
	s.sleep_night()
	check(
		s.carpet == Lease.Carpet.DAMP and s.damp_nights == 1 and s.mildew_cost().y > first.y,
		"wet carpet persists and worsens"
	)
	s.act("ac")
	check(s.mildew_cost() == Vector2i.ZERO, "AC overnight preview")
	s.sleep_night()
	check(s.carpet == Lease.Carpet.DRY and s.damp_nights == 0, "overnight drying")
	s.apply_weather(4)
	s.can_help = false
	s.favors = 0
	s.ac = true
	check(not s.act("drain") and not s.act("call"), "storm requires two")
	check(s.act("ask") and not s.helper and not s.act("ask"), "no spam reroll")
	check(s.act("trade") and s.helper and s.debt, "zero favor alternative")
	var copy := Lease.new()
	check(copy.restore(s.snapshot()) and copy.helper and copy.carpet == Lease.Carpet.FLOODED, "restore flood")
	copy.sleep_night()
	check(
		copy.minute == 1080 and copy.carpet == Lease.Carpet.FLOODED and copy.helper,
		"AC alone cannot remove standing water"
	)
	check(s.act("drain") and s.carpet == Lease.Carpet.DAMP and not s.helper, "drain leaves damp")
	check(s.act("rest") and s.carpet == Lease.Carpet.DRY, "day drying")
	s.sleep_night()
	check(s.minute == 1080 and not s.debt, "repayment")
	s.sleep_night()
	check(s.day == 5 and s.minute == Lease.START and s.carpet == Lease.Carpet.FLOODED, "scheduled storm")
	check(s.act("swap") and s.promise, "laundry on storm day")
	s = Lease.new()
	s.move_in(4)
	s.apply_weather(4)
	check(s.act("call") and s.favors == 0 and s.act("drain"), "guaranteed help")
	s = Lease.new()
	s.move_in(4)
	s.apply_weather(4)
	s.can_help = true
	check(s.act("ask") and s.helper and s.favors == 1 and s.act("drain"), "volunteer help")
	s = Lease.new()
	s.move_in(2)
	s.apply_weather(4)
	check(s.act("join") and s.act("drain") and s.favors == 2 and not s.act("drain"), "upstairs assists once")
	s.respond(0)
	check(
		s.reaction == 0 and s.mildew_cost() == Vector2i.ZERO,
		"damp room does not reject AC or affect other floors"
	)
	s = Lease.new()
	s.apply_weather(4)
	check(s.act("decline") and not s.act("join"), "refuse politely")
	s.sleep_night()
	check(s.carpet == Lease.Carpet.DAMP and s.favors == 1, "other tenants cooperate")


func test_balance():
	var s := Lease.new()
	s.room = 1
	s.apply_weather(4)
	check(s.act("join"), "upstairs can promise help")
	s.sleep_night()
	check(s.helper and s.carpet == Lease.Carpet.FLOODED, "one night grace after a promise")
	s.sleep_night()
	check(
		not s.helper and s.carpet == Lease.Carpet.DAMP and s.favors == 1, "unkept promise cannot freeze B01"
	)
	s = Lease.new()
	s.room = 4
	s.tick(60)
	check(s.ac and s.act("off") and s.blower_cost() == Vector2i(2, 4), "short daytime blast")
	check(s.act("plugs") and s.blower_cost() == Vector2i(2, 1), "earplugs help with daytime blast")
	s.ac = true
	check(s.blower_cost() == Vector2i.ZERO, "never bill both daytime and overnight fan")
	s = Lease.new()
	s.room = 4
	check(s.act("quiet") and s.act("meal") and not s.ac and not "blower" in s.used, "negotiate before noise")
	s = Lease.new()
	s.dirt = 20
	s.day = s.away_start
	s.robot = true
	check(s.tomorrow_dirt() == 31, "robot still needs help during Australia week")
	s = Lease.new()
	s.dirt = 44
	s.ac = true
	s.chores = false
	s.minute = Lease.MIDNIGHT
	check(s.night_cost() == Vector2i.ZERO, "day one fatigue offsets cooling")
	s.dirt = 45
	check(s.night_cost() == Vector2i(-4, -2), "first dirt threshold")
	s.dirt = 75
	check(s.night_cost() == Vector2i(-8, -4), "second dirt threshold")
	s = Lease.new()
	s.heat = 89
	s.act("ac")
	s.reaction = 2
	s.advance(11)
	check(not s.ac and s.heat_cost() == 5 and "cutoff" in s.used, "cutoff leaves residual cooling")
	s.fan = true
	check(s.heat_cost() == 5, "relief does not stack")
	s.sleep_night()
	check(not "cutoff" in s.used, "no residual cooling next morning")
	s = Lease.new()
	s.act("ac")
	s.act("off")
	check(s.heat_cost() == 7, "manual cycling grants no residual cooling")
	s = Lease.new()
	s.day = 40
	s.hp = 100
	s.calm = 100
	s.act("pay")
	s.act("ac")
	s.reaction = 0
	s.sleep_night()
	check(s.score == 200 and s.ending == "四十夜 · 盛夏退房", "perfect finish remains possible")
	s = Lease.new()
	s.day = 30
	s.minute = Lease.MIDNIGHT
	s.calm = 1
	s.sleep_night()
	check(s.ending == "群聊已静音" and not s.decision, "failed night takes precedence over moving out")


# Check the arithmetic bounds used by Balance.lean against the actual game.
func test_sleep_contracts():
	var s := Lease.new()
	for d in range(1, 41):
		s.day = d
		var fatigue := 1 if d < 8 else 2 if d < 21 else 3 if d < 31 else 5
		var valid := true
		for spare in 9:
			s.minute = Lease.MIDNIGHT - 60 * spare
			valid = valid and s.sleep_debit() == maxi(0, fatigue - maxi(0, spare - 2))
			if d < 8 or d >= 32:
				continue
			s.room = 4
			s.carpet = Lease.Carpet.FLOODED
			s.damp_nights = 3
			s.shirt = true
			s.wash_due = d % 6 == 2
			s.chores = false
			s.dirt = 0
			for air in [false, true]:
				s.ac = air
				s.plugs = true
				valid = valid and s.night_cost().y <= (5 if s.wash_due else 0) - 15 - s.sleep_debit()
		check(valid, "fatigue and flooded-room bound, day %d" % d)
	for level in [0, 2]:
		s = Lease.new()
		s.room = level
		for heat in range(83, 90):
			s.heat = heat
			var valid := true
			for mask in 16:
				s.window_open = bool(mask & 1)
				s.blind = bool(mask & 2)
				s.fan = bool(mask & 4)
				s.used = ["cutoff"] if mask & 8 else []
				var raw := maxi(0, s.bedroom_temp() - 79)
				valid = valid and s.heat_cost() == (ceili(raw * 0.5) if mask & 12 else raw)
			check(valid, "temperature contract %d / %d" % [level, heat])
	check(
		Lease.REST.y == 4 and Lease.BREAKFAST.y <= 2 and Lease.LARGE_BREAKFAST.y <= 2,
		"flooded-room recovery bounds"
	)
	check(Lease.MEAL.y == 1 and Lease.WASH.y == 2 and Lease.PERFECT.y == 2, "other flooded-room bounds")
	for id in [
		"ac",
		"assist",
		"caught",
		"wash",
		"swap",
		"clean",
		"move",
		"packed",
		"meal",
		"extra",
		"borrow",
		"perfect",
		"plunge",
		"rest",
		"pay",
		"off",
		"quiet",
		"fan",
		"robot",
		"plugs",
		"boxes",
		"window",
		"tag",
		"ask",
		"trade",
		"call"
	]:
		s = Lease.new()
		s.money = 100
		s.room = 4
		s.ac = id == "off"
		s.carpet = Lease.Carpet.FLOODED
		var before := s.calm
		var ok := s.act(id)
		var bound: int = (
			{"clean": 3, "rest": 4, "wash": 2, "perfect": 2, "meal": 1, "extra": 1, "packed": 1, "borrow": 1}
			. get(id, 0)
		)
		check(
			ok and s.calm - before <= bound and (id != "rest" or not s.act("rest")),
			"mood gain bound for " + id
		)


func test_breakfast():
	for id in ["packed", "borrow", "extra"]:
		var s := Lease.new()
		s.day = s.away_start
		s.chores = false
		check(s.act(id) and not s.act("meal"), "one meal " + id)
		var gain := Vector2i(2, 1) if id == "packed" else Vector2i(4, 2)
		var expected := Vector2i(s.hp, s.calm) + s.night_cost() + gain
		var saved := Lease.new()
		check(saved.restore(s.snapshot()) and saved.breakfast_gain() == gain, "persist breakfast " + id)
		saved.sleep_night()
		check(Vector2i(saved.hp, saved.calm) == expected and not saved.stock, "next morning payout " + id)
	var s := Lease.new()
	check(
		s.toss_percent() == 45 and s.act("tag") and s.toss_percent() == 20 and s.TOSS_PENALTY == 7, "box risk"
	)
	s.day = 40
	check(
		not s.act("borrow") and not s.act("packed") and not s.act("extra") and s.act("meal"),
		"no storing breakfast on move-out day"
	)


func test_calendar():
	var s := Lease.new()
	var turns := 0
	var duties := 0
	var interviews := 0
	for day in range(1, 41):
		turns += int(Lease.MIDNIGHT - s.minute)
		duties += int(s.chores)
		interviews += int(s.wash_due)
		check(s.day == day and s.wash_due == (day % 6 == 2), "interview schedule day %d" % day)
		if day < 40:
			s.next_day()
	check(
		turns == 19200 and duties == 14 and interviews == 7 and s.money == 80,
		"forty days of income, chores and time"
	)
	s = Lease.new()
	s.money += 29 * 5 + 60
	for id in ["fan", "robot", "plugs", "boxes"]:
		check(s.act(id), "buy " + id)
	for i in 13:
		s.chores = true
		check(s.act("pay"), "pay duty " + str(i))
	s.chores = true
	check(s.money == 7 and not s.act("pay"), "29 moves cannot cover the full cart")
	check(s.act("move") and s.act("pay") and s.money == 2, "30 moves cover the full cart ignoring scheduling")


func test_consistency():
	var s := Lease.new()
	s.agreed = true
	s.discovered = true
	check(s.act("ac"), "cool once")
	var health := Vector2i(s.hp, s.calm)
	for i in 3:
		check(
			s.act("off") and s.act("ac") and Vector2i(s.hp, s.calm) == health,
			"manual switch without repeated healing"
		)
	s.agreed = false
	s.respond(0.0)
	s.advance(3.0)
	check(s.act("off") and s.reaction == 3 and is_equal_approx(s.elapsed, 7.0), "turn around mid-walk")
	s.advance(3.0)
	check(s.reaction == 0 and s.switches == 0 and not s.incident, "canceled trip leaves no false cutoff")
	s.act("ac")
	s.reaction = 2
	s.advance(10)
	check(not s.available("ac") and not s.available("assist"), "real cutoff requires agreement")
	check(
		s.act("agree") and s.act("ac") and Vector2i(s.hp, s.calm) == health,
		"restart after truce is not a second reward"
	)

	s = Lease.new()
	s.move_in(4)
	s.apply_weather(3)
	s.silenced = true
	s.act("ac")
	s.tick(31)
	s.act("off")
	s.day = 2
	s.dry_days = 0
	s.sleep_night()
	check(
		s.drying_minutes == 31.0 and s.carpet == Lease.Carpet.DAMP, "drying survives a night with the AC off"
	)
	s.act("ac")
	s.tick(14)
	check(s.carpet == Lease.Carpet.DRY, "finish drying the following day")
	s.apply_weather(3)
	s.tick(10)
	s.apply_weather(3)
	check(s.drying_minutes == 0, "new rain soaks the carpet again")
	s.day = 40
	s.apply_weather(4)
	check(not s.act("trade") and not s.act("visit_two"), "no commitments after the lease")

	s = Lease.new()
	s.move_in(4)
	s.tick(60.0)
	check(s.act("quiet") and not s.ac and not s.available("quiet"), "turn off upstairs AC by agreement")
	s = Lease.new()
	s.move_in(4)
	s.act("ac")
	check(not s.quiet_request_possible(), "cannot pay upstairs to undo your own switch")
	s = Lease.new()
	s.move_in(2)
	s.day = 7
	s.heat = 88
	s.act("clip")
	s.act("blind")
	s.act("window")
	var original := s.own_room_temp(true)
	check(
		(
			s.act("visit_one")
			and s.own_room_temp(true) == original
			and s.bedroom_temp() == s.temperature(Lease.LEVELS[s.fan_host()], true)
		),
		"own curtains stay at home during a visit"
	)
	s = Lease.new()
	check(s.act("wash") and not s.message.contains("面试"), "ordinary laundry has no imaginary interview")
	s.day = s.away_start
	check(s.act("pay") and not s.message.begins_with("阿姨"), "no instant reply from Australia")
	s = Lease.new()
	s.day = 39
	check(s.act("swap") and s.promise, "one last favor before moving")
	s.next_day()
	check(s.act("swap") and not s.promise, "no promise past the lease")
	var data := s.snapshot()
	data.drying_minutes = 999.0
	check(not s.restore(data), "reject impossible drying progress")


func test_stories():
	var outcomes := {}
	for room in 5:
		for rollout in 12:
			var s := Lease.new()
			s.move_in(room)
			s.stories.seed_id = rollout
			var owner := s.stories.owner(s)
			var tenant := s.stories.lounge(s)
			check(owner != room and tenant not in [room, s.fan_host(), 4], "roommate assignments")
			check(not s.act("answer_a", room) and not s.act("answer_a"), "no invisible speaker")
			s.minute = 1019.5
			var copy := Lease.new()
			check(copy.restore(s.snapshot()), "conversation seed saved")
			var id: String = Lease.Stories.TALK[rollout % 2]
			check(s.act(id, tenant) and copy.act(id, tenant) and copy.favors == s.favors, "stable chance")
			check(s.minute == 1049.5 and s.stories.lounge(s) == tenant and s.calm == 80, "talk across hour")
			outcomes[s.favors] = true
			check(not s.act("answer_b", owner), "one meaningful talk per night")
			s.next_day()
			var first: Dictionary = Lease.Stories.Dialogue.CHAPTERS[tenant][0]
			check(s.stories.callback(tenant) == first.followup[rollout % 2], "remember selected answer")
			check(s.act("answer_a", tenant) and s.stories.friends() == 1, "count unique friends")
			s.next_day()
			check(
				s.act("answer_b", tenant) and s.stories.farewell(tenant) == Lease.Stories.NOTES[tenant][1],
				"personal farewell"
			)
			s.next_day()
			check(s.act("answer_a", tenant) and s.stories.callback(tenant) == "", "replayable stories")
	check(outcomes.has(1) and outcomes.has(2) and outcomes.size() == 2, "favor can hit or miss")
	var lease := Lease.new()
	check(not lease.act("order") and not lease.act("steal") and not lease.act("photo"), "gate finds")
	check(lease.act("receipt") and not lease.act("receipt"), "pick up receipt once")
	lease.money = 11
	check(not lease.act("order"), "no overdraft for noodles")
	lease.money = 12
	lease.minute = 1405.25
	check(not lease.act("order"), "no delivery after midnight")
	lease.minute = 1405.0
	check(
		(
			lease.act("order")
			and lease.minute == 1440
			and lease.money == 0
			and lease.hp == 98
			and lease.calm == 96
		),
		"delivery result"
	)
	lease.next_day()
	lease.money = 40
	check(
		lease.act("order") and not lease.act("meal") and not lease.act("order") and not lease.stock,
		"dinner exclusivity"
	)
	lease.next_day()
	check(lease.act("packed") and not lease.act("order"), "can't double up after packing")
	lease.day = 40
	check(
		lease.act("tape") and lease.act("photo") and not lease.act("portrait"), "finds alone are not enough"
	)
	var fresh := Lease.new()
	var save := lease.snapshot()
	check(fresh.restore(save) and fresh.stories.owner(fresh) == lease.stories.owner(lease), "stable owner")
	check(
		(
			lease.act("give_back")
			and lease.favors == 3
			and not lease.act("give_back")
			and not lease.act("steal")
		),
		"return badge exactly once"
	)
	check(fresh.act("steal") and fresh.ending == Lease.Stories.ARREST, "secret finale on last day")
	fresh.sleep_night()
	check(
		(
			not fresh.act("give_back")
			and lease.restore(fresh.snapshot())
			and lease.ending == Lease.Stories.ARREST
		),
		"arrest persists"
	)
	save.stories.answers[0].append(2)
	check(not fresh.restore(save), "reject impossible answer")
	save.erase("stories")
	check(fresh.restore(save) and fresh.stories.found.is_empty(), "pre-story save migration")


func test_invitations():
	for i in 12:
		var s := Lease.new()
		s.stories.seed_id = i
		var seen := []
		for day in range(1, 41):
			s.day = day
			s.used.clear()
			s.minute = Lease.START
			var index := s.stories.event_index(day)
			if index < 0:
				check(not s.available("join_event"), "no invitation off schedule")
				continue
			check(index not in seen and (day >= 26 or index < 4), "no duplicate or early ghost event")
			seen.append(index)
			check(
				s.act("join_event") and not s.act("join_event") and s.minute == Lease.START + 25, "one visit"
			)
			var resumed := Lease.new()
			check(
				resumed.restore(s.snapshot()) and not resumed.available("join_event"),
				"pending invitation saved"
			)
			resumed.next_day()
			check(resumed.message == Lease.Stories.INVITES[index].followup, "tomorrow's follow-up")
			var control := Lease.new()
			control.restore(s.snapshot())
			control.used.clear()
			control.next_day()
			check(control.message != resumed.message, "unanswered invitation expires")
			match index:
				0:
					check(resumed.hp == control.hp + 3, "pickles")
				1:
					check(resumed.money == control.money + 5, "lamp sale")
				2:
					check(resumed.calm == control.calm + 4, "cat purr")
				3, 5:
					check(resumed.favors == control.favors + 1, "neighbor favor")
				4:
					check(resumed.dirt == control.dirt - 15, "clean kitchen")
		check(seen.size() == 6, "six different invitations")


func test_power_watch():
	var s := Lease.new()
	s.move_in(0)
	var warning := s.warning()
	check(s.act("lookout") and s.warning() > warning and not s.act("lookout"), "one live lookout")
	s.agreed = true
	check(s.act("ac") and not s.has_lookout() and s.meter.forecast(s) == 2, "overnight projection")
	s.tick(59.75)
	s.act("off")
	s.tick(30)
	check(s.meter.forecast(s) == 1, "short use only one mark")
	s.act("ac")
	s.skip_minutes(60.25)
	s.act("off")
	check(s.meter.minutes == 120 and s.meter.forecast(s) == 2, "cumulative AC across chore and off time")
	s.act("caught")
	s.act("caught")
	check(s.meter.forecast(s) == 3, "one extra mark at most for being caught")
	s.next_day()
	check(s.meter.level == 3 and s.meter.minutes == 0 and s.meter.forecast(s) == 2, "cooldown")
	s.agreed = true
	s.act("ac")
	s.next_day()
	check(s.guarding() and s.aunt_home and s.meter.forecast(s) == 0, "threshold starts full watch")
	for hour in range(16, 24):
		s.minute = float(hour * 60)
		check(
			s.aunt_present() and s.activity() == "guard" and not s.act("ac") and not s.act("assist"),
			"no walk or free assist at hour %d" % hour
		)
	s.minute = 1425
	check(not s.act("book_cover") and not s.act("cover_shift"), "no useless midnight booking")
	s.minute = 1424
	check(s.act("book_cover") and s.minute == 1439 and not s.act("cover_shift"), "no double payment")
	var copy := Lease.new()
	check(copy.restore(s.snapshot()) and copy.snapshot() == s.snapshot(), "phone and meter round trip")
	check(s.act("assist") and s.favors == 0 and "booked" not in s.used, "single use")
	s.act("off")
	check(not s.act("ac") and not s.act("assist"), "watch continues after first start")
	s.next_day()
	check(not s.guarding() and s.meter.level == 0 and s.available("ac"), "chair put away")
	var old := s.snapshot()
	old.erase("chat")
	old.erase("meter")
	check(
		copy.restore(old) and copy.meter.level == 0 and not copy.chat.posts.is_empty(), "old diary migration"
	)
	var broken := s.snapshot()
	broken.meter.minutes = NAN
	check(not copy.restore(broken), "invalid meter")
	broken = s.snapshot()
	broken.chat.posts.append([1])
	check(not copy.restore(broken), "invalid message")
	s = Lease.new()
	s.away_start = 9
	s.day = 8
	s.meter.level = 4
	s.agreed = true
	s.act("ac")
	s.next_day()
	for i in 7:
		check(
			not s.guarding() and s.away() and s.activity() == "out" and s.available("ac"), "defer during trip"
		)
		s.next_day()
	check(s.guarding() and s.aunt_present(), "deferred inspection on return")
	s.room = 4
	s.carpet = Lease.Carpet.DAMP
	s.tick(135)
	check(
		not s.ac and not s.quiet_request_possible() and s.carpet == Lease.Carpet.DAMP,
		"no upstairs auto-start through guard"
	)
	s.favors = 0
	check(not s.act("book_cover") and s.act("cover_shift") and s.debt and s.act("assist"), "trade a shift")
	s.tick(45)
	check(s.carpet == Lease.Carpet.DRY, "coordinated drying under guard")
	s.act("off")
	check(not s.act("cover_shift"), "cannot promise the same shift twice")
	s.next_day()
	check(s.minute == 1080 and not s.debt, "debt honored")
	s.day = 40
	s.meter.level = Lease.Watch.LIMIT
	check(not s.act("cover_shift"), "no future debt past lease")
	s = Lease.new()
	s.move_in(2)
	var initial := s.chat.posts.size()
	s.act("rest")
	check(s.chat.posts.size() == initial, "keep solo diary out of chat")
	s.tick(180)
	check(s.chat.posts.size() == initial + 1, "evening check-in crosses a time skip")
	for i in 100:
		s.chat.send(1, 1200 + i, "Roommate  ·  %d" % i)
	check(
		s.chat.posts.size() == Lease.Chat.LIMIT and s.chat.unread == Lease.Chat.LIMIT,
		"bounded message history"
	)


func test_team_plays():
	var s := Lease.new()
	s.move_in(3)
	var old := s.snapshot()
	old.erase("crew")
	check(s.crew.available(s) and not s.crew.second_screen(s), "dry basement sits out")
	s.apply_weather(3)
	check(s.crew.second_screen(s), "wet carpet brings a second screen")
	s.apply_weather(4)
	check(not s.crew.available(s), "no one plays during a flood")
	s.meter.level = 5
	s.carpet = Lease.Carpet.DAMP
	check(not s.crew.available(s), "no pickup through a guard")
	s.meter.level = 0
	s.aunt_home = false
	check(not s.crew.available(s), "no screen when nobody is watching")
	s.aunt_home = true
	var friend := s.stories.lounge(s)
	var calm := s.calm
	check(s.act("teammate_caught", friend) and s.calm == calm and s.caught == 0, "volunteer bears risk")
	check(s.crew.suspicion[friend] == 1 and s.crew.suspicion[s.room] == 0, "separate suspicion")
	check(s.meter.forecast(s) == 1, "volunteer still draws a mark")
	check(s.act("caught") and s.crew.streak == 2 and s.crew.badges.is_empty(), "two stops")
	check(s.act("ac") and s.crew.streak == 0, "break the streak")
	s.act("off")
	for i in 4:
		s.act("caught")
	check(s.crew.suspicion[s.room] == 3 and s.crew.badges == ["zone"], "bounded suspicion and one badge")
	var restored := Lease.new()
	var data := s.snapshot()
	check(restored.restore(data) and restored.snapshot() == data, "team save")
	data.crew.suspicion[2] = 4
	check(not restored.restore(data) and restored.snapshot() == s.snapshot(), "atomic suspicion validation")
	data = s.snapshot()
	data.crew.last = {0: "call", 2: "call"}
	data.crew.day = 1
	check(not restored.restore(data), "reject duplicate credit")
	check(restored.restore(old) and restored.crew.badges.is_empty(), "pre-team save")
	s.next_day()
	check(s.crew.suspicion[s.room] == 3, "caught last night")
	s.next_day()
	check(s.crew.suspicion[s.room] == 2 and s.crew.suspicion[friend] == 0, "clean night cools suspicion")
