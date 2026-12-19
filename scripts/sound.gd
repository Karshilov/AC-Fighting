extends Node

# Short original cues, generated once so a warning never waits on disk I/O.
var sounds := {}
var players := []
var index := 0
var blower := AudioStreamPlayer.new()
var foley := AudioStreamPlayer3D.new()
var music: Array[AudioStreamPlayer] = []
var notes := {}
var rng := RandomNumberGenerator.new()
var beat := 0
var until_beat := 0.0
var until_foley := 0.0
var last_action := ""
var last_alert := false
var last_watch := false

# Eight bars. A muted reply to the opening phrase gets closer to the bass
# in the late variation. Rests leave room for footsteps and kitchen sounds.
const TUNE := [
	76,
	0,
	79,
	81,
	0,
	79,
	0,
	74,
	72,
	0,
	76,
	0,
	0,
	0,
	0,
	0,
	74,
	76,
	0,
	79,
	0,
	74,
	0,
	72,
	69,
	0,
	0,
	0,
	0,
	0,
	0,
	0
]
const NIGHT := [
	75, 0, 0, 76, 0, 0, 0, 70, 0, 0, 63, 0, 0, 0, 0, 0, 68, 0, 67, 0, 0, 0, 64, 0, 63, 0, 0, 0, 0, 0, 0, 0
]
const BASS := [48, 45, 41, 43]
const LOW := [45, 41, 38, 40]


func _ready():
	rng.seed = 86071
	add_child(foley)
	foley.unit_size = 3.2
	foley.max_distance = 16.0
	foley.max_db = -1.0
	for i in 5:
		var voice := AudioStreamPlayer.new()
		music.append(voice)
		add_child(voice)
	for pitch in TUNE + NIGHT + BASS + LOW:
		if pitch > 0 and not notes.has(pitch):
			notes[pitch] = pluck(pitch)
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
			+ rng.randf_range(-0.065, 0.065)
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
	sounds.talk = tone([330, 392], 0.09, 0.085)
	sounds.bond = tone([392, 494, 587, 740], 0.113, 0.115)
	sounds.tape = tone([220, 330, 440, 0, 415, 440, 330, 294, 247, 0, 196, 165], 0.205, 0.113, 0.037)
	sounds.portrait = tone([988, 0, 988, 0, 1318, 138], 0.136, 0.1, 0.08)
	sounds.order = tone([659, 523, 0, 392, 523], 0.13, 0.146)
	sounds.arrest = tone([107, 0, 112, 0, 98, 0, 0, 440, 554, 440, 554, 220], 0.165, 0.17, 0.086)
	sounds.start = tone([392, 494, 587, 784], 0.114, 0.16)
	sounds.ok = tone([523, 659, 784], 0.094, 0.16)
	sounds.look = tone([698, 554], 0.074, 0.16)
	sounds.dark = tone([110, 103, 87], 0.23, 0.21)
	sounds.step = tone([82], 0.09, 0.09, 0.14)
	sounds.drip = tone([582, 866], 0.047, 0.071, 0.08)
	sounds.mop = tone([195, 260, 330], 0.12, 0.12, 0.46)
	sounds.knock = tone([181, 0, 154], 0.105, 0.24)
	sounds.open = texture_sound(0.39, 112, 368, 0.4)
	sounds.shut = texture_sound(0.26, 235, 61, 0.38)
	sounds.sweep = texture_sound(0.46, 66, 133, 0.97)
	sounds.yoga = texture_sound(0.42, 198, 126, 0.71)
	sounds.kitchen = tone([1164, 872, 1452], 0.091, 0.119, 0.17)
	sounds.walk = texture_sound(0.145, 118, 47, 0.49)
	sounds.glance = texture_sound(0.33, 449, 711, 0.23)
	sounds.keyring = tone([1174, 1760, 1568, 2093], 0.076, 0.102)
	sounds.notify = tone([784, 1046], 0.085, 0.094)
	sounds.signal = tone([523, 784, 1046], 0.077, 0.16)
	sounds.guard = tone([324, 0, 310, 314], 0.092, 0.14, 0.28)
	sounds.switch = tone([285, 118], 0.043, 0.2, 0.9)
	sounds.cloth = texture_sound(0.37, 137, 215, 0.92)
	sounds.spoon = tone([1602, 1420], 0.137, 0.159, 0.14)
	sounds.stop = texture_sound(0.24, 143, 54, 0.79)


