extends Puzzle
## Lay the track with a finger, from the engine to the station, past everyone who waits.
## There are only so many rails. lv: {w, h, start, goal, stops, rocks, rails, sol}

const FOLK := ["#ee8434", "#9aa4b4", "#f5e3c4", "#6f7fd0", "#e87ba4"]

var way: Array[Vector2i] = []
var s := 1.0
var mid := Vector2(0, 1.12)
var _bits: Array[Node3D] = []
var _spare: Array[Node3D] = []
var _train: Array[Node3D] = []
var _folk: Dictionary[Vector2i, Node3D] = {}
var _aboard: Array[Vector2i] = []      # who has cheered
var _draw := false
var _rocks: Dictionary[Vector2i, bool] = {}
var _go := 0.0
var _seat := 0


static func cell(a: Array) -> Vector2i:
	return Vector2i(int(a[0]), int(a[1]))


func build() -> void:
	var w := int(lv.w)
	var h := int(lv.h)
	s = minf(4.75 / h, 11.2 / w)
	add_child(Kit.once("field%d_%d" % [w, h], func(k: Kit) -> void:
		for y in h:
			for x in w:
				k.mat("plain:#6fa35c" if (x + y) % 2 else "plain:#7aae65")
				k.box(_v(Vector2i(x, y), -0.42), Vector3(s, s, 0.2), 0.0), false))
	for r: Array in lv.rocks:
		var c := cell(r)
		_rocks[c] = true
		var tree := (c.x * 7 + c.y * 3) % 3 != 0
		var n := Kit.once("block%s" % tree, func(k: Kit) -> void:
			if tree:
				k.mat("wood").tube([Vector3(0, -0.34, 0), Vector3(0, -0.05, 0)], 0.07)
				k.mat("#3f7f4c")
				for q: Array in [[-0.1, 0.3], [0.1, 0.24], [0.28, 0.17]]:
					k.put(Vector3(0, q[0], 0)).post(q[1], 0.02, 0.0, 0.32, 0.03, 14)
			else:
				k.mat("#8b8792").ball(Vector3(-0.08, -0.08, 0), 0.27, Vector3(1.1, 0.8, 0.8), 6, 9)
				k.ball(Vector3(0.2, -0.16, 0.08), 0.17, Vector3(1.1, 0.8, 0.8), 6, 9))
		n.position = _v(c, -0.1)
		n.scale = Vector3.ONE * s
		add_child(n)
	var i := 0
	for r: Array in lv.stops:
		var n := person(i)
		n.position = _v(cell(r), 0.05)
		n.scale = Vector3.ONE * s * 0.8
		add_child(n)
		_folk[cell(r)] = n
		var g := Parts.ring(1.25 * s, Color(1, 0.9, 0.5, 0.8))
		g.position = _v(cell(r), -0.2)
		add_child(g)
		i += 1
	var st := Kit.once("station", func(k: Kit) -> void:
		k.mat("cream").box(Vector3(0, -0.08, 0), Vector3(0.66, 0.44, 0.4), 0.03)
		k.mat("#c8503e").prism([Vector2(-0.46, 0.1), Vector2(0.46, 0.1), Vector2(0, 0.46)], -0.26, 0.26, 0.03)
		k.mat("#4a7f9a").box(Vector3(0, -0.16, 0.2), Vector3(0.18, 0.28, 0.03), 0.01)
		k.mat("gold").disc(0.09, 0.22, 0.3)
		k.put(Vector3(0, 0.2, 0.0)).disc(0.09, 0.26, 0.3))
	st.position = _v(cell(lv.goal), 0.05)
	st.scale = Vector3.ONE * s
	add_child(st)
	var gg := Parts.ring(1.4 * s, Color(0.6, 1, 0.6, 0.8))
	gg.position = _v(cell(lv.goal), -0.2)
	add_child(gg)
	for j in 1 + mini(lv.stops.size(), 3):
		var e := engine() if j == 0 else wagon(j)
		e.scale = Vector3.ONE * s * 0.95
		add_child(e)
		_train.append(e)
	for j in int(lv.rails):
		var b := Kit.once("sparerail", _straight.bind(0.44))
		b.position = Vector3((j - (int(lv.rails) - 1) * 0.5) * minf(0.42, 9.6 / int(lv.rails)), bench() + 0.42, 1.2)
		b.rotation.z = PI / 2
		b.scale = Vector3(1.3, 1, 1)
		add_child(b)
		_spare.append(b)
	way = [cell(lv.start)]
	_lay()


func _v(c: Vector2i, z := 0.0) -> Vector3:
	return Vector3(mid.x + (c.x - (int(lv.w) - 1) * 0.5) * s, mid.y - (c.y - (int(lv.h) - 1) * 0.5) * s, z)


func _cell_at(q: Vector2) -> Vector2i:
	return Vector2i(floori((q.x - mid.x) / s + int(lv.w) * 0.5), floori((mid.y - q.y) / s + int(lv.h) * 0.5))


