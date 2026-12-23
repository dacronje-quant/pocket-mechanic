extends Puzzle
## Turn the dials until your wave lies on top of the pale one, and the voice comes through.
## lv: {dials: ["high" | "wide" | "shift" | "high2" | "wide2"], start: [n], goal: [n], steps: n}

const W := 9.6
const MID := Vector2(0, 2.0)
const PTS := 96
const FACE := {"high": 0, "wide": 1, "shift": 2, "high2": 3, "wide2": 4}

var at: Array[int] = []
var _show: Array[float] = []
var _dials: Array[Node3D] = []
var _rings: Array[MeshInstance3D] = []
var _want: MultiMeshInstance3D
var _mine: MultiMeshInstance3D
var _grab: Dictionary[int, Array] = {}
var _near := 0.0


func build() -> void:
	at.assign(lv.start.map(func(v: float) -> int: return int(v)))
	add_child(Kit.once("scope", func(k: Kit) -> void:
		k.mat("plain:#12322c").box(Vector3(MID.x, MID.y, -0.4), Vector3(W + 0.5, 2.9, 0.1), 0.03)
		k.mat("plain:#1d4a41")
		for i in 13:
			k.box(Vector3((i - 6) * W / 12.0, MID.y, -0.34), Vector3(0.02, 2.8, 0.01), 0.0)
		for i in 5:
			k.box(Vector3(0, MID.y + (i - 2) * 0.65, -0.34), Vector3(W + 0.3, 0.02, 0.01), 0.0)
		k.mat("copper")
		k.tube([Vector3(-W * 0.5 - 0.3, MID.y - 1.5, -0.3), Vector3(W * 0.5 + 0.3, MID.y - 1.5, -0.3), Vector3(W * 0.5 + 0.3, MID.y + 1.5, -0.3), Vector3(-W * 0.5 - 0.3, MID.y + 1.5, -0.3)], 0.12, 8, true)))
	_want = _line("glow:#c9a94e", 0.13)
	_mine = _line("glow:#7dffb0", 0.075)
	var n := at.size()
	for i in n:
		_show.append(at[i])
		var x := (i - (n - 1) * 0.5) * minf(2.7, 10.4 / n)
		var kind := int(FACE[lv.dials[i]])
		add_child(Kit.once("dialplate%d_%d" % [kind, int(lv.steps)], func(k: Kit) -> void:
			k.mat("darkwood").disc(1.0, -0.4, -0.2, 0.05, 40)
			k.mat("cream")
			for j in int(lv.steps):
				var d := Vector2.from_angle(_turn(j) + PI / 2) * 0.86
				k.put(Vector3(d.x, d.y, -0.2)).disc(0.045 if j else 0.07, 0, 0.03, 0.0, 10)
			k.put(Vector3.ZERO)))
		get_child(-1).position = Vector3(x, -0.72, 0)
		var ring := Parts.ring(2.7)
		ring.position = Vector3(x, -0.72, -0.1)
		add_child(ring)
		_rings.append(ring)
		var d := Kit.once("dial%d" % kind, func(k: Kit) -> void:
			var p := PackedVector2Array()
			for j in 48:
				p.append(Vector2.from_angle(TAU * j / 48) * (0.72 + (0.035 if j % 4 < 2 else 0.0)))
			k.mat(Parts.SEVEN[[0, 1, 2, 5, 3][kind]]).prism(p, -0.2, 0.18, 0.06)
			k.mat("cream").prism([Vector2(-0.09, 0.38), Vector2(0.09, 0.38), Vector2(0, 0.68)], 0.16, 0.22, 0.01)
			_sign(k, kind))
		d.position = Vector3(x, -0.72, 0.1)
		add_child(d)
		_dials.append(d)


## A little picture of what the dial does.
static func _sign(k: Kit, kind: int) -> void:
	k.mat("cream")
	var up := kind % 3 == 0
	if kind == 2:
		k.tube([Vector3(-0.26, 0, 0.2), Vector3(0.26, 0, 0.2)], 0.035, 6)
	elif up:
		k.tube([Vector3(0, -0.24, 0.2), Vector3(0, 0.2, 0.2)], 0.035, 6)
	for s: float in [-1.0, 1.0]:
		var c := Vector2(0, 0.2 * s) if up else Vector2(0.28 * s, 0)
		var a := (PI / 2 * s) if up else (0.0 if s > 0 else PI)
		if kind == 1 or kind == 4:
			a += PI if false else 0.0
		k.put(Vector3(c.x, c.y, 0.18), Basis(Vector3.BACK, a)).prism([Vector2(0, -0.13), Vector2(0.17, 0), Vector2(0, 0.13)], 0.0, 0.05, 0.01)
	k.put(Vector3.ZERO)
	if kind == 1 or kind == 4:
		var p := PackedVector3Array()
		for i in 17:
			p.append(Vector3(-0.2 + 0.4 * i / 16.0, sin(i * 0.785) * 0.09, 0.2))
		k.tube(p, 0.03, 6)


