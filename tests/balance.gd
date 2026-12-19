extends SceneTree

# Play real leases through their public actions. Only human timing and choices
# are modelled. A daily seed keeps weather independent of UI/skill randomness.
const Lease = preload("res://scripts/lease.gd")
const MAIN := ["sleep", "routine", "rush", "stall", "fan", "casual", "social", "regular", "planner"]
const VARIANTS := ["no_fan", "no_robot", "no_cooling", "no_help", "pay", "simple", "expert"]
const PROBES := ["early", "tagged", "unmarked", "share", "curtains", "quiet", "no_chat", "team"]
const HEADER := "profile,room,n,d30_pct,d40_pct,mean40_all,p10_finish,p50_finish,p90_finish,mean_day,hp_out,calm_out,avg_caught,avg_cutoffs,avg_ac_nights,avg_wet_nights,avg_dirty_nights,avg_critical_nights,avg_pay,avg_fan_day,avg_robot_day,avg_money,avg_favors,mean30_all,full_nights_pct,avg_guard_nights,avg_guard_starts"
var runs := 128
var first := 0
var rooms := [0, 2, 4]
var profiles := MAIN.duplicate()
var skill := RandomNumberGenerator.new()
var profile: String
var s
var guards := 0
var guarded_starts := 0
var ac_nights := 0
var wet := 0
var dirty := 0
var critical := 0
var paid := 0
var fan_day := 0
var robot_day := 0
var full := 0
var nights := 0
var failed := false


func _initialize():
	for arg in OS.get_cmdline_user_args():
		if arg == "--all":
			rooms = [0, 1, 2, 3, 4]
		elif arg == "--variants":
			profiles.append_array(VARIANTS)
		elif arg == "--probes":
			profiles.append_array(PROBES)
		elif arg.begins_with("--runs="):
			runs = arg.get_slice("=", 1).to_int()
		elif arg.begins_with("--first="):
			first = arg.get_slice("=", 1).to_int()
		elif arg.begins_with("--profiles="):
			profiles = Array(arg.get_slice("=", 1).split(","))
		else:
			printerr("Unknown simulation option: ", arg)
			quit(2)
			return
	if runs <= 0 or first < 0 or profiles.is_empty():
		quit(2)
		return
	for id in profiles:
		if id not in MAIN and id not in VARIANTS and id not in PROBES:
			printerr("Unknown simulation profile: ", id)
			quit(2)
			return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://test-results"))
	var output := FileAccess.open("res://test-results/balance.csv", FileAccess.WRITE)
	if not output:
		printerr("Cannot write test-results/balance.csv: ", error_string(FileAccess.get_open_error()))
		quit(1)
		return
	output.store_line(HEADER)
	print("profile / room     30%    40%   mean40  P10/50/90 finish  HP/mood deaths")
	for id in profiles:
		profile = id
		for room in rooms:
			var line := batch(room)
			if failed:
				quit(1)
				return
			output.store_line(",".join(line))
			print(
				(
					"%-11s %-3s  %5s  %5s   %5s    %s/%s/%s     %s/%s"
					% [id, line[1], line[3], line[4], line[5], line[6], line[7], line[8], line[10], line[11]]
				)
			)
	output.close()
	quit()