func _in(c: Vector2i) -> bool:
	return c.x >= 0 and c.y >= 0 and c.x < int(lv.w) and c.y < int(lv.h) and not _rocks.has(c)


static func person(i: int) -> Node3D:
	return preload("res://puzzles/cams.gd").figure("stage", i)


## The engine, seen from the side, looking right.
static func engine() -> MeshInstance3D:
	return Kit.once("toyengine", func(k: Kit) -> void:
		k.mat("#d9473a").box(Vector3(-0.22, 0.12, 0), Vector3(0.3, 0.46, 0.4), 0.04)
		k.put(Vector3(0.12, 0.02, 0), Basis(Vector3.BACK, -PI / 2)).post(0.17, 0.17, -0.26, 0.3, 0.04)
		k.put(Vector3.ZERO).mat("#2f3a4a").box(Vector3(-0.22, 0.37, 0), Vector3(0.4, 0.07, 0.48), 0.03)
		k.mat("glow:#ffe9a8").box(Vector3(-0.22, 0.18, 0.2), Vector3(0.16, 0.16, 0.02), 0.01)
		k.mat("gold").post(0.06, 0.1, 0.0, 0.01)
		k.put(Vector3(0.24, 0.14, 0)).post(0.06, 0.1, 0.0, 0.2, 0.02)
		k.put(Vector3.ZERO)
		for x: float in [-0.24, 0.06, 0.28]:
			k.mat("iron").disc(0.0001, 0, 0.001)
			k.put(Vector3(x, -0.17, 0.18)).disc(0.13 if x < 0.2 else 0.1, 0, 0.07)
			k.mat("gold").disc(0.05, 0.05, 0.1)
		k.put(Vector3.ZERO).mat("glow:#fff1b8").ball(Vector3(0.43, 0.03, 0), 0.07))


static func wagon(i: int) -> MeshInstance3D:
	return Kit.once("toywagon%d" % i, func(k: Kit) -> void:
		k.mat(["#3f8fb8", "#58a04a", "#e0a030", "#a765d8"][i % 4]).box(Vector3(0, 0.0, 0), Vector3(0.62, 0.26, 0.38), 0.04)
		k.mat("cream").box(Vector3(0, 0.14, 0), Vector3(0.66, 0.05, 0.42), 0.02)
		for x: float in [-0.18, 0.18]:
			k.mat("iron").put(Vector3(x, -0.17, 0.17)).disc(0.11, 0, 0.07)
			k.mat("gold").disc(0.04, 0.05, 0.1)
		k.put(Vector3.ZERO))


static func _straight(k: Kit, half := 0.5) -> void:
	k.mat("wood")
	for i in 3:
		k.box(Vector3((i - 1) * half * 0.66, 0, -0.05), Vector3(0.12, 0.62, 0.06), 0.01)
	k.mat("steel")
	for y: float in [-0.18, 0.18]:
		k.box(Vector3(0, y, 0.0), Vector3(half * 2.0, 0.06, 0.07), 0.01)


static func _curve(k: Kit) -> void:
	# from the right side round to the top
	var c := Vector2(0.5, 0.5)
	k.mat("wood")
	for i in 3:
		var a := PI + PI / 2 * (i + 0.5) / 3.0
		k.put(Vector3(c.x + cos(a) * 0.5, c.y + sin(a) * 0.5, -0.05), Basis(Vector3.BACK, a)).box(Vector3.ZERO, Vector3(0.62, 0.12, 0.06), 0.01)
	k.put(Vector3.ZERO).mat("steel")
	for r: float in [0.32, 0.68]:
		var p := PackedVector3Array()
		for i in 9:
			var a := PI + PI / 2 * i / 8.0
			p.append(Vector3(c.x + cos(a) * r, c.y + sin(a) * r, 0))
		k.tube(p, 0.035, 6)


func _lay() -> void:
	for b in _bits: b.queue_free()
	_bits.clear()
	for i in way.size():
		var a := way[i - 1] - way[i] if i > 0 else Vector2i.ZERO
		var b := way[i + 1] - way[i] if i < way.size() - 1 else Vector2i.ZERO
		if a == Vector2i.ZERO: a = -b
		if b == Vector2i.ZERO: b = -a
		if a == Vector2i.ZERO:
			continue
		var n: Node3D
		if a == -b:
			n = Kit.once("railstraight", _straight)
			n.rotation.z = 0.0 if a.y == 0 else PI / 2
		else:
			n = Kit.once("railcurve", _curve)
			# the corner that lies between both ways out
			var q := Vector2(a.x + b.x, -(a.y + b.y))
			n.rotation.z = q.angle() - PI / 4
		n.position = _v(way[i], -0.26)
		n.scale = Vector3(s, s, 1)
		add_child(n)
		_bits.append(n)
	for j in _spare.size():
		_spare[j].visible = j >= way.size() - 1
	_park(0.0)


func _left() -> int:
	return int(lv.rails) - (way.size() - 1)


