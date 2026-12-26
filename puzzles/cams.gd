extends Puzzle
## Shaped wheels turn under rods, and the rods lift whatever stands on them. The card above each rod shows one
## whole turn of the dance it wants. Every wheel wears a small card of the dance it makes, with a gold dot for each
## bump, and draws its own line over the wanted one as soon as it is held under a rod. lv: {rods: [{cam, turn}],
## tray: [cam...], skin: "stage" or "cups", spin: true when a tap may turn a wheel by a quarter}

const CAMS := ["round", "egg", "bean", "clover", "snail", "square"]
const COL := ["#fff1d0", "#e8604c", "#4fb3c9", "#8bbf4d", "#b07ad0", "#f0913c"]
const Y := -0.35
const ROD := 0.4
const CARD := 2.86           # how high the cards hang
const HILL := 0.66           # and how high the lines on them climb
## Where a wheel's bumps are, and where its line begins so that no hill is cut in two
const BUMPS := [[], [0.0], [0.0, PI], [0.0, TAU / 3, TAU * 2 / 3], [TAU * 0.88], [0.0]]
const FROM := [0.0, -PI, -PI / 2, -PI / 3, 0.0, -PI]
const BASE := 0.62
const LIFT := 0.62

var on: Array = []           # the piece on each rod
var _x: Array[float] = []
var _rods: Array[Node3D] = []
var _figs: Array[Node3D] = []
var _beads: Array[MeshInstance3D] = []
var _mine: Array[MeshInstance3D] = []      # the line of the wheel that is there, or held there
var _keys: Array[String] = []
var _turns: Array[MeshInstance3D] = []     # a round arrow: the right wheel, it only wants a tap
var _rings: Array[MeshInstance3D] = []
var _lamps: Array[Parts.Lamp] = []
var _h: Array[float] = []
var _a := 0.0
var _w := 2.4


## How high a cam lifts, 0..1, at an angle.
static func lift(cam: int, a: float) -> float:
	a = wrapf(a, 0.0, TAU)
	match cam:
		1: return pow(0.5 + 0.5 * cos(a), 2.2)
		2: return 0.5 + 0.5 * cos(2.0 * a)
		3: return 0.5 + 0.5 * cos(3.0 * a)
		4:
			var u := a / TAU
			return smoothstep(0.0, 1.0, u / 0.88) if u < 0.88 else smoothstep(1.0, 0.0, (u - 0.88) / 0.12)
		5: return smoothstep(-0.25, 0.25, cos(a))
	return 0.0


static func wheel(cam: int) -> MeshInstance3D:
	return Kit.once("cam%d" % cam, func(k: Kit) -> void:
		var p := PackedVector2Array()
		for i in 72:
			var a := TAU * i / 72
			p.append(Vector2.from_angle(a + PI / 2) * (BASE + LIFT * lift(cam, a) - (0.0 if cam else -0.1)))
		k.mat(COL[cam]).prism(p, -0.16, 0.16, 0.05)
		k.mat("gold").disc(0.24, -0.2, 0.22, 0.04)
		k.mat("iron").disc(0.09, 0.2, 0.26, 0.02)
		k.mat("glow:#ffd35c")
		for b: float in BUMPS[cam]:
			var q := Vector2.from_angle(b + PI / 2) * (BASE + LIFT - 0.2)
			k.ball(Vector3(q.x, q.y, 0.17), 0.1, Vector3(1, 1, 0.5), 6, 14))


## One turn of a wheel as a line, drawn on a card for `want`. `ahead`: how many quarters it is out of step.
static func line(cam: int, want: int, ahead: int, wide: float, high: float, thick: float, color: String, dots := false) -> MeshInstance3D:
	return Kit.once("camline%s" % [[cam, want, ahead, wide, high, color]], func(k: Kit) -> void:
		var l := PackedVector3Array()
		for i in 73:
			l.append(Vector3((i / 72.0 - 0.5) * wide, (lift(cam, i / 72.0 * TAU + FROM[want] + ahead * PI / 2) - 0.5) * high, 0))
		k.mat("plain:" + color).tube(l, thick, 8)
		if dots:
			k.mat("plain:#ffc21e")
			for b: float in BUMPS[cam]:
				k.ball(Vector3((fposmod((b - FROM[want]) / TAU, 1.0) - 0.5) * wide, 0.5 * high, thick), thick * 1.75, Vector3.ONE, 6, 12), false)


