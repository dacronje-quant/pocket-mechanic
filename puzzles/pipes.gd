extends Puzzle
## Turn the pipes until the water reaches every cup, each its own colour.
## lv: {w, h, mask: [openings of each cell, 1 up 2 right 4 down 8 left], start: [quarter turns],
## fixed: [cells], src: [[cell, side, colour]], cups: [[cell, side, colour]]}
## A source or cup sits outside the board next to its cell.

const DIR := [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]
const WATER := ["#38b6ff", "#ff9d3c", "#7ddc5a"]

var turns: Array[int] = []
var wet: Dictionary[int, int] = {}      # cell -> colours, as bits
var s := 1.0
var mid := Vector2(0, 0.95)
var _tile: Array[Node3D] = []
var _flow: Array[Node3D] = []
var _amount: Array[float] = []
var _cups: Array = []
var _ok: Array[bool] = []


static func spun(m: int, n: int) -> int:
	n = posmod(n, 4)
	return ((m << n) | (m >> (4 - n))) & 15


func build() -> void:
	var w := int(lv.w)
	var h := int(lv.h)
	s = minf(4.5 / h, 8.4 / w)
	turns.assign(lv.start.map(func(v: float) -> int: return int(v)))
	add_child(Kit.once("pipewall%d_%d" % [w, h], func(k: Kit) -> void:
		for i in w * h:
			k.mat("plain:#5b7a68" if (i % w + i / w) % 2 else "plain:#4f6d5c").box(_v(i, -0.42), Vector3(s - 0.04, s - 0.04, 0.1), 0.03), false))
	for i in w * h:
		var m := int(lv.mask[i])
		_amount.append(0.0)
		if m == 0:
			_tile.append(null)
			_flow.append(null)
			continue
		var fixed: bool = float(i) in lv.get("fixed", [])
		var n := Node3D.new()
		# drawn as if opening one way, then turned
		var base := m
		var rot := 0
		for r in 4:
			if spun(m, -r) in [1, 3, 5, 7, 15]:
				base = spun(m, -r)
				rot = r
				break
		n.add_child(Kit.once("pipe%d%s" % [base, fixed], _pipe.bind(base, 0.2, "iron" if fixed else "copper", true)))
		var fl := Kit.once("flow%d" % base, _pipe.bind(base, 0.115, "glow:#ffffff", false), false)
		fl.material_override = _shine(0)
		fl.position.z = 0.16
		n.add_child(fl)
		n.set_meta("rot", rot)
		n.position = _v(i, -0.1)
		n.scale = Vector3(s, s, s)
		n.rotation.z = -PI / 2 * (rot + turns[i])
		add_child(n)
		_tile.append(n)
		_flow.append(fl)
	for q: Array in lv.src:
		var n := Kit.once("source%d" % int(q[2]), func(k: Kit) -> void:
			k.mat("brass").disc(0.44, -0.2, 0.1, 0.06, 30)
			k.mat("glow:" + WATER[int(q[2])]).disc(0.3, 0.06, 0.16, 0.05, 26)
			k.mat("brass")
			for a in 8: k.bolt(Vector3(cos(TAU * a / 8) * 0.37, sin(TAU * a / 8) * 0.37, 0.1), 0.04))
		n.position = _out(int(q[0]), int(q[1]))
		n.scale = Vector3.ONE * s
		add_child(n)
	for q: Array in lv.cups:
		var c := int(q[2])
		var n: Node3D = _lift(c) if lv.get("skin", "") == "lift" else _cup(c)
		n.position = _out(int(q[0]), int(q[1])) + Vector3(0, 0, 0.1)
		n.scale = Vector3.ONE * s * 0.95
		add_child(n)
		var tea: Node3D
		if lv.get("skin", "") == "lift":
			tea = _plate(c)
			tea.position.y = LIFT_LOW
		else:
			tea = Kit.once("tealevel%d" % c, func(k: Kit) -> void: k.mat("glow:" + WATER[c]).post(0.3, 0.33, 0.1, 0.18, 0.02, 24))
			tea.visible = false
		n.add_child(tea)
		var steam := Parts.glow(Color(WATER[c]), 1.6)
		steam.position = Vector3(0, 0.3, 0.2)
		n.add_child(steam)
		Parts.shine(steam, 0.0)
		_cups.append([n, tea, steam])
		_ok.append(false)
	_run()


