extends Puzzle
## Magnus's new nest: hang whatever is pretty wherever it looks best. Nothing is wrong here.
## lv: {spots: [[x, y]], tray: [what], need: n}

const THINGS := ["gear", "bulb", "bell", "star", "mirror", "ribbon", "heart", "lamp", "button", "moon"]
var _at: Array[int] = []
var _mag: Puppet
var _rings: Array[MeshInstance3D] = []


func build() -> void:
	var n := Place.nest_mesh()
	n.position = Vector3(0, 0.1, -0.1)
	n.scale = Vector3.ONE * 1.5
	add_child(n)
	add_child(Kit.once("nestbranch", func(k: Kit) -> void:
		k.mat("darkwood")
		k.tube([Vector3(-5.2, -0.6, -0.3), Vector3(-2.5, 0.0, -0.3), Vector3(0, 0.05, -0.3), Vector3(2.5, -0.05, -0.3), Vector3(5.2, 0.5, -0.3)], 0.2, 10)
		k.tube([Vector3(-2.4, 0, -0.3), Vector3(-3.4, 1.4, -0.3), Vector3(-4.6, 2.3, -0.3)], 0.13, 8)
		k.tube([Vector3(2.4, 0, -0.3), Vector3(3.2, 1.6, -0.3), Vector3(4.6, 2.9, -0.3)], 0.13, 8)))
	_mag = Puppet.new("magnus", 2.7)
	_mag.position = Vector3(0, 0.75, -0.25)
	add_child(_mag)
	for q: Array in lv.spots:
		_at.append(-1)
		var r := Parts.ring(1.1, Color(1, 0.9, 0.5))
		r.position = Vector3(q[0], q[1], 0.35)
		add_child(r)
		_rings.append(r)
	var list: Array[Piece] = []
	for i in lv.tray.size():
		var what: String = lv.tray[i]
		list.append(add_piece(Kit.once("nest" + what, _thing.bind(what)), i, 0.42))
	lay_out(list, 0.6)


static func _thing(k: Kit, what: String) -> void:
	match what:
		"gear": k.mat("gold").rim(Parts.gear_outline(8), 0.2, -0.07, 0.07, 0.02)
		"bulb":
			k.mat("glow:#ffe07a").ball(Vector3(0, -0.06, 0), 0.27)
			k.mat("steel").post(0.13, 0.13, 0.16, 0.4, 0.02, 14)
		"bell": k.mat("gold").lathe([Vector2(0, 0.38), Vector2(0.14, 0.34), Vector2(0.24, 0.1), Vector2(0.38, -0.22), Vector2(0.3, -0.24), Vector2(0, -0.1)], 22, true)
		"star":
			k.mat("#ffd23e")
			Parts.mark(k, 1, 0.4, -0.07, 0.14)
		"mirror":
			k.mat("brass").disc(0.4, -0.08, 0.02, 0.03, 28)
			k.mat("glow:#cdeeff").disc(0.31, 0.0, 0.05, 0.02, 28)
		"ribbon":
			k.mat("#e2496a")
			for s: float in [-1.0, 1.0]: k.prism([Vector2(0, 0.06), Vector2(s * 0.42, 0.28), Vector2(s * 0.42, -0.24), Vector2(0, -0.06)], -0.07, 0.07, 0.03)
			k.ball(Vector3.ZERO, 0.12)
		"heart":
			k.mat("#e8503c")
			Parts.mark(k, 4, 0.4, -0.08, 0.16)
		"lamp":
			k.mat("glow:#7ff0c0").ball(Vector3.ZERO, 0.25)
			k.mat("brass").torus(Vector3.ZERO, 0.29, 0.05, Vector3.BACK, 24)
			k.torus(Vector3.ZERO, 0.29, 0.05, Vector3.RIGHT, 24)
		"button":
			k.mat("#3fa7e0").disc(0.36, -0.08, 0.08, 0.04, 28)
			k.mat("#1d4a66")
			for q: Vector2 in [Vector2(.11, .11), Vector2(-.11, .11), Vector2(.11, -.11), Vector2(-.11, -.11)]: k.put(Vector3(q.x, q.y, 0.07)).disc(0.05, 0, 0.03, 0.0, 10)
			k.put(Vector3.ZERO)
		"moon":
			k.mat("#dfe7ff")
			Parts.mark(k, 3, 0.4, -0.07, 0.14)


func _spot(i: int) -> Vector3:
	return Vector3(lv.spots[i][0], lv.spots[i][1], 0.35)


func drop(piece: Piece, p: Vector2) -> bool:
	var best := -1
	var near := 1.1
	for i in _at.size():
		var d := p.distance_to(Vector2(_spot(i).x, _spot(i).y))
		if d < near and (_at[i] < 0 or _at[i] == int(piece.kind)):
			near = d
			best = i
	remember()
	var was := _at.find(int(piece.kind))
	if was >= 0: _at[was] = -1
	if best < 0:
		piece.slot = null
		return false
	_put(best, piece)
	check()
	return true


func _put(i: int, piece: Piece) -> void:
	_at[i] = int(piece.kind)
	piece.slot = i
	piece.goal = _spot(i)
	piece.size = 1.0
	Snd.note(i + 4, "bell")
	_mag.jump()


func solved_now() -> bool:
	return _at.filter(func(v: int) -> bool: return v >= 0).size() >= int(lv.need)


func save_state() -> Variant:
	return _at.duplicate()


func load_state(v: Variant) -> void:
	_at.assign(v)
	for p in pieces:
		var i := _at.find(int(p.kind))
		p.slot = i if i >= 0 else null
		if i >= 0:
			p.goal = _spot(i)
			p.size = 1.0
		else: p.rest()


func hint() -> Dictionary:
	var i := _at.find(-1)
	for p in pieces:
		if p.slot == null and i >= 0:
			return {from = p.position, to = _spot(i), run = func() -> void:
				remember()
				_put(i, p)
				check()}
	return {}


func tick(_dt: float) -> void:
	for i in _rings.size():
		Parts.shine(_rings[i], 0.0 if _at[i] >= 0 or done else 0.6 + 0.25 * sin(t * 3.0 + i))
	for p in pieces:
		if p.slot != null: p.rotation.z = sin(t * 2.0 + float(p.kind)) * (0.45 if done else 0.2)


func finish() -> void:
	_mag.jump()
	Snd.play("sparkle")
	if not Snd.silent: Snd.say("bench.magnus.%d" % (tier + 1))
