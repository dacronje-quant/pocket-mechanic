extends Puzzle
## A picture cut into tiles, one of them missing: slide them home.
## lv: {w, h, pic, order: [tile at each place, -1 for the hole]}

var at: Array[int] = []       # tile at each place
var s := 1.4
var mid := Vector2(0, 0.9)
var _tiles: Dictionary[int, Piece] = {}
var _plan: Array = []
var _plan_key := ""


func build() -> void:
	var w := int(lv.w)
	var h := int(lv.h)
	s = minf(4.9 / h, 9.0 / w)
	at.assign(lv.order.map(func(v: float) -> int: return int(v)))
	var tex: Texture2D = load("res://art/pics/%s.webp" % lv.pic)
	add_child(Kit.once("frame%d_%d" % [w, h], func(k: Kit) -> void:
		k.mat("plain:#1d1712").box(Vector3(0, 0, -0.35), Vector3(w * s, h * s, 0.1), 0.01)
		k.mat("gold")
		k.tube([Vector3(-w * s / 2 - .12, -h * s / 2 - .12, 0), Vector3(w * s / 2 + .12, -h * s / 2 - .12, 0), Vector3(w * s / 2 + .12, h * s / 2 + .12, 0), Vector3(-w * s / 2 - .12, h * s / 2 + .12, 0)], 0.14, 10, true)
		for x: float in [-1.0, 1.0]:
			for y: float in [-1.0, 1.0]:
				k.ball(Vector3(x * (w * s / 2 + .12), y * (h * s / 2 + .12), 0), 0.24)))
	get_child(-1).position = Vector3(mid.x, mid.y, 0)
	for i in w * h:
		var v := at[i]
		if v < 0:
			continue
		var tile := Node3D.new()
		tile.add_child(Kit.once("tile%s" % s, func(k: Kit) -> void:
			k.mat("brass").box(Vector3.ZERO, Vector3(s - 0.04, s - 0.04, 0.3), 0.06)))
		var face := MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = Vector2(s - 0.17, s - 0.17)
		face.mesh = q
		face.position.z = 0.155
		var m := StandardMaterial3D.new()
		m.albedo_texture = tex
		m.albedo_color = Color(0.8, 0.8, 0.8)
		m.emission_enabled = true
		m.emission_texture = tex
		m.emission_energy_multiplier = 0.3
		m.roughness = 0.7
		m.uv1_scale = Vector3(1.0 / w, 1.0 / h, 1)
		m.uv1_offset = Vector3(float(v % w) / w, float(v / w) / h, 0)
		face.material_override = m
		tile.add_child(face)
		var p := add_piece(tile, v, 0.1)
		p.stuck = true
		p.place(_spot(i), true)
		_tiles[v] = p


func _spot(i: int) -> Vector3:
	var w := int(lv.w)
	return Vector3(mid.x + (i % w - (w - 1) * 0.5) * s, mid.y - (i / w - (int(lv.h) - 1) * 0.5) * s, 0)


func _place_at(q: Vector2) -> int:
	var w := int(lv.w)
	var x := floori((q.x - mid.x) / s + w * 0.5)
	var y := floori((mid.y - q.y) / s + int(lv.h) * 0.5)
	return y * w + x if x >= 0 and y >= 0 and x < w and y < int(lv.h) else -1


## Pushes the whole row or column between i and the hole.
func press(f: Finger) -> bool:
	var i := _place_at(f.on(0.1))
	if i < 0 or done:
		return false
	var w := int(lv.w)
	var hole := at.find(-1)
	if i == hole:
		return false
	var step := 0
	if i / w == hole / w:
		step = signi(i - hole)
	elif i % w == hole % w:
		step = signi(i - hole) * w
	else:
		_tiles[at[i]].wobble()
		Snd.play("click", 0.7)
		return true
	remember()
	while hole != i:
		_step(hole + step)
		hole += step
	Snd.play("swish", randf_range(0.9, 1.1))
	check()
	return true


func _step(from: int) -> void:
	var hole := at.find(-1)
	at[hole] = at[from]
	at[from] = -1
	_tiles[at[hole]].place(_spot(hole))


func solved_now() -> bool:
	for i in at.size():
		if at[i] >= 0 and at[i] != i:
			return false
	return true


func save_state() -> Variant:
	return at.duplicate()


func load_state(v: Variant) -> void:
	at.assign(v)
	for i in at.size():
		if at[i] >= 0:
			_tiles[at[i]].place(_spot(i))


func hint() -> Dictionary:
	if _plan.is_empty() or _plan_key != str(at):
		var w := int(lv.w)
		var n := at.size()
		_plan = Search.path(at.duplicate(), func(st: Array) -> Array:
			var out := []
			var hole := st.find(-1)
			for d: Array in [[-1, hole % w > 0], [1, hole % w < w - 1], [-w, hole >= w], [w, hole < n - w]]:
				if d[1]:
					var b := st.duplicate()
					b[hole] = b[hole + d[0]]
					b[hole + d[0]] = -1
					out.append([hole + d[0], b])
			return out, func(st: Array) -> Variant: return hash(st), func(st: Array) -> bool:
			for i in n:
				if st[i] >= 0 and st[i] != i: return false
			return true, func(st: Array) -> int:
			var far := 0
			for i in n:
				if st[i] >= 0:
					far += absi(st[i] % w - i % w) + absi(st[i] / w - i / w)
			return far, 12000)
	if _plan.is_empty():
		return {}
	var from: int = _plan[0]
	return {from = _spot(from), to = _spot(at.find(-1)), run = func() -> void:
		remember()
		_step(from)
		_plan.pop_front()
		_plan_key = str(at)
		Snd.play("swish")
		check()}


func finish() -> void:
	for v in _tiles:
		_tiles[v].wobble()
	Snd.play("sparkle")
