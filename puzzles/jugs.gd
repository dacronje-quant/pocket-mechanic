extends Puzzle
## Pour from jug to jug until the water stands at every golden line. A jug pours until it is
## empty or the other is full. lv: {caps, start, goal: [level or -1], tap: may fill and empty}

const U := 0.42
const Y := -1.45

var at: Array[int] = []
var _show: Array[float] = []
var _jugs: Array[Node3D] = []
var _water: Array[Node3D] = []
var _x: Array[float] = []
var _w: Array[float] = []
var _up := -1
var _rings: Array[MeshInstance3D] = []
var _lamps: Dictionary[int, Parts.Lamp] = {}
var _pour: Array = []          # [from, to, seconds]
var _hold := -1
var _drag := Vector2.ZERO
var _tap: Node3D
var _drain: Node3D
var _stream: MeshInstance3D


func build() -> void:
	at.assign(lv.start.map(func(v: float) -> int: return int(v)))
	var n: int = lv.caps.size()
	var total := 0.0
	for c: float in lv.caps:
		_w.append(0.55 + float(c) * 0.03)
	for w in _w: total += w * 2.0
	var gap := minf(1.25, (8.4 - total) / maxf(n - 1, 1))
	var x := -(total + gap * (n - 1)) * 0.5
	add_child(Kit.once("jugshelf", func(k: Kit) -> void:
		k.mat("darkwood").box(Vector3(0, Y - 0.12, 0.1), Vector3(11.0, 0.2, 1.3), 0.04)))
	for i in n:
		x += _w[i]
		_x.append(x)
		x += _w[i] + gap
		_show.append(at[i])
		var cap := int(lv.caps[i])
		var j := Node3D.new()
		add_child(j)
		_jugs.append(j)
		var r := _w[i]
		var water := Kit.once("water%s" % r, func(k: Kit) -> void:
			k.mat("#2f9fe0").post(r * 0.9, r * 0.9, 0.0, 1.0, 0.0, 28), false)
		j.add_child(water)
		_water.append(water)
		var goal := int(lv.goal[i])
		j.add_child(Kit.once("jug%d_%d" % [cap, goal], func(k: Kit) -> void:
			k.mat("copper").post(r * 1.04, r * 1.08, -0.02, 0.1, 0.04, 30)
			k.torus(Vector3(0, cap * U + 0.32, 0), r * 1.02, 0.06, Vector3.UP, 30)
			k.tube([Vector3(r, cap * U + 0.1, 0), Vector3(r + 0.32, cap * U + 0.02, 0), Vector3(r + 0.32, cap * U * 0.4, 0), Vector3(r, cap * U * 0.3, 0)], 0.07)
			k.mat("glass:#d9f3ff2c").lathe([Vector2(r, 0.05), Vector2(r, cap * U + 0.32)], 30, true)
			k.mat("cream")
			for m in range(1, cap):
				k.box(Vector3(-r * 0.62, 0.1 + m * U, r * 0.8), Vector3(0.2, 0.035, 0.02), 0.0)
			if goal >= 0:
				k.mat("glow:#ffc93c").torus(Vector3(0, 0.1 + goal * U, 0), r * 1.05, 0.05, Vector3.UP, 32)
				k.put(Vector3(-r - 0.12, 0.1 + goal * U, 0.1)).prism([Vector2(-0.28, -0.17), Vector2(-0.28, 0.17), Vector2(0.06, 0)], -0.06, 0.06, 0.02)
				k.put(Vector3.ZERO)))
		j.position = Vector3(_x[i], Y, 0.25)
		var g := Parts.ring(1.5)
		g.position = Vector3(_x[i], Y + cap * U + 1.0, 0.4)
		add_child(g)
		_rings.append(g)
		if goal >= 0:
			var l := Parts.Lamp.new("#7dff8a", 0.14, 6.0)
			l.position = Vector3(_x[i], Y - 0.12, 0.8)
			add_child(l)
			_lamps[i] = l
	_stream = Parts.rope(0.09, "#4fb8f0")
	add_child(_stream)
	_stream.visible = false
	if lv.get("tap", false):
		_tap = Kit.once("faucet", func(k: Kit) -> void:
			k.mat("brass").tube([Vector3(-0.9, 0, -0.5), Vector3(-0.2, 0, 0), Vector3(0.1, -0.1, 0.1), Vector3(0.12, -0.5, 0.1)], 0.15)
			k.mat("#2f9fe0").put(Vector3(-0.3, 0.32, 0)).post(0.3, 0.3, 0, 0.14, 0.04)
			k.put(Vector3.ZERO).mat("brass").tube([Vector3(-0.3, 0, 0), Vector3(-0.3, 0.34, 0)], 0.06))
		_tap.position = Vector3(-4.9, 2.6, 0.3)
		add_child(_tap)
		_drain = Kit.once("drain", func(k: Kit) -> void:
			k.mat("iron").lathe([Vector2(0.2, -0.5), Vector2(0.3, -0.2), Vector2(0.72, 0.1), Vector2(0.75, 0.2), Vector2(0.62, 0.14), Vector2(0.0, -0.1)], 26, true)
			k.mat("#e8603c").put(Vector3(0, 0.75, 0)).prism([Vector2(-0.22, 0.12), Vector2(0.22, 0.12), Vector2(0, -0.22)], -0.05, 0.05, 0.02)
			k.box(Vector3(0, 0.24, 0), Vector3(0.14, 0.28, 0.1), 0.02)
			k.put(Vector3.ZERO))
		_drain.position = Vector3(5.0, Y + 0.45, 0.3)
		add_child(_drain)
	for i in n: _level(i)


