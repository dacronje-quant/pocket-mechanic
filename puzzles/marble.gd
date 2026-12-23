extends Puzzle
## A marble run. Fill the empty places so that every marble rolls into the tin of its colour.
## Slopes always send marbles the same way; a rocker tips over after each one.
## lv: {rows, spots: [[x, y, part or ""]] parts "L" "R" "F" (rocker, now left) "G" (now right),
## tray: [parts], marbles: [colour], tins: [[x, colour]], sol: [part per empty spot]}

const SX := 1.05

var on: Array = []                  # part on every spot: String or null
var _pc: Array = []
var _spin: Array[float] = []
var _state: Array[String] = []      # as they are during a run
var _rings: Dictionary[int, MeshInstance3D] = {}
var _balls: Array[Node3D] = []
var _next := 0
var _path: Array = []               # points of the rolling marble
var _u := 0.0
var _in: Array = []                 # tin of each marble so far
var _run := false
var _bad := 0.0
var _lever: Node3D
var _hop: Array = []


var SY := 1.12


func _v(x: float, y: float, z := 0.0) -> Vector3:
	return Vector3(x * SX, 2.35 - y * SY, z)


static func part(kind: String) -> Node3D:
	return Kit.once("run" + ("F" if kind == "G" else kind), func(k: Kit) -> void:
		if kind in ["F", "G"]:
			k.mat("#4fb3c9")
			k.prism([Vector2(-0.56, 0.14), Vector2(-0.09, 0.02), Vector2(-0.07, 0.5), Vector2(0.07, 0.5), Vector2(0.09, 0.02), Vector2(0.56, 0.14), Vector2(0.56, -0.06), Vector2(0, -0.26), Vector2(-0.56, -0.06)], -0.22, 0.12, 0.03)
			k.mat("gold").disc(0.15, 0.08, 0.2, 0.03)
		else:
			var d := -1.0 if kind == "L" else 1.0
			k.mat("#f0913c" if kind == "L" else "#8bbf4d")
			var p := PackedVector2Array([Vector2(-0.5 * d, 0.34), Vector2(0.52 * d, -0.16), Vector2(0.52 * d, -0.32), Vector2(-0.5 * d, 0.1)])
			k.prism(p, -0.22, 0.12, 0.03)
			k.mat("cream").put(Vector3(0, 0.0, 0.12), Basis(Vector3.BACK, -0.46 * d)).prism([Vector2(-0.1 * d, -0.09), Vector2(0.18 * d, 0.0), Vector2(-0.1 * d, 0.09)], 0.0, 0.04, 0.01)
			k.put(Vector3.ZERO))


func build() -> void:
	SY = minf(1.12, 3.55 / (float(lv.rows) + 0.05))
	var tins := {}
	add_child(Kit.once("runback%s" % JSON.stringify(lv.spots).md5_text(), func(k: Kit) -> void:
		k.mat("plain:#5a6690")
		for q: Array in lv.spots:
			k.put(_v(q[0], q[1], -0.4)).disc(0.62, -0.04, 0.04, 0.02, 28)
		k.put(Vector3.ZERO).mat("brass").put(_v(0, -0.95, 0)).lathe([Vector2(0.18, -0.35), Vector2(0.2, -0.15), Vector2(0.5, 0.2), Vector2(0.5, 0.26), Vector2(0.42, 0.24)], 24, true)
		k.put(Vector3.ZERO)))
	for i in lv.spots.size():
		var q: Array = lv.spots[i]
		on.append(null)
		_spin.append(0.0)
		_pc.append(null)
		if q[2] != "":
			var n := part(q[2])
			n.position = _v(q[0], q[1])
			add_child(n)
			on[i] = q[2]
			_pc[i] = n
			var f := Kit.once("runfix", func(k: Kit) -> void:
				k.mat("iron")
				for a in 4: k.bolt(Vector3(cos(0.78 + a * PI / 2) * 0.5, sin(0.78 + a * PI / 2) * 0.5, -0.36), 0.06))
			f.position = n.position
			add_child(f)
		else:
			var g := Parts.ring(1.45)
			g.position = _v(q[0], q[1], 0.1)
			add_child(g)
			_rings[i] = g
	for q: Array in lv.tins:
		var c := int(q[1])
		tins[int(q[0])] = c
		var n := Kit.once("tin%d" % c, func(k: Kit) -> void:
			k.mat(Parts.SEVEN[c]).lathe([Vector2(0, -0.3), Vector2(0.36, -0.3), Vector2(0.44, 0.24), Vector2(0.38, 0.24), Vector2(0.32, -0.22), Vector2(0, -0.22)], 26, true)
			k.mat("cream").put(Vector3(0, -0.04, 0.4))
			Parts.mark(k, c, 0.15, 0.0, 0.05)
			k.put(Vector3.ZERO))
		n.position = _v(q[0], float(lv.rows) + 0.05, 0.0)
		add_child(n)
	for i in lv.marbles.size():
		var b := Parts.marble(int(lv.marbles[i]), 0.24)
		add_child(b)
		_balls.append(b)
	var list: Array[Piece] = []
	for c: String in lv.tray:
		list.append(add_piece(part(c), c, 0.6, 0.95))
	lay_out(list, 0.5, 1.25, 8.2)
	_lever = Kit.once("runlever", func(k: Kit) -> void:
		k.mat("darkwood").box(Vector3(0, -0.5, 0), Vector3(0.7, 0.3, 0.6), 0.05)
		k.mat("steel").tube([Vector3(0, -0.4, 0), Vector3(0, 0.55, 0)], 0.07)
		k.mat("#e8503c").ball(Vector3(0, 0.66, 0), 0.24))
	_lever.position = Vector3(4.8, bench() + 0.64, 1.0)
	add_child(_lever)
	var r := Parts.ring(1.7)
	r.position = Vector3(4.8, bench() + 1.25, 1.1)
	add_child(r)
	_rings[-1] = r
	_reset()


