class_name Outside
extends Node3D
## The broken treasure from outside, as a doll's house: a frame round its rooms and on top, below
## and at the sides what makes it a clock, a train or a robot. Everything here starts to move
## when `going` is turned up, once all is mended.

const W := RoomSet.WIDE
const H := RoomSet.HIGH
const Z := 2.1
## frame, second colour, trim
const COLOURS := {"clock": ["#8a5a36", "#3f7f78", "gold"], "musicbox": ["#b5566a", "#6d2f45", "gold"], "train": ["#b8402f", "#2f5f86", "brass"], "radio": ["#7a4a2e", "#4a2d1f", "brass"],
	"tea": ["#b86a42", "#8a4a30", "brass"], "bertie": ["#4f8a86", "#33615f", "copper"], "orrery": ["#33437c", "#232f5c", "gold"], "tower": ["#8f889c", "#4a7f80", "gold"]}

var what := ""
var going := 0.0
var top := 0.0
var bottom := 0.0
var _m: Array = []
var _t := 0.0


static func places(kind: String, count: int) -> Array[Vector2]:
	var out: Array[Vector2] = []
	if kind == "tower":
		for i in count: out.append(Vector2((i % 2 - 0.5) * W, (i / 2) * H))
	else:
		for i in count: out.append(Vector2((i - 1) * W, 0) if i < 3 else Vector2((i - 3.5) * W, H))
	return out


func _init(kind: String, count: int) -> void:
	what = kind
	var c: Array = COLOURS[kind]
	var at := places(kind, count)
	add("frame", _frame.bind(c, at), Vector3.ZERO, false)
	var half := W if kind == "tower" else W * 1.5
	top = (3 if kind == "tower" else 2) * H - H * 0.5 + 0.3
	bottom = -H * 0.5 + 0.3
	match kind:
		"clock": _clock(c, half)
		"musicbox": _musicbox(c, half)
		"train": _train(c, half)
		"radio": _radio(c, half)
		"tea": _tea(c, half)
		"bertie": _bertie(c, half)
		"orrery": _orrery(c, half)
		"tower": _tower(c, half)


static func _frame(k: Kit, c: Array, at: Array[Vector2]) -> void:
	var a := RoomSet.shade(c[0], 0.0)
	var b := RoomSet.shade(c[1], 0.0)
	for q in at:
		for s: float in [-1.0, 1.0]:
			k.mat(a).box(Vector3(q.x + s * W * 0.5, q.y + 0.26, 0.0), Vector3(1.0, H + 0.9, 5.0), 0.12)
			k.mat(b).box(Vector3(q.x + s * W * 0.5, q.y + 0.26, Z + 0.5), Vector3(0.4, H + 0.4, 0.2), 0.06)
			k.mat(a).box(Vector3(q.x, q.y + 0.26 + s * H * 0.5, 0.0), Vector3(W + 1.0, 0.9, 5.0), 0.12)
			k.mat(b).box(Vector3(q.x, q.y + 0.26 + s * H * 0.5, Z + 0.5), Vector3(W, 0.34, 0.2), 0.06)
	k.mat("clean:" + str(c[2]))
	for q in at:
		for x: float in [-0.5, 0.5]:
			for y: float in [-0.5, 0.5]:
				k.ball(Vector3(q.x + x * W, q.y + 0.26 + y * H, Z + 0.6), 0.42, Vector3(1, 1, 0.6), 8, 16)


func add(key: String, make: Callable, at := Vector3.ZERO, ink := true) -> MeshInstance3D:
	var m := Kit.once("out" + what + key, make, ink)
	m.position = at
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	return m


