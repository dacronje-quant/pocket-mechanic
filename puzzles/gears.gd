extends Puzzle
## Put gears on the empty axles so the power reaches every output.
## lv.pegs: [x, y, front teeth, back teeth] (0: empty axle, -1: nothing fits in that layer)
## lv.tray: [front, back] teeth; lv.sol: {peg: tray index}; lv.power: the driving peg;
## lv.out: [{peg, what, dir, speed}] dir and speed are optional wishes.

const Z := [0.0, -0.33]
const PAINTS := ["#e8604c", "gold", "#4fb3c9", "#8bbf4d", "#b07ad0", "#f0913c", "#e87ba4"]

class Shaft:
	var at: Vector2
	var teeth := [0, 0]
	var fixed := false
	var node: Node3D
	var piece: Piece
	var spin := 0.0       # turns for each turn of the driver
	var angle := 0.0
	var live := false

var shafts: Array[Shaft] = []
var outs: Array[Dictionary] = []
var jam := false
var _was: Dictionary[Shaft, bool] = {}   # what was turning a moment ago
var run := 0.0
var _jam_t := 0.0
var _pegs: Array[Node3D] = []
var _rings: Array[MeshInstance3D] = []


static func paint_of(teeth: int) -> String:
	return {8: "#e8604c", 10: "#f0913c", 12: "gold", 14: "#8bbf4d", 16: "#4fb3c9", 20: "#b07ad0", 24: "#e87ba4"}.get(teeth, "brass")


static func stack(front: int, back: int, paint := "") -> Node3D:
	var n := Node3D.new()
	if front > 0:
		n.add_child(Parts.gear(front, paint if paint != "" else paint_of(front)))
	if back > 0:
		var g := Parts.gear(back, paint if paint != "" else paint_of(back))
		g.position.z = Z[1]
		n.add_child(g)
	return n


func build() -> void:
	var i := 0
	for p: Array in lv.pegs:
		var s := Shaft.new()
		s.at = Vector2(p[0], p[1])
		s.fixed = int(p[2]) > 0 or int(p[3] if p.size() > 3 else 0) > 0
		if s.fixed:
			s.teeth = [int(p[2]), int(p[3] if p.size() > 3 else 0)]
			s.node = stack(s.teeth[0], s.teeth[1], "copper" if i == int(lv.power) else "steel")
			s.node.position = Vector3(s.at.x, s.at.y, 0)
			add_child(s.node)
		else:
			var peg := Parts.peg()
			peg.position = Vector3(s.at.x, s.at.y, 0)
			add_child(peg)
			_pegs.append(peg)
			var ring := Parts.glow(Color(1, 0.8, 0.35, 0.9), 1.5)
			(ring.material_override as ShaderMaterial).set_shader_parameter("ring", 1.0)
			ring.position = peg.position + Vector3(0, 0, 0.2)
			add_child(ring)
			_rings.append(ring)
		shafts.append(s)
		i += 1
	var list: Array[Piece] = []
	for g: Array in lv.tray:
		var big := maxi(g[0], g[1])
		var pc := add_piece(stack(g[0], g[1]), g, Parts.gear_r(big) + 0.1, 0.8)
		pc.spin_free = true
		list.append(pc)
	lay_out(list, 0.5)
	_crank(shafts[int(lv.power)])
	for o: Dictionary in lv.out:
		_out(o)
	_work_out()


## The driving gear wears a little steam motor, so one sees where power begins.
func _crank(s: Shaft) -> void:
	var m := Kit.once("motor", func(k: Kit) -> void:
		k.mat("copper").disc(0.34, 0.18, 0.44, 0.06)
		k.mat("glow:#ffb347").disc(0.2, 0.4, 0.5, 0.04)
		k.mat("brass")
		for b in 6:
			k.bolt(Vector3(cos(TAU * b / 6) * 0.27, sin(TAU * b / 6) * 0.27, 0.44), 0.035))
	m.position = Vector3(s.at.x, s.at.y, 0)
	add_child(m)