func build() -> void:
	var n: int = lv.rods.size()
	_w = minf(3.0, 10.4 / n)
	add_child(Kit.once("camshaft", func(k: Kit) -> void:
		k.mat("steel").put(Vector3(0, Y, -0.3), Basis(Vector3.BACK, PI / 2)).post(0.1, 0.1, -5.5, 5.5)))
	for i in n:
		var x := (i - (n - 1) * 0.5) * _w
		_x.append(x)
		on.append(null)
		_h.append(0.0)
		var ring := Parts.ring(2.2)
		ring.position = Vector3(x, Y, 0.1)
		add_child(ring)
		_rings.append(ring)
		var peg := Parts.peg()
		peg.position = Vector3(x, Y, 0)
		add_child(peg)
		var rod := Kit.once("camrod", func(k: Kit) -> void:
			k.mat("steel").post(0.07, 0.07, 0.1, ROD, 0.02, 12)
			k.mat("brass").disc(0.13, -0.12, 0.12, 0.03, 18)
			k.box(Vector3(0, 0.1, 0), Vector3(0.12, 0.2, 0.16), 0.03)
			k.mat("darkwood").post(0.42, 0.38, ROD - 0.05, ROD + 0.07, 0.03, 22))
		add_child(rod)
		_rods.append(rod)
		var fig := figure(lv.skin, i)
		rod.add_child(fig)
		fig.position.y = ROD + 0.07
		fig.scale = Vector3.ONE * 0.9
		_figs.append(fig)
		add_child(Kit.once("camcard%s" % _w, func(k: Kit) -> void:
			k.mat("gold").box(Vector3(0, 0, -0.1), Vector3(_w - 0.2, 1.2, 0.08), 0.05)
			k.mat("plain:#1f1a26").box(Vector3(0, 0, -0.05), Vector3(_w - 0.32, 1.08, 0.08), 0.03)))
		get_child(-1).position = Vector3(x, CARD, 0)
		var cam := int(lv.rods[i].cam)
		var want := line(cam, cam, 0, _w - 0.62, HILL, 0.075, "#d9c9ab", true)
		want.position = Vector3(x, CARD, 0.05)
		add_child(want)
		var bead := Kit.once("cambead", func(k: Kit) -> void: k.mat("glow:#ffffff").ball(Vector3.ZERO, 0.12, Vector3.ONE, 8, 14))
		add_child(bead)
		_beads.append(bead)
		_mine.append(null)
		var arrow := Kit.once("camturn", func(k: Kit) -> void:
			var l := PackedVector3Array()
			for j in 25: l.append(Vector3(cos(deg_to_rad(215.0 - j * 10.0)), sin(deg_to_rad(215.0 - j * 10.0)), 0) * 0.62)
			k.mat("plain:#ffffff").tube(l, 0.075, 8)
			k.prism(PackedVector2Array([Vector2(0.3, -0.3), Vector2(0.86, -0.18), Vector2(0.5, -0.68)]), -0.04, 0.04, 0.02))
		arrow.position = Vector3(x, Y, 0.45)
		add_child(arrow)
		_turns.append(arrow)
		_keys.append("")
		var l := Parts.Lamp.new("#7dff8a", 0.14, 6.0)
		l.position = Vector3(x + _w * 0.5 - 0.14, CARD + 0.56, 0.1)
		add_child(l)
		_lamps.append(l)
	var list: Array[Piece] = []
	for c: Array in lv.tray:
		var holder := wheel(int(c[0]))
		var p := add_piece(holder, int(c[0]), 1.15, 0.5)
		p.spin_free = true
		var tag := Kit.once("camtag", func(k: Kit) -> void:
			k.mat("gold").box(Vector3(0, 0, -0.06), Vector3(1.62, 0.86, 0.06), 0.05)
			k.mat("plain:#1f1a26").box(Vector3(0, 0, -0.02), Vector3(1.5, 0.74, 0.06), 0.03))
		tag.position = Vector3(0, -1.36, 2.2)
		tag.scale = Vector3.ONE * 1.45
		tag.add_child(line(p.kind, p.kind, 0, 1.26, 0.44, 0.06, "#d9c9ab", true))
		tag.get_child(-1).position.z = 0.05
		p.add_child(tag)
		p.set_meta("tag", tag)
		p.set_meta("turn", int(c[1]))
		list.append(p)
	lay_out(list, 1.0)      # each stands on its card