func _clock(c: Array, half: float) -> void:
	add("roof", func(k: Kit) -> void:
		k.mat(RoomSet.shade("#c89a5c", -0.05)).prism([Vector2(-22, 0), Vector2(22, 0), Vector2(0, 15)], -2.0, 1.2, 0.1)
		for s: float in [-1.0, 1.0]:
			for i in 9:
				var u := i / 8.0
				var p := Vector3(s * lerpf(24.5, 0.6, u), lerpf(-1.6, 15.6, u), 0.6)
				k.mat(RoomSet.shade(["#3f7f78", "#4f958c", "#356b66"][i % 3], 0.0))
				k.put(p, Basis(Vector3.BACK, -s * 0.615)).box(Vector3(s * 1.2, 0, 0), Vector3(4.0, 1.5, 5.6 + 0.1 * i), 0.1)
		k.put(Vector3.ZERO)
		k.mat(RoomSet.shade("#6a4128", 0.0)).put(Vector3(0, 5.2, 0)).disc(4.1, 1.2, 1.6, 0.1, 40)
		k.mat("clean:cream").put(Vector3(0, 5.2, 0)).disc(3.6, 1.4, 1.9, 0.1, 40)
		k.mat("clean:#3a2418")
		for i in 12:
			var a := TAU * i / 12
			k.put(Vector3(sin(a) * 2.9, 5.2 + cos(a) * 2.9, 1.9)).disc(0.3 if i % 3 == 0 else 0.17, 0, 0.1, 0.0, 12)
		k.put(Vector3.ZERO), Vector3(0, top, 0), false)
	for i in 2:
		var h := add("hand%d" % i, func(k: Kit) -> void: k.mat("clean:#3a2418").box(Vector3(0, 1.0 + i * 0.4, 0), Vector3(0.36 - i * 0.1, 2.2 + i * 0.8, 0.12), 0.04), Vector3(0, top + 5.2, 2.1 + i * 0.1))
		h.rotation.z = 0.9 - i * 2.2
		_m.append([h, "turn", -0.5 if i == 0 else -3.0])
	for i in 3:
		var w := add("cone", func(k: Kit) -> void:
			k.mat("clean:gold").tube([Vector3(0, 0, 0), Vector3(0, -3.4, 0)], 0.12, 6)
			k.mat("clean:#9a6236")
			for r in 5: k.lathe([Vector2(0, -3.0 - r * 0.8), Vector2(1.05 - absf(r - 1.6) * 0.22, -3.7 - r * 0.8), Vector2(0, -3.9 - r * 0.8)], 14, true, false), Vector3((i - 1) * 9.0, bottom, 1.0))
		_m.append([w, "swing", 0.09, i * 0.8])
	var bird := Puppet.new("coo", 5.6)
	bird.position = Vector3(0, top + 10.4, 7.0)
	bird.visible = false
	add_child(bird)
	_m.append([bird, "pop", top + 9.0])
	bottom -= 7.5
	top += 18.0


func _musicbox(c: Array, half: float) -> void:
	add("lid", func(k: Kit) -> void:
		k.mat(RoomSet.shade(c[0], 0.0)).box(Vector3(0, 6.2, -2.4), Vector3(half * 1.34, 12.4, 1.0), 0.3)
		k.mat(RoomSet.shade("#7a2a42", 0.0)).box(Vector3(0, 6.2, -1.85), Vector3(half * 1.34 - 2.4, 10.4, 0.2), 0.1)
		k.mat("clean:gold")
		for s: float in [-1.0, 1.0]:
			k.box(Vector3(s * (half * 0.67 - 0.6), 6.2, -1.8), Vector3(0.36, 11.6, 0.2), 0.05)
			k.ball(Vector3(s * half * 0.67, 12.4, -2.2), 0.9)
		k.box(Vector3(0, 11.9, -1.8), Vector3(half * 1.34 - 1.0, 0.36, 0.2), 0.05)
		k.post(3.4, 3.4, 0.0, 0.7, 0.1, 40), Vector3(0, top, 0))
	var f := Puppet.new("clementine", 11.0)
	f.position = Vector3(0, top + 0.7, 0.6)
	add_child(f)
	_m.append([f, "dance", 0.0])
	var crank := add("crank", func(k: Kit) -> void:
		k.mat("clean:gold").tube([Vector3(0, 0, 0), Vector3(3.4, 0, 0), Vector3(3.4, 3.2, 0), Vector3(5.6, 3.2, 0)], 0.42, 10)
		k.mat("clean:#c8483c").ball(Vector3(6.0, 3.2, 0), 1.0), Vector3(half + 0.4, 0.4, 0))
	_m.append([crank, "crank", 3.0])
	_feet("gold")
	top += 12.5


