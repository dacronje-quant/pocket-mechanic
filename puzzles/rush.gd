extends Puzzle
## A crowded yard: slide the wagons along their own rails until the red engine can leave.
## lv: {cars: [[x, y, length, 0 across | 1 down]], sol: [[car, by]]}. The first is the engine.

const N := 6
const S := 0.86
const MID := Vector2(-0.4, 0.95)

var at: Array[int] = []        # where along its rail each stands
var _cars: Array[Piece] = []
var _plan: Array = []
var _grab: Dictionary[int, Array] = {}
var _out := 0.0


func build() -> void:
	add_child(Kit.once("yard", func(k: Kit) -> void:
		k.mat("plain:#8d7a63").box(Vector3(0, 0, -0.4), Vector3(N * S + 0.1, N * S + 0.1, 0.16), 0.02)
		for i in N:
			for j in N:
				k.mat("plain:#7d6b56" if (i + j) % 2 else "plain:#98856d").box(Vector3((i - 2.5) * S, (j - 2.5) * S, -0.32), Vector3(S - 0.04, S - 0.04, 0.02), 0.0)
		k.mat("darkwood")
		var w := N * S * 0.5 + 0.14
		var y := (2.5 - _row()) * S
		k.box(Vector3(-w, 0, -0.1), Vector3(0.18, w * 2 + 0.18, 0.5), 0.04)
		k.box(Vector3(0, w, -0.1), Vector3(w * 2, 0.18, 0.5), 0.04)
		k.box(Vector3(0, -w, -0.1), Vector3(w * 2, 0.18, 0.5), 0.04)
		var up := w - (y + S * 0.5)
		var dn := (y - S * 0.5) + w
		k.box(Vector3(w, w - up * 0.5, -0.1), Vector3(0.18, up, 0.5), 0.04)
		k.box(Vector3(w, -w + dn * 0.5, -0.1), Vector3(0.18, dn, 0.5), 0.04)
		k.mat("steel")
		for d: float in [-0.18, 0.18]:
			k.box(Vector3(w + 1.2, y + d, -0.3), Vector3(2.5, 0.06, 0.08), 0.01)
		k.mat("wood")
		for i in 6:
			k.box(Vector3(w + 0.2 + i * 0.42, y, -0.35), Vector3(0.14, 0.6, 0.06), 0.01)))
	get_child(-1).position = Vector3(MID.x, MID.y, 0)
	var sig := Parts.Lamp.new("#7dff8a", 0.2)
	sig.position = Vector3(MID.x + N * S * 0.5 + 1.2, MID.y + (2.5 - _row()) * S + 0.75, 0)
	add_child(sig)
	sig.name = "signal"
	for i in lv.cars.size():
		var c: Array = lv.cars[i]
		at.append(int(c[1]) if int(c[3]) else int(c[0]))
		var p := add_piece(_car(i, int(c[2])), i, 0.1)
		p.stuck = true
		p.turn = 0.0 if not int(c[3]) else -PI / 2
		p.rotation.z = p.turn
		p.place(_spot(i, at[i]), true)
		_cars.append(p)
	_plan = lv.sol.duplicate(true)


func _row() -> int:
	return int(lv.cars[0][1])


## From above. The engine is red; wagons carry crates, logs or coal.
static func _car(i: int, n: int) -> MeshInstance3D:
	return Kit.once("yardcar%d_%d" % [i if i < 1 else 1 + i % 6, n], func(k: Kit) -> void:
		var l := n * S - 0.12
		var w := S - 0.14
		k.mat("iron").box(Vector3(0, 0, -0.18), Vector3(l + 0.06, w * 0.7, 0.16), 0.03)
		if i == 0:
			k.mat("#e2402f").box(Vector3(-l * 0.28, 0, 0.12), Vector3(l * 0.4, w, 0.5), 0.07)
			k.put(Vector3(l * 0.2, 0, 0.06), Basis(Vector3.BACK, -PI / 2)).post(w * 0.4, w * 0.4, -l * 0.3, l * 0.3, 0.06)
			k.put(Vector3.ZERO).mat("#2f3a4a").box(Vector3(-l * 0.28, 0, 0.4), Vector3(l * 0.46, w * 1.06, 0.08), 0.03)
			k.mat("gold").put(Vector3(l * 0.32, 0, 0.3)).disc(0.14, 0, 0.25)
			k.put(Vector3(l * 0.05, 0, 0.3)).disc(0.1, 0, 0.14)
			k.put(Vector3.ZERO).mat("glow:#fff1b8").ball(Vector3(l * 0.5, 0, 0.1), 0.12)
			return
		var c: String = ["#3f8fb8", "#58a04a", "#d99a2e", "#9560c4", "#e58a4e", "#4aa79a"][i % 6]
		k.mat(c).box(Vector3(0, 0, 0.0), Vector3(l, w, 0.3), 0.06)
		k.mat("plain:#33261d").box(Vector3(0, 0, 0.14), Vector3(l - 0.18, w - 0.18, 0.06), 0.0)
		var cnt := n * 2 - 1
		match i % 3:
			0:
				k.mat("wood")
				for j in cnt:
					k.box(Vector3((j - (cnt - 1) * 0.5) * (l - 0.2) / cnt, 0, 0.26), Vector3((l - 0.3) / cnt, w * 0.6, 0.26), 0.03)
			1:
				k.mat("#f0c24a")
				for j in cnt * 2:
					k.ball(Vector3((j / 2 - (cnt - 1) * 0.5) * (l - 0.2) / cnt, (j % 2 - 0.5) * 0.3, 0.2), 0.17, Vector3.ONE, 6, 10)
			_:
				k.mat("cream")
				for y: float in [-0.17, 0.17]:
					k.put(Vector3(0, y, 0.24), Basis(Vector3.BACK, PI / 2)).post(0.14, 0.14, -l * 0.42, l * 0.42, 0.03, 12)
		k.put(Vector3.ZERO); k.mat("iron"))


