extends SceneTree


func _initialize():
	var file := FileAccess.open("res://build/NOTICE.txt", FileAccess.WRITE)
	if not file:
		quit(1)
		return
	var engine := Engine.get_version_info()
	(
		file
		. store_line(
			(
				"AC-Fighting  /  北郊 86°F  /  North Shore 86°F\nBuilt with Godot Engine %d.%d.%d  ·  https://godotengine.org/license/\n"
				% [engine.major, engine.minor, engine.patch]
			)
		)
	)
	file.store_line(Engine.get_license_text())
	file.store_line("\nGodot third-party notices\n")
	for component in Engine.get_copyright_info():
		file.store_line("\n" + component.name)
		for part in component.parts:
			for copyright in part.copyright:
				file.store_line("    " + copyright)
			file.store_line("    License: " + part.license)
	for key in Engine.get_license_info():
		file.store_line("\n" + key + "\n" + Engine.get_license_info()[key])
	file.close()
	quit(0)