func _out(o: Dictionary) -> void:
	var s := shafts[int(o.peg)]
	var n := Node3D.new()
	n.position = Vector3(s.at.x, s.at.y, 0.22)
	add_child(n)
	var what: String = o.what
	var d := o.duplicate()
	d.shaft = s
	d.node = n
	d.ok = false
	n.add_child(Kit.once("out" + what, _out_shape.bind(what)))
	if o.has("dir") or o.has("speed"):
		var ghost := Node3D.new()
		ghost.position = Vector3(s.at.x, s.at.y, 0.2)
		add_child(ghost)
		var a := Kit.once("arrows", func(k: Kit) -> void:
			k.mat("glow:#fff0c0")
			for h in 2:
				var line := PackedVector3Array()
				for i in 12:
					var an := PI * h + 1.9 * i / 11.0
					line.append(Vector3(cos(an), sin(an), 0))
				k.tube(line, 0.05, 6)
				var e := PI * h + 1.95
				k.put(Vector3(cos(e), sin(e), 0), Basis(Vector3.BACK, e))
				k.prism([Vector2(-0.17, -0.05), Vector2(0.17, -0.05), Vector2(0, 0.24)], -0.05, 0.05, 0.02)
				k.put(Vector3.ZERO))
		a.scale = Vector3.ONE * (maxf(Parts.gear_r(maxi(s.teeth[0], s.teeth[1])), 0.7) + 0.3)      # wide enough to be seen round a fan without its gear
		a.scale.z = 1.0
		if int(o.get("dir", 1)) < 0:
			a.scale.x *= -1.0
		ghost.add_child(a)
		d.ghost = ghost
	outs.append(d)


static func _out_shape(k: Kit, what: String) -> void:
	match what:
		"hands", "hand":
			k.mat("cream").disc(0.62, 0.0, 0.06, 0.02, 40)
			k.mat("#2c2320")
			for i in 12:
				var d := Vector2.from_angle(TAU * i / 12)
				k.box(Vector3(d.x * 0.52, d.y * 0.52, 0.07), Vector3(0.05, 0.05, 0.02), 0.005)
			k.mat("#c8443a")
			k.prism([Vector2(-0.06, -0.12), Vector2(0.06, -0.12), Vector2(0.035, 0.38), Vector2(0, 0.52), Vector2(-0.035, 0.38)], 0.08, 0.12, 0.01)
			k.mat("brass").disc(0.09, 0.06, 0.16, 0.02)
		"fan":
			k.mat("#f3e6c8")
			for i in 4:
				k.put(Vector3(0, 0, 0.1), Basis(Vector3.BACK, TAU * i / 4) * Basis(Vector3.UP, 0.35))
				var p := PackedVector2Array()
				for j in 16:
					var a := TAU * j / 16
					p.append(Vector2(cos(a) * 0.2, 0.45 + sin(a) * 0.32))
				k.prism(p, -0.02, 0.02, 0.01)
			k.put(Vector3.ZERO)
			k.mat("#c8443a").disc(0.17, 0.0, 0.24, 0.05)
		"star":
			k.mat("glow:#ffd76b")
			var st := PackedVector2Array()
			for i in 10:
				st.append(Vector2.from_angle(TAU * i / 10 + PI / 2) * (0.5 if i % 2 == 0 else 0.24))
			k.prism(st, 0.0, 0.14, 0.05)
		"face":
			k.mat("cream").disc(0.7, 0.0, 0.07, 0.02, 44)
			k.mat("gold").torus(Vector3(0, 0, 0.05), 0.72, 0.06, Vector3.BACK, 44)
			k.mat("#2b3552")
			for i in 12:
				var d := Vector2.from_angle(TAU * i / 12)
				k.put(Vector3(d.x * 0.57, d.y * 0.57, 0.08), Basis(Vector3.BACK, TAU * i / 12))
				k.box(Vector3.ZERO, Vector3(0.12, 0.04, 0.02), 0.005)
			k.put(Vector3.ZERO)
			k.prism([Vector2(-0.06, -0.14), Vector2(0.06, -0.14), Vector2(0.03, 0.4), Vector2(0, 0.55), Vector2(-0.03, 0.4)], 0.09, 0.13, 0.01)
			k.mat("gold").disc(0.09, 0.06, 0.18, 0.02)


