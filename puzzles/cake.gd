extends Puzzle
## Two bakers, one cake: both halves must match, as in a mirror. Put each sweet where its
## twin would stand. lv: {slots: [[radius, turn 0..1]], want: [kind], given: [slot], lines: n
## mirror lines, or turn: n equal slices, extra: [kind]}

const TILT := 0.0
const MID := Vector2(0, 0.95)

var on: Array = []
var _rings: Array[MeshInstance3D] = []
var _cake: Node3D
var _spin := 0.0


static func sweet(kind: int) -> MeshInstance3D:
	return Kit.once("sweet%d" % kind, _sweet.bind(kind))


static func _sweet(k: Kit, kind: int) -> void:
	match kind:
		0:   # cherry
			k.mat("#e02f3c").ball(Vector3(0, 0, 0.18), 0.27)
			k.mat("#4f8a3a").tube([Vector3(0, 0.1, 0.4), Vector3(0.1, 0.3, 0.45), Vector3(0.25, 0.4, 0.4)], 0.03)
		1:   # star biscuit
			k.mat("gold")
			Parts.mark(k, 1, 0.34, 0.0, 0.18)
		2:   # blueberry
			k.mat("#4a63c8").ball(Vector3(0, 0, 0.16), 0.24)
			k.mat("#2b3c86").put(Vector3(0, 0, 0.38))
			Parts.mark(k, 1, 0.1, 0.0, 0.04)
			k.put(Vector3.ZERO)
		3:   # mint leaf
			k.mat("#4fae62")
			k.prism([Vector2(0, -0.34), Vector2(0.2, -0.12), Vector2(0.22, 0.1), Vector2(0, 0.36), Vector2(-0.22, 0.1), Vector2(-0.2, -0.12)], 0.0, 0.14, 0.04)
			k.mat("#c9f0c0").box(Vector3(0, 0, 0.15), Vector3(0.03, 0.5, 0.02), 0.0)
		4:   # heart
			k.mat("#ef6fa8")
			Parts.mark(k, 4, 0.33, 0.0, 0.2)
		5:   # cream
			k.mat("#ffe9c9").lathe([Vector2(0.3, 0.0), Vector2(0.32, 0.12), Vector2(0.2, 0.24), Vector2(0.14, 0.34), Vector2(0.0, 0.5)], 14)
		6:   # orange slice
			k.mat("#f08a22").disc(0.32, 0.0, 0.14, 0.03)
			k.mat("#ffd08a")
			for i in 6:
				k.put(Vector3.ZERO, Basis(Vector3.BACK, TAU * i / 6)).prism([Vector2(0.05, 0.02), Vector2(0.25, -0.09), Vector2(0.25, 0.09)], 0.12, 0.16, 0.0)
			k.put(Vector3.ZERO)


func build() -> void:
	_cake = Node3D.new()
	_cake.position = Vector3(MID.x, MID.y, -0.3)
	add_child(_cake)
	_cake.add_child(Kit.once("cake", func(k: Kit) -> void:
		k.mat("plain:#dfe9ea").disc(2.72, -0.2, -0.1, 0.03, 56)
		k.mat("plain:#e8a3b4").disc(2.45, -0.1, 0.06, 0.05, 56)
		k.mat("plain:#fff3e2").disc(2.3, -0.05, 0.12, 0.05, 56)
		k.mat("plain:#f7c9d4")
		for i in 28:
			k.ball(Vector3(cos(TAU * i / 28) * 2.36, sin(TAU * i / 28) * 2.36, 0.08), 0.17, Vector3.ONE, 6, 10)))
	var lines := int(lv.get("lines", 0))
	var cut := int(lv.get("turn", 0))
	_cake.add_child(Kit.once("cakelines%d_%d" % [lines, cut], func(k: Kit) -> void:
		k.mat("glow:#e8604c")
		var n := lines * 2 if lines else cut
		for i in n:
			var a := PI / 2 + TAU * i / n
			for j in 9:
				var d := Vector2.from_angle(a) * (0.15 + j * 0.245)
				k.disc(0.0001, 0, 0.0001)
				k.put(Vector3(d.x, d.y, 0.12)).disc(0.035, 0, 0.02, 0.0, 8)
		k.put(Vector3.ZERO)))
	for i in lv.slots.size():
		on.append(null)
		var g := Parts.ring(0.95, Color(1, 0.55, 0.3, 1))
		g.mesh = Kit.once("cakespot", func(k: Kit) -> void: k.mat("glow:#d97a34").disc(0.27, 0.0, 0.015, 0.0, 26, 0.22), false).mesh
		g.material_override = null
		g.position = _spot(i) + Vector3(0, 0, 0.02)
		add_child(g)
		_rings.append(g)
	for g: float in lv.given:
		var n := sweet(int(lv.want[int(g)]))
		n.position = _spot(int(g)) - _cake.position
		_cake.add_child(n)
		on[int(g)] = n
	var list: Array[Piece] = []
	var bag: Array = lv.extra.duplicate()
	for i in lv.want.size():
		if not float(i) in lv.given:
			bag.append(lv.want[i])
	bag.sort()
	for v: float in bag:
		var p := add_piece(sweet(int(v)), int(v), 0.36, 0.95)
		list.append(p)
	lay_out(list, 0.4)


