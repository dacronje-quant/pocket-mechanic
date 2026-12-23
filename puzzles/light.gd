extends Puzzle
## Turn the mirrors until light of the right colour reaches every star.
## lv.skin "faces": the stars are the faces of the tower clock. lv: {w, h, src: [[x, y, dir, colour]], parts: [[x, y, kind, turn, fixed]], stars: [[x, y, colour]],
## sol: [turn]}  dir 0 up 1 right 2 down 3 left; colours are bits: 1 red 2 green 4 blue, 7 white.
## kinds: "m" mirror (turn 0 "/", 1 "\"), "h" half mirror, "p" prism: white light leaves it red to
## the left, green straight on, blue to the right; "r" "g" "b" coloured glass, "w" a wall.

const DIR := [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]
const COL := {1: "#ff4a3d", 2: "#4fe06a", 3: "#ffe04a", 4: "#4a8cff", 5: "#f06cff", 6: "#4be8f0", 7: "#fff4d6"}

var turns: Array[int] = []
var s := 1.0
var mid := Vector2(0, 0.95)
var _at: Dictionary[Vector2i, int] = {}
var _nodes: Array[Node3D] = []
var _beams: Array[MeshInstance3D] = []
var _used := 0
var _stars: Array = []
var _got: Array[int] = []


func build() -> void:
	var w := int(lv.w)
	var h := int(lv.h)
	s = minf(4.8 / h, 9.6 / w)
	add_child(Kit.once("lightfloor%d_%d" % [w, h], func(k: Kit) -> void:
		for i in w * h:
			k.mat("plain:#2b356b" if (i % w + i / w) % 2 else "plain:#323d78").box(_v(Vector2i(i % w, i / w), -0.44), Vector3(s - 0.04, s - 0.04, 0.08), 0.02), false))
	for q: Array in lv.src:
		var c := int(q[3])
		var n := Kit.once("lamphouse%d" % c, func(k: Kit) -> void:
			k.mat("brass").put(Vector3(0, -0.12, 0), Basis.IDENTITY).post(0.32, 0.32, -0.22, 0.2, 0.05, 22)
			k.post(0.24, 0.32, 0.18, 0.4, 0.03, 22)
			k.put(Vector3.ZERO).mat("glow:" + COL[c]).post(0.24, 0.24, 0.24, 0.31, 0.01, 20))
		n.position = _v(Vector2i(int(q[0]), int(q[1])))
		n.scale = Vector3.ONE * s
		n.rotation.z = -PI / 2 * int(q[2])
		add_child(n)
	for i in lv.parts.size():
		var q: Array = lv.parts[i]
		var c := Vector2i(int(q[0]), int(q[1]))
		_at[c] = i
		turns.append(int(q[3]))
		var n := Kit.once("optic%s%s" % [q[2], bool(q[4])], _part.bind(str(q[2]), bool(q[4])))
		n.position = _v(c)
		n.scale = Vector3.ONE * s
		n.rotation.z = _angle(i)
		add_child(n)
		_nodes.append(n)
	for q: Array in lv.stars:
		var c := int(q[2])
		var n := Node3D.new()
		n.position = _v(Vector2i(int(q[0]), int(q[1])))
		n.scale = Vector3.ONE * s
		n.add_child(Kit.once("starcup%d" % c, func(k: Kit) -> void:
			k.mat("iron").disc(0.42, -0.3, -0.2, 0.03, 30)
			k.mat(COL[c]).disc(0.42, -0.22, -0.14, 0.02, 30, 0.35)))
		var face: bool = lv.get("skin", "") == "faces"
		var a := _face(c, false) if face else Kit.once("staroff%d" % c, func(k: Kit) -> void:
			k.mat("#" + Color(COL[c]).darkened(0.55).to_html(false))
			Parts.mark(k, 1, 0.3, -0.15, 0.16))
		var b := _face(c, true) if face else Kit.once("staron%d" % c, func(k: Kit) -> void:
			k.mat("glow:" + COL[c])
			Parts.mark(k, 1, 0.33, -0.15, 0.2))
		n.add_child(a)
		n.add_child(b)
		var g := Parts.glow(Color(COL[c]), 2.0)
		g.position.z = 0.2
		n.add_child(g)
		add_child(n)
		_stars.append([n, a, b, g])
		_got.append(0)
	_trace()


