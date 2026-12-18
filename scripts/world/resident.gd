extends Node3D

# A single actor per occupied room. The same rig can host, help with water,
# walk to the thermostat or distract the landlady.
const SKIN := ["f5b28b", "b87553", "f5c295", "cf8969", "e6a376"]
const HAIR := ["573130", "292234", "8b4533", "342536", "242235"]
var head: Node3D
var feet: Array[Node3D] = []
var hands: Array[Node3D] = []
var eyes: Array[Node3D] = []
var room_id: int


func build(h, i: int):
	room_id = i
	var skin: String = SKIN[i]
	var hair: String = HAIR[i]
	var shirt: String = h.ACCENTS[i]
	h.shadow(Vector3.ZERO, 0.86, 0.53, self)
	for side in [-1, 1]:
		var hip: Node3D = h.group(Vector3(side * 0.128, 0.71, 0), self)
		feet.append(hip)
		h.cyl(Vector3(0, -0.29, 0), 0.108, 0.59, "35415b", hip)
		h.oval(Vector3(0, -0.63, 0.055), Vector3(0.24, 0.15, 0.4), h.CREAM, hip)
		var shoulder: Node3D = h.group(Vector3(side * 0.25, 1.14, 0), self)
		hands.append(shoulder)
		h.rod(Vector3.ZERO, Vector3(0, -0.26, 0.035), 0.107, shirt, shoulder)
		h.rod(Vector3(0, -0.23, 0.033), Vector3(0, -0.44, 0.13), 0.076, skin, shoulder)
		h.oval(Vector3(0, -0.45, 0.147), Vector3.ONE * 0.18, skin, shoulder)
	h.cyl(Vector3(0, 0.94, 0), 0.288, 0.59, shirt, self, 0.252)
	h.cyl(Vector3(0, 1.218, 0), 0.21, 0.05, h.FABRICS[i], self)
	h.cyl(Vector3(0, 0.75, 0), 0.292, 0.064, h.FABRICS[i], self)
	h.box(Vector3(0.11, 1.025, 0.25), Vector3(0.14, 0.126, 0.036), h.FABRICS[i], self)
	head = h.group(Vector3(0, 1.56, 0), self)
	h.oval(Vector3.ZERO, Vector3(0.71, 0.68, 0.68), skin, head)
	h.oval(Vector3(0, 0.238, -0.06), Vector3(0.795, 0.39, 0.78), hair, head)
	for side in [-1, 1]:
		eyes.append(h.oval(Vector3(side * 0.136, 0, 0.312), Vector3(0.057, 0.088, 0.042), h.DARK, head))
		h.oval(Vector3(side * 0.17, -0.08, 0.29), Vector3(0.09, 0.035, 0.035), "e28273", head)
		h.oval(Vector3(side * 0.35, -0.02, 0), Vector3(0.13, 0.16, 0.14), skin, head)
		h.rod(Vector3(0, -0.124, 0.31), Vector3(side * 0.063, -0.107, 0.314), 0.013, h.DARK, head)
		if i == 4:
			h.oval(Vector3(side * 0.37, 0, 0), Vector3(0.17, 0.34, 0.32), h.GOLD, head)
		if i == 0:
			h.oval(Vector3(side * 0.32, 0.23, -0.18), Vector3.ONE * 0.29, hair, head)
		if i == 2:
			h.oval(Vector3(side * 0.277, -0.1, -0.17), Vector3(0.21, 0.57, 0.4), hair, head)
	if i == 1:
		h.cyl(Vector3(0, 0.32, 0), 0.4, 0.21, "284762", head, 0.32)
		h.oval(Vector3(0, 0.23, 0.297), Vector3(0.76, 0.067, 0.49), "487c97", head)
	if i == 2:
		h.oval(Vector3(0.045, 0.36, 0), Vector3(0.91, 0.22, 0.83), h.PEACH, head).rotation.z = 0.17
	if i == 3:
		for j in 7:
			h.oval(
				Vector3(0.28 * cos(j * TAU / 7), 0.25, 0.24 * sin(j * TAU / 7)),
				Vector3.ONE * 0.28,
				hair,
				head
			)
		h.box(Vector3(0, -0.14, 0.32), Vector3(0.13, 0.042, 0.03), h.CREAM, head)
	scale = Vector3.ONE * [0.94, 1.03, 0.97, 1.01, 1.0][i]


func pose(t: float, walk := 0.0, wave := 0.0):
	var beat := t + room_id * 1.37
	head.position.y = 1.56 + sin(beat * 2.2) * 0.017 + absf(walk) * 0.034
	head.rotation.z = sin(beat * 1.65) * 0.054 + wave * 0.13
	head.rotation.y = 0.105 * sin(beat * 1.3)
	for i in 2:
		var side := i * 2 - 1
		feet[i].rotation.x = side * walk * 0.51
		hands[i].rotation.x = -side * walk * 0.39 - 0.11
		hands[i].rotation.z = side * (0.15 + 0.035 * sin(beat * 2.0))
		eyes[i].scale.y = 0.009 if fposmod(beat, 3.76) < 0.1 else 0.088
	hands[1].rotation.z += wave * (2.13 + sin(t * 12) * 0.29)
	hands[1].rotation.x -= wave * 0.46