func _level(i: int) -> void:
	_water[i].visible = _show[i] > 0.02
	_water[i].position.y = 0.1
	_water[i].scale.y = maxf(_show[i] * U, 0.001)


const TAP := -2
const DRAIN := -3


func _at(q: Vector2) -> int:
	for i in _x.size():
		if absf(q.x - _x[i]) < _w[i] + 0.45 and q.y > Y - 0.4 and q.y < Y + int(lv.caps[i]) * U + 1.3:
			return i
	if _tap and q.distance_to(Vector2(_tap.position.x, _tap.position.y)) < 1.0:
		return TAP
	if _drain and q.distance_to(Vector2(_drain.position.x, _drain.position.y + 0.3)) < 1.1:
		return DRAIN
	return -1


func _how_much(s: Array, a: int, b: int) -> int:
	if a == b or a == DRAIN or b == TAP:
		return 0
	if a == TAP:
		return int(lv.caps[b]) - int(s[b]) if b >= 0 else 0
	if b == DRAIN:
		return s[a]
	return mini(s[a], int(lv.caps[b]) - int(s[b]))


func press(f: Finger) -> bool:
	var i := _at(f.on(0.3))
	if i == -1 or not _pour.is_empty():
		if _up != -1:
			_up = -1
		return false
	if done:
		if i >= 0:
			Snd.note(12 - at[i], "bell")
			_show[i] += 0.4
		return true
	if _up != -1 and _up != i:
		if _how_much(at, _up, i) > 0:
			_go(_up, i)
		elif i >= 0 and at[i] > 0:
			_up = i
			Snd.play("pickUp")
		else:
			_up = -1
			Snd.play("nuhUh", 1.2, 0.5)
		return true
	if _up == i:
		_up = -1
		Snd.play("click")
		return true
	if i == DRAIN or (i >= 0 and at[i] == 0):
		if i >= 0: Snd.play("bong", 2.0, 0.4)
		return true
	_up = i
	_hold = f.id
	_drag = Vector2.ZERO
	Snd.play("pickUp")
	return true


func slide(f: Finger) -> void:
	if f.id == _hold and _up >= 0 and f.moved > 0.3:
		_drag = f.on(0.6)


func release(f: Finger) -> void:
	if f.id != _hold:
		return
	_hold = -1
	if f.moved > 0.4 and _up != -1:
		var b := _at(f.on(0.3))
		if b != -1 and b != _up and _how_much(at, _up, b) > 0:
			_go(_up, b)
			return
		_up = -1
	_drag = Vector2.ZERO


func _go(a: int, b: int, now := false) -> void:
	remember()
	_up = -1
	_drag = Vector2.ZERO
	var n := _how_much(at, a, b)
	if a >= 0: at[a] -= n
	if b >= 0: at[b] += n
	if now:
		check()
		return
	_pour = [a, b, 0.0]
	Snd.play("splash", 1.0, 0.7)


