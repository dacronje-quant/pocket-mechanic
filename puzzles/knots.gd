extends Puzzle
## A tangle of wires: pull the plugs about until no wire crosses another. Red wires spark, free
## ones glow. lv: {nodes: [[x, y]] at first, edges: [[a, b]], sol: [[x, y]]}. Plug 0 is the speaker.

const WIDE := 5.0
const LOW := -1.35
const HIGH := 3.3
const NEAR := 0.6

var at: Array[Vector2] = []
var _wire: Array[MeshInstance3D] = []
var _free: Array[bool] = []
var _spark: Array[MeshInstance3D] = []
var _boom := 0.0
var _cone: Node3D

static var _mats: Dictionary[String, StandardMaterial3D] = {}


func build() -> void:
	for i in lv.nodes.size():
		var q: Array = lv.nodes[i]
		at.append(Vector2(float(q[0]), float(q[1])))
		var what: Node3D = _speaker() if i == 0 else _plug(i)
		var p := add_piece(what, i, 0.62 if i == 0 else 0.45)
		p.slot = i
		p.place(_v(i), true)
	for e: Array in lv.edges:
		var m := Kit.once("knotwire", func(k: Kit) -> void: k.mat("#ffffff").tube([Vector3.ZERO, Vector3.UP], 1.0, 10, false, false), false)
		add_child(m)
		_wire.append(m)
		_free.append(false)
	for i in 14:
		var g := Parts.glow(Color(1, 0.5, 0.3), 0.75)
		g.visible = false
		add_child(g)
		_spark.append(g)
	_look(true)


func _speaker() -> Node3D:
	var n := Node3D.new()
	n.add_child(Kit.once("speakerbox", func(k: Kit) -> void:
		k.mat("wood").disc(0.66, -0.2, 0.04, 0.08, 36)
		k.mat("brass").torus(Vector3(0, 0, 0.05), 0.56, 0.06)
		for a in 6: k.bolt(Vector3(cos(TAU * a / 6) * 0.62, sin(TAU * a / 6) * 0.62, 0.04), 0.035)))
	_cone = Kit.once("speakercone", func(k: Kit) -> void:
		k.mat("#e0785a").lathe([Vector2(0.52, 0.06), Vector2(0.44, 0.1), Vector2(0.2, 0.02), Vector2(0.0, 0.02)], 30, false)
		k.mat("#5a3a34").ball(Vector3(0, 0, 0.06), 0.19, Vector3(1, 1, 0.6), 8, 18))
	n.add_child(_cone)
	return n


static func _plug(i: int) -> Node3D:
	return Kit.once("knotplug%d" % (i % 7), func(k: Kit) -> void:
		k.mat("brass").disc(0.4, -0.16, 0.0, 0.05, 30)
		k.mat(Parts.SEVEN[i % 7]).disc(0.33, -0.04, 0.12, 0.06, 28)
		k.mat("cream")
		Parts.mark(k, i, 0.19, 0.1, 0.06))


func _v(i: int) -> Vector3:
	return Vector3(at[i].x, at[i].y, 0.3)


static func _mat(name: String, c: Color) -> StandardMaterial3D:
	if not _mats.has(name):
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = c
		_mats[name] = m
	return _mats[name]


static func _side(o: Vector2, u: Vector2, v: Vector2) -> float:
	return (u - o).cross(v - o)


static func _cross(p: Vector2, q: Vector2, a: Vector2, b: Vector2) -> bool:
	return _side(p, q, a) * _side(p, q, b) < 0.0 and _side(a, b, p) * _side(a, b, q) < 0.0


## Which wires are free, and where the others cross, if the plugs stood at `w`.
func _tangle(w: Array[Vector2]) -> Array:
	var free: Array[bool] = []
	var spots: Array[Vector2] = []
	free.resize(lv.edges.size())
	free.fill(true)
	for i in lv.edges.size():
		var a := int(lv.edges[i][0])
		var b := int(lv.edges[i][1])
		for j in i:
			var c := int(lv.edges[j][0])
			var d := int(lv.edges[j][1])
			if c in [a, b] or d in [a, b]: continue
			if _cross(w[a], w[b], w[c], w[d]):
				free[i] = false
				free[j] = false
				var x: Variant = Geometry2D.segment_intersects_segment(w[a], w[b], w[c], w[d])
				if x != null: spots.append(x)
		# a wire must not run underneath a plug either
		for c in w.size():
			if c != a and c != b and Geometry2D.get_closest_point_to_segment(w[c], w[a], w[b]).distance_to(w[c]) < 0.3:
				free[i] = false
				spots.append(w[c])
	return [free, spots]