func _feet(paint: String) -> void:
	var half := (W if what == "tower" else W * 1.5) - 2.0
	for s: float in [-1.0, 1.0]:
		add("foot", func(k: Kit) -> void:
			k.mat("clean:" + paint).lathe([Vector2(1.1, 0), Vector2(1.7, -0.5), Vector2(1.2, -1.2), Vector2(1.9, -1.9), Vector2(1.5, -2.4), Vector2(0, -2.4)], 22, true), Vector3(s * half, bottom, 0.8))
	bottom -= 2.6


func _train(c: Array, half: float) -> void:
	add("top", func(k: Kit) -> void:
		k.mat(RoomSet.shade(c[1], 0.0)).box(Vector3(-W - 5.6, 1.0, -0.4), Vector3(8.6, 1.4, 5.6), 0.3)
		for x: float in [-9.2, -2.4]: k.box(Vector3(-W + x, -4.6, 0), Vector3(0.7, 10.0, 0.7), 0.1)
		k.mat("clean:iron").put(Vector3(W * 0.5 + 3.6, 0, 0)).lathe([Vector2(1.7, 0), Vector2(1.7, 0.6), Vector2(1.25, 0.9), Vector2(1.25, 5.4), Vector2(2.4, 7.4), Vector2(2.4, 8.0), Vector2(1.7, 8.0), Vector2(0, 7.0)], 28, true)
		k.mat("clean:brass").put(Vector3(-2.5, 0, 0)).lathe([Vector2(2.6, 0), Vector2(2.7, 1.4), Vector2(1.8, 3.0), Vector2(0, 3.7)], 28, true)
		k.ball(Vector3(0, 4.0, 0), 0.5)
		k.put(Vector3(-W * 0.5 - 1.0, 0, 0)).mat("gold").lathe([Vector2(0, 3.2), Vector2(0.5, 3.0), Vector2(1.1, 1.4), Vector2(1.7, 0.6), Vector2(0, 0.9)], 24, true)
		k.put(Vector3.ZERO), Vector3(0, top, 0))
	add("nose", func(k: Kit) -> void:
		k.mat("clean:brass").put(Vector3.ZERO, Basis(Vector3.UP, PI / 2)).disc(3.6, 0, 1.0, 0.2, 40)
		k.mat("glow:#ffe9a8").put(Vector3(1.0, 1.2, 0), Basis(Vector3.UP, PI / 2)).disc(1.4, 0, 0.6, 0.2, 28)
		k.put(Vector3.ZERO).mat("iron").prism([Vector2(0, -3.2), Vector2(5.6, -7.6), Vector2(0, -7.6)], -2.0, 2.0, 0.2), Vector3(half + 0.6, 0.6, 0))
	for i in 4:
		var w := add("wheel", func(k: Kit) -> void:
			k.mat("clean:#c8483c").disc(3.3, -0.4, 0.4, 0.12, 40, 2.6)
			for j in 4:
				k.put(Vector3.ZERO, Basis(Vector3.BACK, PI * j / 4)).box(Vector3.ZERO, Vector3(5.6, 0.5, 0.4), 0.08)
			k.put(Vector3.ZERO).mat("brass").disc(0.9, -0.5, 0.7, 0.1, 24), Vector3((i - 1.5) * 13.0, bottom - 1.6, 2.6))
		_m.append([w, "turn", -2.2])
	add("rail", func(k: Kit) -> void:
		k.mat("clean:steel").box(Vector3(0, -5.2, 2.4), Vector3(half * 2 + 12, 0.5, 1.2), 0.1)
		k.mat(RoomSet.shade("#6a4a34", 0.0))
		for i in 17: k.box(Vector3((i - 8) * 4.2, -5.8, 1.6), Vector3(1.8, 0.7, 5.0), 0.1), Vector3(0, bottom, 0), false)
	_m.append([null, "steam", Vector3(W * 0.5 + 3.6, top + 8.4, 0)])
	bottom -= 6.2
	top += 8.6


