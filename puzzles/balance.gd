extends Puzzle
## A mobile of beams. Hang a weight on every hook so that all the beams hang level.
## lv.beams: [{at: [x, y] (the first only), arms: [[offset, what, value, drop]]}] what: "w" a
## fixed weight, "h" an empty hook, "b" another beam. lv.tray: weights. lv.sol: weight per hook.

const U := 0.72

var tilt: Array[float] = []
var speed: Array[float] = []
var hooks: Array[Dictionary] = []     # {beam, arm, piece, node, ring, at}
var _beams: Array[Node3D] = []
var _ropes: Array = []
var _weights: Array = []
var _lamps: Array[Parts.Lamp] = []


static func big(w: int) -> float:
	return 0.24 + 0.062 * w


static func weight(w: int, fixed := false) -> MeshInstance3D:
	return Kit.once("weight%d%s" % [w, fixed], func(k: Kit) -> void:
		var r := big(w)
		k.mat("iron" if fixed else Parts.SEVEN[(w - 1) % 7])
		k.post(r * 1.12, r * 0.86, -r * 1.0, r * 0.72, 0.09, 26)
		k.mat("brass").torus(Vector3(0, r * 0.72 + 0.1, 0), 0.11, 0.035, Vector3.BACK, 16)
		k.post(r * 0.35, r * 0.3, r * 0.7, r * 0.7 + 0.05, 0.02)
		# as many studs as it is heavy
		k.mat("cream" if fixed else "#fff6df")
		var rows: Array = [[], [1], [2], [2, 1], [2, 2], [2, 1, 2], [3, 3], [2, 3, 2], [3, 2, 3], [3, 3, 3]][w]
		for y in rows.size():
			for x: int in rows[y]:
				var p := Vector2((x - (rows[y] - 1) * 0.5) * 0.17, ((rows.size() - 1) * 0.5 - y) * 0.17 - r * 0.12)
				var rr := r * lerpf(1.12, 0.86, (p.y + r) / (r * 1.72))
				k.bolt(Vector3(p.x, p.y, sqrt(maxf(0.01, rr * rr - p.x * p.x)) - 0.01), 0.062))


func build() -> void:
	var n := 0
	for b: Dictionary in lv.beams:
		tilt.append(0.0)
		speed.append(0.0)
		var wide := 0.0
		for a: Array in b.arms:
			wide = maxf(wide, absf(a[0]))
		var beam := Kit.once("beam%s" % wide, func(k: Kit) -> void:
			k.mat("copper").prism([Vector2(-wide * U - 0.16, -0.06), Vector2(0, -0.13), Vector2(wide * U + 0.16, -0.06), Vector2(wide * U + 0.16, 0.06), Vector2(0, 0.2), Vector2(-wide * U - 0.16, 0.06)], -0.09, 0.09, 0.03)
			k.mat("cream")
			for i in range(1, int(wide) + 1):
				for s: float in [-1.0, 1.0]:
					k.bolt(Vector3(i * U * s, 0, 0.09), 0.05)
			k.mat("gold").disc(0.19, -0.13, 0.15, 0.04))
		add_child(beam)
		_beams.append(beam)
		var ropes := []
		var ws := []
		for a: Array in b.arms:
			var r := Parts.rope(0.03, "#d8b98a")
			add_child(r)
			ropes.append(r)
			var w: Node3D = null
			if a[1] == "w":
				w = weight(int(a[2]), true)
				add_child(w)
			elif a[1] == "h":
				w = Kit.once("hook", func(k: Kit) -> void:
					k.mat("gold").torus(Vector3(0, -0.08, 0), 0.13, 0.04, Vector3.BACK, 18))
				add_child(w)
				var ring := Parts.ring(1.0)
				add_child(ring)
				hooks.append({beam = n, arm = ws.size(), piece = null, node = w, ring = ring, at = Vector2.ZERO})
			ws.append(w)
		_ropes.append(ropes)
		_weights.append(ws)
		var lamp := Parts.Lamp.new("#7dff8a", 0.11, 6.0)
		add_child(lamp)
		_lamps.append(lamp)
		n += 1
	var top: Array = lv.beams[0].at
	var post := Kit.once("mobilepost", func(k: Kit) -> void:
		k.mat("darkwood").box(Vector3(0, 0.62, -0.3), Vector3(1.5, 0.22, 0.6), 0.05)
		k.mat("brass").tube([Vector3(0, 0.6, 0), Vector3(0, 0.05, 0)], 0.045)
		k.disc(0.09, -0.02, 0.2, 0.03))
	post.position = Vector3(top[0], top[1], 0)
	add_child(post)
	var list: Array[Piece] = []
	for w: float in lv.tray:
		var p := add_piece(weight(int(w)), int(w), big(int(w)) + 0.12)
		list.append(p)
	lay_out(list, 0.3)
	for i in 200:
		_swing(0.03, true)


func _load(b: int) -> float:
	var s := 0.0
	var i := 0
	for a: Array in lv.beams[b].arms:
		s += _heavy(b, i, a)
		i += 1
	return s


