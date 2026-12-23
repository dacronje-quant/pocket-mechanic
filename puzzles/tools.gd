extends Puzzle
## Finch's tools fell off the wall. Hang every tool on its own shadow; a touch turns it.
## lv: {wall: [[kind, make, quarter turns, x, y]], bench: [[kind, make, quarter turns]], turn}

const LONG := 1.0        # half the length of a tool

var _shade: Array[Node3D] = []
var _hit: Array[float] = []


func build() -> void:
	var s := _size()
	for i in lv.wall.size():
		var q: Array = lv.wall[i]
		var n := Node3D.new()
		n.position = Vector3(float(q[3]), float(q[4]), -0.3)
		n.scale = Vector3.ONE * s
		n.rotation.z = -PI / 2 * int(q[2])
		var m := _tool(int(q[0]), int(q[1]), true)
		m.scale.z = 0.12
		n.add_child(m)
		add_child(n)
		_shade.append(n)
		_hit.append(0.0)
	var list: Array[Piece] = []
	for q: Array in lv.bench:
		var n := Node3D.new()
		n.scale = Vector3.ONE * s
		n.add_child(_tool(int(q[0]), int(q[1]), false))
		var p := add_piece(n, [int(q[0]), int(q[1])], s * (0.95 if lv.wall.size() <= 4 else 0.72))
		p.set_meta("turn", int(q[2]))
		p.turn = -PI / 2 * int(q[2])
		p.rotation.z = p.turn
		list.append(p)
	lay_out(list, 1.0, 1.25, 9.8)


func _size() -> float:
	return 1.15 if lv.wall.size() <= 4 else 1.0


static func _tool(kind: int, make: int, shade: bool) -> MeshInstance3D:
	return Kit.once("tool%d_%d_%s" % [kind, make, shade], _draw.bind(kind, make, shade), not shade)


