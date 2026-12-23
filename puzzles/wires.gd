extends Puzzle
## Join each pair of lamps with a wire. Wires never cross, and every socket must have one.
## lv: {w, h, pairs: [[[x, y], [x, y]]], sol: [[[x, y], ...]]}

var way: Array = []        # for each colour the cells it runs through
var s := 1.0
var mid := Vector2(0, 0.95)
var _wire: Array[MeshInstance3D] = []
var _lamps: Array = []
var _draw: Dictionary[int, int] = {}
var _spark := 0.0


static func cell(a: Array) -> Vector2i:
	return Vector2i(int(a[0]), int(a[1]))


func build() -> void:
	var w := int(lv.w)
	var h := int(lv.h)
	s = minf(5.1 / h, 9.6 / w)
	add_child(Kit.once("sockets%d_%d" % [w, h], func(k: Kit) -> void:
		k.mat("plain:#57483a").box(Vector3(mid.x, mid.y, -0.42), Vector3(w * s + 0.15, h * s + 0.15, 0.12), 0.04)
		for y in h:
			for x in w:
				var p := _v(Vector2i(x, y), -0.34)
				k.mat("plain:#6d5b48").box(p, Vector3(s - 0.07, s - 0.07, 0.06), 0.02)
				k.mat("plain:#2c241d").put(p + Vector3(0, 0, 0.03)).disc(s * 0.12, 0, 0.012, 0.0, 16)
				k.put(Vector3.ZERO), false))
	for i in lv.pairs.size():
		way.append([] as Array[Vector2i])
		var m := MeshInstance3D.new()
		add_child(m)
		_wire.append(m)
		var two := []
		for j in 2:
			var base := Kit.once("wireend%d_%.2f" % [i, s], func(k: Kit) -> void:
				k.mat("brass").disc(s * 0.42, -0.3, -0.16, 0.04)
				k.mat(Parts.SEVEN[i]).disc(s * 0.35, -0.18, 0.02, 0.05)
				k.mat("cream")
				Parts.mark(k, i, s * 0.2, 0.0, 0.06))
			base.position = _v(cell(lv.pairs[i][j]))
			add_child(base)
			var g := Parts.glow(Color(Parts.SEVEN[i]), s * 2.0)
			g.position = base.position + Vector3(0, 0, 0.15)
			add_child(g)
			Parts.shine(g, 0.0)
			two.append(g)
		_lamps.append(two)


func _v(c: Vector2i, z := 0.0) -> Vector3:
	return Vector3(mid.x + (c.x - (int(lv.w) - 1) * 0.5) * s, mid.y - (c.y - (int(lv.h) - 1) * 0.5) * s, z)


func _cell_at(q: Vector2) -> Vector2i:
	return Vector2i(floori((q.x - mid.x) / s + int(lv.w) * 0.5), floori((mid.y - q.y) / s + int(lv.h) * 0.5))


func _end_of(c: Vector2i) -> int:
	for i in lv.pairs.size():
		if c == cell(lv.pairs[i][0]) or c == cell(lv.pairs[i][1]):
			return i
	return -1


func _joined(i: int) -> bool:
	var a: Array = way[i]
	return a.size() > 1 and _end_of(a[0]) == i and _end_of(a[-1]) == i


func _wind(i: int) -> void:
	var a: Array = way[i]
	if a.size() < 2:
		_wire[i].mesh = null
		return
	var p := PackedVector3Array()
	for j in a.size():
		var c := _v(a[j], -0.12)
		if j > 0 and j < a.size() - 1 and (a[j] - a[j - 1]) != (a[j + 1] - a[j]):
			var x := _v(a[j - 1], -0.12)
			var y := _v(a[j + 1], -0.12)
			for u in 6:
				var v := u / 5.0
				var e0 := c.lerp(x, 0.5)
				var e1 := c.lerp(y, 0.5)
				p.append(e0.lerp(c, v).lerp(c.lerp(e1, v), v))
		else:
			p.append(c)
	var k := Kit.new()
	k.mat(Parts.SEVEN[i]).tube(p, s * 0.14, 8)
	_wire[i].mesh = k.commit()