func batch(room: int) -> Array:
	guards = 0
	guarded_starts = 0
	ac_nights = 0
	wet = 0
	dirty = 0
	critical = 0
	paid = 0
	fan_day = 0
	robot_day = 0
	full = 0
	nights = 0
	var days := 0
	var score30 := 0
	var score40 := 0
	var reached := 0
	var hp_out := 0
	var mood_out := 0
	var caught := 0
	var cutoffs := 0
	var cash := 0
	var favors := 0
	var finish: Array[int] = []
	for run in range(first, first + runs):
		var base := 862026 + run * 1009
		seed(base)
		s = Lease.new()
		s.move_in(room)
		s.stories.seed_id = base
		while s.ending == "":
			var today: int = s.day
			seed(base + today * 3)
			skill.seed = base + today * 3 + 1
			play_day()
			if s.ending != "":
				break
			settle()
			record_night()
			# next_day draws once for an exposed box before calendar rolls.
			seed(base + today * 3 + 2)
			if not (s.stock and "safe" not in s.used and not s.away()):
				randf()
			s.sleep_night()
			if s.decision:
				reached += 1
				score30 += s.score
				s.choose(true)
			if (
				s.money < 0
				or s.favors < 0
				or s.minute < Lease.START
				or s.minute > Lease.MIDNIGHT
				or s.day > 40
				or (s.ending == "" and s.day != today + 1)
			):
				push_error(
					"Invalid transition / %s / room %d / run %d / day %d" % [profile, room, run, today]
				)
				failed = true
				return []
		days += s.day
		caught += s.caught
		cutoffs += s.switches
		cash += s.money
		favors += s.favors
		if s.hp <= 0:
			hp_out += 1
		elif s.calm <= 0:
			mood_out += 1
		elif s.day == 40:
			finish.append(s.score)
			score40 += s.score
		else:
			failed = true
	finish.sort()
	var row: Array = [
		profile, Lease.ROOMS[room].left(3), runs, avg(reached * 100), avg(finish.size() * 100), avg(score40)
	]
	for p in [0.1, 0.5, 0.9]:
		row.append(finish[roundi(p * (finish.size() - 1))] if finish.size() > 0 else "-")
	row.append_array([avg(days), hp_out, mood_out])
	for value in [
		caught, cutoffs, ac_nights, wet, dirty, critical, paid, fan_day, robot_day, cash, favors, score30
	]:
		row.append(avg(value))
	row.append("%.1f" % (100.0 * full / maxi(1, nights)))
	row.append(avg(guards))
	row.append(avg(guarded_starts))
	return row


func avg(n: int) -> String:
	return "%.1f" % (float(n) / runs)


func record_night():
	nights += 1
	if s.guarding():
		guards += 1
		guarded_starts += int("ac" in s.used)
	ac_nights += int(s.ac)
	wet += int(s.carpet == Lease.Carpet.FLOODED or (s.carpet == Lease.Carpet.DAMP and not s.ac))
	dirty += int(s.dirt >= 45)
	var delta: Vector2i = s.night_cost()
	full += int(s.hp + delta.x >= 100 and s.calm + delta.y >= 100)
	critical += int(mini(s.hp + delta.x, s.calm + delta.y) <= 25)


func settle():
	if s.reaction in [1, 2]:
		s.advance(Lease.WALK_TIME, profile not in ["casual", "curtains"])
	if s.reaction == 3:
		s.advance(Lease.WALK_TIME)


