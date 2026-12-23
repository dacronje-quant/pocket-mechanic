extends Puzzle
## Shaped wheels turn under rods, and the rods lift whatever stands on them. Give every rod
## the wheel that makes its dancer follow the wavy line. lv: {rods: [{cam, turn}], tray: [cam...],
## skin: "stage" or "cups", spin: true when a tap may turn a wheel by a quarter}

const CAMS := ["round", "egg", "bean", "clover", "snail", "square"]
const COL := ["#fff1d0", "#e8604c", "#4fb3c9", "#8bbf4d", "#b07ad0", "#f0913c"]
const Y := -0.75
const BASE := 0.62
const LIFT := 0.62

var on: Array = []           # the piece on each rod
var _x: Array[float] = []
var _rods: Array[Node3D] = []
var _figs: Array[Node3D] = []
var _dots: Array[MultiMeshInstance3D] = []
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
		k.mat("cream")
		k.bolt(Vector3(0, BASE * 0.72, 0.16), 0.07))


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
			k.mat("steel").post(0.07, 0.07, 0.1, 1.75, 0.02, 12)
			k.mat("brass").disc(0.13, -0.12, 0.12, 0.03, 18)
			k.box(Vector3(0, 0.1, 0), Vector3(0.12, 0.2, 0.16), 0.03)
			k.mat("darkwood").post(0.42, 0.38, 1.7, 1.82, 0.03, 22))
		add_child(rod)
		_rods.append(rod)
		var fig := figure(lv.skin, i)
		rod.add_child(fig)
		fig.position.y = 1.82
		_figs.append(fig)
		add_child(Kit.once("camwindow%s" % _w, func(k: Kit) -> void:
			k.mat("plain:#1f1a26").box(Vector3(0, 1.98, -0.42), Vector3(_w - 0.35, 2.3, 0.08), 0.03)))
		get_child(-1).position.x = x
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = Kit.once("wavedot", func(k: Kit) -> void: k.mat("glow:#ffd35c").ball(Vector3.ZERO, 0.05, Vector3.ONE, 5, 8), false).mesh
		mm.instance_count = 34
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.position = Vector3(x, 0, -0.3)
		add_child(mi)
		_dots.append(mi)
		var l := Parts.Lamp.new("#7dff8a", 0.12, 6.0)
		l.position = Vector3(x, 3.38, -0.2)
		add_child(l)
		_lamps.append(l)
	var list: Array[Piece] = []
	for c: Array in lv.tray:
		var holder := wheel(int(c[0]))
		var p := add_piece(holder, int(c[0]), 0.85, 0.62)
		p.spin_free = true
		p.set_meta("turn", int(c[1]))
		list.append(p)
	lay_out(list, 0.4)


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


func drop(p: Piece, q: Vector2) -> bool:
	var best := -1
	var near := 1.5
	for i in _x.size():
		var d := q.distance_to(Vector2(_x[i], Y))
		if d < near:
			near = d
			best = i
	if best < 0:
		p.remove_meta("told")
		return false
	if not p.has_meta("told"):
		remember()
	p.remove_meta("told")
	_put(p, best)
	Snd.play("clunk")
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
		# the line it should follow runs past from right to left; the dancer is in the middle
		var mm := _dots[i].multimesh
		var half := (_w - 0.5) * 0.5
		for d in mm.instance_count:
			var u := (float(d) / (mm.instance_count - 1)) * 2.0 - 1.0
			var y := Y + BASE + 0.13 + _want(i, _a + u * 2.4) * LIFT + 1.82 + 0.62
			mm.set_instance_transform(d, Transform3D(Basis().scaled(Vector3.ONE * (1.7 if absf(u) < 0.05 else 1.0)), Vector3(u * half, y, 0)))
	if not done:
		for p in pieces:
			if p.slot == null:
				p.body.rotation.z = lerp_angle(p.body.rotation.z, sin(t + p.home.x) * 0.1, 0.1)


func finish() -> void:
	Snd.play("whirr")