func _spot(i: int, a: float) -> Vector3:
	var c: Array = lv.cars[i]
	var h := (float(c[2]) - 1.0) * 0.5
	var x := (a + h) if not int(c[3]) else float(c[0])
	var y := (a + h) if int(c[3]) else float(c[1])
	return Vector3(MID.x + (x - 2.5) * S, MID.y + (2.5 - y) * S, 0.05)


static func _full(cars: Array, a: Array) -> Dictionary:
	var g := {}
	for i in cars.size():
		for k in int(cars[i][2]):
			g[Vector2i(a[i] + k, int(cars[i][1])) if not int(cars[i][3]) else Vector2i(int(cars[i][0]), a[i] + k)] = i
	return g


static func _room(cars: Array, a: Array, g: Dictionary, i: int, d: int) -> int:
	var n := 0
	var c: Array = cars[i]
	while true:
		var e: int = a[i] + n * d + (int(c[2]) if d > 0 else -1)
		if e < 0 or e >= N:
			break
		var q := Vector2i(e, int(c[1])) if not int(c[3]) else Vector2i(int(c[0]), e)
		if g.has(q):
			break
		n += 1
	return n


func press(f: Finger) -> bool:
	var q := f.on(0.2)
	if done:
		_out = 0.0
		Snd.play("chug")
		return true
	for i in _cars.size():
		var p := _cars[i].position
		var c: Array = lv.cars[i]
		var half := Vector2(float(c[2]) * S * 0.5, S * 0.5)
		if int(c[3]):
			half = Vector2(half.y, half.x)
		if absf(q.x - p.x) < half.x and absf(q.y - p.y) < half.y:
			var g := _full(lv.cars, at)
			_grab[f.id] = [i, q, at[i], _room(lv.cars, at, g, i, -1), _room(lv.cars, at, g, i, 1)]
			_cars[i].size = 1.05
			Snd.play("click")
			return true
	return false


func slide(f: Finger) -> void:
	if not _grab.has(f.id):
		return
	var g := _grab[f.id]
	var i: int = g[0]
	var q := f.on(0.2) - (g[1] as Vector2)
	var by := (q.x if not int(lv.cars[i][3]) else -q.y) / S
	by = clampf(by, -float(g[3]), float(g[4]))
	_cars[i].goal = _spot(i, g[2] + by)
	_cars[i].set_meta("by", roundi(by))


func release(f: Finger) -> void:
	if not _grab.has(f.id):
		return
	var g := _grab[f.id]
	_grab.erase(f.id)
	var i: int = g[0]
	_cars[i].size = 1.0
	var by := int(_cars[i].get_meta("by", 0))
	_cars[i].remove_meta("by")
	if by != 0:
		remember()
		_shift(i, by)
	_cars[i].place(_spot(i, at[i]))
	check()


func _shift(i: int, by: int) -> void:
	if not _plan.is_empty() and int(_plan[0][0]) == i and int(_plan[0][1]) == by:
		_plan.pop_front()
	else:
		_plan.clear()
	at[i] += by
	_cars[i].place(_spot(i, at[i]))
	Snd.play("clunk", 0.9)


func solved_now() -> bool:
	return at[0] + int(lv.cars[0][2]) == N


func save_state() -> Variant:
	return [at.duplicate(), _plan.duplicate(true)]


func load_state(v: Variant) -> void:
	at = v[0]
	_plan = v[1]
	for i in at.size():
		_cars[i].place(_spot(i, at[i]))


func hint() -> Dictionary:
	if _plan.is_empty():
		var cars: Array = lv.cars
		_plan = Search.path(Array(at), func(a: Array) -> Array:
			var out := []
			var g := _full(cars, a)
			for i in a.size():
				for d: int in [-1, 1]:
					for n in range(1, _room(cars, a, g, i, d) + 1):
						var b := a.duplicate()
						b[i] += d * n
						out.append([[i, d * n], b])
			return out, func(a: Array) -> Variant: return hash(a), func(a: Array) -> bool:
			return a[0] + int(cars[0][2]) == N, Callable(), 5000)
	if _plan.is_empty():
		return {from = _cars[0].position, run = undo}
	var m: Array = _plan[0]
	var i := int(m[0])
	return {from = _spot(i, at[i]), to = _spot(i, at[i] + int(m[1])), run = func() -> void:
		remember()
		_shift(i, int(m[1]))
		check()}


func tick(dt: float) -> void:
	(get_node("signal") as Parts.Lamp).on = done
	if done:
		_out += dt
		var x := smoothstep(0.2, 2.2, _out) * 4.4
		_cars[0].goal = _spot(0, at[0]) + Vector3(x, 0, 0)
		_cars[0].size = 1.0 - smoothstep(1.6, 2.2, _out) * 0.999
		_cars[0].visible = _out < 2.3


func finish() -> void:
	Snd.play("chug")