func _radio(c: Array, half: float) -> void:
	add("arch", func(k: Kit) -> void:
		var p := PackedVector2Array([Vector2(-W - 0.5, 0), Vector2(W + 0.5, 0)])
		for i in 25:
			var a := PI * i / 24
			p.append(Vector2(cos(a) * (W + 0.5), sin(a) * 9.5))
		k.mat(RoomSet.shade(c[0], 0.0)).prism(p, -2.4, 2.0, 0.3)
		k.mat(RoomSet.shade("#c89a5c", 0.0))
		for i in 7:
			var x := (i - 3) * 3.0
			var h := sqrt(maxf(0.0, 1.0 - pow(x / 13.0, 2))) * 7.0
			k.box(Vector3(x, 0.8 + h * 0.5, 2.1), Vector3(1.5, h, 0.4), 0.2)
		k.mat("clean:brass")
		var rim := PackedVector3Array()
		for i in 25:
			var a := PI * i / 24
			rim.append(Vector3(cos(a) * W, sin(a) * 9.0, 2.2))
		k.tube(rim, 0.3, 8), Vector3(0, top, 0))
	var g := Parts.glow(Color(1, 0.75, 0.4), 22.0)
	g.position = Vector3(0, top + 4.0, 3.2)
	add_child(g)
	_m.append([g, "glow", 0.5])
	for s: float in [-1.0, 1.0]:
		var n := add("knob", func(k: Kit) -> void:
			k.mat("clean:brass").put(Vector3.ZERO, Basis(Vector3.UP, PI / 2)).disc(2.3, 0, 1.5, 0.3, 32)
			k.mat("clean:darkwood").disc(1.5, 1.5, 2.2, 0.3, 28)
			k.put(Vector3.ZERO), Vector3(s * (half + 0.6), 2.0, 0))
		if s < 0: n.rotation.y = PI
	_feet("darkwood")
	top += 10.0