func _now() -> Array[Vector2]:
	var w: Array[Vector2] = []
	for p in pieces:
		var k := (RoomSet.DIST - 0.1) / (RoomSet.DIST - p.position.z)
		w.append(Vector2(p.position.x, p.position.y) * k)
	return w


func _look(first := false) -> void:
	var w := _now()
	var got := _tangle(w)
	var live := 0.5 + 0.5 * sin(t * 6.0)
	for i in _wire.size():
		var free: bool = got[0][i]
		if free and not _free[i] and not first and not done: Snd.note(5 + i % 8, "box", 0.5)
		_free[i] = free
		var a: Vector2 = w[int(lv.edges[i][0])]
		var b: Vector2 = w[int(lv.edges[i][1])]
		var z := 0.02 + i * 0.004
		Parts.span(_wire[i], Vector3(a.x, a.y, z), Vector3(b.x, b.y, z))
		var r := 0.075 if free else 0.06
		_wire[i].basis.x *= r
		_wire[i].basis.z *= r
		_wire[i].material_override = _mat("free", Color("#ffd257")) if free else _mat("tangled", Color("#e2523f"))
	for i in _spark.size():
		_spark[i].visible = i < got[1].size() and not done
		if _spark[i].visible:
			var s: Vector2 = got[1][i]
			_spark[i].position = Vector3(s.x, s.y, 0.25)
			Parts.shine(_spark[i], 0.45 + 0.4 * live)


## Dropped onto another plug, the two change places.
func _move(i: int, to: Vector2) -> void:
	remember()
	to = Vector2(clampf(to.x, -WIDE, WIDE), clampf(to.y, LOW, HIGH))
	for j in at.size():
		if j != i and at[j].distance_to(to) < NEAR:
			at[j] = at[i]
			pieces[j].place(_v(j))
	at[i] = to
	pieces[i].size = 1.0
	pieces[i].place(_v(i))


func drop(p: Piece, q: Vector2) -> bool:
	_move(p.kind, q)
	Snd.play("click", 0.9)
	check()
	return true


func tap_piece(p: Piece) -> void:
	super(p)
	if p.kind == 0: _boom = 0.4


func poke(f: Finger) -> bool:
	for p in pieces:
		if f.on(0.3).distance_to(Vector2(p.position.x, p.position.y)) < 0.6:
			p.wobble()
			_boom = 1.0
			Snd.play("bong", 0.8 + int(p.kind) * 0.1, 0.7)
			return true
	return false


func solved_now() -> bool:
	return not false in _tangle(at)[0]


func save_state() -> Variant:
	return at.duplicate()


func load_state(v: Variant) -> void:
	at.assign(v)
	for i in at.size():
		pieces[i].size = 1.0
		pieces[i].place(_v(i))


func hint() -> Dictionary:
	# of the plugs that are not where they could be, the one with the worst tangle
	var free: Array = _tangle(at)[0]
	var best := -1
	var most := -1
	for i in at.size():
		var want := Vector2(float(lv.sol[i][0]), float(lv.sol[i][1]))
		if at[i].distance_to(want) < 0.2: continue
		var n := 0
		for e in lv.edges.size():
			if i in [int(lv.edges[e][0]), int(lv.edges[e][1])] and not free[e]: n += 1
		if n > most:
			most = n
			best = i
	if best < 0: return {}
	var to := Vector2(float(lv.sol[best][0]), float(lv.sol[best][1]))
	return {from = _v(best), to = Vector3(to.x, to.y, 0.0), run = func() -> void:
		_move(best, to)
		check()}


func tick(dt: float) -> void:
	_look()
	_boom = move_toward(_boom, 0.0, dt * 1.2)
	var beat := maxf(_boom, absf(sin(t * 7.0)) * clampf(4.0 - won_t, 0.35, 1.0) if done else 0.0)
	_cone.position.z = beat * 0.14
	pieces[0].body.scale = Vector3.ONE * (1.0 + beat * 0.12)


func finish() -> void:
	_boom = 1.0
	Snd.play("zap")
	Snd.play("bong", 0.7)