func solved_now() -> bool:
	for i in at.size():
		if int(lv.goal[i]) >= 0 and at[i] != int(lv.goal[i]):
			return false
	return _pour.is_empty()


func save_state() -> Variant:
	return at.duplicate()


func load_state(v: Variant) -> void:
	at.assign(v)
	_up = -1
	_pour.clear()


func _place(i: int) -> Vector3:
	if i == TAP: return _tap.position
	if i == DRAIN: return _drain.position
	return Vector3(_x[i], Y + 0.6, 0.4)


func hint() -> Dictionary:
	if not _pour.is_empty():
		return {}
	var way := Search.path(Array(at), func(s: Array) -> Array:
		var out := []
		var who := range(s.size())
		if lv.get("tap", false): who = who + [TAP, DRAIN]
		for a: int in who:
			for b: int in who:
				var n := _how_much(s, a, b)
				if n > 0:
					var c := s.duplicate()
					if a >= 0: c[a] -= n
					if b >= 0: c[b] += n
					out.append([[a, b], c])
		return out, func(s: Array) -> Variant: return hash(s), func(s: Array) -> bool:
		for i in s.size():
			if int(lv.goal[i]) >= 0 and s[i] != int(lv.goal[i]): return false
		return true)
	if way.is_empty():
		return {}
	var a: int = way[0][0]
	var b: int = way[0][1]
	return {from = _place(a), to = _place(b), run = _go.bind(a, b, true)}


func tick(dt: float) -> void:
	_stream.visible = false
	for i in _jugs.size():
		var home := Vector3(_x[i], Y, 0.25)
		var lean := 0.0
		if i == _up:
			home += Vector3(0, 0.45, 0.5)
			if _drag != Vector2.ZERO:
				home = Vector3(_drag.x, _drag.y - int(lv.caps[i]) * U * 0.5, 0.8)
		if not _pour.is_empty() and _pour[0] == i:
			var b: int = _pour[1]
			var to := _place(b)
			var top := (Y + int(lv.caps[b]) * U + 0.4) if b >= 0 else to.y + 0.6
			var s := signf(_x[i] - to.x) if absf(_x[i] - to.x) > 0.01 else 1.0
			home = Vector3(to.x + s * (int(lv.caps[i]) * U + 0.3), top + 0.1, 0.7)
			lean = s * 1.25
			if float(_pour[2]) > 0.35:
				_stream.visible = true
				Parts.span(_stream, Vector3(to.x + s * 0.1, top + 0.35, 0.6), Vector3(to.x, (Y + 0.1 + _show[b] * U) if b >= 0 else to.y, 0.4))
		_jugs[i].position = _jugs[i].position.lerp(home, 1.0 - exp(-dt * 11.0))
		_jugs[i].rotation.z = lerpf(_jugs[i].rotation.z, lean, 1.0 - exp(-dt * 9.0))
		if _pour.is_empty() or float(_pour[2]) > 0.35:
			_show[i] = move_toward(_show[i], at[i], dt * maxf(2.5, absf(_show[i] - at[i]) * 5.0))
		_level(i)
		_rings[i].visible = _up != -1 and _up != i and not done and _how_much(at, _up, i) > 0
		Parts.shine(_rings[i], 0.7 + 0.3 * sin(t * 5.0))
	if not _pour.is_empty():
		_pour[2] += dt
		if _pour[0] == TAP and _tap:
			var b: int = _pour[1]
			_stream.visible = true
			_jugs[b].position = _jugs[b].position.lerp(Vector3(_tap.position.x + 0.12, 0.2, 0.4), 1.0 - exp(-dt * 14.0))
			Parts.span(_stream, _tap.position + Vector3(0.12, -0.5, 0.1), Vector3(_tap.position.x + 0.12, _jugs[b].position.y + 0.2, 0.4))
		if float(_pour[2]) > 1.05:
			_pour.clear()
			check()
	for i in _lamps:
		_lamps[i].on = at[i] == int(lv.goal[i]) and _pour.is_empty()


func finish() -> void:
	Snd.play("splash", 1.3)