## Who stands on the rods.
static func figure(skin: String, i: int) -> Node3D:
	return Kit.once("fig%s%d" % [skin, i], func(k: Kit) -> void:
		if skin == "cups":
			k.mat(["#e8604c", "#4fb3c9", "gold", "#8bbf4d"][i % 4])
			k.lathe([Vector2(0, 0), Vector2(0.2, 0.0), Vector2(0.34, 0.2), Vector2(0.38, 0.5), Vector2(0.33, 0.5), Vector2(0.28, 0.24), Vector2(0, 0.2)], 24, true)
			k.torus(Vector3(0.42, 0.28, 0), 0.13, 0.045)
			k.mat("#8a4a22").post(0.33, 0.33, 0.38, 0.42, 0.01)
			return
		var c: String = ["#ee8434", "#9aa4b4", "#f5e3c4", "#6f7fd0"][i % 4]
		k.mat(["#3f7f74", "#b0475a", "#4a5fa8", "gold"][i % 4]).post(0.32, 0.16, 0.0, 0.42, 0.04)
		k.mat(c).ball(Vector3(0, 0.62, 0), 0.29, Vector3(1.05, 0.95, 0.95))
		match i % 4:
			0:   # the fox
				for s: float in [-1.0, 1.0]:
					k.put(Vector3(0.17 * s, 0.82, 0), Basis(Vector3.BACK, -0.3 * s)).post(0.12, 0.01, 0.0, 0.28)
				k.put(Vector3.ZERO).mat("#fff2dc").ball(Vector3(0, 0.54, 0.16), 0.16)
			1:   # the mouse
				for s: float in [-1.0, 1.0]:
					k.disc(0.0001, 0, 0.001)
					k.ball(Vector3(0.24 * s, 0.86, 0), 0.17, Vector3(1, 1, 0.4))
				k.mat("#f3b7b7")
				for s: float in [-1.0, 1.0]:
					k.ball(Vector3(0.24 * s, 0.86, 0.05), 0.11, Vector3(1, 1, 0.4))
			2:   # the hare
				for s: float in [-1.0, 1.0]:
					k.ball(Vector3(0.13 * s, 1.08, 0), 0.1, Vector3(1, 2.8, 0.6))
			3:   # the owl
				k.mat("cream")
				for s: float in [-1.0, 1.0]:
					k.ball(Vector3(0.12 * s, 0.66, 0.2), 0.13, Vector3(1, 1, 0.5))
				k.mat(c)
				for s: float in [-1.0, 1.0]:
					k.put(Vector3(0.18 * s, 0.84, 0), Basis(Vector3.BACK, -0.5 * s)).post(0.07, 0.01, 0.0, 0.18)
				k.put(Vector3.ZERO)
		k.mat("#1d1715")
		for s: float in [-1.0, 1.0]:
			k.ball(Vector3(0.11 * s, 0.67, 0.25), 0.045)
		k.ball(Vector3(0, 0.57, 0.31), 0.04))


func _want(i: int, a: float) -> float:
	return lift(int(lv.rods[i].cam), a + int(lv.rods[i].turn) * PI / 2)


func _right(i: int) -> bool:
	var p: Piece = on[i]
	if p == null or p.kind != int(lv.rods[i].cam):
		return false
	return not lv.get("spin", false) or _same(p.kind, int(p.get_meta("turn")), int(lv.rods[i].turn))


static func _same(cam: int, a: int, b: int) -> bool:
	return posmod(a - b, 2 if cam == 2 else 4) == 0 or cam == 0


func picked(p: Piece) -> void:
	if p.slot != null:
		remember()
		p.set_meta("told", true)
		on[p.slot] = null
		p.slot = null


## The rod a finger is nearest to, or -1.
func _under(q: Vector2) -> int:
	var best := -1
	var near := 1.5
	for i in _x.size():
		var d := q.distance_to(Vector2(_x[i], Y))
		if d < near:
			near = d
			best = i
	return best


func drop(p: Piece, q: Vector2) -> bool:
	var best := _under(q)
	if best < 0:
		p.remove_meta("told")
		return false
	if not p.has_meta("told"):
		remember()
	p.remove_meta("told")
	_put(p, best)
	Snd.play("clunk")
	if _right(best): Snd.note(4 + best, "bell")
	check()
	return true


