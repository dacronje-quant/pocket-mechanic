extends Puzzle
## Magnus's wishes: a new box for his treasures, and cards that each show a scrap of how he wants it. A card's
## lamp lights up when its scrap is somewhere in the box; only one way to fill the box lights them all.
## lv: {w, h, things: [what], sol: [thing for each place], cards: [[[x, y, what]]]} what: a thing, "?" something,
## "star*" a star of any colour, "*1" anything of that colour.

const Nest := preload("res://puzzles/nest.gd")
const PAINT := ["#ffd23e", "#2f8fe0", "#b3213f"]
const MARK := {"star": 1, "moon": 3, "heart": 4}
const MID := Vector2(1.75, 1.05)
## Rosa's song, a step for each beat
const SONG := [0, 1, 2, 0, 0, 1, 2, 0, 2, 3, 4, 4]

var at: Array[int] = []
var _c := 1.2
var _cards: Array[Node3D] = []
var _lamps: Array[Parts.Lamp] = []
var _met: Array[bool] = []
var _rings: Array[MeshInstance3D] = []
var _mag: Puppet
var _beat := 0


static func thing(what: String) -> MeshInstance3D:
	if what[0] == "*":      # only a colour
		return Kit.once("wish" + what, func(k: Kit) -> void: k.mat(PAINT[int(what[1])]).disc(0.33, -0.05, 0.1, 0.05, 26))
	var last := what[-1]
	if last == "*":         # only a shape
		return Kit.once("wish" + what, func(k: Kit) -> void:
			k.mat("#8b8494")
			Parts.mark(k, MARK[what.left(-1)], 0.44, -0.05, 0.12))
	if last.is_valid_int():
		return Kit.once("wish" + what, func(k: Kit) -> void:
			k.mat(PAINT[int(last)])
			Parts.mark(k, MARK[what.left(-1)], 0.44, -0.08, 0.18))
	return Kit.once("nest" + what, Nest._thing.bind(what))


func build() -> void:
	var w := int(lv.w)
	var h := int(lv.h)
	_c = minf(1.32, minf(4.3 / w, 4.0 / h))
	add_child(Kit.once("wishbox%d_%d" % [w, h], func(k: Kit) -> void:
		var x := w * _c * 0.5
		var y := h * _c * 0.5
		k.mat("darkwood").box(Vector3(0, 0, -0.3), Vector3(x * 2 + 0.2, y * 2 + 0.2, 0.1), 0.02)
		k.mat("#c08a45")      # straw all round, for it is a nest after all
		for i in 3:
			var g := 0.1 + i * 0.09
			var line := PackedVector3Array()
			for j in 40:
				var a := TAU * j / 40.0
				var q := Vector2(cos(a), sin(a))
				q /= maxf(absf(q.x), absf(q.y))
				line.append(Vector3(q.x * (x + g), q.y * (y + g) + 0.03 * sin(a * 7 + i), -0.1 + 0.05 * sin(a * 9.0 + i * 2)))
			k.tube(line, 0.09, 6, true)
		k.mat("#e0b36a")
		for i in w:
			for j in h: k.box(Vector3((i + 0.5) * _c - x, (j + 0.5) * _c - y, -0.24), Vector3(_c - 0.1, _c - 0.1, 0.06), 0.03)))
	get_child(-1).position = Vector3(MID.x, MID.y, 0)
	for i in w * h:
		at.append(-1)
		var r := Parts.ring(_c * 0.95, Color(1, 0.95, 0.7))
		r.position = _spot(i) + Vector3(0, 0, -0.1)
		add_child(r)
		_rings.append(r)
	_mag = Puppet.new("magnus", 1.8)
	_mag.position = Vector3(4.75, -1.5, 0.3)
	add_child(_mag)
	var n: int = lv.cards.size()
	var rows := 2 if n <= 4 else 3
	var high := 5.0 / rows
	for i in n:
		var cols := ceili(n / float(rows))
		var card := _card(lv.cards[i], high, 3.6 if cols == 1 else 2.05)
		card.position = Vector3(-3.15 + (i % cols - (cols - 1) * 0.5) * 2.35, 1.0 + ((rows - 1) * 0.5 - i / cols) * high, 0.05)
		add_child(card)
		_cards.append(card)
		_met.append(false)
	var list: Array[Piece] = []
	for i: int in lv.things.size():
		list.append(add_piece(thing(lv.things[i]), i, 0.44))
	lay_out(list, 0.6)