func _reset() -> void:
	_run = false
	_next = 0
	_in.clear()
	_path.clear()
	_state.clear()
	for i in on.size(): _state.append(on[i] if on[i] else "")
	for i in _balls.size():
		_balls[i].position = _wait_at(i)
		_balls[i].visible = true


func _wait_at(i: int) -> Vector3:
	return _v(-0.35 * 0 - 0.5 * i - (0.0 if i == 0 else 0.35), -1.0, 0.1) + Vector3(0, 0.34 if i else 0.12, 0)


func _spot(x: int, y: int) -> int:
	for i in lv.spots.size():
		if int(lv.spots[i][0]) == x and int(lv.spots[i][1]) == y: return i
	return -1


## Lets one marble through: [points on its way, tin]. Rockers tip.
func _through(st: Array[String]) -> Array:
	var x := 0
	var y := 0
	var pts := [_v(0, -0.9, 0.1)]
	var tips := []
	while y < int(lv.rows):
		var i := _spot(x, y)
		if i < 0 or st[i] == "":
			return [pts + [_v(x, y, 0.1), _v(x, float(lv.rows) + 1.6, 0.4)], -99, tips]
		var left := st[i] in ["L", "F"]
		pts.append(_v(x, y - 0.18, 0.1))
		tips.append([pts.size() - 1, i])
		if st[i] == "F": st[i] = "G"
		elif st[i] == "G": st[i] = "F"
		x += -1 if left else 1
		y += 1
	pts.append(_v(x, float(lv.rows) - 0.2, 0.05))
	pts.append(_v(x, float(lv.rows) + 0.05, 0.05))
	return [pts, x, tips]


func _colour_at(x: int) -> int:
	for q: Array in lv.tins:
		if int(q[0]) == x: return int(q[1])
	return -1


func _works() -> bool:
	if on.any(func(p: Variant) -> bool: return p == null):
		return false
	var st: Array[String] = []
	st.assign(on)
	for c: float in lv.marbles:
		if _colour_at(_through(st)[1]) != int(c):
			return false
	return true


func _go() -> void:
	if _run or _bad > 0.0: return
	_reset()
	_run = true
	_start_next()
	Snd.play("ratchet")


func _start_next() -> void:
	var r := _through(_state)
	_path = r[0]
	_hop = r[2]
	_in.append(r[1])
	_u = 0.0
	Snd.play("marble")


func press(f: Finger) -> bool:
	if f.on(1.0).distance_to(Vector2(4.8, bench() + 1.05)) < 1.0:
		_lever.set_meta("pull", 1.0)
		_go()
		return true
	return false


func picked(p: Piece) -> void:
	if _run: _reset()
	if p.slot != null:
		remember()
		p.set_meta("told", true)
		on[p.slot] = null
		_pc[p.slot] = null
		p.slot = null
	_reset()


func drop(p: Piece, q: Vector2) -> bool:
	var best := -1
	var near := 0.95
	for i in lv.spots.size():
		if lv.spots[i][2] != "": continue
		var d := q.distance_to(Vector2(_v(lv.spots[i][0], lv.spots[i][1]).x, _v(lv.spots[i][0], lv.spots[i][1]).y))
		if d < near:
			near = d
			best = i
	if best < 0:
		p.remove_meta("told")
		return false
	if not p.has_meta("told"): remember()
	p.remove_meta("told")
	_put(p, best)
	Snd.play("clunk", 1.2)
	return true