## Every tool stands upright, two units long.
static func _draw(k: Kit, kind: int, make: int, shade: bool) -> void:
	var dark := "flat:#101a1f"
	var use := func(c: String) -> void: k.mat(dark if shade else c)
	var grip: String = Parts.SEVEN[[0, 1, 3, 4, 5, 2][kind]]
	match kind:
		0:      # hammers: claw, mallet, round
			use.call(grip)
			k.box(Vector3(0, -0.3, 0), Vector3(0.24, 1.3, 0.2), 0.05)
			use.call("steel")
			if make == 0:
				k.box(Vector3(0.12, 0.6, 0), Vector3(0.72, 0.36, 0.3), 0.05)
				k.prism([Vector2(-0.2, 0.78), Vector2(-0.24, 0.42), Vector2(-0.72, 0.28), Vector2(-0.5, 0.62)], -0.12, 0.12, 0.03)
			elif make == 1:
				k.box(Vector3(0, 0.62, 0), Vector3(1.24, 0.62, 0.36), 0.08)
			else:
				k.box(Vector3(0.05, 0.6, 0), Vector3(0.7, 0.28, 0.26), 0.04)
				k.ball(Vector3(-0.42, 0.6, 0), 0.25, Vector3.ONE, 8, 18)
				k.box(Vector3(0.48, 0.6, 0), Vector3(0.2, 0.46, 0.34), 0.04)
		1:      # spanners: open, ring, both ends open
			use.call(grip)
			k.box(Vector3(0, 0, 0), Vector3(0.26, 1.24, 0.14), 0.04)
			var jaw := func(y: float, s: float) -> void:
				k.prism([Vector2(-0.2, y - s * 0.42), Vector2(-0.44, y - s * 0.1), Vector2(-0.42, y + s * 0.36), Vector2(-0.18, y + s * 0.3), Vector2(-0.18, y - s * 0.02), Vector2(0.18, y - s * 0.02), Vector2(0.18, y + s * 0.3), Vector2(0.42, y + s * 0.36), Vector2(0.44, y - s * 0.1), Vector2(0.2, y - s * 0.42)] if s < 0 else
					[Vector2(0.2, y - 0.42), Vector2(0.44, y - 0.1), Vector2(0.42, y + 0.36), Vector2(0.18, y + 0.3), Vector2(0.18, y - 0.02), Vector2(-0.18, y - 0.02), Vector2(-0.18, y + 0.3), Vector2(-0.42, y + 0.36), Vector2(-0.44, y - 0.1), Vector2(-0.2, y - 0.42)], -0.1, 0.1, 0.03)
			var eye := func(y: float) -> void: k.put(Vector3(0, y, 0)).disc(0.4, -0.1, 0.1, 0.03, 30, 0.2)
			if make == 1: eye.call(0.68)
			else: jaw.call(0.62, 1.0)
			k.put(Vector3.ZERO)
			if make == 2: jaw.call(-0.62, -1.0)
			else: eye.call(-0.68)
			k.put(Vector3.ZERO)
		2:      # drivers: long, stout, crossed top
			use.call(grip)
			var g := 0.26 if make == 0 else 0.36
			var low := -0.95
			var top := -0.15 if make != 1 else 0.1
			k.post(g * 0.8, g, low, top, 0.08, 20)
			use.call("steel")
			k.post(0.09 if make == 0 else 0.13, 0.09 if make == 0 else 0.13, top, 0.75, 0.01, 14)
			if make == 2: k.box(Vector3(0, top + 0.1, 0), Vector3(0.86, 0.14, 0.14), 0.03)
			k.prism([Vector2(-0.1, 0.7), Vector2(0.1, 0.7), Vector2(0.2, 0.86), Vector2(0.14, 1.0), Vector2(-0.14, 1.0), Vector2(-0.2, 0.86)], -0.05, 0.05, 0.015)
		3:      # keys: one, two or three teeth, and another bow
			use.call("gold")
			if make == 0: k.put(Vector3(0, 0.62, 0)).disc(0.38, -0.08, 0.08, 0.03, 30, 0.19)
			elif make == 1:
				for a in 3: k.put(Vector3(cos(TAU * a / 3 + PI / 2) * 0.24, 0.6 + sin(TAU * a / 3 + PI / 2) * 0.24, 0)).disc(0.24, -0.08, 0.08, 0.02, 24, 0.1)
			else:
				k.put(Vector3(0, 0.62, 0))
				k.rim([Vector2(0.38, -0.38), Vector2(0.38, 0.38), Vector2(-0.38, 0.38), Vector2(-0.38, -0.38)], 0.2, -0.08, 0.08, 0.02)
			k.put(Vector3.ZERO).box(Vector3(0, -0.35, 0), Vector3(0.17, 1.3, 0.15), 0.03)
			for j in make + 1: k.box(Vector3(0.24, -0.9 + j * 0.27, 0), Vector3(0.36, 0.15, 0.13), 0.02)
		4:      # saws: wide, bow, small
			use.call(grip)
			k.put(Vector3(0, -0.66, 0)).disc(0.34, -0.1, 0.1, 0.04, 26, 0.15)
			k.put(Vector3.ZERO)
			use.call("steel")
			if make == 1:
				k.tube([Vector3(-0.1, -0.36, 0), Vector3(-0.42, -0.2, 0), Vector3(-0.42, 0.9, 0), Vector3(0.24, 0.96, 0)], 0.07, 10)
				k.box(Vector3(0.2, 0.3, 0), Vector3(0.11, 1.36, 0.06), 0.01)
			else:
				var w := 0.42 if make == 0 else 0.2
				var hi := 1.0 if make == 0 else 0.7
				var p := PackedVector2Array([Vector2(-w, -0.4), Vector2(w * 0.8, -0.4)])
				var teeth := 7 if make == 0 else 6
				for j in teeth:
					var y := lerpf(-0.36, hi - 0.06, (j + 0.5) / teeth)
					p.append(Vector2(lerpf(w, w * 0.45, (j + 0.5) / teeth) + 0.11, y))
					p.append(Vector2(lerpf(w, w * 0.45, (j + 1.0) / teeth), y + (hi + 0.3) / teeth * 0.5))
				p.append(Vector2(-w, hi))
				k.prism(p, -0.05, 0.05, 0.01)
		5:      # brushes: flat, round, broom
			use.call("wood")
			k.box(Vector3(0, -0.45, 0), Vector3(0.2, 1.05, 0.16), 0.06)
			use.call("brass")
			var w2: float = [0.3, 0.17, 0.5][make]
			k.box(Vector3(0, 0.18, 0), Vector3(w2 * 2.0, 0.3, 0.24), 0.04)
			use.call(grip)
			if make == 1: k.prism([Vector2(-0.17, 0.32), Vector2(0.17, 0.32), Vector2(0.25, 0.55), Vector2(0, 1.0), Vector2(-0.25, 0.55)], -0.1, 0.1, 0.03)
			else:
				var h2 := 0.95 if make == 0 else 0.62
				k.prism([Vector2(-w2, 0.32), Vector2(w2, 0.32), Vector2(w2 + 0.08, h2), Vector2(-w2 - 0.08, h2)], -0.1, 0.1, 0.03)


