class_name Outside
extends Node3D
## A treasure seen whole: its picture from tools/scenes, with a window for every room inside. The rooms
## are really there, behind the windows. The same model stands on the counter and in the story.
## What turns, swings or waves are pictures of their own; they move once `going` is turned up.

const Z := 2.3               # the front of the machine
static var _all: Dictionary = {}

var what := ""
var going := 0.0
var box: Array = []          # left, right, below, above
var far := Vector3.ZERO      # where to look from to see all of it
var fade := 1.0:
	set(v):
		fade = v
		visible = v > 0.01
		for p in _plates: p.put("fade", v)
var _plates: Array[Plate] = []
var _part: Dictionary[String, Plate] = {}
var _pivot: Dictionary[String, Vector2] = {}
var _m: Array = []
var _t := 0.0
var _run := 0.0              # how far the wheels have turned


static func facts(kind: String) -> Dictionary:
	if _all.is_empty(): _all = JSON.parse_string(FileAccess.get_file_as_string("res://data/machines.json"))
	return _all[kind]


static func places(kind: String, count: int) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for c: Array in (facts(kind).cells as Array).slice(0, count): out.append(Vector2(c[0], c[1]))
	return out


func _init(kind: String, _count: int) -> void:
	what = kind
	var f := facts(kind)
	box = f.box
	far = Vector3(f.eye[0], f.eye[1], f.eye[2])
	_plates.append(_plate(kind, box, 1))
	for n: String in f.parts:
		var p: Dictionary = f.parts[n]
		_part[n] = _plate("%s_%s" % [kind, n], p.box, 2)
		_pivot[n] = Vector2(p.pivot[0], p.pivot[1])
		_part[n].put("pivot", _pivot[n])
		_plates.append(_part[n])
	match kind:
		"clock":
			var bird := Puppet.new("coo", 6.4)
			bird.position = Vector3(0, 27.6, Z + 0.6)
			bird.visible = false
			add_child(bird)
			_m.append([bird, "pop", 27.6])
		"musicbox":
			var fox := Puppet.new("clementine", 12.5)
			fox.position = Vector3(0, 9.6, Z + 0.6)
			add_child(fox)
			_m.append([fox, "dance", 9.6])
		"radio": _glow(Vector2(0, 5.3), 16.0, 0.55)
		"tea": _glow(Vector2(0, -11.0), 26.0, 0.35, Color(1, 0.5, 0.2))
		"bertie":
			_glow(Vector2(0, 5.3), 12.0, 0.5, Color(1, 0.4, 0.35))
			_glow(Vector2(0, 48.6), 12.0, 0.6)
		"orrery": _glow(Vector2(0, 32.2), 34.0, 0.6)
		"train": _glow(Vector2(37.5, 9.0), 14.0, 0.7)
		"tower": _glow(Vector2(0, 33.6), 24.0, 0.4)


## A picture as large as `b`, and room around it to turn in.
func _plate(pic: String, b: Array, order: int) -> Plate:
	var w := float(b[1]) - float(b[0])
	var h := float(b[3]) - float(b[2])
	var s := 1.0 - Z / far.z
	var more := 0.0 if order == 1 else maxf(w, h) * 0.6 + (62.0 if pic.contains("planet") else 6.0)
	var q := func(x: float, y: float) -> Vector2: return Vector2(far.x + (x - far.x) * s, far.y + (y - far.y) * s)
	var a: Vector2 = q.call(float(b[0]) - more, float(b[2]) - more)
	var c: Vector2 = q.call(float(b[1]) + more, float(b[3]) + more)
	var p := Plate.new(pic, [[a.x, a.y, c.x, c.y, Z + order * 0.02]], [], order)
	p.put("eye", far).put("frame", Vector4((float(b[0]) + float(b[1])) * 0.5, (float(b[2]) + float(b[3])) * 0.5, w, h))
	p.put("only", Vector4(b[0], b[2], b[1], b[3]))
	add_child(p)
	return p


func _glow(at: Vector2, size: float, much: float, c := Color(1, 0.8, 0.4)) -> void:
	var g := Parts.glow(c, size)
	g.position = Vector3(at.x, at.y, Z + 0.4)
	Parts.shine(g, 0.0)
	add_child(g)
	_m.append([g, "glow", much])


func _spin(n: String, a: float) -> void:
	if _part.has(n): _part[n].put("spin", a)


