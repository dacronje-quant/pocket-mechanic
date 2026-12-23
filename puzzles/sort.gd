extends Puzzle
## Move spools (or tea) from rod to rod until every rod holds one colour.
## Only onto the same colour, or onto an empty rod. lv.tubes: colours from the bottom up;
## lv.cap: how many fit; lv.skin: "spool" or "tea".

const H := 0.62

var tubes: Array = []        # colours, for the thinking
var _pc: Array = []          # the pieces in them
var _x: Array[float] = []
var _up := -1                # the rod whose top is lifted
var _rods: Array[Node3D] = []
var _rings: Array[MeshInstance3D] = []
var _low := -1.1
var _gap := 1.7
var _hold: Dictionary[int, int] = {}


func build() -> void:
	var n: int = lv.tubes.size()
	var cap := int(lv.cap)
	_gap = minf(1.95, 10.2 / n)
	var wide := minf(0.72, _gap * 0.42)
	_low = 0.55 - cap * H * 0.5
	for i in n:
		_x.append((i - (n - 1) * 0.5) * _gap)
		var rod := Kit.once("rod%s%d%s" % [lv.skin, cap, wide], _rod.bind(lv.skin, cap * H, wide))
		rod.position = Vector3(_x[i], _low, 0.3)
		add_child(rod)
		_rods.append(rod)
		var g := Parts.ring(1.5)
		g.position = Vector3(_x[i], _low + cap * H + 0.55, 0.4)
		add_child(g)
		_rings.append(g)
		tubes.append([])
		_pc.append([])
		for c: float in lv.tubes[i]:
			var p := add_piece(_spool(int(c), wide) if lv.skin == "spool" else _tea(int(c), wide), int(c), 0.1)
			p.stuck = true
			(tubes[i] as Array).append(int(c))
			(_pc[i] as Array).append(p)
	_lay(true)


static func _rod(k: Kit, skin: String, h: float, r: float) -> void:
	if skin == "spool":
		k.mat("darkwood").post(r * 1.12, r * 1.05, -0.24, 0.0, 0.05, 26)
		k.mat("brass").post(0.12, 0.1, 0.0, h + 0.3, 0.04, 14)
		k.ball(Vector3(0, h + 0.32, 0), 0.15, Vector3.ONE, 8, 14)
	else:
		k.mat("copper").post(r * 1.0, r * 1.12, -0.24, -0.02, 0.05, 26)
		k.torus(Vector3(0, h + 0.18, 0), r * 1.02, 0.06, Vector3.UP, 30)
		k.mat("glass:#cfeefa30")
		k.lathe([Vector2(r * 1.02, 0.0), Vector2(r * 1.02, h + 0.18)], 28, true)


static func _spool(c: int, r: float) -> MeshInstance3D:
	return Kit.once("spool%d%s" % [c, r], func(k: Kit) -> void:
		k.mat("wood").post(r, r, -H * 0.5 + 0.01, -H * 0.5 + 0.1, 0.03, 26)
		k.post(r, r, H * 0.5 - 0.1, H * 0.5 - 0.01, 0.03, 26)
		k.mat(Parts.SEVEN[c])
		var p := PackedVector2Array()
		var y := -H * 0.5 + 0.09
		while y < H * 0.5 - 0.08:
			p.append(Vector2(r * 0.86, y)); p.append(Vector2(r * 0.91, y + 0.03)); p.append(Vector2(r * 0.86, y + 0.06))
			y += 0.065
		k.lathe(p, 26, true)
		k.mat("cream")
		Parts.mark(k, c, 0.15, r * 0.86, 0.08))


static func _tea(c: int, r: float) -> MeshInstance3D:
	return Kit.once("tea%d%s" % [c, r], func(k: Kit) -> void:
		k.mat(Parts.SEVEN[c]).post(r * 0.95, r * 0.95, -H * 0.5, H * 0.5 - 0.015, 0.06, 28)
		k.mat("cream")
		Parts.mark(k, c, 0.16, r * 0.93, 0.05))


func _spot(i: int, j: int) -> Vector3:
	return Vector3(_x[i], _low + (j + 0.5) * H, 0.3)


func _lay(now := false) -> void:
	for i in tubes.size():
		for j in tubes[i].size():
			var p: Piece = _pc[i][j]
			var up: bool = i == _up and j >= tubes[i].size() - _run(tubes, i)
			p.place(_spot(i, j) if not up else Vector3(_x[i], _low + int(lv.cap) * H + 0.62 + (j - tubes[i].size() + 1) * H * -1.0 * -1.0 + (_run(tubes, i) - 1) * H, 0.45), now)


## How many of one colour lie on top.
static func _run(s: Array, i: int) -> int:
	var a: Array = s[i]
	var n := 0
	while n < a.size() and a[a.size() - 1 - n] == a[-1]:
		n += 1
	return n