func _at(i: int) -> Vector3:
	return Vector3(shafts[i].at.x, shafts[i].at.y, 0)


## Which gears turn, how fast and which way; or a jam.
func _work_out() -> void:
	_was.clear()
	for s in shafts:
		if s.live:
			_was[s] = true
		s.live = false
		s.spin = 0.0
	jam = false
	var first := shafts[int(lv.power)]
	first.live = true
	first.spin = float(lv.get("turn", 1))
	var todo: Array[Shaft] = [first]
	while not todo.is_empty():
		var a: Shaft = todo.pop_back()
		for b in shafts:
			if b == a:
				continue
			for l in 2:
				if a.teeth[l] <= 0 or b.teeth[l] <= 0:
					continue
				var d := a.at.distance_to(b.at)
				if absf(d - Parts.gear_r(a.teeth[l] + b.teeth[l])) > 0.09:
					continue
				var sp: float = -a.spin * a.teeth[l] / float(b.teeth[l])
				if not b.live:
					b.live = true
					b.spin = sp
					if not b.node or not _was.has(b):
						b.angle = _mesh(a, b, l)
					todo.append(b)
				elif absf(b.spin - sp) > 0.01:
					jam = true
	if jam:
		for s in shafts:
			s.spin = 0.0
	for o in outs:
		var s: Shaft = o.shaft
		o.ok = s.live and not jam
		if o.has("dir") and signf(s.spin) != signf(float(o.dir)):
			o.ok = false
		if o.has("speed") and absf(absf(s.spin) - float(o.speed)) > 0.02:
			o.ok = false


func _fits(i: int, g: Array) -> bool:
	var s := shafts[i]
	for j in shafts.size():
		if j == i:
			continue
		var b := shafts[j]
		for l in 2:
			if g[l] <= 0:
				continue
			var d := s.at.distance_to(b.at)
			if b.teeth[l] > 0 and d < Parts.gear_r(g[l] + b.teeth[l]) - 0.09:
				return false
			# nor may it lean on somebody's axle
			if d < Parts.gear_r(g[l]) + 0.12:
				return false
	return true


func _seat(p: Piece, i: int) -> void:
	_lift(p)
	var s := shafts[i]
	if s.piece:
		var old := s.piece
		_lift(old)
		old.rest()
	s.piece = p
	s.teeth = [int(p.kind[0]), int(p.kind[1])]
	p.slot = i
	p.size = 1.0
	p.place(_at(i))
	# let the teeth fall into the gaps of a neighbour
	for b in shafts:
		for l in 2:
			if b != s and b.teeth[l] > 0 and s.teeth[l] > 0 and absf(s.at.distance_to(b.at) - Parts.gear_r(s.teeth[l] + b.teeth[l])) < 0.09 and (b.fixed or b.live):
				s.angle = _mesh(b, s, l)
				return


static func _mesh(a: Shaft, b: Shaft, l: int) -> float:
	var dir := (b.at - a.at).angle()
	var na: int = a.teeth[l]
	var nb: int = b.teeth[l]
	var pa := (dir - a.angle) * na / TAU
	var phase := pa - floorf(pa)
	return dir + PI - TAU / nb * (0.5 - phase)


func _lift(p: Piece) -> void:
	if p.slot != null:
		var s := shafts[p.slot]
		s.piece = null
		s.teeth = [0, 0]
		p.slot = null


func picked(p: Piece) -> void:
	if p.slot != null:
		remember()
		p.set_meta("told", true)
		_lift(p)
		_work_out()