func _line(paint: String, r: float) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = Kit.once("wavebit" + paint, func(k: Kit) -> void: k.mat(paint).tube([Vector3(0, -0.5, 0), Vector3(0, 0.5, 0)], r, 6), false).mesh
	mm.instance_count = PTS
	var m := MultiMeshInstance3D.new()
	m.multimesh = mm
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	return m


func _turn(j: float) -> float:
	return -TAU * j / float(lv.steps) * 0.86


func _wave(v: Array, x: float) -> float:
	var p := {"high": 4.0, "wide": 3.0, "shift": 0.0, "high2": 0.0, "wide2": 5.0}
	for i in v.size():
		p[lv.dials[i]] = float(v[i])
	var y := sin(x * TAU * (0.75 + float(p.wide) * 0.5) + float(p.shift) * TAU / float(lv.steps) + t * 0.0) * (0.12 + float(p.high) * 0.13)
	y += sin(x * TAU * (3.0 + float(p.wide2))) * float(p.high2) * 0.07
	return y


func _draw(m: MultiMeshInstance3D, v: Array, z: float) -> void:
	var a := Vector3.ZERO
	for i in PTS + 1:
		var u := float(i) / PTS - 0.5
		var b := Vector3(MID.x + u * W, MID.y + clampf(_wave(v, u), -1.35, 1.35), z)
		if i > 0:
			var d := b - a
			m.multimesh.set_instance_transform(i - 1, Transform3D(Basis(Vector3.BACK, d.angle_to(Vector3.UP) * -1.0).scaled_local(Vector3(1, d.length() * 1.15, 1)), (a + b) * 0.5))
		a = b


func press(f: Finger) -> bool:
	var q := f.on(0.1)
	for i in _dials.size():
		var c := Vector2(_dials[i].position.x, _dials[i].position.y)
		if q.distance_to(c) < 1.15:
			if not done: remember()
			_grab[f.id] = [i, (q - c).angle(), 0.0, at[i], false]
			Snd.play("click")
			return true
	return false


func slide(f: Finger) -> void:
	if not _grab.has(f.id):
		return
	var g := _grab[f.id]
	var c := Vector2(_dials[g[0]].position.x, _dials[g[0]].position.y)
	var a := (f.on(0.1) - c).angle()
	if f.on(0.1).distance_to(c) < 0.2:
		return
	g[2] += wrapf(a - float(g[1]), -PI, PI)
	g[1] = a
	var step := TAU * 0.86 / float(lv.steps)
	var want := clampi(int(g[3]) - roundi(float(g[2]) / step), 0, int(lv.steps) - 1)
	if want != at[g[0]]:
		at[g[0]] = want
		g[4] = true
		Snd.play("tick", 0.9 + want * 0.05)
		if not done: Snd.play("staticBurst", 1.2, 0.25 * (1.0 - _near))


func release(f: Finger) -> void:
	if _grab.has(f.id):
		var g := _grab[f.id]
		_grab.erase(f.id)
		if not g[4] and not done:      # a tap: one step on
			at[g[0]] = (at[g[0]] + 1) % int(lv.steps)
			Snd.play("tick")
		check()


func solved_now() -> bool:
	for i in at.size():
		if at[i] != int(lv.goal[i]):
			return false
	return _grab.is_empty()


func save_state() -> Variant:
	return at.duplicate()


func load_state(v: Variant) -> void:
	at.assign(v)


func hint() -> Dictionary:
	for i in at.size():
		if at[i] != int(lv.goal[i]):
			var c := _dials[i].position
			var a := _turn(at[i]) + PI / 2
			var b := _turn(int(lv.goal[i])) + PI / 2
			var arc := []
			for k in 9:
				var e := lerpf(a, b, k / 8.0)
				arc.append(c + Vector3(cos(e), sin(e), 0.2) * 0.6)
			return {from = arc[0], line = arc, to = arc[-1], run = func() -> void:
				remember()
				at[i] = int(lv.goal[i])
				check()}
	return {}


func tick(dt: float) -> void:
	var off := 0.0
	for i in at.size():
		_show[i] = ease_to(_show[i], at[i], dt, 14.0)
		_dials[i].rotation.z = _turn(_show[i])
		_rings[i].visible = not done and at[i] != int(lv.goal[i]) and false
		off += absf(at[i] - float(lv.goal[i]))
	_near = 1.0 / (1.0 + off * 0.5)
	_draw(_want, lv.goal, -0.24)
	_draw(_mine, _show, -0.1)
	if done:
		var s := sin(t * 6.0) * 0.12
		_mine.scale.y = 1.0 + s
		_mine.position.y = -MID.y * s
	Snd.hold("crackle", 0.0 if done or _grab.is_empty() else 0.12 * (1.0 - _near))


func finish() -> void:
	Snd.hold("crackle", 0.0)
	Snd.play("sparkle")
