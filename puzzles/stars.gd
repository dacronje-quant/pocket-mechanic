extends Puzzle
## Draw the star picture in one go: every line once, without lifting the light.
## lv: {nodes: [[x, y]], edges: [[a, b]], sol: [node, ...]}

var way: Array[int] = []
var _pt: Array[Vector2] = []
var _stars: Array[Node3D] = []
var _halo: Array[MeshInstance3D] = []
var _dim: Dictionary[Vector2i, Node3D] = {}
var _lit: Dictionary[Vector2i, Node3D] = {}
var _tip: Node3D
var _line: Node3D
var _held := false
var _finger := Vector2.ZERO


static func key(a: int, b: int) -> Vector2i:
	return Vector2i(mini(a, b), maxi(a, b))


func build() -> void:
	for q: Array in lv.nodes: _pt.append(Vector2(q[0], q[1]))
	for e: Array in lv.edges:
		var k := key(int(e[0]), int(e[1]))
		var a := _pt[k.x]
		var b := _pt[k.y]
		var n := Kit.once("starline%s%s" % [a, b], func(kk: Kit) -> void:
			kk.mat("glow:#7f8fd8")
			var l := a.distance_to(b)
			var cnt := int(l / 0.24)
			for i in range(1, cnt):
				var p := a.lerp(b, float(i) / cnt)
				kk.ball(Vector3(p.x, p.y, -0.2), 0.04, Vector3.ONE, 5, 8), false)
		add_child(n)
		_dim[k] = n
		var g := Parts.rope(0.075, "glow:#ffe07a")
		Parts.span(g, Vector3(a.x, a.y, -0.12), Vector3(b.x, b.y, -0.12))
		g.visible = false
		add_child(g)
		_lit[k] = g
	for i in _pt.size():
		var n := Kit.once("skystar", func(k: Kit) -> void:
			k.mat("glow:#fff3c4")
			Parts.mark(k, 1, 0.27, -0.12, 0.16)
			k.mat("gold").disc(0.36, -0.2, -0.12, 0.02, 26, 0.3))
		n.position = Vector3(_pt[i].x, _pt[i].y, 0)
		add_child(n)
		_stars.append(n)
		var h := Parts.glow(Color(1, 0.85, 0.5), 1.6)
		h.position = n.position + Vector3(0, 0, 0.1)
		add_child(h)
		_halo.append(h)
	_line = Parts.rope(0.06, "glow:#fff3c4")
	add_child(_line)
	_line.visible = false
	_tip = Parts.ring(1.3, Color(1, 0.95, 0.6, 1))
	add_child(_tip)
	_show()


func _used() -> Dictionary:
	var u := {}
	for i in way.size() - 1: u[key(way[i], way[i + 1])] = true
	return u


func _show() -> void:
	var u := _used()
	for k in _lit:
		_lit[k].visible = u.has(k)
		_dim[k].visible = not u.has(k)


func _near(q: Vector2, r := 0.62) -> int:
	var best := -1
	for i in _pt.size():
		if q.distance_to(_pt[i]) < r:
			r = q.distance_to(_pt[i])
			best = i
	return best


func _to(i: int) -> bool:
	if way.is_empty():
		way = [i]
		Snd.note(i % 7 + 4, "bell", 0.6)
		return true
	if i == way[-1]: return false
	if way.size() > 1 and i == way[-2] and _held:
		way.pop_back()
		_show()
		Snd.play("pop", 1.2, 0.5)
		return true
	var k := key(way[-1], i)
	if not _lit.has(k) or _used().has(k): return false
	way.append(i)
	_show()
	Snd.note(way.size() % 12 + 3, "bell", 0.6)
	return true


func press(f: Finger) -> bool:
	var i := _near(f.on(0.0), 0.8)
	if done:
		if i >= 0: Snd.note(i + 4, "bell")
		return i >= 0
	if i < 0: return false
	remember()
	_held = true
	_finger = f.on(0.0)
	if not _to(i) and i != way[-1]:
		var at := way.find(i)
		if at >= 0:       # back to a star passed before
			way.resize(way.rfind(i) + 1)
		else:
			way = [i]
		_show()
		Snd.play("click")
	return true


func slide(f: Finger) -> void:
	if not _held: return
	_finger = f.on(0.0)
	var i := _near(_finger, 0.5)
	if i >= 0: _to(i)


func release(_f: Finger) -> void:
	if _held:
		_held = false
		check()


func solved_now() -> bool:
	return not _held and _used().size() == lv.edges.size()


func save_state() -> Variant:
	return way.duplicate()


func load_state(v: Variant) -> void:
	way.assign(v)
	_show()


func hint() -> Dictionary:
	var n := 0
	while n < way.size() and way[n] == int(lv.sol[n]): n += 1
	if n < way.size():
		var first := _pt[int(lv.sol[maxi(n - 1, 0)])]
		return {from = Vector3(first.x, first.y, 0), run = func() -> void:
			remember()
			way.resize(n)
			_show()}
	var a := _pt[int(lv.sol[maxi(n - 1, 0)])]
	var b := _pt[int(lv.sol[n if n > 0 else 1])]
	return {from = Vector3(a.x, a.y, 0), to = Vector3(b.x, b.y, 0), run = func() -> void:
		remember()
		if n == 0: way.append(int(lv.sol[0]))
		way.append(int(lv.sol[maxi(n, 1)]))
		_show()
		Snd.note(way.size() % 12 + 3, "bell", 0.6)
		check()}


func tick(_dt: float) -> void:
	# stars where an odd number of lines meet are where one may begin: they beckon
	var deg := {}
	for e: Array in lv.edges:
		for v: float in e: deg[int(v)] = deg.get(int(v), 0) + 1
	for i in _stars.size():
		var call_it: bool = way.is_empty() and deg.get(i, 0) % 2 == 1
		_stars[i].scale = Vector3.ONE * (1.0 + (0.22 * absf(sin(t * 3.0)) if call_it else 0.0) + (0.12 * sin(t * 4.0 + i) if done else 0.0))
		Parts.shine(_halo[i], 0.75 if i in way else (0.5 if call_it else 0.18))
	_tip.visible = not way.is_empty() and not done
	if _tip.visible: _tip.position = Vector3(_pt[way[-1]].x, _pt[way[-1]].y, 0.15)
	_line.visible = _held and not way.is_empty() and _finger.distance_to(_pt[way[-1]]) > 0.1
	if _line.visible:
		Parts.span(_line, Vector3(_pt[way[-1]].x, _pt[way[-1]].y, 0), Vector3(_finger.x, _finger.y, 0))


func finish() -> void:
	_line.visible = false
	Snd.play("sparkle")
