extends Puzzle
## Tip the tray: every marble rolls until something stops it. Each must drop into the cup of
## its colour. lv: {w, h, walls: [[x, y, side 1 right | 2 down]], blocks: [[x, y]],
## marbles: [[x, y, colour]], cups: [[x, y, colour]]}

const DIR := [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]

var at: Array = []            # cell of each marble, or (-1, -1) once it is in its cup
var s := 1.0
var mid := Vector2(0, 0.95)
var _tray: Node3D
var _balls: Array[Node3D] = []
var _way: Array = []          # where each is rolling: [[from, to, falls]]
var _roll := 1.0
var _lean := Vector2.ZERO
var _goal_lean := Vector2.ZERO
var _wall: Dictionary[Vector3i, bool] = {}
var _block: Dictionary[Vector2i, bool] = {}
var _arrows: Array[Node3D] = []
var _from: Dictionary[int, Vector2] = {}
var _still := 0.0


func build() -> void:
	var w := int(lv.w)
	var h := int(lv.h)
	s = minf(4.5 / h, 7.0 / w)
	for q: Array in lv.walls: _wall[Vector3i(int(q[0]), int(q[1]), int(q[2]))] = true
	for q: Array in lv.blocks: _block[Vector2i(int(q[0]), int(q[1]))] = true
	_tray = Node3D.new()
	_tray.position = Vector3(mid.x, mid.y, 0)
	add_child(_tray)
	var cups := {}
	for q: Array in lv.cups: cups[Vector2i(int(q[0]), int(q[1]))] = int(q[2])
	_tray.add_child(Kit.once("tray%s" % JSON.stringify([w, h, lv.walls, lv.blocks, lv.cups]).md5_text(), func(k: Kit) -> void:
		k.mat("wood").box(Vector3(0, 0, -0.5), Vector3(w * s + 0.5, h * s + 0.5, 0.2), 0.06)
		for y in h:
			for x in w:
				var c := Vector2i(x, y)
				var p := _v(c, -0.38)
				if _block.has(c):
					k.mat("darkwood").box(p + Vector3(0, 0, 0.25), Vector3(s * 0.94, s * 0.94, 0.5), 0.07)
					k.mat("gold").bolt(p + Vector3(0, 0, 0.5), 0.1)
				elif not cups.has(c):
					k.mat("plain:#d9b98a" if (x + y) % 2 else "plain:#cfac7a").box(p, Vector3(s, s, 0.04), 0.0)
				else:
					k.mat("plain:#2a201a").box(p + Vector3(0, 0, -0.03), Vector3(s, s, 0.04), 0.0)
					k.mat(Parts.SEVEN[cups[c]]).put(p + Vector3(0, 0, -0.02)).disc(s * 0.47, 0, 0.1, 0.03, 30, s * 0.33)
					Parts.mark(k, cups[c], s * 0.16, 0.0, 0.02)
					k.put(Vector3.ZERO)
		k.mat("copper")
		for q: Vector3i in _wall:
			var p := _v(Vector2i(q.x, q.y), -0.16)
			if q.z == 1: k.box(p + Vector3(s * 0.5, 0, 0), Vector3(0.12, s + 0.1, 0.4), 0.04)
			else: k.box(p - Vector3(0, s * 0.5, 0), Vector3(s + 0.1, 0.12, 0.4), 0.04)
		k.mat("darkwood")
		for x: float in [-1.0, 1.0]: k.box(Vector3(x * (w * s * 0.5 + 0.14), 0, -0.15), Vector3(0.24, h * s + 0.5, 0.6), 0.06)
		for y: float in [-1.0, 1.0]: k.box(Vector3(0, y * (h * s * 0.5 + 0.14), -0.15), Vector3(w * s + 0.5, 0.24, 0.6), 0.06)))
	for q: Array in lv.marbles:
		at.append(Vector2i(int(q[0]), int(q[1])))
		var b := Parts.marble(int(q[2]), s * 0.34)
		b.position = _v(at[-1], -0.05)
		_tray.add_child(b)
		_balls.append(b)
		_way.append([at[-1], at[-1], false])
	for d in 4:
		var a := Kit.once("tiltarrow", func(k: Kit) -> void:
			k.mat("#e8503c").disc(0.5, -0.1, 0.06, 0.05, 30)
			k.mat("cream").prism([Vector2(-0.26, -0.18), Vector2(0.26, -0.18), Vector2(0, 0.3)], 0.05, 0.14, 0.02))
		var v := Vector2(DIR[d].x, -DIR[d].y)
		a.position = Vector3(mid.x + v.x * (w * s * 0.5 + 0.95), mid.y + v.y * 0.0, 0.1) if v.x != 0 else Vector3(mid.x + (w * s * 0.5 + 0.95) * 1.0 + 0.0, mid.y + v.y * 1.45, 0.1)
		if v.x == 0: a.position.x = mid.x + w * s * 0.5 + 0.95
		a.rotation.z = -PI / 2 * d
		add_child(a)
		_arrows.append(a)


func _v(c: Vector2i, z := 0.0) -> Vector3:
	return Vector3((c.x - (int(lv.w) - 1) * 0.5) * s, -(c.y - (int(lv.h) - 1) * 0.5) * s, z)


func _shut(c: Vector2i, d: int) -> bool:
	var n: Vector2i = c + (DIR[d] as Vector2i)
	if n.x < 0 or n.y < 0 or n.x >= int(lv.w) or n.y >= int(lv.h) or _block.has(n):
		return true
	match d:
		0: return _wall.has(Vector3i(n.x, n.y, 2))
		1: return _wall.has(Vector3i(c.x, c.y, 1))
		2: return _wall.has(Vector3i(c.x, c.y, 2))
	return _wall.has(Vector3i(n.x, n.y, 1))