static func _cup(c: int) -> Node3D:
	return Kit.once("teacup%d" % c, func(k: Kit) -> void:
		k.mat("cream").lathe([Vector2(0, -0.34), Vector2(0.2, -0.34), Vector2(0.34, -0.1), Vector2(0.38, 0.22), Vector2(0.33, 0.22), Vector2(0.28, -0.05), Vector2(0, -0.2)], 26, true)
		k.torus(Vector3(0.42, 0.0, 0), 0.13, 0.045)
		k.mat(WATER[c]).torus(Vector3(0, 0.12, 0), 0.375, 0.045, Vector3.UP, 26)
		k.put(Vector3(0, -0.04, 0.33))
		Parts.mark(k, [1, 5, 3][c], 0.1, 0.0, 0.05)
		k.put(Vector3.ZERO))


const LIFT_LOW := 0.0

## A steam lift: once steam comes, its plate goes up and carries a bell.
static func _lift(c: int) -> Node3D:
	return Kit.once("steamlift%d" % c, func(k: Kit) -> void:
		k.mat("iron").post(0.36, 0.38, -0.44, -0.34, 0.03, 24)
		k.mat("copper").post(0.27, 0.27, -0.36, -0.02, 0.03, 24)
		k.mat(WATER[c]).torus(Vector3(0, -0.08, 0), 0.275, 0.045, Vector3.UP, 26)
		k.put(Vector3(0, -0.22, 0.26))
		k.mat("cream")
		Parts.mark(k, [1, 5, 3][c], 0.1, 0.0, 0.05)
		k.put(Vector3.ZERO))


static func _plate(c: int) -> Node3D:
	return Kit.once("liftplate%d" % c, func(k: Kit) -> void:
		k.mat("steel").post(0.09, 0.09, -0.32, 0.02, 0.0, 14)
		k.mat("brass").post(0.34, 0.34, 0.0, 0.07, 0.02, 24)
		k.mat("gold").lathe([Vector2(0.24, 0.09), Vector2(0.17, 0.2), Vector2(0.12, 0.34), Vector2(0.0, 0.38)], 20, true)
		k.ball(Vector3(0, 0.4, 0), 0.05))


static var _shines: Dictionary[int, StandardMaterial3D] = {}

static func _shine(c: int) -> StandardMaterial3D:
	if not _shines.has(c):
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = Color("#2a211c") if c == 0 else Color("#b06a5a") if c > 4 or c == 3 else Color(WATER[{1: 0, 2: 1, 4: 2}[c]])
		_shines[c] = m
	return _shines[c]


static func _pipe(k: Kit, m: int, r: float, paint: String, shell: bool) -> void:
	k.mat(paint)
	var d := [Vector3.UP, Vector3.RIGHT, Vector3.DOWN, Vector3.LEFT]
	var open := []
	for i in 4:
		if m & (1 << i): open.append(d[i])
	if open.size() == 2 and (open[0] + open[1]).length() > 0.1:
		var p := PackedVector3Array()
		var c: Vector3 = (open[0] + open[1]) * 0.5
		p.append(open[0] * 0.5)
		for j in 9:
			var v := j / 8.0
			p.append((open[0] as Vector3).lerp(Vector3.ZERO, v).lerp(Vector3.ZERO.lerp(open[1], v), v) * 0.42)
		p.append(open[1] * 0.5)
		k.tube(p, r, 10)
	else:
		for o: Vector3 in open:
			k.tube([Vector3.ZERO, o * 0.5], r, 10)
		if open.size() != 2:
			k.ball(Vector3.ZERO, r * (1.45 if shell else 1.2), Vector3.ONE, 8, 14)
	if shell:
		k.mat("brass" if paint == "copper" else "iron")
		for o: Vector3 in open:
			k.tube([o * 0.4, o * 0.5], r * 1.3, 12)
		if paint == "iron" and open.size() > 0:
			k.mat("brass")
			for a in 4: k.bolt(Vector3(0.3 * (1 if a < 2 else -1), 0.3 * (1 if a % 2 else -1), -0.2), 0.05)


func _v(i: int, z := 0.0) -> Vector3:
	var w := int(lv.w)
	return Vector3(mid.x + (i % w - (w - 1) * 0.5) * s, mid.y - (i / w - (int(lv.h) - 1) * 0.5) * s, z)


func _out(i: int, side: int) -> Vector3:
	return _v(i, 0.0) + Vector3(DIR[side].x, -DIR[side].y, 0) * s * 0.96


func _mask(i: int) -> int:
	return spun(int(lv.mask[i]), turns[i])