func _tea(c: Array, half: float) -> void:
	add("dome", func(k: Kit) -> void:
		k.at = Transform3D(Basis.from_scale(Vector3(1, 1, 0.16)), Vector3.ZERO)
		k.mat("clean:copper").lathe([Vector2(W + 0.4, 0), Vector2(W, 2.2), Vector2(W * 0.75, 5.4), Vector2(W * 0.4, 7.4), Vector2(0, 8.0)], 44, true)
		k.mat("clean:gold").lathe([Vector2(W + 0.9, 0), Vector2(W + 0.9, 0.9), Vector2(W + 0.3, 1.0)], 44, true)
		k.at = Transform3D.IDENTITY
		k.lathe([Vector2(1.2, 7.8), Vector2(1.0, 8.6), Vector2(1.9, 9.6), Vector2(1.6, 10.9), Vector2(0, 11.4)], 24, true), Vector3(0, top, 0))
	add("spout", func(k: Kit) -> void:
		k.mat("clean:copper").tube([Vector3(0, -2, 0), Vector3(3.4, -1.0, 0), Vector3(5.2, 2.6, 0), Vector3(8.0, 5.2, 0)], 1.4, 14, false, true, PackedFloat32Array([1.5, 1.2, 0.8, 0.7]))
		k.mat("clean:gold").put(Vector3(8.0, 5.2, 0), Basis(Vector3.BACK, -0.8)).torus(Vector3.ZERO, 1.05, 0.3, Vector3.UP, 20), Vector3(half + 0.2, 1.0, 0))
	add("handle", func(k: Kit) -> void:
		k.mat("clean:copper").tube([Vector3(0, 3.4, 0), Vector3(-3.6, 4.2, 0), Vector3(-6.0, 3.4, 0), Vector3(-7.4, 1.2, 0), Vector3(-7.0, -1.2, 0), Vector3(-5.0, -2.8, 0), Vector3(-2.4, -3.4, 0), Vector3(0, -3.4, 0)], 0.95, 12), Vector3(-half - 0.2, 0.6, 0))
	add("cup", func(k: Kit) -> void:
		k.mat("clean:cream").lathe([Vector2(1.0, 0), Vector2(1.7, 0.4), Vector2(2.5, 2.0), Vector2(2.7, 3.4), Vector2(2.4, 3.4), Vector2(0, 0.6)], 30, true)
		k.torus(Vector3(2.9, 1.9, 0), 0.9, 0.24)
		k.lathe([Vector2(0, -0.3), Vector2(3.6, 0.1), Vector2(3.4, 0.3), Vector2(0, 0)], 30, true)
		k.mat("clean:#3b8fc0").torus(Vector3(0, 3.0, 0), 2.66, 0.14, Vector3.UP, 30), Vector3(half + 9.0, bottom - 2.0, 1.5))
	_m.append([null, "steam", Vector3(half + 8.4, 6.8, 0)])
	_feet("gold")
	top += 11.0


func _bertie(c: Array, half: float) -> void:
	add("head", func(k: Kit) -> void:
		k.mat("clean:copper").post(2.4, 2.4, -0.4, 1.4, 0.1, 28)
		k.mat("clean:#e9dcc0").box(Vector3(0, 6.4, 0), Vector3(16.0, 10.4, 4.4), 0.9)
		k.mat("clean:teal").box(Vector3(0, 11.6, 0), Vector3(17.0, 1.6, 4.8), 0.5)
		k.box(Vector3(0, 1.6, 0), Vector3(17.0, 1.2, 4.8), 0.4)
		for s: float in [-1.0, 1.0]:
			k.mat("clean:copper").put(Vector3(s * 8.0, 6.4, 0), Basis(Vector3.UP, s * PI / 2)).disc(2.4, 0, 1.2, 0.3, 28)
			k.put(Vector3(s * 3.4, 7.4, 2.2)).mat("copper").disc(2.0, 0, 0.4, 0.1, 32)
			k.mat("clean:#fffaf0").disc(1.6, 0.2, 0.6, 0.1, 32)
			k.mat("clean:#2a1a14").disc(0.95, 0.5, 0.8, 0.1, 28)
			k.mat("glow:#ffffff").put(Vector3(s * 3.4 + 0.35, 7.9, 3.0)).disc(0.3, 0, 0.1, 0.0, 14)
		k.put(Vector3.ZERO).mat("#2a1a14").tube([Vector3(-2.6, 4.2, 2.3), Vector3(-1.3, 3.5, 2.35), Vector3(0, 3.3, 2.35), Vector3(1.3, 3.5, 2.35), Vector3(2.6, 4.2, 2.3)], 0.24, 8)
		k.mat("clean:brass").post(0.4, 0.3, 12.2, 14.4, 0.05, 14), Vector3(0, top, 0))
	var g := add("bulb", func(k: Kit) -> void: k.mat("glow:#ffb84d").ball(Vector3.ZERO, 1.0), Vector3(0, top + 15.0, 0))
	_m.append([g, "blink", 0.0])
	for s: float in [-1.0, 1.0]:
		var a := add("arm%d" % int(s), func(k: Kit) -> void:
			k.mat("clean:copper").ball(Vector3.ZERO, 2.2)
			k.mat("clean:teal").tube([Vector3(s * 0.6, -0.6, 0), Vector3(s * 4.4, -3.6, 0), Vector3(s * 5.4, -8.6, 0)], 1.1, 12)
			k.mat("clean:copper").ball(Vector3(s * 5.4, -9.6, 0), 2.0, Vector3(1, 1.1, 0.9))
			for i in 3: k.ball(Vector3(s * 5.4 + (i - 1) * 1.1, -11.4, 0.3), 0.7, Vector3(0.8, 1.4, 0.9), 8, 12), Vector3(s * (half + 1.6), 4.6, 0))
		_m.append([a, "arm", s])
		add("shoe", func(k: Kit) -> void:
			k.mat("clean:teal").post(1.6, 1.8, -2.4, 0.2, 0.1, 22)
			k.mat("clean:copper")
			k.at = Transform3D(Basis.from_scale(Vector3(1.4, 1, 1.2)), Vector3(0, -4.4, 0.6))
			k.lathe([Vector2(2.9, 0), Vector2(3.0, 0.8), Vector2(2.2, 2.0), Vector2(0, 2.6)], 26, true), Vector3(s * 11.0, bottom, 0.4))
	bottom -= 4.6
	top += 15.0