static func _can(s: Array, a: int, b: int, cap: int) -> bool:
	if a == b or s[a].is_empty() or s[b].size() >= cap:
		return false
	return s[b].is_empty() or s[b][-1] == s[a][-1]


func _tube_at(q: Vector2) -> int:
	var best := -1
	var near := _gap * 0.55
	if q.y < _low - 0.9:
		return -1
	for i in _x.size():
		if absf(q.x - _x[i]) < near:
			near = absf(q.x - _x[i])
			best = i
	return best


func press(f: Finger) -> bool:
	var i := _tube_at(f.on(0.3))
	if i < 0:
		return false
	if done:
		for p: Piece in _pc[i]:
			p.wobble()
			Snd.note(p.kind + 7, "box")
		return true
	if _up >= 0 and _up != i:
		if _can(tubes, _up, i, int(lv.cap)):
			_go(_up, i)
		else:
			_up = -1 if tubes[i].is_empty() else i
			Snd.play("nuhUh" if _up < 0 else "pickUp", 1.0, 0.6)
			_lay()
		return true
	if _up == i:
		_up = -1
		Snd.play("clunk", 1.2, 0.6)
	elif not tubes[i].is_empty():
		_up = i
		_hold[f.id] = i
		Snd.play("pickUp")
	_lay()
	return true


func slide(f: Finger) -> void:
	if _hold.has(f.id) and _up == _hold[f.id] and f.moved > 0.3:
		var n := _run(tubes, _up)
		var q := f.on(0.8)
		for j in n:
			(_pc[_up][tubes[_up].size() - 1 - j] as Piece).goal = Vector3(q.x, q.y - j * H, 0.9)


func release(f: Finger) -> void:
	if not _hold.has(f.id):
		return
	var a := _hold[f.id]
	_hold.erase(f.id)
	if f.moved > 0.3 and _up == a:
		var b := _tube_at(f.on(0.3))
		if b >= 0 and _can(tubes, a, b, int(lv.cap)):
			_go(a, b)
			return
		if b != a:
			Snd.play("boing", 1.0, 0.5)
		_up = -1
		_lay()


func _go(a: int, b: int) -> void:
	_up = -1
	remember()
	_shift(a, b)
	Snd.play("clunk" if lv.skin == "spool" else "splash", 1.1, 0.8)
	_lay()
	if _full(tubes, b):
		Snd.note(9 + b, "bell")
		for p: Piece in _pc[b]: p.wobble()
	check()


func _shift(a: int, b: int) -> void:
	for n in mini(_run(tubes, a), int(lv.cap) - tubes[b].size()):
		(tubes[b] as Array).append(tubes[a].pop_back())
		(_pc[b] as Array).append(_pc[a].pop_back())


func _full(s: Array, i: int) -> bool:
	return s[i].size() == int(lv.cap) and _run(s, i) == int(lv.cap)


func _sorted(s: Array) -> bool:
	for i in s.size():
		if not s[i].is_empty() and not _full(s, i):
			return false
	return true


func solved_now() -> bool:
	return _sorted(tubes)


func save_state() -> Variant:
	return [tubes.duplicate(true), _pc.map(func(a: Array) -> Array: return a.duplicate())]


func load_state(v: Variant) -> void:
	tubes = v[0]
	_pc = v[1]
	_up = -1
	_lay()


func hint() -> Dictionary:
	var cap := int(lv.cap)
	var way := Search.path(tubes.duplicate(true), func(s: Array) -> Array:
		var out := []
		for a in s.size():
			if s[a].is_empty() or _full(s, a):
				continue
			var free := false
			for b in s.size():
				if not _can(s, a, b, cap):
					continue
				if s[b].is_empty():
					if free or _run(s, a) == s[a].size():
						continue
					free = true
				var t2 := s.duplicate(true)
				for n in mini(_run(s, a), cap - s[b].size()):
					(t2[b] as Array).append(t2[a].pop_back())
				out.append([[a, b], t2])
		return out, func(s: Array) -> Variant:
		var k := s.map(func(a: Array) -> String: return str(a))
		k.sort()
		return "".join(k), _sorted, func(s: Array) -> int:
		var n := 0
		for a: Array in s:
			for j in range(1, a.size()):
				if a[j] != a[j - 1]: n += 1
		return n, 4000)
	if way.is_empty():
		return {from = _spot(0, 0), run = undo}
	var a: int = way[0][0]
	var b: int = way[0][1]
	return {from = _spot(a, tubes[a].size() - 1), to = Vector3(_x[b], _low + cap * H, 0.4), run = func() -> void: _go(a, b)}


func tick(_dt: float) -> void:
	for i in _rings.size():
		_rings[i].visible = _up >= 0 and _up != i and not done and _can(tubes, _up, i, int(lv.cap))
		Parts.shine(_rings[i], 0.7 + 0.3 * sin(t * 5.0))


func finish() -> void:
	for i in tubes.size():
		for p: Piece in _pc[i]:
			p.wobble()
	Snd.play("sparkle")