func _go_to(c: Vector2i) -> bool:
	if way.size() > 1 and c == way[-2]:
		way.pop_back()
		return true
	var i := way.find(c)
	if i >= 0:
		way.resize(i + 1)
		return true
	var d := c - way[-1]
	if absi(d.x) + absi(d.y) != 1 or not _in(c) or way[-1] == cell(lv.goal):
		return false
	if _left() <= 0:
		return false
	way.append(c)
	return true


func press(f: Finger) -> bool:
	var c := _cell_at(f.on(0.0))
	if done:
		_go = 0.001
		Snd.play("chug")
		return true
	var i := way.find(c)
	if i < 0:
		var d := c - way[-1]
		if absi(d.x) + absi(d.y) != 1 or not _in(c):
			return false
	remember()
	_draw = true
	if _go_to(c):
		_lay()
		Snd.play("clunk", 1.4, 0.6)
	return true


func slide(f: Finger) -> void:
	if not _draw:
		return
	var c := _cell_at(f.on(0.0))
	for n in 12:
		if c == way[-1]:
			return
		var d := c - way[-1]
		var step := Vector2i(signi(d.x), 0) if absi(d.x) >= absi(d.y) else Vector2i(0, signi(d.y))
		if not _go_to(way[-1] + step):
			var other := Vector2i(0, signi(d.y)) if step.x != 0 else Vector2i(signi(d.x), 0)
			if other == Vector2i.ZERO or not _go_to(way[-1] + other):
				if _left() <= 0 and n == 0:
					Snd.play("nuhUh", 1.0, 0.5)
				return
		_lay()
		Snd.play("clunk", randf_range(1.3, 1.6), 0.5)


func release(_f: Finger) -> void:
	if _draw:
		_draw = false
		check()


func solved_now() -> bool:
	if way[-1] != cell(lv.goal) or _draw:
		return false
	for r: Array in lv.stops:
		if not cell(r) in way:
			return false
	return true


func save_state() -> Variant:
	return way.duplicate()


func load_state(v: Variant) -> void:
	way = v
	_lay()


func hint() -> Dictionary:
	var i := 0
	while i < way.size() and i < lv.sol.size() and way[i] == cell(lv.sol[i]):
		i += 1
	if i < way.size():
		var c := way[i - 1]
		return {from = _v(way[-1]), to = _v(c), run = func() -> void:
			remember()
			way.resize(i)
			_lay()
			check()}
	# as far as it runs straight
	var n := i
	while n + 1 < lv.sol.size() and cell(lv.sol[n + 1]) - cell(lv.sol[n]) == cell(lv.sol[i]) - way[-1]:
		n += 1
	return {from = _v(way[-1]), to = _v(cell(lv.sol[n])), run = func() -> void:
		remember()
		for j in range(i, n + 1):
			way.append(cell(lv.sol[j]))
		_lay()
		check()}


func _along(d: float) -> Vector3:
	d = clampf(d, 0.0, way.size() - 1.0)
	var i := mini(int(d), way.size() - 1)
	var j := mini(i + 1, way.size() - 1)
	return _v(way[i], 0.12).lerp(_v(way[j], 0.12), d - i)


func _park(d: float) -> void:
	for j in _train.size():
		var n := _train[j]
		n.visible = j == 0 or done
		var at := d - j * 0.8
		var p := _along(at)
		var q := _along(at + 0.3) - _along(at - 0.3)
		n.position = p + Vector3(0, 0, 0.02 * j)
		if q.length() > 0.01:
			var flip := q.x < -0.05
			n.scale.x = absf(n.scale.x) * (-1.0 if flip else 1.0)
			var a := atan2(q.y, absf(q.x)) if absf(q.x) > 0.05 else signf(q.y) * PI / 2
			n.rotation.z = lerp_angle(n.rotation.z, a * (-1.0 if flip else 1.0), 0.35)


func tick(dt: float) -> void:
	if done:
		if _go > 0.0 or won_t < 0.1:
			_go += dt * 3.4
		_park(_go)
		_seat = 0
		for c in _folk:
			var on := way.find(c)
			var n := _folk[c]
			if on >= 0 and _go > on + 0.4:
				_seat += 1
				if not c in _aboard:
					_aboard.append(c)
					Snd.play("cheer", 1.3, 0.5)
				n.position = _train[mini(_seat, _train.size() - 1)].position + Vector3(0, 0.1 * s, -0.12)
				n.scale = Vector3.ONE * s * 0.62
			else:
				n.position = _v(c, 0.05) + Vector3(0, absf(sin(t * 6.0 + c.x)) * 0.12, 0)
				n.scale = Vector3.ONE * s * 0.8
		if _go > way.size() + 4:
			_go = 0.0 if fmod(won_t, 20.0) > 19.9 else way.size() + 4.0
	else:
		for c in _folk:
			_folk[c].position.y = _v(c).y - 0.32 * s + maxf(0.0, sin(t * 4.0 + c.x * 2.0)) * (0.1 if not c in way else 0.0)


func finish() -> void:
	_go = 0.001
	Snd.play("chug")
	_park(0.0)