func mono(data: PackedByteArray) -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.mix_rate = 22050
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.data = data
	return wav


func pluck(midi: int) -> AudioStreamWAV:
	var hz := 440.0 * pow(2.0, (midi - 69) / 12.0)
	var data := PackedByteArray()
	var count := 38000 if midi < 55 else 20480
	data.resize(count * 2)
	for j in count:
		var t := j / 22050.0
		var p := TAU * hz * t
		var envelope := (
			minf(1.0, t * 185.0) * exp(-t * (3.2 if midi < 55 else 5.8)) * minf(1.0, (count - j) * 0.005)
		)
		var sample := sin(p) + 0.21 * sin(p * 2.007) + 0.15 * sin(p * 3.003) * exp(-9 * t)
		data.encode_s16(j * 2, int(16000 * sample * envelope))
	return mono(data)


func texture_sound(seconds: float, start: float, finish: float, air: float) -> AudioStreamWAV:
	var count := int(22050 * seconds)
	var data := PackedByteArray()
	data.resize(count * 2)
	var breath := 0.0
	var phase := 0.0
	for j in count:
		var t := float(j) / count
		phase += TAU * lerpf(start, finish, t) / 22050.0
		breath = lerpf(breath, rng.randf_range(-1, 1), 0.25 + 0.24 * sin(t * PI))
		var wave := lerpf(sin(phase) + 0.28 * sin(phase * 2.02), breath * 2, air)
		data.encode_s16(j * 2, int(9700 * wave * sin(t * PI) * pow(1.0 - t, 0.7)))
	return mono(data)


func soundtrack(dt: float, tension: float, live: bool, stealth: bool):
	until_beat -= dt
	if not live or until_beat > 0:
		return
	var eerie := tension > 0.46
	until_beat = 0.39 if eerie else 0.31
	var pitch: int = (NIGHT if eerie else TUNE)[beat]
	var db: float = -27 if stealth else -18
	if beat % 8 == 0:
		music[4].stream = notes[(LOW if eerie else BASS)[beat >> 3]]
		music[4].volume_db = db - 2
		music[4].play()
	if pitch:
		var voice := music[beat % 4]
		voice.stream = notes[pitch]
		voice.volume_db = db - 4 if eerie else db
		voice.play()
	beat = (beat + 1) % 32


func listen(dt: float, actor: Node3D, activity: String, alert: bool, watch: bool, live: bool):
	foley.global_position = actor.global_position + Vector3.UP * 1.21
	if not live or activity == "out":
		if foley.playing:
			foley.stop()
		last_action = ""
		last_watch = false
		last_alert = false
		return
	until_foley -= dt
	var cue := ""
	if activity == "guard":
		if last_action != activity or until_foley <= 0:
			cue = "guard"
			until_foley = 3.8
	elif watch and not last_watch:
		cue = "glance"
	elif alert and not last_alert:
		cue = {"kitchen": "spoon", "sweep": "stop"}.get(activity, "cloth")
	elif not alert and not watch and (last_action != activity or until_foley <= 0):
		cue = activity
		until_foley = {"yoga": 2.25, "sweep": 0.82, "kitchen": 1.24, "walk": 0.35}.get(activity, 1.0)
	if not cue.is_empty():
		foley.volume_db = -1.0 if alert or watch else -6.5
		foley.stream = sounds[cue]
		foley.play()
	last_action = activity
	last_alert = alert
	last_watch = watch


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
			var wave := sin(phase) + 0.2 * sin(2.01 * phase) + noise * rng.randf_range(-1, 1)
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