func _on(i: int) -> Piece:
	for p in pieces:
		if p.slot == i: return p
	return null


func _fits(p: Piece, i: int) -> bool:
	var q: Array = lv.wall[i]
	return p.kind[0] == int(q[0]) and p.kind[1] == int(q[1]) and posmod(int(p.get_meta("turn")), 4) == int(q[2])


func _hang(p: Piece, i: int) -> void:
	remember()
	_put_on(p, i)
	Snd.play("clunk", 1.1)
	Snd.note(5 + pieces.filter(func(o: Piece) -> bool: return o.slot != null).size(), "box")
	_hit[i] = 1.0
	check()


func _put_on(p: Piece, i: int) -> void:
	p.slot = i
	p.stuck = true
	p.size = 1.0
	p.place(_shade[i].position + Vector3(0, 0, 0.35))


func drop(p: Piece, q: Vector2) -> bool:
	var best := -1
	var near := 1.25
	for i in _shade.size():
		var d := q.distance_to(Vector2(_shade[i].position.x, _shade[i].position.y))
		if d < near and _on(i) == null:
			near = d
			best = i
	if best < 0 or not _fits(p, best): return false
	_hang(p, best)
	return true


func tap_piece(p: Piece) -> void:
	if not lv.turn:
		super(p)
		return
	remember()
	_spin(p)
	Snd.play("swish", 1.2)
	changed.emit()


func _spin(p: Piece) -> void:
	p.set_meta("turn", int(p.get_meta("turn")) + 1)
	p.turn -= PI / 2


func poke(f: Finger) -> bool:
	for p in pieces:
		if p.slot != null and f.on(0.0).distance_to(Vector2(p.position.x, p.position.y)) < 1.0:
			p.wobble()
			Snd.note(5 + int(p.slot), "box")
			return true
	return false


func solved_now() -> bool:
	for i in lv.wall.size():
		if _on(i) == null: return false
	return true


func save_state() -> Variant:
	return pieces.map(func(p: Piece) -> Array: return [p.slot, p.get_meta("turn")])


func load_state(v: Variant) -> void:
	for j in pieces.size():
		var p := pieces[j]
		p.stuck = false
		p.set_meta("turn", v[j][1])
		p.turn = -PI / 2 * int(v[j][1])
		p.rest()
		if v[j][0] != null: _put_on(p, v[j][0])


func hint() -> Dictionary:
	for i in lv.wall.size():
		if _on(i): continue
		for p in pieces:
			if p.slot != null or p.kind[0] != int(lv.wall[i][0]) or p.kind[1] != int(lv.wall[i][1]): continue
			if not _fits(p, i): return {from = p.position, run = func() -> void: tap_piece(p)}
			var to := _shade[i].position
			return {from = p.position, to = Vector3(to.x, to.y, 0.0), run = func() -> void: _hang(p, i)}
	return {}


func tick(dt: float) -> void:
	for i in _shade.size():
		_hit[i] = move_toward(_hit[i], 0.0, dt * 2.0)
		_shade[i].scale = Vector3.ONE * _size() * (1.0 + sin(_hit[i] * PI) * 0.12)
	if done:
		for p in pieces:
			if p.slot != null: p.body.rotation.z = sin(t * 4.0 + int(p.slot)) * 0.09


func finish() -> void:
	Snd.play("sparkle")