func _orrery(c: Array, half: float) -> void:
	add("post", func(k: Kit) -> void:
		k.mat("clean:gold").post(0.8, 0.6, 0, 7.0, 0.1, 20)
		k.lathe([Vector2(4.0, 0), Vector2(3.0, 0.8), Vector2(1.2, 1.4), Vector2(0.8, 2.4)], 30, true), Vector3(0, top, 0))
	var sun := add("sun", func(k: Kit) -> void: k.mat("glow:#ffc94d").ball(Vector3.ZERO, 3.0, Vector3.ONE, 16, 28), Vector3(0, top + 8.6, 0))
	var g := Parts.glow(Color(1, 0.8, 0.4), 17.0)
	g.position = Vector3(0, top + 8.6, 3.2)
	add_child(g)
	_m.append([g, "glow", 0.6])
	_m.append([sun, "turn", 0.3])
	for q: Array in [[8.0, 1.2, "#6fb0d0", 1.3, 0.0], [13.5, 1.7, "#d9795a", 0.8, 2.0], [19.5, 2.1, "#e0b765", 0.5, 4.2]]:
		var r := float(q[0])
		add("ring%s" % q[0], func(k: Kit) -> void:
			var line := PackedVector3Array()
			for i in 64: line.append(Vector3(cos(TAU * i / 64) * r, sin(TAU * i / 64) * r * 0.24, sin(TAU * i / 64) * -r * 0.2))
			k.mat("clean:gold").tube(line, 0.16, 6, true), Vector3(0, top + 8.6, 0))
		var p := add("planet%s" % q[0], func(k: Kit) -> void:
			k.mat("clean:" + str(q[2])).ball(Vector3.ZERO, q[1], Vector3.ONE, 12, 22)
			if q[0] > 19.0: k.mat("clean:gold").put(Vector3.ZERO, Basis(Vector3(1, 0, 0.3).normalized(), 1.2)).disc(q[1] * 1.8, -0.1, 0.1, 0.0, 36, q[1] * 1.35), Vector3(r, top + 8.6, 0))
		_m.append([p, "orbit", r, float(q[3]), float(q[4]), top + 8.6])
	_feet("gold")
	top += 13.5