## A face of the tower clock, dark or lit from inside.
static func _face(c: int, lit: bool) -> MeshInstance3D:
	return Kit.once("towerface%d%s" % [c, lit], func(k: Kit) -> void:
		k.mat("glow:" + (COL[c] if c != 7 else "#ffe9a8") if lit else "#" + Color(COL[c]).darkened(0.6).to_html(false)).disc(0.35, -0.16, -0.06, 0.02, 30)
		k.mat("#2a2440")
		for i in 12: k.put(Vector3(cos(TAU * i / 12) * 0.28, sin(TAU * i / 12) * 0.28, -0.06)).disc(0.035 if i % 3 == 0 else 0.018, 0.0, 0.02, 0.0, 8)
		k.put(Vector3.ZERO)
		k.box(Vector3(0, 0.1, -0.03), Vector3(0.05, 0.24, 0.03), 0.01)
		k.box(Vector3(0.07, 0, -0.03), Vector3(0.18, 0.05, 0.03), 0.01))


static func _part(k: Kit, kind: String, fixed: bool) -> void:
	if kind == "w":
		k.mat("#5a5470").box(Vector3(0, 0, -0.1), Vector3(0.86, 0.86, 0.5), 0.08)
		return
	if kind in ["r", "g", "b"]:
		var c: String = COL[{"r": 1, "g": 2, "b": 4}[kind]]
		k.mat("brass").disc(0.42, -0.1, 0.1, 0.03, 30, 0.33)
		k.mat("glass:" + c + "b0").disc(0.34, -0.04, 0.04, 0.0, 28)
		return
	if kind == "p":
		k.mat("iron").disc(0.42, -0.3, -0.2, 0.03, 30)
		k.mat("glass:#e8f6ffb0").prism([Vector2(-0.36, -0.24), Vector2(0.36, -0.24), Vector2(0, 0.38)], -0.2, 0.25, 0.03)
		k.mat("cream")
		for i in 3:
			var a := PI / 2 + TAU * i / 3
			k.tube([Vector3(cos(a) * 0.4, sin(a) * 0.4 - 0.03, 0.25), Vector3(cos(a + TAU / 3) * 0.4, sin(a + TAU / 3) * 0.4 - 0.03, 0.25)], 0.025, 6)
		return
	# drawn lying along x; turned by the puzzle
	k.mat("iron" if fixed else ("gold" if kind == "m" else "#4fb3c9")).disc(0.4, -0.3, -0.18, 0.04, 30)
	if not fixed:
		k.mat("cream")
		for a: float in [PI / 2, -PI / 2]:
			k.put(Vector3(cos(a) * 0.28, sin(a) * 0.28, -0.17)).disc(0.05, 0, 0.03, 0.0, 10)
		k.put(Vector3.ZERO)
	k.mat("darkwood").box(Vector3(0, 0, -0.05), Vector3(0.88, 0.16, 0.26), 0.03)
	k.mat("glow:#cfeaff" if kind == "m" else "glass:#a9e0ffb0").box(Vector3(0, 0, 0.05), Vector3(0.82, 0.09, 0.3), 0.02)


func _v(c: Vector2i, z := 0.0) -> Vector3:
	return Vector3(mid.x + (c.x - (int(lv.w) - 1) * 0.5) * s, mid.y - (c.y - (int(lv.h) - 1) * 0.5) * s, z)


func _turns(i: int) -> bool:
	return lv.parts[i][2] in ["m", "h"]


func _angle(i: int) -> float:
	return (PI / 4 - PI / 2 * turns[i]) if _turns(i) else 0.0


## "/" sends right to up; "\" sends right to down.
static func _bounce(d: int, turn: int) -> int:
	return [1, 0, 3, 2][d] if posmod(turn, 2) == 0 else [3, 2, 1, 0][d]