func play_day():
	if profile == "sleep":
		return
	# Include searching, walking between floors and waiting out a glance.
	# These are assumptions about play pace, separate from chore costs.
	var seconds := (
		90
		if profile in ["casual", "curtains", "social", "team"]
		else 55 if profile in ["regular", "no_chat"] else 38
	)
	s.tick(seconds * Lease.CLOCK_RATE)
	if profile in ["routine", "rush", "stall"]:
		if profile == "stall":
			s.act("join")
		if profile != "routine":
			s.act("ac")
		s.act("meal" if s.day == 40 else "packed")
		s.act("rest")
		if profile == "routine":
			s.act("wash")
			if s.room == 4:
				s.act("off")
		return
	var casual := profile in ["casual", "curtains", "social", "team"]
	var fan_only := profile == "fan"
	var skilled := (
		not casual
		and profile != "no_chat"
		and (profile == "planner" or profile in VARIANTS or profile in PROBES)
	)
	var basement: bool = s.room == 4
	# Draw all skill samples even if an action is skipped.
	var timing := skill.randfn(0, 0.044 if skilled else 0.092 if casual else 0.068)
	var risk := skill.randf()
	var pack := skill.randf()
	if profile == "curtains" and not basement:
		s.act("clip")
		if not s.blind:
			s.act("blind")
		if s.window_open != (s.weather == 0):
			s.act("window")
	if not casual:
		if not basement:
			s.act("clip")
			if not s.blind:
				s.act("blind")
			if s.window_open != (s.weather in [0, 2]):
				s.act("window")
			if profile != "no_fan" and not s.fan and s.parking and s.money == 20:
				s.act("move")
			if profile != "no_fan" and s.act("fan"):
				fan_day += s.day
		if basement or s.fan:
			s.act("plugs")
		if not fan_only and profile != "no_robot" and s.act("robot"):
			robot_day += s.day
	if profile == "quiet" and basement and s.carpet == Lease.Carpet.DRY:
		s.act("quiet")
	if profile == "share" and not basement and s.carpet == Lease.Carpet.FLOODED:
		s.act("join")
		s.act("drain")
	if basement and profile != "no_help" and not fan_only:
		if s.carpet == Lease.Carpet.FLOODED:
			s.act("ask")
			if not s.helper and not s.act("call"):
				s.act("trade")
			s.act("drain")
	if s.chores:
		var should_pay: bool = (
			profile == "pay"
			or (not fan_only and (s.hp < 36 or s.calm < 33 or s.minute > Lease.START + 180 or s.robot))
		)
		if should_pay and s.act("pay"):
			paid += 1
		else:
			s.act("perfect" if absf(sin(timing * 3.2)) <= s.tolerance() else "plunge")
	if s.dirt >= (37 if skilled else 45):
		s.act("clean")
	if profile == "social":
		for item in ["receipt", "give_back", "photo", "tape"]:
			s.act(item)
		s.act("join_event")
		if s.day % 3 == 1:
			s.act("answer_a", s.stories.lounge(s))
		s.act("portrait")
		if s.hp <= 72 or s.calm <= 70:
			s.act("order")
	var safe: bool = skilled or fan_only or (not casual and pack < 0.65)
	if s.day == 40:
		s.act("meal")
	elif profile in ["tagged", "unmarked"]:
		if profile == "tagged":
			s.act("tag")
		s.act("extra")
	elif profile != "share" or not s.act("borrow"):
		s.act("packed" if safe and profile != "simple" else "meal")
	var dry: bool = basement and s.carpet == Lease.Carpet.DAMP
	var wants: bool = dry if basement else s.bedroom_temp() >= (84 if s.fan else 82)
	if wants and not fan_only and profile != "no_cooling" and s.guarding():
		# No-chat mirrors regular play but skips arranging a distraction.
		if profile not in ["casual", "curtains", "no_chat"] and (s.act("book_cover") or s.act("cover_shift")):
			var missed: bool = risk < (0.04 if skilled else 0.15)
			s.act("miss_cover" if missed else "assist")
			settle()
	elif wants and not fan_only and profile != "no_cooling" and s.available("ac"):
		var miss: float = 0.0 if profile == "expert" else (0.035 if skilled else 0.20 if casual else 0.10)
		if not casual and s.available("assist") and (not skilled or s.favors > 1 or basement):
			s.act("assist")
		elif (
			s.aunt_present()
			and (
				risk
				< miss * (1.45 - s.warning() * 0.35 + s.tension() * 0.5 + 0.08 * s.crew.suspicion[s.room])
			)
		):
			s.act("caught")
		else:
			s.act("ac")
		settle()
		if not casual and s.discovered and not s.ac and s.act("agree"):
			s.act("ac")
	if s.wash_due:
		s.act("wash")
	if not casual and not fan_only:
		if s.parking and (s.favors < 1 or (not s.robot and profile != "no_robot")):
			s.act("move")
		if not basement and s.favors == 0 and s.calm > 45:
			s.act("swap")
	if profile != "early" or (s.ac and s.carpet == Lease.Carpet.DAMP) or s.calm < 75:
		s.act("rest")
	if profile != "early":
		s.act("wash")
	if basement and s.carpet != Lease.Carpet.DAMP:
		s.act("off")