func _move(n: String, by: Vector2) -> void:
	if _part.has(n): _part[n].put("shift", by)


func _puff(at: Vector2, every: float, dt: float, big := 5.0) -> void:
	if fmod(_t, every) >= dt: return
	var b := Node3D.new()
	add_child(b)
	b.position = Vector3(at.x, at.y, Z + 0.8)
	b.scale = Vector3.ONE * big
	Bits.throw(b, Vector3.ZERO, "steam", 6)
	get_tree().create_timer(3.0).timeout.connect(b.queue_free)


func _process(dt: float) -> void:
	dt = minf(dt, 0.05)
	_t += dt
	var k := going
	_run += dt * k
	var on := k > 0.5
	for m in _m:
		var n: Node3D = m[0]
		match m[1]:
			"dance":
				(n as Puppet).hop = absf(sin(_t * 3.0)) * 0.9 * k
				if on: (n as Puppet).face_to(fmod(_t, 2.4) < 1.2)
			"pop":
				n.visible = on
				n.position.y = float(m[2]) + 0.8 * absf(sin(_t * 4.0))
			"glow": Parts.shine(n, k * (float(m[2]) + 0.12 * sin(_t * 6.0)))
	match what:
		"clock", "tower":
			_spin("minute", -_run * 2.6)
			_spin("hour", -_run * 2.6 / 12.0)
			for i in 3: _spin("cone%d" % i, sin(_t * 2.4 + i * 0.9) * 0.11 * k)
		"musicbox":
			# the handle comes round towards us and goes away again
			if _part.has("crank"): _part.crank.put("grow", Vector2(1, cos(_run * 3.4)))
		"train":
			for i in 5: _spin("wheel%d" % i, -_run * (2.6 if i < 3 else 4.0))
			_move("rod", Vector2(cos(-_run * 2.6) - 1.0, sin(-_run * 2.6)) * 2.2)
			_spin("bell", sin(_t * 7.0) * 0.4 * k)
			if on: _puff(Vector2(24, 25), 0.7, dt, 6.0)
		"radio":
			_spin("needle", -0.2 + 1.5 * sin(_t * 1.1) * k)
			for i in 4: _spin("knob%d" % i, sin(_run * 1.7 + i) * 1.2)
		"tea":
			_spin("needle", -(1.9 + 0.25 * sin(_t * 9.0)) * k)
			_move("lid", Vector2(0, absf(sin(_t * 11.0)) * 0.9 * k))
			_spin("lid", sin(_t * 13.0) * 0.02 * k)
			if _part.has("tap"): _part.tap.put("grow", Vector2(cos(_run * 2.0), 1))
			if on:
				_puff(Vector2(-29, -9), 0.8, dt, 4.0)
				_puff(Vector2(0, 40), 1.1, dt, 5.0)
		"bertie":
			_spin("armR", 0.32 * sin(_t * 5.0) * k)
			_spin("armL", -0.14 * absf(sin(_t * 2.5)) * k)
			if _part.has("heart"): _part.heart.put("grow", Vector2.ONE * (1.0 + 0.14 * k * maxf(0.0, sin(_t * 5.6))))
			if _part.has("bulb"): _part.bulb.put("glow", 0.5 * k * (0.5 + 0.5 * sin(_t * 8.0)))
		"orrery":
			_spin("sun", _run * 0.5)
			var i := 0
			for o: Array in ORBITS:
				var a := float(o[2])
				_move("planet%d" % i, _on_ring(o, a + _run * float(o[3])) - _on_ring(o, a))
				i += 1


## The rings of the orrery as in tools/scenes/machines.py: radius, lean, where the planet begins, pace.
const ORBITS := [[14.0, 0.32, 3.6, 1.1], [20.5, -0.26, 5.4, 0.7], [20.5, -0.26, 2.5, 0.7], [27.0, 0.3, 3.45, 0.45], [27.0, 0.3, 6.1, 0.45]]

func _on_ring(o: Array, a: float) -> Vector2:
	var u := float(o[1])
	var x := cos(a) * float(o[0])
	var y := sin(a) * float(o[0])
	var tip := PI / 2 - 0.98
	# first tipped towards us, then leaning to the side
	var z := y * sin(tip)
	return Vector2(x * cos(u) + z * sin(u), -x * sin(u) + z * cos(u))
