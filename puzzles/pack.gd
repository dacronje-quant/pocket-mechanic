extends Puzzle
## Parcels of every shape: all of them must go into the wagon. A tap turns a parcel.
## lv: {w, h, gone: [[x, y]] corners the wagon lacks, pieces: [[[x, y], ...]], turns: [start turn],
## sol: [[x, y, turn]], turn: may be turned}

const Z := -0.05
var s := 0.8
var mid := Vector2(0, 1.05)
var _gone: Dictionary[Vector2i, bool] = {}
var _go := 0.0


func build() -> void:
	var w := int(lv.w)
	var h := int(lv.h)
	s = minf(4.2 / h, 7.6 / w)
	mid = Vector2(0, 1.15)
	for g: Array in lv.get("gone", []):
		_gone[Vector2i(int(g[0]), int(g[1]))] = true
	add_child(Kit.once("cargo%s" % JSON.stringify([w, h, _gone.keys()]), func(k: Kit) -> void:
		k.mat("#3f8fb8").box(Vector3(0, 0, -0.45), Vector3(w * s + 0.5, h * s + 0.5, 0.2), 0.06)
		for y in h:
			for x in w:
				var c := Vector2i(x, y)
				var p := Vector3((x - (w - 1) * 0.5) * s, ((h - 1) * 0.5 - y) * s, -0.33)
				if _gone.has(c):
					k.mat("#3f8fb8").box(p + Vector3(0, 0, 0.2), Vector3(s - 0.02, s - 0.02, 0.45), 0.05)
					k.mat("gold").bolt(p + Vector3(0, 0, 0.42), 0.1)
				else:
					k.mat("plain:#e9d3a5").box(p, Vector3(s - 0.05, s - 0.05, 0.06), 0.0)
		k.mat("gold")
		var q := Vector2(w * s * 0.5 + 0.17, h * s * 0.5 + 0.17)
		k.tube([Vector3(-q.x, -q.y, -0.25), Vector3(q.x, -q.y, -0.25), Vector3(q.x, q.y, -0.25), Vector3(-q.x, q.y, -0.25)], 0.1, 8, true)
		for sx: float in [-0.6, 0.6]:
			k.mat("iron").put(Vector3(q.x * sx, -q.y - 0.18, -0.2)).disc(0.42, 0, 0.16)
			k.mat("gold").disc(0.16, 0.1, 0.2)
			k.put(Vector3.ZERO)))
	get_child(-1).position = Vector3(mid.x, mid.y, 0)
	var list: Array[Piece] = []
	for i in lv.pieces.size():
		var cells: Array = lv.pieces[i]
		var p := add_piece(_parcel(i, cells), i, sqrt(cells.size()) * s * 0.72, 0.62)
		p.turn = -PI / 2 * int(lv.turns[i])
		p.rotation.z = p.turn
		p.set_meta("turn", int(lv.turns[i]))
		list.append(p)
	lay_out(list, 0.62, 1.25, 10.2)


static func _mid(cells: Array) -> Vector2:
	var hi := Vector2.ZERO
	for c: Array in cells:
		hi = hi.max(Vector2(c[0], c[1]))
	return hi * 0.5


func _parcel(i: int, cells: Array) -> MeshInstance3D:
	return Kit.once("parcel%s%s%d" % [JSON.stringify(cells), s, i], func(k: Kit) -> void:
		var m := _mid(cells)
		var have := {}
		for c: Array in cells: have[Vector2i(int(c[0]), int(c[1]))] = true
		k.mat(Parts.SEVEN[i % 7])
		for c: Vector2i in have:
			var p := Vector3((c.x - m.x) * s, (m.y - c.y) * s, 0)
			k.box(p, Vector3(s - 0.08, s - 0.08, 0.42), 0.06)
			if have.has(c + Vector2i(1, 0)): k.box(p + Vector3(s * 0.5, 0, 0), Vector3(0.3, s - 0.08, 0.42), 0.05)
			if have.has(c + Vector2i(0, 1)): k.box(p - Vector3(0, s * 0.5, 0), Vector3(s - 0.08, 0.3, 0.42), 0.05)
		k.mat("cream")
		for c: Vector2i in have:
			var p := Vector3((c.x - m.x) * s, (m.y - c.y) * s, 0.21)
			if have.has(c + Vector2i(1, 0)): k.box(p + Vector3(s * 0.5, 0, 0), Vector3(s, 0.09, 0.03), 0.01)
			if have.has(c + Vector2i(0, 1)): k.box(p - Vector3(0, s * 0.5, 0), Vector3(0.09, s, 0.03), 0.01)
		var f: Array = cells[cells.size() / 2]
		k.put(Vector3((float(f[0]) - m.x) * s, (m.y - float(f[1])) * s, 0.24))
		for a: float in [0.6, 2.5]:
			k.ball(Vector3(cos(a) * 0.12, sin(a) * 0.12, 0.02), 0.1, Vector3(1.2, 0.8, 0.6), 6, 10)
		k.ball(Vector3(0, 0, 0.05), 0.06)
		k.put(Vector3.ZERO))


