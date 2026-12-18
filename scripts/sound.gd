extends Node

# Short original cues, generated once so a warning never waits on disk I/O.
var sounds := {}
var players := []
var index := 0
var blower := AudioStreamPlayer.new()


func _ready():
	add_child(blower)
	var motor := AudioStreamWAV.new()
	motor.mix_rate = 22050
	motor.format = AudioStreamWAV.FORMAT_16_BITS
	var bytes := PackedByteArray()
	bytes.resize(44100)
	for i in 22050:
		var phase := TAU * i / 22050.0
		var value := (
			sin(phase * 86) * 0.42
			+ sin(phase * 172) * 0.14
			+ sin(phase * 88) * 0.13
			+ randf_range(-0.065, 0.065)
		)
		bytes.encode_s16(i * 2, int(32000 * value))
	motor.data = bytes
	motor.loop_mode = AudioStreamWAV.LOOP_FORWARD
	motor.loop_end = 22050
	blower.stream = motor
	for i in 4:
		var speaker := AudioStreamPlayer.new()
		add_child(speaker)
		players.append(speaker)
	sounds.start = tone([392, 494, 587, 784], 0.114, 0.16)
	sounds.ok = tone([523, 659, 784], 0.094, 0.16)
	sounds.look = tone([698, 554], 0.074, 0.16)
	sounds.dark = tone([110, 103, 87], 0.23, 0.21)
	sounds.step = tone([82], 0.09, 0.09, 0.14)
	sounds.rustle = tone([259, 293], 0.115, 0.1, 0.6)
	sounds.drip = tone([582, 866], 0.047, 0.071, 0.08)
	sounds.mop = tone([195, 260, 330], 0.12, 0.12, 0.46)


func tone(notes: Array, duration: float, gain: float, noise := 0.0) -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.mix_rate = 22050
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	var samples := PackedByteArray()
	var length := int(stream.mix_rate * duration)
	samples.resize(notes.size() * length * 2)
	for n in notes.size():
		for i in length:
			var t := float(i) / length
			var phase: float = TAU * notes[n] * duration * t
			var wave := sin(phase) + 0.2 * sin(2.01 * phase) + noise * randf_range(-1, 1)
			var envelope := minf(1, t * 20) * pow(1 - t, 2)
			samples.encode_s16((n * length + i) * 2, int(32000 * gain * wave * envelope))
	stream.data = samples
	return stream


func play(cue: String):
	var speaker = players[index]
	speaker.stream = sounds[cue]
	speaker.play()
	index = (index + 1) % players.size()


func hum(enabled: bool, y: float, live: bool):
	if not enabled:
		if blower.playing:
			blower.stop()
		return
	blower.volume_db = clampf(-34.0 - y * 6.5, -44, -12) - (0 if live else 9)
	if not blower.playing:
		blower.play()
