extends RefCounted

const EN = preload("res://scripts/i18n/english.gd").TEXT
const Lease = preload("res://scripts/lease.gd")
const SETTINGS_PATH := "user://settings.cfg"
static var english := false
static var formatted_messages := {}


static func t(source: String) -> String:
	return EN.get(source, source) if english else source


static func load_settings(path: String):
	var settings := ConfigFile.new()
	english = (
		not path.is_empty()
		and settings.load(path) == OK
		and settings.get_value("display", "language", "zh") == "en"
	)


static func save_settings(path: String) -> Error:
	if path.is_empty():
		return OK
	var settings := ConfigFile.new()
	settings.load(path)
	settings.set_value("display", "language", "en" if english else "zh")
	return settings.save(path)


# The save format contains rendered chat lines. Enumerate the four bounded
# templates once, so the same lease can be read in either language.
static func _static_init():
	for weather in Lease.WEATHER:
		formatted_messages[Lease.WINDOW_MESSAGE % weather] = EN[Lease.WINDOW_MESSAGE] % EN[weather]
	for days in range(1, 8):
		formatted_messages[Lease.TRIP_MESSAGE % days] = EN[Lease.TRIP_MESSAGE] % days
	for gain in [Lease.BREAKFAST, Lease.LARGE_BREAKFAST]:
		var values := [gain.x, gain.y]
		formatted_messages[Lease.BREAKFAST_MESSAGE % values] = EN[Lease.BREAKFAST_MESSAGE] % values
	formatted_messages[Lease.ROBOT_MESSAGE % Lease.ROBOT_POWER] = EN[Lease.ROBOT_MESSAGE] % Lease.ROBOT_POWER


static func message(source: String) -> String:
	if not english:
		return source
	var body := source.trim_suffix(Lease.BUDGET_MESSAGE)
	var suffix := t(Lease.BUDGET_MESSAGE) if source != body else ""
	if body.contains("  ·  ") and not EN.has(body) and not formatted_messages.has(body):
		var parts := body.split("  ·  ", true, 1)
		return t(parts[0]) + "  ·  " + t(parts[1]) + suffix
	return formatted_messages.get(body, t(body)) + suffix


static func history(entry: String) -> String:
	if not english:
		return entry
	var split_at := entry.find("   ")
	if split_at == -1:
		return message(entry)
	var day := entry.left(split_at).to_int()
	return t(Lease.HISTORY_ENTRY) % [day, message(entry.substr(split_at + 3))]
