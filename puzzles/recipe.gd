extends Puzzle
## The Professor's secret tea. Put a spoonful in every bowl and touch the pot to taste it. A star:
## right there! Two arrows: it belongs in another bowl. A small dark dot: not in this tea at all.
## Stars stay; the rest goes back to the jars. The shelf above remembers what was tried.
## lv: {jars: [colour, ...], sol: [colour per bowl]}

const Y := 0.15
const KEPT := 3

var bowl: Array[int] = []          # colour in each bowl, -1 for none
var sure: Array[bool] = []         # known to be right
var tried: Array = []              # [colours, marks] of each tasting
var right := false
var _x: Array[float] = []
var _leaf: Array[Node3D] = []
var _ring: Array[MeshInstance3D] = []
var _star: Array[Node3D] = []
var _shelf: Node3D
var _pot: Node3D
var _pot_ring: MeshInstance3D
var _taste := 0.0
var _gap := 1.6
var _pop: Array[float] = []


func build() -> void:
	var n: int = lv.sol.size()
	_gap = minf(1.75, 7.6 / n)
	for i in n:
		bowl.append(-1)
		sure.append(false)
		_pop.append(0.0)
		_x.append(-1.35 + (i - (n - 1) * 0.5) * _gap)
	add_child(Kit.once("teashelf", func(k: Kit) -> void:
		k.mat("darkwood").box(Vector3(0, Y - 0.72, 0.0), Vector3(10.6, 0.18, 1.2), 0.04)))
	for i in n:
		var b := Kit.once("teabowl", func(k: Kit) -> void:
			k.mat("cream").lathe([Vector2(0, -0.5), Vector2(0.34, -0.5), Vector2(0.36, -0.42), Vector2(0.62, -0.05), Vector2(0.66, 0.16), Vector2(0.6, 0.16), Vector2(0.5, -0.05), Vector2(0, -0.2)], 30, true)
			k.mat("copper").torus(Vector3(0, 0.15, 0), 0.63, 0.045, Vector3.UP, 30))
		b.position = Vector3(_x[i], Y, 0.3)
		add_child(b)
		var g := Parts.ring(1.7)
		g.position = Vector3(_x[i], Y + 0.25, 0.9)
		add_child(g)
		_ring.append(g)
		var l := Node3D.new()
		l.position = Vector3(_x[i], Y + 0.36, 0.35)
		add_child(l)
		_leaf.append(l)
		var s := _sign(2)
		s.position = Vector3(_x[i], Y - 1.12, 0.6)
		add_child(s)
		_star.append(s)
	_shelf = Node3D.new()
	add_child(_shelf)
	_pot = Node3D.new()
	_pot.position = Vector3(3.95, Y - 0.1, 0.4)
	_pot.add_child(Kit.once("tastepot", func(k: Kit) -> void:
		k.mat("copper").ball(Vector3(0, -0.02, 0), 0.72, Vector3(1.05, 0.86, 1), 16, 30)
		k.post(0.4, 0.46, -0.62, -0.48, 0.04, 26)
		k.tube([Vector3(-0.6, -0.12, 0), Vector3(-0.95, 0.1, 0), Vector3(-1.12, 0.46, 0)], 0.13, 12)
		k.mat("brass").torus(Vector3(0.78, 0.04, 0), 0.32, 0.07)
		k.post(0.4, 0.34, 0.52, 0.64, 0.04, 26)
		k.ball(Vector3(0, 0.76, 0), 0.12)
		k.mat("cream")
		for s: float in [-1.0, 1.0]: k.ball(Vector3(s * 0.22, 0.12, 0.62), 0.15, Vector3(1, 1.1, 0.5), 8, 16)
		k.mat("#3a2a24")
		for s: float in [-1.0, 1.0]: k.ball(Vector3(s * 0.2, 0.12, 0.7), 0.075, Vector3(1, 1, 0.6), 6, 12)
		k.tube([Vector3(-0.16, -0.18, 0.7), Vector3(-0.08, -0.25, 0.71), Vector3(0.08, -0.25, 0.71), Vector3(0.16, -0.18, 0.7)], 0.03, 6)))
	add_child(_pot)
	_pot_ring = Parts.ring(2.7)
	_pot_ring.position = _pot.position + Vector3(0, 0.1, 0.9)
	add_child(_pot_ring)
	var list: Array[Piece] = []
	for c: float in lv.jars:
		var p := add_piece(_jar(int(c)), int(c), 0.55)
		list.append(p)
	lay_out(list)
	_paint()


static func _jar(c: int) -> Node3D:
	return Kit.once("teajar%d" % c, func(k: Kit) -> void:
		k.mat(Parts.SEVEN[c]).post(0.44, 0.44, -0.5, 0.26, 0.06, 26)
		k.mat("cream")
		k.put(Vector3(0, -0.12, 0.42))
		Parts.mark(k, c, 0.24, 0.0, 0.05)
		k.put(Vector3.ZERO)
		k.mat("wood").post(0.36, 0.4, 0.26, 0.5, 0.05, 24))


static func _heap(c: int) -> Node3D:
	return Kit.once("teaheap%d" % c, func(k: Kit) -> void:
		k.mat(Parts.SEVEN[c]).ball(Vector3(0, -0.16, 0), 0.5, Vector3(1.05, 0.95, 0.9), 12, 24)
		k.mat("cream")
		Parts.mark(k, c, 0.21, 0.4, 0.08))