func _put(p: Piece, i: int) -> void:
	if p.slot != null:
		on[p.slot] = null
	if on[i]:
		(on[i] as Piece).rest()
	on[i] = p
	p.slot = i
	p.size = 1.0
	p.place(Vector3(_x[i], Y, 0))


func tap_piece(p: Piece) -> void:
	if p.slot != null and lv.get("spin", false):
		remember()
		p.set_meta("turn", posmod(int(p.get_meta("turn")) + 1, 4))
		Snd.play("ratchet")
		if _right(p.slot): Snd.note(4 + int(p.slot), "bell")
		check()
	else:
		super(p)


func solved_now() -> bool:
	return range(on.size()).all(_right)


func save_state() -> Variant:
	return pieces.map(func(p: Piece) -> Array: return [p.slot, p.get_meta("turn")])


func load_state(v: Variant) -> void:
	for i in on.size():
		on[i] = null
	for i in pieces.size():
		pieces[i].rest()
		pieces[i].set_meta("turn", v[i][1])
		if v[i][0] != null:
			_put(pieces[i], v[i][0])


func hint() -> Dictionary:
	for i in on.size():
		if _right(i):
			continue
		var want := int(lv.rods[i].cam)
		if on[i] and (on[i] as Piece).kind == want:
			var c: Piece = on[i]
			return {from = c.position, run = func() -> void: tap_piece(c)}
		for p in pieces:
			if p.kind == want and (p.slot == null or not _right(p.slot)):
				return {from = p.position, to = Vector3(_x[i], Y, 0), run = func() -> void:
					remember()
					_put(p, i)
					check()}
	return {}


func tick(dt: float) -> void:
	_a += dt * (1.9 if done else 1.5)
	for i in _x.size():
		var p: Piece = on[i]
		var goal := -0.12
		if p and not p.held:
			var turn := int(p.get_meta("turn")) * PI / 2
			p.body.rotation.z = lerp_angle(p.body.rotation.z, -(_a + turn), 1.0 - exp(-dt * 25.0))
			goal = lift(p.kind, _a + turn)
		_h[i] = ease_to(_h[i], goal, dt, 22.0)
		_rods[i].position = Vector3(_x[i], Y + BASE + 0.13 + _h[i] * LIFT, 0)
		_figs[i].rotation.y = sin(_a * 2.0 + i) * 0.3 * (1.0 if p else 0.0)
		var right := _right(i)
		_lamps[i].on = right
		_rings[i].visible = p == null and not done
		Parts.shine(_rings[i], 0.55 + 0.25 * sin(t * 3.0 + i))
		# the white bead runs along the wanted line, as high as the dancer should be
		var from: float = FROM[int(lv.rods[i].cam)]
		var u := fposmod((_a + int(lv.rods[i].turn) * PI / 2 - from) / TAU, 1.0)
		_beads[i].position = Vector3(_x[i] + (u - 0.5) * (_w - 0.62), CARD + (_want(i, _a) - 0.5) * HILL, 0.2)
		var there: Piece = p
		for h: Piece in held.values():
			if _under(Vector2(h.goal.x, h.goal.y)) == i: there = h
		_draw(i, there)
		_turns[i].visible = p != null and not _right(i) and p.kind == int(lv.rods[i].cam) and not done
		_turns[i].rotation.z = -0.3 * maxf(0.0, sin(t * 4.0))
	for p in pieces:
		(p.get_meta("tag") as Node3D).visible = p.slot == null and not done
	if not done:
		for p in pieces:
			if p.slot == null:
				p.body.rotation.z = lerp_angle(p.body.rotation.z, sin(t + p.home.x) * 0.1, 0.1)


func _draw(i: int, p: Piece) -> void:
	var cam := int(lv.rods[i].cam)
	# another wheel altogether shows the picture from its own card
	var ahead := posmod(int(p.get_meta("turn")) - int(lv.rods[i].turn), 4) if p and p.kind == cam else 0
	var key := "%d %d" % [p.kind, ahead] if p else ""
	if key == _keys[i]: return
	_keys[i] = key
	if _mine[i]: _mine[i].queue_free()
	_mine[i] = null
	if p == null: return
	_mine[i] = line(p.kind, p.kind, ahead, _w - 0.62, HILL, 0.066, COL[p.kind])
	_mine[i].position = Vector3(_x[i], CARD, 0.13)
	add_child(_mine[i])


func finish() -> void:
	Snd.play("whirr")