## Where all the marbles come to rest: [new places, whether each fell in, where it was last].
func _tip(st: Array, d: int) -> Array:
	var v: Vector2i = DIR[d]
	var order := range(st.size())
	order.sort_custom(func(a: int, b: int) -> bool: return Vector2(st[a]).dot(v) > Vector2(st[b]).dot(v))
	var out := st.duplicate()
	var last := st.duplicate()
	for i: int in order:
		var c: Vector2i = st[i]
		if c.x < 0:
			continue
		while true:
			if _cup(c) == int(lv.marbles[i][2]):
				last[i] = c
				c = Vector2i(-1, -1)
				break
			if _shut(c, d) or range(st.size()).any(func(j: int) -> bool: return j != i and out[j] == c + v and (out[j].x >= 0)):
				last[i] = c
				break
			c += v
		out[i] = c
	return [out, last]


func _cup(c: Vector2i) -> int:
	for q: Array in lv.cups:
		if int(q[0]) == c.x and int(q[1]) == c.y:
			return int(q[2])
	return -1


func _do(d: int, now := false) -> void:
	if _roll < 1.0 and not now:
		return
	var r := _tip(at, d)
	_goal_lean = Vector2(DIR[d].x, -DIR[d].y) * 0.2
	_still = 0.45
	if r[0] == at:
		Snd.play("clunk", 0.7, 0.5)
		return
	remember()
	for i in at.size():
		_way[i] = [at[i], r[1][i], r[0][i].x < 0 and at[i].x >= 0]
	at = r[0]
	_roll = 1.0 if now else 0.0
	Snd.play("marble")
	if now: check()


func press(f: Finger) -> bool:
	var q := f.on(0.1)
	for d in 4:
		if q.distance_to(Vector2(_arrows[d].position.x, _arrows[d].position.y)) < 0.68 and not done:
			_arrows[d].scale = Vector3.ONE * 0.85
			_do(d)
			return true
	if absf(q.x - mid.x) < int(lv.w) * s * 0.5 + 0.4 and absf(q.y - mid.y) < int(lv.h) * s * 0.5 + 0.4:
		_from[f.id] = q
		return true
	return false


func slide(f: Finger) -> void:
	if not _from.has(f.id):
		return
	var d := f.on(0.1) - _from[f.id]
	if done:
		_goal_lean = d.limit_length(1.0) * 0.2
		_still = 0.2
		return
	if d.length() > 0.7:
		_from.erase(f.id)
		_do((1 if d.x > 0 else 3) if absf(d.x) > absf(d.y) else (0 if d.y > 0 else 2))


func release(f: Finger) -> void:
	_from.erase(f.id)


func solved_now() -> bool:
	return _roll >= 1.0 and at.all(func(c: Vector2i) -> bool: return c.x < 0)


func save_state() -> Variant:
	return at.duplicate()


func load_state(v: Variant) -> void:
	at = v
	_roll = 1.0
	for i in at.size(): _way[i] = [at[i], at[i], at[i].x < 0]


func hint() -> Dictionary:
	if _roll < 1.0:
		return {}
	var way := Search.path(at.duplicate(), func(st: Array) -> Array:
		var out := []
		for d in 4:
			var r: Array = _tip(st, d)[0]
			if r != st: out.append([d, r])
		return out, func(st: Array) -> Variant: return hash(st), func(st: Array) -> bool:
		return st.all(func(c: Vector2i) -> bool: return c.x < 0), Callable(), 3000)
	if way.is_empty():
		return {from = _tray.position, run = undo}
	var d: int = way[0]
	return {from = _arrows[d].position, run = _do.bind(d, true)}


func tick(dt: float) -> void:
	if _roll < 1.0:
		_roll = minf(1.0, _roll + dt * 2.6)
		if _roll >= 1.0:
			var fell := false
			for i in at.size():
				if _way[i][2]: fell = true
			Snd.play("drop" if fell else "clunk", 1.2)
			check()
	_still -= dt
	if _still < 0.0: _goal_lean = Vector2.ZERO
	_lean = _lean.lerp(_goal_lean, 1.0 - exp(-dt * 10.0))
	_tray.rotation = Vector3(-_lean.y, _lean.x, 0)
	for i in _balls.size():
		var a := _v(_way[i][0], -0.02)
		var b := _v(_way[i][1], -0.02)
		var u := _roll * _roll
		var b3 := _balls[i]
		if at[i].x < 0 and not _way[i][2]:
			b3.position.z = -0.32
			b3.scale = Vector3.ONE * 0.8
			continue
		b3.position = a.lerp(b, minf(1.0, u * 1.15))
		if _way[i][2] and _roll > 0.86:
			b3.position.z = lerpf(-0.02, -0.32, (_roll - 0.86) / 0.14)
			b3.scale = Vector3.ONE * lerpf(1.0, 0.8, (_roll - 0.86) / 0.14)
		else:
			b3.scale = Vector3.ONE
		if a != b and _roll < 1.0:
			b3.rotation = Vector3(-(b3.position.y - a.y), b3.position.x - a.x, 0) / (s * 0.34)
	for a in _arrows:
		a.scale = a.scale.lerp(Vector3.ONE, 0.2)
		a.visible = not done


func finish() -> void:
	Snd.play("sparkle")