## The cells of a parcel after so many quarter turns to the right, from (0, 0) on.
static func turned(cells: Array, n: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for c: Array in cells: out.append(Vector2i(int(c[0]), int(c[1])))
	for k in posmod(n, 4):
		var hi := 0
		for c in out: hi = maxi(hi, c.y)
		for j in out.size(): out[j] = Vector2i(hi - out[j].y, out[j].x)
	return out


func _cells(p: Piece, o: Vector2i) -> Array[Vector2i]:
	var out := turned(lv.pieces[p.kind], int(p.get_meta("turn")))
	for j in out.size(): out[j] += o
	return out


func _spot(p: Piece, o: Vector2i) -> Vector3:
	var hi := Vector2i.ZERO
	for c in turned(lv.pieces[p.kind], int(p.get_meta("turn"))): hi = Vector2i(maxi(hi.x, c.x), maxi(hi.y, c.y))
	return Vector3(mid.x + (o.x + hi.x * 0.5 - (int(lv.w) - 1) * 0.5) * s, mid.y + ((int(lv.h) - 1) * 0.5 - o.y - hi.y * 0.5) * s, Z)


func _in(cs: Array[Vector2i]) -> bool:
	for c in cs:
		if c.x < 0 or c.y < 0 or c.x >= int(lv.w) or c.y >= int(lv.h) or _gone.has(c):
			return false
	return true


func _over(p: Piece, cs: Array[Vector2i]) -> Array[Piece]:
	var out: Array[Piece] = []
	for q in pieces:
		if q != p and q.slot != null:
			for c in _cells(q, q.slot):
				if c in cs:
					out.append(q)
					break
	return out


func picked(p: Piece) -> void:
	if p.slot != null:
		remember()
		p.set_meta("told", true)
		p.slot = null


func drop(p: Piece, _q: Vector2) -> bool:
	var told := p.has_meta("told")
	p.remove_meta("told")
	# the nearest place on the grid for it
	var base := _spot(p, Vector2i.ZERO)
	var at := p.position
	var k := (RoomSet.DIST - Z) / (RoomSet.DIST - at.z)
	at = Vector3(at.x * k, at.y * k, Z)
	var o := Vector2i(roundi((at.x - base.x) / s), roundi((base.y - at.y) / s))
	if absf(at.x - mid.x) > int(lv.w) * s * 0.5 + 0.5 or absf(at.y - mid.y) > int(lv.h) * s * 0.5 + 0.5:
		return false
	var cs := _cells(p, o)
	if not _in(cs):
		return false
	var over := _over(p, cs)
	if over.size() > 1:
		return false
	if not told: remember()
	for q in over: q.rest()
	p.slot = o
	p.size = 1.0
	p.place(_spot(p, o))
	Snd.play("clunk", 0.9)
	check()
	return true


func tap_piece(p: Piece) -> void:
	if not lv.get("turn", false):
		super(p)
		return
	remember()
	p.set_meta("turn", posmod(int(p.get_meta("turn")) + 1, 4))
	p.turn -= PI / 2
	if p.slot != null: p.rest()
	Snd.play("swish", 1.2)


func solved_now() -> bool:
	return pieces.all(func(p: Piece) -> bool: return p.slot != null)


func save_state() -> Variant:
	return pieces.map(func(p: Piece) -> Array: return [p.slot, p.get_meta("turn"), p.turn])


func load_state(v: Variant) -> void:
	for i in pieces.size():
		pieces[i].set_meta("turn", v[i][1])
		pieces[i].turn = v[i][2]
		pieces[i].rest()
		if v[i][0] != null:
			pieces[i].slot = v[i][0]
			pieces[i].size = 1.0
			pieces[i].place(_spot(pieces[i], v[i][0]))


func hint() -> Dictionary:
	for i in pieces.size():
		var p := pieces[i]
		var want: Array = lv.sol[i]
		var o := Vector2i(int(want[0]), int(want[1]))
		var have: Array[Vector2i] = _cells(p, p.slot) if p.slot != null else ([] as Array[Vector2i])
		var goal := turned(lv.pieces[i], int(want[2]))
		for j in goal.size(): goal[j] += o
		goal.sort(); have.sort()
		if goal == have:
			continue
		var over := _over(p, goal)
		if not over.is_empty():
			var q := over[0]
			return {from = q.position, to = q.home, run = func() -> void:
				remember()
				q.rest()
				check()}
		var here := _cells(p, o)
		here.sort()
		if here != goal:
			return {from = p.position, run = func() -> void: tap_piece(p)}
		return {from = p.position, to = _spot(p, o), run = func() -> void:
			remember()
			p.slot = o
			p.size = 1.0
			p.place(_spot(p, o))
			check()}
	return {}


func finish() -> void:
	for p in pieces: p.wobble()
	Snd.play("sparkle")