func _trace() -> void:
	_used = 0
	for i in _got.size(): _got[i] = 0
	var todo := []
	var seen := {}
	for q: Array in lv.src:
		todo.append([Vector2i(int(q[0]), int(q[1])), int(q[2]), int(q[3])])
	while not todo.is_empty():
		var b: Array = todo.pop_back()
		var from: Vector2i = b[0]
		var d: int = b[1]
		var c: int = b[2]
		var key := [from, d, c]
		if seen.has(key): continue
		seen[key] = true
		var p := from
		while true:
			p += DIR[d]
			if p.x < 0 or p.y < 0 or p.x >= int(lv.w) or p.y >= int(lv.h):
				_beam(_v(from), _v(p) - Vector3(DIR[d].x, -DIR[d].y, 0) * s * 0.45, c)
				break
			var star := -1
			for j in lv.stars.size():
				if int(lv.stars[j][0]) == p.x and int(lv.stars[j][1]) == p.y: star = j
			if star >= 0:
				_got[star] |= c
				_beam(_v(from), _v(p), c)
				break
			if lv.src.any(func(q: Array) -> bool: return int(q[0]) == p.x and int(q[1]) == p.y):
				_beam(_v(from), _v(p), c)
				break
			if _at.has(p):
				var i := _at[p]
				_beam(_v(from), _v(p), c)
				match str(lv.parts[i][2]):
					"m": todo.append([p, _bounce(d, turns[i]), c])
					"h":
						todo.append([p, _bounce(d, turns[i]), c])
						todo.append([p, d, c])
					"p":
						if c & 1: todo.append([p, posmod(d - 1, 4), 1])
						if c & 2: todo.append([p, d, 2])
						if c & 4: todo.append([p, posmod(d + 1, 4), 4])
					"r": if c & 1: todo.append([p, d, 1])
					"g": if c & 2: todo.append([p, d, 2])
					"b": if c & 4: todo.append([p, d, 4])
				break
	for i in range(_used, _beams.size()): _beams[i].visible = false
	for j in _stars.size():
		var ok := _got[j] == int(lv.stars[j][2])
		if ok and not (_stars[j][2] as Node3D).visible and t > 0.0: Snd.note(9 + j * 2, "bell")
		(_stars[j][1] as Node3D).visible = not ok
		(_stars[j][2] as Node3D).visible = ok
		(_stars[j][3] as Node3D).visible = ok


static var _mats: Dictionary[int, StandardMaterial3D] = {}

func _beam(a: Vector3, b: Vector3, c: int) -> void:
	if _used == _beams.size():
		var m := Kit.once("beamrod", func(k: Kit) -> void: k.mat("light:#ffffff").tube([Vector3.ZERO, Vector3.UP], 1.0, 8, false, false), false)
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(m)
		_beams.append(m)
	if not _mats.has(c):
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = Color(COL[c])
		_mats[c] = m
	var n := _beams[_used]
	_used += 1
	n.visible = true
	n.material_override = _mats[c]
	Parts.span(n, a + Vector3(0, 0, 0.12), b + Vector3(0, 0, 0.12))
	n.basis.x *= 0.055
	n.basis.z *= 0.055


func press(f: Finger) -> bool:
	var q := f.on(0.0)
	var c := Vector2i(floori((q.x - mid.x) / s + int(lv.w) * 0.5), floori((mid.y - q.y) / s + int(lv.h) * 0.5))
	if not _at.has(c):
		return false
	var i := _at[c]
	if not _turns(i) or lv.parts[i][4]:
		_nodes[i].scale = Vector3.ONE * s * 0.92
		Snd.play("click", 0.6)
		return true
	if not done: remember()
	turns[i] += 1
	Snd.play("ratchet", 1.3)
	_trace()
	check()
	return true


func solved_now() -> bool:
	for j in _got.size():
		if _got[j] != int(lv.stars[j][2]): return false
	return true


func save_state() -> Variant:
	return turns.duplicate()


func load_state(v: Variant) -> void:
	turns.assign(v)
	_trace()


func hint() -> Dictionary:
	for i in turns.size():
		if _turns(i) and posmod(turns[i], 2) != int(lv.sol[i]):
			return {from = _nodes[i].position + Vector3(0, 0, 0.2), run = func() -> void:
				remember()
				turns[i] += 1
				_trace()
				check()}
	return {}


func tick(dt: float) -> void:
	for i in _nodes.size():
		_nodes[i].rotation.z = lerpf(_nodes[i].rotation.z, _angle(i), 1.0 - exp(-dt * 18.0))
		_nodes[i].scale = _nodes[i].scale.lerp(Vector3.ONE * s, 0.2)
	for j in _stars.size():
		if (_stars[j][2] as Node3D).visible:
			(_stars[j][2] as Node3D).rotation.z = sin(t * 2.0 + j) * 0.15 + (t * 1.5 if done and not lv.has("skin") else 0.0)
			Parts.shine(_stars[j][3], 0.6 + 0.2 * sin(t * 4.0 + j))


func finish() -> void:
	Snd.play("sparkle")