func drop(p: Piece, q: Vector2) -> bool:
	var best := -1
	var near := 1.0
	for i in shafts.size():
		if not shafts[i].fixed and shafts[i].at.distance_to(q) < near:
			near = shafts[i].at.distance_to(q)
			best = i
	if best < 0:
		p.remove_meta("told")
		_work_out()
		return false
	if not p.has_meta("told"):
		remember()
	p.remove_meta("told")
	var old := shafts[best].teeth
	shafts[best].teeth = [0, 0]
	if not _fits(best, p.kind):
		shafts[best].teeth = old
		_work_out()
		return false
	_seat(p, best)
	_work_out()
	Snd.play("clunk", 1.15 - Parts.gear_r(maxi(p.kind[0], p.kind[1])) * 0.18)
	if jam:
		_jam_t = 1.2
		Snd.play("nuhUh")
	elif shafts[best].live:
		Snd.play("ratchet")
	check()
	return true


func solved_now() -> bool:
	if jam:
		return false
	return outs.all(func(o: Dictionary) -> bool: return o.ok)


func save_state() -> Variant:
	return pieces.map(func(p: Piece) -> Variant: return p.slot)


func load_state(v: Variant) -> void:
	for p in pieces:
		_lift(p)
	for i in pieces.size():
		if v[i] == null:
			pieces[i].rest()
		else:
			_seat(pieces[i], v[i])
	_work_out()


func hint() -> Dictionary:
	for key: String in lv.sol:
		var i := int(key)
		var want: Array = lv.tray[lv.sol[key]]
		if shafts[i].piece and shafts[i].piece.kind == want:
			continue
		if shafts[i].piece:
			var bad := shafts[i].piece
			return {from = bad.position, to = bad.home, run = func() -> void:
				remember()
				_lift(bad); bad.rest(); _work_out(); check()}
		for p in pieces:
			if p.kind == want and (p.slot == null or not (lv.sol.has(str(p.slot)) and lv.tray[lv.sol[str(p.slot)]] == want)):
				# something in the way that does not belong there?
				var s := shafts[i]
				if not _fits(i, want):
					for q in pieces:
						if q.slot != null and q != p and (not lv.sol.has(str(q.slot)) or lv.tray[lv.sol[str(q.slot)]] != q.kind):
							return {from = q.position, to = q.home, run = func() -> void:
								remember()
								_lift(q); q.rest(); _work_out(); check()}
				return {from = p.position, to = _at(i), run = func() -> void: drop(p, s.at)}
	for q in pieces:
		if q.slot != null and not lv.sol.has(str(q.slot)):
			return {from = q.position, to = q.home, run = func() -> void:
				remember()
				_lift(q); q.rest(); _work_out(); check()}
	return {}


func tick(dt: float) -> void:
	run += dt
	_jam_t = maxf(0.0, _jam_t - dt)
	var pace := dt * (1.5 if done else 0.9)
	for i in shafts.size():
		var s := shafts[i]
		s.angle += s.spin * pace
		var a := s.angle + (sin(run * 40.0) * 0.04 if jam and s.live else 0.0)
		if s.node:
			s.node.rotation.z = a
		if s.piece and not s.piece.held:
			s.piece.body.rotation.z = a
	var j := 0
	for i in shafts.size():
		if not shafts[i].fixed:
			var show := shafts[i].piece == null and not done
			_rings[j].visible = show
			(_rings[j].material_override as ShaderMaterial).set_shader_parameter("amount", (0.35 + 0.25 * sin(t * 3.0 + i)) * (2.0 if not held.is_empty() else 1.0))
			j += 1
	for o in outs:
		var s: Shaft = o.shaft
		(o.node as Node3D).rotation.z = s.angle
		if o.has("ghost"):
			var g: Node3D = o.ghost
			g.rotation.z += float(o.get("speed", 0.6)) * pace * (1.0 if int(o.get("dir", 1)) > 0 else -1.0)
			g.visible = not done
			var e := 1.0 + (0.0 if o.ok else 0.04 * sin(t * 5.0))
			g.scale = Vector3(e, e, 1)


func finish() -> void:
	Snd.play("whirr")