func press(f: Finger) -> bool:
	var c := _cell_at(f.on(-0.1))
	if done:
		var e := _end_of(c)
		if e >= 0:
			_spark = 1.0
			Snd.play("zap", 0.8 + e * 0.12, 0.6)
		return e >= 0
	var i := _end_of(c)
	if i >= 0:
		remember()
		way[i] = [c]
	else:
		for j in way.size():
			if c in way[j]:
				i = j
		if i < 0:
			return false
		remember()
		(way[i] as Array).resize((way[i] as Array).find(c) + 1)
	_draw[f.id] = i
	_wind(i)
	Snd.play("click", 1.0 + i * 0.1)
	return true


func slide(f: Finger) -> void:
	if not _draw.has(f.id):
		return
	var i := _draw[f.id]
	var goal := _cell_at(f.on(-0.1))
	for n in 14:
		var a: Array = way[i]
		var at: Vector2i = a[-1]
		if goal == at:
			return
		var d := goal - at
		var one := Vector2i(signi(d.x), 0) if absi(d.x) >= absi(d.y) else Vector2i(0, signi(d.y))
		var two := Vector2i(0, signi(d.y)) if one.x != 0 else Vector2i(signi(d.x), 0)
		if not _step(i, at + one) and (two == Vector2i.ZERO or not _step(i, at + two)):
			return


func _step(i: int, c: Vector2i) -> bool:
	var a: Array = way[i]
	if c.x < 0 or c.y < 0 or c.x >= int(lv.w) or c.y >= int(lv.h):
		return false
	if c in a:
		a.resize(a.find(c) + 1)
		_wind(i)
		return true
	if _joined(i):
		return false
	var e := _end_of(c)
	if e >= 0 and e != i:
		return false
	for j in way.size():
		if j != i and c in way[j]:
			(way[j] as Array).resize((way[j] as Array).find(c))
			_wind(j)
			Snd.play("pop", 0.8, 0.5)
	a.append(c)
	_wind(i)
	if _joined(i):
		Snd.play("zap", 0.9 + i * 0.1, 0.7)
		_spark = 1.0
	else:
		Snd.play("tick", 1.0 + a.size() * 0.05, 0.6)
	return true


func release(f: Finger) -> void:
	if _draw.has(f.id):
		_draw.erase(f.id)
		check()


func solved_now() -> bool:
	if not _draw.is_empty():
		return false
	var n := 0
	for i in way.size():
		if not _joined(i):
			return false
		n += (way[i] as Array).size()
	return n == int(lv.w) * int(lv.h)


func save_state() -> Variant:
	return way.map(func(a: Array) -> Array: return a.duplicate())


func load_state(v: Variant) -> void:
	way = v
	for i in way.size(): _wind(i)


func hint() -> Dictionary:
	for i in way.size():
		var want: Array = lv.sol[i].map(func(a: Array) -> Vector2i: return cell(a))
		var back := want.duplicate()
		back.reverse()
		if way[i] == want or way[i] == back:
			continue
		return {from = _v(want[0]), line = want.map(func(c: Vector2i) -> Vector3: return _v(c)), to = _v(want[-1]), run = func() -> void:
			remember()
			for j in way.size():
				if j != i:
					for c: Vector2i in want:
						var at: int = (way[j] as Array).find(c)
						if at >= 0: (way[j] as Array).resize(at)
					_wind(j)
			way[i] = want
			_wind(i)
			_spark = 1.0
			check()}
	return {}


func tick(dt: float) -> void:
	_spark = move_toward(_spark, 0.0, dt * 1.5)
	for i in _lamps.size():
		var v := 0.0
		if _joined(i):
			v = 0.65 + 0.35 * maxf(_spark, 0.5 + 0.5 * sin(t * 5.0 + i) if done else 0.0)
		for g: MeshInstance3D in _lamps[i]:
			Parts.shine(g, v)


func finish() -> void:
	_spark = 1.0
	Snd.play("zap")