func _put(p: Piece, i: int) -> void:
	if p.slot != null:
		on[p.slot] = null
		_pc[p.slot] = null
	if _pc[i] is Piece: (_pc[i] as Piece).rest()
	on[i] = p.kind
	_pc[i] = p
	p.slot = i
	p.size = 1.0
	p.place(_v(lv.spots[i][0], lv.spots[i][1]))
	_reset()


func solved_now() -> bool:
	return _in.size() == lv.marbles.size() and _path.is_empty() and range(_in.size()).all(func(i: int) -> bool: return _colour_at(_in[i]) == int(lv.marbles[i]))


func save_state() -> Variant:
	return pieces.map(func(p: Piece) -> Variant: return p.slot)


func load_state(v: Variant) -> void:
	for p in pieces:
		if p.slot != null:
			on[p.slot] = null
			_pc[p.slot] = null
		p.rest()
	for i in pieces.size():
		if v[i] != null: _put(pieces[i], v[i])
	_reset()


func hint() -> Dictionary:
	if _works():
		return {from = _lever.position + Vector3(0, 0.66, 0.1), run = func() -> void:
			_reset()
			for i in lv.marbles.size(): _in.append(_through(_state)[1])
			_path.clear()
			check()}
	var n := 0
	for i in lv.spots.size():
		if lv.spots[i][2] != "": continue
		var want: String = lv.sol[n]
		n += 1
		if on[i] == want: continue
		for p in pieces:
			if p.kind == want and (p.slot == null or on[p.slot] != _want(p.slot)):
				return {from = p.position, to = _v(lv.spots[i][0], lv.spots[i][1]), run = func() -> void:
					remember()
					_put(p, i)}
	return {}


func _want(i: int) -> String:
	var n := 0
	for j in i:
		if lv.spots[j][2] == "": n += 1
	return lv.sol[n]


func tick(dt: float) -> void:
	for i in on.size():
		if on[i] == null: continue
		var st := _state[i] if _state.size() > i and _state[i] != "" else str(on[i])
		var a := 0.0
		if st == "F": a = 0.42
		if st == "G": a = -0.42
		# a rocker shows how it stood until the marble has passed
		if _run and not _path.is_empty():
			for h: Array in _hop:
				if h[1] == i and _u < float(h[0]) + 0.45: a = -a
		_spin[i] = ease_to(_spin[i], a, dt, 14.0)
		if _pc[i] is Piece: (_pc[i] as Piece).turn = _spin[i]
		else: (_pc[i] as Node3D).rotation.z = _spin[i]
	for p in pieces:
		if p.slot == null: p.turn = {"F": 0.42, "G": -0.42}.get(p.kind, 0.0)
	if _run:
		if not _path.is_empty():
			_u += dt * 4.2
			var k := mini(int(_u), _path.size() - 2)
			var v := minf(_u - k, 1.0)
			var b := _balls[_next]
			var p: Vector3 = (_path[k] as Vector3).lerp(_path[k + 1], v)
			p.y += sin(v * PI) * 0.12
			b.position = p
			b.rotation.z -= dt * 6.0
			if _u >= _path.size() - 1:
				_path.clear()
				var ok: bool = _colour_at(_in[_next]) == int(lv.marbles[_next])
				if ok:
					Snd.note(6 + _next, "bell")
				else:
					Snd.play("nuhUh")
					_bad = 1.0
					_run = false
				_next += 1
				if ok and _next < _balls.size(): _start_next()
				elif ok:
					_run = false
					check()
	if _bad > 0.0:
		_bad -= dt
		if _bad <= 0.0: _reset()
	for i in _balls.size():
		if i > _next or (i == _next and not _run and _bad <= 0.0 and not done):
			_balls[i].position = _balls[i].position.lerp(_wait_at(i - _next), 1.0 - exp(-dt * 8.0))
	for i in _rings:
		_rings[i].visible = not done and ((i >= 0 and on[i] == null) or (i < 0 and not _run and not on.any(func(p: Variant) -> bool: return p == null)))
		Parts.shine(_rings[i], 0.55 + 0.25 * sin(t * 3.0))
	var pull := move_toward(float(_lever.get_meta("pull", 0.0)), 0.0, dt * 1.6)
	_lever.set_meta("pull", pull)
	_lever.rotation.z = -sin(pull * PI) * 0.7
	if done and not _run and won_t > 1.5 and fmod(won_t, 9.0) < dt: _go()


func finish() -> void:
	if _in.size() == lv.marbles.size():
		for i in _balls.size():
			var x: float = _in[i]
			var before := range(i).filter(func(j: int) -> bool: return _in[j] == _in[i]).size()
			_balls[i].position = _v(x, float(lv.rows) - 0.05, 0.05) + Vector3((before % 2) * 0.24 - 0.12, before * 0.12, 0)
		_next = _balls.size()
	Snd.play("cheer", 1.0, 0.6)