func _spot(i: int) -> Vector3:
	var d := Vector2.from_angle(PI / 2 - TAU * float(lv.slots[i][1])) * float(lv.slots[i][0])
	return Vector3(MID.x + d.x, MID.y + d.y, -0.17)


func _kind(i: int) -> int:
	if on[i] is Piece:
		return (on[i] as Piece).kind
	return int(lv.want[i]) if on[i] else -1


func picked(p: Piece) -> void:
	if p.slot != null:
		remember()
		p.set_meta("told", true)
		on[p.slot] = null
		p.slot = null


func drop(p: Piece, q: Vector2) -> bool:
	var best := -1
	var near := 0.75
	for i in on.size():
		var d := q.distance_to(Vector2(_spot(i).x, _spot(i).y))
		if d < near and (on[i] == null or on[i] is Piece):
			near = d
			best = i
	if best < 0:
		p.remove_meta("told")
		return false
	if not p.has_meta("told"):
		remember()
	p.remove_meta("told")
	_put(p, best)
	Snd.play("pop", 0.9 + 0.1 * int(p.kind))
	check()
	return true


func _put(p: Piece, i: int) -> void:
	if p.slot != null:
		on[p.slot] = null
	if on[i] is Piece:
		(on[i] as Piece).rest()
	on[i] = p
	p.slot = i
	p.size = 1.0
	p.place(_spot(i))


func solved_now() -> bool:
	for i in on.size():
		if _kind(i) != int(lv.want[i]):
			return false
	return true


func save_state() -> Variant:
	return pieces.map(func(p: Piece) -> Variant: return p.slot)


func load_state(v: Variant) -> void:
	for i in on.size():
		if on[i] is Piece: on[i] = null
	for p in pieces: p.rest()
	for i in pieces.size():
		if v[i] != null: _put(pieces[i], v[i])


func hint() -> Dictionary:
	for i in on.size():
		if _kind(i) == int(lv.want[i]):
			continue
		for p in pieces:
			if p.kind == int(lv.want[i]) and (p.slot == null or int(lv.want[p.slot]) != p.kind):
				return {from = p.position, to = _spot(i), run = func() -> void:
					remember()
					_put(p, i)
					check()}
	return {}


func tick(dt: float) -> void:
	for i in _rings.size():
		_rings[i].visible = on[i] == null and not done
		_rings[i].scale = Vector3.ONE * (1.0 + 0.06 * sin(t * 4.0 + i))
	if done:
		_spin += dt * 0.7 * smoothstep(0.3, 1.5, won_t)
		_cake.rotation.z = _spin
		for p in pieces:
			if p.slot != null:
				var d := Vector2(_spot(p.slot).x, _spot(p.slot).y) - MID
				d = d.rotated(_spin)
				p.goal = Vector3(MID.x + d.x, MID.y + d.y, -0.17)
				p.position = p.goal
				p.rotation.z = _spin


func finish() -> void:
	Snd.play("sparkle")