## Only the places the scrap speaks of are there, so it looks torn from a picture of the box.
func _card(cells: Array, high: float, wide: float) -> Node3D:
	var n := Node3D.new()
	var cw := 0
	var ch := 0
	for q: Array in cells:
		cw = maxi(cw, int(q[0]) + 1)
		ch = maxi(ch, int(q[1]) + 1)
	var c := minf(0.95, minf(wide / cw, (high - 0.36) / ch))
	for q: Array in cells:
		var p := Vector3((float(q[0]) - (cw - 1) * 0.5) * c, ((ch - 1) * 0.5 - float(q[1])) * c, 0)
		var tile := Kit.once("wishtile%s" % c, func(k: Kit) -> void:
			k.mat("#fff6e0").box(Vector3(0, 0, -0.1), Vector3(c + 0.12, c + 0.12, 0.06), 0.02)
			k.mat("#c58f4a").box(Vector3(0, 0, -0.05), Vector3(c - 0.06, c - 0.06, 0.05), 0.02))
		tile.position = p
		n.add_child(tile)
		if q[2] != "?":
			var g := thing(q[2])
			g.position = p + Vector3(0, 0, 0.06)
			g.scale = Vector3.ONE * c * 0.98
			n.add_child(g)
	var l := Parts.Lamp.new("#7dff8a", 0.13, 5.0)
	# on the shoulder of its last place in the top row
	var top := 0.0
	for q: Array in cells:
		if int(q[1]) == 0: top = maxf(top, float(q[0]) + 1.0)
	l.position = Vector3((top - cw * 0.5) * c, ch * c * 0.5, 0.2)
	n.add_child(l)
	_lamps.append(l)
	return n


func _spot(i: int) -> Vector3:
	var w := int(lv.w)
	return Vector3(MID.x + (i % w - (w - 1) * 0.5) * _c, MID.y + ((int(lv.h) - 1) * 0.5 - i / w) * _c, 0.1)


func _is(what: String, i: int) -> bool:
	if i < 0: return false
	var a: String = lv.things[i]
	return what == "?" or what == a or (what[-1] == "*" and a.left(-1) == what.left(-1)) or (what[0] == "*" and a[-1] == what[1])


## Is this scrap somewhere in the box?
func _found(cells: Array) -> bool:
	var w := int(lv.w)
	var h := int(lv.h)
	for y in h:
		for x in w:
			if cells.all(func(q: Array) -> bool:
				var a := x + int(q[0])
				var b := y + int(q[1])
				return a < w and b < h and _is(q[2], at[b * w + a])): return true
	return false


func _look() -> void:
	for i in _cards.size():
		var yes := _found(lv.cards[i])
		if yes and not _met[i]:
			Snd.note(4 + i, "bell")
			_mag.jump()
		_met[i] = yes
		_lamps[i].on = yes


func picked(p: Piece) -> void:
	if p.slot == null: return
	remember()
	p.set_meta("from", p.slot)
	at[p.slot] = -1
	p.slot = null
	_look()


func drop(p: Piece, q: Vector2) -> bool:
	var best := -1
	var near := _c * 0.75
	for i in at.size():
		var d := q.distance_to(Vector2(_spot(i).x, _spot(i).y))
		if d < near:
			near = d
			best = i
	var from: int = p.get_meta("from", -1)
	p.remove_meta("from")
	if best < 0:
		check()
		return false
	if from < 0: remember()
	_put(best, p, from)
	check()
	return true


## Whoever lies there already goes where the new one came from.
func _put(i: int, p: Piece, from := -1) -> void:
	if at[i] >= 0 and at[i] != int(p.kind):
		var old := pieces[at[i]]
		if from >= 0 and at[from] < 0: _seat(from, old)
		else: old.rest()
	_seat(i, p)
	Snd.play("clunk", 1.3, 0.7)
	_look()


func _seat(i: int, p: Piece) -> void:
	at[i] = int(p.kind)
	p.slot = i
	p.size = _c * 0.95
	p.goal = _spot(i)


func solved_now() -> bool:
	return not -1 in at and _cards.size() > 0 and lv.cards.all(_found)


func save_state() -> Variant:
	return at.duplicate()


func load_state(v: Variant) -> void:
	at.assign(v)
	for p in pieces:
		var i := at.find(int(p.kind))
		if i >= 0: _seat(i, p)
		else: p.rest()
	_look()


func hint() -> Dictionary:
	for i in at.size():
		if at[i] == int(lv.sol[i]): continue
		var p := pieces[int(lv.sol[i])]
		return {from = p.position, to = _spot(i), run = func() -> void:
			remember()
			var from: int = p.slot if p.slot != null else -1
			if from >= 0: at[from] = -1
			_put(i, p, from)
			check()}
	return {}


func tick(_dt: float) -> void:
	for i in _rings.size():
		Parts.shine(_rings[i], 0.0 if at[i] >= 0 or done else 0.3 + 0.15 * sin(t * 3.0 + i))
	if not done: return
	for p in pieces: p.turn = sin(won_t * 3.0 + float(p.kind)) * 0.25
	# the new nest plays Rosa's song, once
	if _beat < SONG.size() and won_t > 3.2 + _beat * 0.36:
		Snd.note(SONG[_beat] + 2, "box")
		_beat += 1


func finish() -> void:
	_mag.jump()
	Snd.play("sparkle")
	thanks = "bench.magnus.%d" % (tier + 1)
