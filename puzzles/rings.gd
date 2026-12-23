extends Puzzle
## A picture of the sky cut into rings. Turn them until it is whole. Some rings pull others along.
## lv: {n, links: [[ring, ring it moves, same way 1 or -1]], start: [twelfths], todo: [turns of each], pic}

const MID := Vector2(0, 0.95)
const R := 2.62
const STEPS := 12

var at: Array[int] = []
var todo: Array[int] = []         # how far each ring still has to be turned by hand
var _show: Array[float] = []
var _ring: Array[Node3D] = []
var _grab: Dictionary[int, Array] = {}
var _ok: Array[bool] = []


func build() -> void:
	var n := int(lv.n)
	at.assign(lv.start.map(func(v: float) -> int: return int(v)))
	todo.assign(lv.todo.map(func(v: float) -> int: return int(v)))
	var tex: Texture2D = load("res://art/pics/%s.webp" % lv.pic)
	var m := StandardMaterial3D.new()
	m.albedo_texture = tex
	m.albedo_color = Color(0.75, 0.75, 0.75)
	m.emission_enabled = true
	m.emission_texture = tex
	m.emission_energy_multiplier = 0.35
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	add_child(Kit.once("ringframe", func(k: Kit) -> void:
		k.mat("gold").put(Vector3(MID.x, MID.y, 0)).disc(R + 0.2, -0.45, -0.05, 0.06, 64, R + 0.03)
		k.mat("glow:#ffe07a").put(Vector3(MID.x, MID.y + R + 0.12, 0)).prism([Vector2(-0.2, 0.2), Vector2(0.2, 0.2), Vector2(0, -0.16)], -0.05, 0.08, 0.02)
		k.put(Vector3.ZERO)))
	for i in n:
		var r0 := R * i / n
		var r1 := R * (i + 1.0) / n
		var d := Node3D.new()
		d.position = Vector3(MID.x, MID.y, 0)
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for j in 72:
			var a := TAU * j / 72
			var b := TAU * (j + 1) / 72
			for q: Vector2 in [Vector2.from_angle(a) * r0, Vector2.from_angle(b) * r1, Vector2.from_angle(a) * r1, Vector2.from_angle(a) * r0, Vector2.from_angle(b) * r0, Vector2.from_angle(b) * r1]:
				st.set_normal(Vector3.BACK)
				st.set_uv(Vector2(0.5 + q.x / R * 0.5, 0.5 - q.y / R * 0.5))
				st.add_vertex(Vector3(q.x, q.y, -0.1))
		var face := MeshInstance3D.new()
		face.mesh = st.commit()
		face.material_override = m
		d.add_child(face)
		d.add_child(Kit.once("ringedge%d_%d" % [n, i], func(k: Kit) -> void:
			k.mat("brass").torus(Vector3(0, 0, -0.1), r1 - 0.02, 0.045, Vector3.BACK, 60, 6)
			if i > 0:
				k.mat("cream")
				for j in STEPS:
					var v := Vector2.from_angle(PI / 2 + TAU * j / STEPS) * (r1 - 0.13)
					k.bolt(Vector3(v.x, v.y, -0.1), 0.028)))
		add_child(d)
		_ring.append(d)
		_show.append(at[i])
		_ok.append(false)
	# at the side: which ring drives which
	for q: Array in lv.links:
		pass


func _pull(i: int, by: int) -> void:
	at[i] += by
	todo[i] -= by
	for q: Array in lv.links:
		if int(q[0]) == i: at[int(q[1])] += by * int(q[2])


func _ring_at(q: Vector2) -> int:
	var d := q.distance_to(MID)
	return -1 if d > R + 0.25 else mini(int(d / R * int(lv.n)), int(lv.n) - 1)


func press(f: Finger) -> bool:
	var q := f.on(0.0)
	var i := _ring_at(q)
	if i < 0: return false
	if not done: remember()
	_grab[f.id] = [i, (q - MID).angle(), 0.0, 0]
	Snd.play("click")
	return true


func slide(f: Finger) -> void:
	if not _grab.has(f.id): return
	var g := _grab[f.id]
	var q := f.on(0.0) - MID
	if q.length() < 0.15: return
	g[2] += wrapf(q.angle() - float(g[1]), -PI, PI)
	g[1] = q.angle()
	var want := roundi(float(g[2]) / TAU * STEPS)
	if want != g[3]:
		_pull(g[0], want - int(g[3]))
		g[3] = want
		Snd.play("ratchet", 1.3 - int(g[0]) * 0.12, 0.8)


func release(f: Finger) -> void:
	if _grab.has(f.id):
		var g := _grab[f.id]
		_grab.erase(f.id)
		if f.moved < 0.15 and not done:
			_pull(g[0], -1)
			Snd.play("ratchet")
		check()


func solved_now() -> bool:
	return _grab.is_empty() and at.all(func(v: int) -> bool: return posmod(v, STEPS) == 0)


func save_state() -> Variant:
	return [at.duplicate(), todo.duplicate()]


func load_state(v: Variant) -> void:
	at = v[0]
	todo = v[1]


func hint() -> Dictionary:
	for i in range(todo.size() - 1, -1, -1):
		var by := posmod(todo[i], STEPS)
		if by == 0: continue
		if by > STEPS / 2: by -= STEPS
		var r := R * (i + 0.5) / int(lv.n)
		var arc := []
		for k in 12:
			var a := PI / 2 + TAU * by / STEPS * k / 11.0
			arc.append(Vector3(MID.x + cos(a) * r, MID.y + sin(a) * r, 0.1))
		return {from = arc[0], line = arc, to = arc[-1], run = func() -> void:
			remember()
			_pull(i, by)
			check()}
	return {}


func tick(dt: float) -> void:
	for i in _ring.size():
		_show[i] = ease_to(_show[i], at[i], dt, 14.0)
		_ring[i].rotation.z = TAU * _show[i] / STEPS
		var ok := posmod(at[i], STEPS) == 0
		if ok and not _ok[i] and t > 0.5 and not done: Snd.play("ding", 1.0 + i * 0.12, 0.35)
		_ok[i] = ok
		_ring[i].position.z = 0.06 if _grab.values().any(func(g: Array) -> bool: return g[0] == i) else 0.0


func finish() -> void:
	Snd.play("sparkle")