## 2 a star, 1 two arrows, 0 a dark dot
static func _sign(m: int) -> Node3D:
	return Kit.once("tastesign%d" % m, func(k: Kit) -> void:
		if m == 2:
			k.mat("glow:#ffd23c")
			Parts.mark(k, 1, 0.3, 0.0, 0.08)
		elif m == 1:
			k.mat("#e9f4ff")
			for s: float in [-1.0, 1.0]:
				k.prism([Vector2(s * 0.1, -0.17), Vector2(s * 0.1, 0.17), Vector2(s * 0.34, 0)], 0.0, 0.07, 0.015)
			k.box(Vector3(0, 0, 0.03), Vector3(0.3, 0.09, 0.06), 0.01)
		else:
			k.mat("#1d2a26").disc(0.13, 0.0, 0.06, 0.02, 16))


func _paint() -> void:
	for i in bowl.size():
		var l := _leaf[i]
		if int(l.get_meta("c", -1)) != bowl[i]:
			for c in l.get_children(): c.queue_free()
			l.set_meta("c", bowl[i])
			if bowl[i] >= 0:
				l.add_child(_heap(bowl[i]))
				_pop[i] = 1.0
		_star[i].visible = sure[i]
	for c in _shelf.get_children(): c.queue_free()
	var from := maxi(0, tried.size() - KEPT)
	for r in range(from, tried.size()):
		var y := 3.35 - (r - from) * 0.78
		for i in bowl.size():
			var m := _heap(tried[r][0][i])
			m.scale = Vector3.ONE * 0.5
			m.position = Vector3(_x[i] - 0.22, y + 0.06, 0.0)
			_shelf.add_child(m)
			var s := _sign(tried[r][1][i])
			s.scale = Vector3.ONE * 0.72
			s.position = Vector3(_x[i] + 0.32, y, 0.1)
			_shelf.add_child(s)


func _full() -> bool:
	return not -1 in bowl


func _put(i: int, c: int) -> void:
	remember()
	bowl[i] = c
	Snd.play("drop", 0.9 + i * 0.08)
	_paint()
	check()


func _bowl_at(q: Vector2) -> int:
	if q.y < Y - 1.0 or q.y > Y + 1.3: return -1
	for i in _x.size():
		if absf(q.x - _x[i]) < _gap * 0.5: return i
	return -1


func drop(p: Piece, q: Vector2) -> bool:
	var i := _bowl_at(q)
	if i < 0 or sure[i]: return false
	p.rest()
	_put(i, p.kind)
	return true


## A touch on a jar fills the next empty bowl.
func tap_piece(p: Piece) -> void:
	p.wobble()
	var i := bowl.find(-1)
	if i >= 0: _put(i, p.kind)
	else: Snd.play("pop", 1.0, 0.5)


func press(f: Finger) -> bool:
	var q := f.on(0.5)
	if q.distance_to(Vector2(_pot.position.x, _pot.position.y)) < 1.15:
		if done:
			_taste = 1.0
			Snd.play("giggle", 1.1, 0.7)
		else: _try()
		return true
	var i := _bowl_at(q)
	if i < 0: return false
	if done or sure[i]:
		_pop[i] = 1.0
		Snd.note(7 + i, "box")
	elif bowl[i] >= 0:
		remember()
		bowl[i] = -1
		Snd.play("pop")
		_paint()
		changed.emit()
	return true


func _marks() -> Array:
	var out := []
	var left := []
	for i in bowl.size():
		var ok := bowl[i] == int(lv.sol[i])
		out.append(2 if ok else 0)
		if not ok: left.append(int(lv.sol[i]))
	for i in bowl.size():
		if out[i] == 0 and bowl[i] in left:
			out[i] = 1
			left.erase(bowl[i])
	return out


func _try() -> void:
	_taste = 1.0
	if not _full():
		Snd.play("nuhUh", 1.1, 0.7)
		return
	remember()
	var m := _marks()
	tried.append([bowl.duplicate(), m])
	right = not (0 in m or 1 in m)
	for i in bowl.size():
		if m[i] == 2:
			sure[i] = true
			Snd.note(7 + i * 2, "bell")
		else: bowl[i] = -1
	Snd.play("splash" if not right else "sparkle", 1.2, 0.8)
	_paint()
	check()


func solved_now() -> bool:
	return right


func save_state() -> Variant:
	return [bowl.duplicate(), sure.duplicate(), tried.duplicate(true)]


func load_state(v: Variant) -> void:
	bowl.assign(v[0])
	sure.assign(v[1])
	tried = v[2]
	right = false
	_paint()


func hint() -> Dictionary:
	for i in bowl.size():
		var c := int(lv.sol[i])
		if bowl[i] != c:
			for p in pieces:
				if p.kind == c:
					return {from = p.position, to = Vector3(_x[i], Y + 0.2, 0.0), run = func() -> void: _put(i, c)}
	return {from = _pot.position + Vector3(0, 0, 0.6), run = _try}


func tick(dt: float) -> void:
	_taste = move_toward(_taste, 0.0, dt * 1.6)
	_pot.rotation.z = sin(_taste * 18.0) * _taste * 0.2 + (sin(t * 5.0) * 0.12 if done else 0.0)
	var ready := _full() and not done
	_pot_ring.visible = ready
	Parts.shine(_pot_ring, 0.7 + 0.3 * sin(t * 5.0))
	for i in bowl.size():
		_pop[i] = move_toward(_pop[i], 0.0, dt * 3.0)
		_leaf[i].scale = Vector3.ONE * (1.0 + sin(_pop[i] * PI) * 0.25)
		_ring[i].visible = bowl[i] < 0 and not done
		Parts.shine(_ring[i], 0.4)
		_star[i].rotation.z = sin(t * 3.0 + i) * 0.15


func finish() -> void:
	for i in bowl.size():
		if bowl[i] < 0: bowl[i] = int(lv.sol[i])
		sure[i] = true
	_paint()
	_taste = 1.0
	Snd.play("sparkle")