func _tower(c: Array, half: float) -> void:
	add("spire", func(k: Kit) -> void:
		k.mat(RoomSet.shade(c[0], 0.05)).box(Vector3(0, 5.6, -0.2), Vector3(24.0, 11.2, 4.4), 0.2)
		k.mat(RoomSet.shade(c[0], -0.14)).box(Vector3(0, 0.4, 0.2), Vector3(half * 2 + 2, 1.2, 5.4), 0.2)
		k.box(Vector3(0, 11.2, 0.2), Vector3(26.0, 1.0, 5.2), 0.2)
		k.mat(RoomSet.shade(c[1], 0.0)).prism([Vector2(-13.4, 11.6), Vector2(13.4, 11.6), Vector2(1.0, 29.0), Vector2(-1.0, 29.0)], -2.2, 2.4, 0.2)
		k.mat("clean:gold").tube([Vector3(0, 28.6, 0), Vector3(0, 32.0, 0)], 0.24, 8)
		k.ball(Vector3(0, 32.2, 0), 0.7)
		k.put(Vector3(0, 5.8, 2.0)).disc(5.0, 0, 0.5, 0.15, 48)
		k.mat("glow:#fff0c8").disc(4.4, 0.3, 0.6, 0.05, 48)
		k.mat("clean:#3a2a3a")
		for i in 12:
			var a := TAU * i / 12
			k.put(Vector3(sin(a) * 3.7, 5.8 + cos(a) * 3.7, 2.6)).disc(0.36 if i % 3 == 0 else 0.2, 0, 0.1, 0.0, 12)
		k.put(Vector3.ZERO), Vector3(0, top, 0))
	for i in 2:
		var h := add("hand%d" % i, func(k: Kit) -> void: k.mat("clean:#3a2a3a").box(Vector3(0, 1.2 + i * 0.4, 0), Vector3(0.5 - i * 0.14, 2.7 + i * 0.9, 0.12), 0.04), Vector3(0, top + 5.8, 2.8 + i * 0.12))
		h.rotation.z = 0.6 - i * 1.4
		_m.append([h, "turn", -0.4 if i == 0 else -2.6])
	add("steps", func(k: Kit) -> void:
		for i in 3: k.mat(RoomSet.shade(c[0], -0.05 * i)).box(Vector3(0, -0.5 - i * 1.0, 0.4), Vector3(half * 2 + 3 + i * 3, 1.0, 5.6 + i), 0.1), Vector3(0, bottom, 0), false)
	bottom -= 3.0
	top += 32.0


func _process(dt: float) -> void:
	_t += dt
	var k := going
	for m in _m:
		var n: Node3D = m[0]
		match m[1]:
			"turn": n.rotation.z += float(m[2]) * dt * k
			"swing": n.rotation.z = sin(_t * 2.4 + float(m[3])) * float(m[2]) * k
			"crank": n.rotation.x += float(m[2]) * dt * k
			"dance":
				(n as Puppet).hop = absf(sin(_t * 3.0)) * 0.7 * k
				if k > 0.5: (n as Puppet).face_to(fmod(_t, 2.4) < 1.2)
			"pop":
				n.visible = k > 0.5
				n.position.y = float(m[2]) + 0.8 * absf(sin(_t * 4.0))
			"glow": Parts.shine(n, k * (float(m[2]) + 0.12 * sin(_t * 6.0)))
			"blink": n.scale = Vector3.ONE * (1.0 + 0.2 * k * sin(_t * 8.0))
			"arm": n.rotation.z = float(m[2]) * (0.1 + k * (1.0 + 0.5 * sin(_t * 5.0)))
			"orbit":
				var a := float(m[4]) + _t * float(m[3]) * (0.06 + k)
				n.position = Vector3(cos(a) * float(m[2]), float(m[5]) + sin(a) * float(m[2]) * 0.24, -sin(a) * float(m[2]) * 0.2)
			"steam":
				if k > 0.5 and fmod(_t, 0.9) < dt:
					var b := Node3D.new()
					add_child(b)
					b.position = m[2]
					b.scale = Vector3.ONE * 5.0
					Bits.throw(b, Vector3.ZERO, "steam", 5)
					get_tree().create_timer(3.0).timeout.connect(b.queue_free)