func _heavy(b: int, i: int, a: Array) -> float:
	if a[1] == "w":
		return a[2]
	if a[1] == "b":
		return _load(int(a[2]))
	for h in hooks:
		if h.beam == b and h.arm == i and h.piece:
			return (h.piece as Piece).kind
	return 0.0


func _pull(b: int) -> float:
	var s := 0.0
	var i := 0
	for a: Array in lv.beams[b].arms:
		s += float(a[0]) * _heavy(b, i, a)
		i += 1
	return s


func _swing(dt: float, still := false) -> void:
	for b in tilt.size():
		var goal := clampf(-_pull(b) * 0.055, -0.34, 0.34)
		if still or done:
			tilt[b] = lerpf(tilt[b], goal, 0.2)
			speed[b] = 0.0
		else:
			speed[b] += ((goal - tilt[b]) * 42.0 - speed[b] * 3.6) * dt
			tilt[b] += speed[b] * dt
	var top: Array = lv.beams[0].at
	_hang(0, Vector2(top[0], top[1]), dt)


func _hang(b: int, at: Vector2, dt: float) -> void:
	_beams[b].position = Vector3(at.x, at.y, 0)
	_beams[b].rotation.z = tilt[b]
	_lamps[b].position = Vector3(at.x, at.y, 0.2)
	_lamps[b].on = absf(_pull(b)) < 0.01 and _load(b) > 0.0 and not hooks.any(func(h: Dictionary) -> bool: return h.beam == b and h.piece == null)
	var i := 0
	for a: Array in lv.beams[b].arms:
		var end := at + Vector2.from_angle(tilt[b]) * float(a[0]) * U
		var low := end - Vector2(0, a[3])
		Parts.span(_ropes[b][i], Vector3(end.x, end.y, 0.02), Vector3(low.x, low.y, 0.02))
		if a[1] == "b":
			_hang(int(a[2]), low, dt)
		elif a[1] == "w":
			(_weights[b][i] as Node3D).position = Vector3(low.x, low.y - big(int(a[2])) * 0.72 - 0.12, 0.05)
		else:
			(_weights[b][i] as Node3D).position = Vector3(low.x, low.y, 0.02)
			for h in hooks:
				if h.beam == b and h.arm == i:
					h.at = low
					(h.ring as Node3D).position = Vector3(low.x, low.y - 0.12, 0.3)
					if h.piece:
						var p: Piece = h.piece
						if not p.held:
							p.goal = Vector3(low.x, low.y - big(p.kind) * 0.72 - 0.2, 0.05)
							if p.position.distance_to(p.goal) < 0.4:
								p.position = p.goal
		i += 1


func picked(p: Piece) -> void:
	if p.slot != null:
		remember()
		p.set_meta("told", true)
		hooks[p.slot].piece = null
		p.slot = null


func drop(p: Piece, q: Vector2) -> bool:
	var best := -1
	var near := 1.1
	for i in hooks.size():
		var d := minf((hooks[i].at as Vector2).distance_to(q), (hooks[i].at as Vector2).distance_to(q + Vector2(0, big(p.kind))))
		if d < near:
			near = d
			best = i
	if not p.has_meta("told") and best >= 0:
		remember()
	p.remove_meta("told")
	if best < 0:
		return false
	_put(p, best)
	Snd.play("clunk", 1.3 - int(p.kind) * 0.07)
	check()
	return true


func _put(p: Piece, i: int) -> void:
	if p.slot != null:
		hooks[p.slot].piece = null
	if hooks[i].piece:
		(hooks[i].piece as Piece).rest()
	hooks[i].piece = p
	p.slot = i
	p.size = 1.0


func solved_now() -> bool:
	for h in hooks:
		if h.piece == null:
			return false
	for b in tilt.size():
		if absf(_pull(b)) > 0.01:
			return false
	return true


func save_state() -> Variant:
	return pieces.map(func(p: Piece) -> Variant: return p.slot)


func load_state(v: Variant) -> void:
	for h in hooks:
		h.piece = null
	for i in pieces.size():
		pieces[i].rest()
	for i in pieces.size():
		if v[i] != null:
			_put(pieces[i], v[i])


func hint() -> Dictionary:
	for i in hooks.size():
		var want := int(lv.sol[i])
		if hooks[i].piece and (hooks[i].piece as Piece).kind == want:
			continue
		for p in pieces:
			if p.kind == want and (p.slot == null or int(lv.sol[p.slot]) != want):
				return {from = p.position, to = (hooks[i].node as Node3D).position, run = func() -> void:
					remember()
					_put(p, i)
					check()}
	return {}


func tick(dt: float) -> void:
	_swing(dt)
	for h in hooks:
		var r: MeshInstance3D = h.ring
		r.visible = h.piece == null and not done
		Parts.shine(r, 0.5 + 0.3 * sin(t * 3.0) + (0.5 if not held.is_empty() else 0.0))


func poke(f: Finger) -> bool:
	for b in _beams.size():
		if f.on(0.0).distance_to(Vector2(_beams[b].position.x, _beams[b].position.y)) < 1.5:
			tilt[b] += 0.3
			Snd.play("squeak")
			return true
	return false


func finish() -> void:
	Snd.play("ding")