## Lets every colour run as far as the pipes allow.
func _run() -> void:
	wet.clear()
	var w := int(lv.w)
	var h := int(lv.h)
	for q: Array in lv.src:
		var bit := 1 << int(q[2])
		if not _mask(int(q[0])) & (1 << int(q[1])):
			continue
		var todo := [int(q[0])]
		while not todo.is_empty():
			var i: int = todo.pop_back()
			if wet.get(i, 0) & bit:
				continue
			wet[i] = wet.get(i, 0) | bit
			for d in 4:
				if _mask(i) & (1 << d):
					var c := Vector2i(i % w, i / w) + (DIR[d] as Vector2i)
					if c.x >= 0 and c.y >= 0 and c.x < w and c.y < h and _mask(c.y * w + c.x) & (1 << (d + 2) % 4):
						todo.append(c.y * w + c.x)
	for j in lv.cups.size():
		var q: Array = lv.cups[j]
		var got: int = wet.get(int(q[0]), 0) if _mask(int(q[0])) & (1 << int(q[1])) else 0
		var ok: bool = got == 1 << int(q[2])
		if ok and not _ok[j] and t > 0.0:
			Snd.note(8 + j * 2, "bell")
		_ok[j] = ok


func press(f: Finger) -> bool:
	var q := f.on(0.0)
	var w := int(lv.w)
	var x := floori((q.x - mid.x) / s + w * 0.5)
	var y := floori((mid.y - q.y) / s + int(lv.h) * 0.5)
	if x < 0 or y < 0 or x >= w or y >= int(lv.h) or done:
		if done: Snd.play("hiss", 1.2, 0.5)
		return false
	var i := y * w + x
	if int(lv.mask[i]) == 0:
		return false
	if float(i) in lv.get("fixed", []):
		Snd.play("click", 0.6)
		_tile[i].scale = Vector3.ONE * s * 0.93
		return true
	remember()
	_turn(i, 1)
	check()
	return true


func _turn(i: int, n: int) -> void:
	turns[i] += n
	Snd.play("ratchet", 1.1)
	_run()


func solved_now() -> bool:
	return _ok.all(func(b: bool) -> bool: return b)


func save_state() -> Variant:
	return turns.duplicate()


func load_state(v: Variant) -> void:
	turns.assign(v)
	_run()


func hint() -> Dictionary:
	# from the source outwards: the first pipe that does not lie as it should
	var w := int(lv.w)
	var seen := {}
	var todo := []
	for q: Array in lv.src: todo.append(int(q[0]))
	while not todo.is_empty():
		var i: int = todo.pop_front()
		if seen.has(i): continue
		seen[i] = true
		var want := int(lv.mask[i])
		if _mask(i) != want:
			var n := 0
			while spun(_mask(i), n) != want: n += 1
			return {from = _v(i, 0.2), run = func() -> void:
				remember()
				_turn(i, n)
				check()}
		for d in 4:
			if want & (1 << d):
				var c := Vector2i(i % w, i / w) + (DIR[d] as Vector2i)
				if c.x >= 0 and c.y >= 0 and c.x < w and c.y < int(lv.h): todo.append(c.y * w + c.x)
	return {}


func tick(dt: float) -> void:
	for i in _tile.size():
		if _tile[i] == null:
			continue
		var n := _tile[i]
		n.rotation.z = lerpf(n.rotation.z, -PI / 2 * (int(n.get_meta("rot")) + turns[i]), 1.0 - exp(-dt * 16.0))
		n.scale = n.scale.lerp(Vector3.ONE * s, 0.2)
		(_flow[i] as MeshInstance3D).material_override = _shine(wet.get(i, 0))
	for j in _cups.size():
		if lv.get("skin", "") == "lift":
			var up: Node3D = _cups[j][1]
			up.position.y = ease_to(up.position.y, 0.27 if _ok[j] else LIFT_LOW, dt, 6.0)
		else: (_cups[j][1] as Node3D).visible = _ok[j]
		Parts.shine(_cups[j][2], (0.5 + 0.2 * sin(t * 4.0 + j)) if _ok[j] else 0.0)
		(_cups[j][0] as Node3D).position.y = _out(int(lv.cups[j][0]), int(lv.cups[j][1])).y + (absf(sin(t * 5.0 + j)) * 0.1 if done else 0.0)


func finish() -> void:
	Snd.play("splash")
	Snd.play("hiss", 1.0, 0.5)
