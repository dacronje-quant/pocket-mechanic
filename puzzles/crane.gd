extends Puzzle
## The weights of the bell tower: pile them all up on the golden stone, one at a time, and
## never a bigger one on a smaller one. lv: {posts: [[size, ...] from below], to: post}

const H := 0.78
const LOW := -1.05
const GAP := 3.5

var on: Array = []
var _pc: Dictionary[int, Piece] = {}
var _up := -1
var _hold: Dictionary[int, int] = {}
var _rings: Array[MeshInstance3D] = []
var _hook: Node3D
var _rope: MeshInstance3D
var _n := 3
var _ghost: Array[Node3D] = []
var _bell: Node3D


func build() -> void:
	for a: Array in lv.posts:
		on.append(a.map(func(v: float) -> int: return int(v)))
		_n = maxi(_n, 0)
	_n = 0
	for a: Array in on: _n += a.size()
	add_child(Kit.once("cranebeam", func(k: Kit) -> void:
		k.mat("darkwood").box(Vector3(0, 3.62, -0.1), Vector3(10.6, 0.24, 0.3), 0.05)
		k.mat("iron")
		for i in 9: k.bolt(Vector3((i - 4) * 1.25, 3.62, 0.06), 0.05)))
	for i in 3:
		var gold: bool = i == int(lv.to)
		var base := Kit.once("stone%s" % gold, func(k: Kit) -> void:
			k.mat("gold" if gold else "#8d8798").box(Vector3(0, -0.2, 0), Vector3(3.0, 0.36, 1.1), 0.08)
			if gold:
				k.mat("glow:#ffe28a")
				k.put(Vector3(0, -0.2, 0.56))
				Parts.mark(k, 1, 0.15, 0.0, 0.03)
				k.put(Vector3.ZERO))
		base.position = Vector3(_x(i), LOW, 0.2)
		add_child(base)
		var g := Parts.ring(1.6)
		g.position = Vector3(_x(i), 2.6, 0.5)
		add_child(g)
		_rings.append(g)
	# the tower as it shall stand, only a pale shape
	for j in _n:
		var s := _n - j
		var w := _wide(s)
		var o := Kit.once("towerghost%s" % w, func(k: Kit) -> void:
			k.mat("plain:#b8963f")
			for y: float in [-1.0, 1.0]: k.box(Vector3(0, y * (H * 0.5 - 0.06), 0), Vector3(w, 0.05, 0.05), 0.0)
			for x: float in [-1.0, 1.0]: k.box(Vector3(x * (w * 0.5 - 0.025), 0, 0), Vector3(0.05, H - 0.12, 0.05), 0.0), false)
		o.position = _spot(int(lv.to), j) + Vector3(0, 0, -0.55)
		add_child(o)
		_ghost.append(o)
	for i in 3:
		for s: int in on[i]:
			var p := add_piece(_weight(s), s, 0.1)
			p.stuck = true
			_pc[s] = p
	_rope = Parts.rope(0.035, "#cbb58a")
	add_child(_rope)
	_hook = Kit.once("cranehook", func(k: Kit) -> void:
		k.mat("iron").ball(Vector3(0, 0.12, 0), 0.13)
		k.torus(Vector3(0, -0.1, 0), 0.13, 0.045))
	add_child(_hook)
	_hook.position = Vector3(0, 3.0, 0.45)
	_bell = Kit.once("towerbell", func(k: Kit) -> void:
		k.mat("gold").lathe([Vector2(0.0, 0.42), Vector2(0.16, 0.4), Vector2(0.24, 0.1), Vector2(0.42, -0.2), Vector2(0.36, -0.2), Vector2(0.0, -0.05)], 26, true)
		k.ball(Vector3(0, -0.24, 0), 0.09))
	add_child(_bell)
	_bell.visible = false
	_lay(true)


static func _x(i: int) -> float:
	return (i - 1) * GAP


func _wide(s: int) -> float:
	return 0.95 + s * (1.9 / maxf(_n, 3))


func _spot(i: int, j: int) -> Vector3:
	return Vector3(_x(i), LOW + H * (j + 0.5), 0.3)


func _weight(s: int) -> Node3D:
	var w := _wide(s)
	return Kit.once("towerweight%d_%d" % [s, _n], func(k: Kit) -> void:
		k.mat(Parts.SEVEN[[4, 2, 1, 0, 3][s - 1]])
		var a := H * 0.5 - 0.02
		k.prism([Vector2(-w * 0.5, -a), Vector2(w * 0.5, -a), Vector2(w * 0.5 - 0.1, a), Vector2(-w * 0.5 + 0.1, a)], -0.32, 0.32, 0.07)
		k.mat("iron").torus(Vector3(0, a - 0.02, 0.0), 0.13, 0.04)
		k.mat("cream")
		for d in s: k.put(Vector3((d - (s - 1) * 0.5) * 0.26, -0.04, 0.32)).disc(0.085, 0.0, 0.03, 0.01, 16)
		k.put(Vector3.ZERO))


func _lay(now := false) -> void:
	for i in 3:
		for j in on[i].size():
			var p := _pc[on[i][j]]
			var top: bool = i == _up and j == on[i].size() - 1
			p.place(Vector3(_x(i), 2.35, 0.5) if top else _spot(i, j), now)


static func _can(s: Array, a: int, b: int) -> bool:
	return a != b and not s[a].is_empty() and (s[b].is_empty() or s[b][-1] > s[a][-1])


func _post_at(q: Vector2) -> int:
	var i := clampi(roundi(q.x / GAP) + 1, 0, 2)
	return i if absf(q.x - _x(i)) < GAP * 0.5 and q.y > LOW - 0.7 else -1


func press(f: Finger) -> bool:
	var i := _post_at(f.on(0.3))
	if i < 0: return false
	if done:
		Snd.play("bong", 0.9 + i * 0.15)
		for s: int in on[i]: _pc[s].wobble()
		return true
	if _up >= 0 and _up != i:
		if _can(on, _up, i): _go(_up, i)
		else: _refuse(i)
		return true
	if _up == i:
		_up = -1
		Snd.play("clunk", 1.0, 0.6)
	elif not on[i].is_empty():
		_up = i
		_hold[f.id] = i
		Snd.play("ratchet", 1.2, 0.7)
	_lay()
	return true


## Too heavy for the small one below: it shakes its head and the crane lets the weight back down.
func _refuse(i: int) -> void:
	Snd.play("nuhUh")
	if not on[i].is_empty(): _pc[on[i][-1]].wobble()
	_up = -1
	_lay()


func slide(f: Finger) -> void:
	if _hold.has(f.id) and _up == _hold[f.id] and f.moved > 0.25:
		var q := f.on(0.6)
		_pc[on[_up][-1]].goal = Vector3(clampf(q.x, -4.6, 4.6), clampf(q.y, LOW + 0.3, 2.6), 0.75)


func release(f: Finger) -> void:
	if not _hold.has(f.id): return
	var a := _hold[f.id]
	_hold.erase(f.id)
	if f.moved > 0.25 and _up == a:
		var b := _post_at(f.on(0.3))
		if b >= 0 and _can(on, a, b): _go(a, b)
		elif b >= 0 and b != a: _refuse(b)
		else:
			_up = -1
			_lay()


func _go(a: int, b: int) -> void:
	remember()
	_up = -1
	(on[b] as Array).append(on[a].pop_back())
	_lay()
	Snd.play("clunk", 1.25 - int(on[b][-1]) * 0.15)
	check()


func solved_now() -> bool:
	return on[int(lv.to)].size() == _n


func save_state() -> Variant:
	return on.duplicate(true)


func load_state(v: Variant) -> void:
	on = v
	_up = -1
	_lay()


func hint() -> Dictionary:
	var to := int(lv.to)
	var way := Search.path(on.duplicate(true), func(s: Array) -> Array:
		var out := []
		for a in 3:
			for b in 3:
				if _can(s, a, b):
					var u := s.duplicate(true)
					(u[b] as Array).append(u[a].pop_back())
					out.append([[a, b], u])
		return out, func(s: Array) -> Variant: return str(s), func(s: Array) -> bool: return s[to].size() == _n)
	if way.is_empty(): return {}
	var a: int = way[0][0]
	var b: int = way[0][1]
	if _up >= 0 and _up != a:      # another one still hangs on the hook
		_up = -1
		_lay()
	return {from = _spot(a, on[a].size() - 1), to = _spot(b, on[b].size()), run = func() -> void: _go(a, b)}


func tick(dt: float) -> void:
	for i in 3:
		_rings[i].visible = _up >= 0 and not done and _can(on, _up, i)
		Parts.shine(_rings[i], 0.7 + 0.3 * sin(t * 5.0))
	for j in _ghost.size(): _ghost[j].visible = j >= on[int(lv.to)].size() and not done
	var goal := Vector3(_hook.position.x, 3.0, 0.45)
	if _up >= 0: goal = _pc[on[_up][-1]].position + Vector3(0, H * 0.5 + 0.12, 0)
	_hook.position = _hook.position.lerp(goal, 1.0 - exp(-dt * 16.0))
	Parts.span(_rope, _hook.position + Vector3(0, 0.12, 0), Vector3(_hook.position.x, 3.55, 0.0))
	_bell.visible = done
	if done:
		_bell.position = Vector3(_x(int(lv.to)), minf(LOW + H * _n + 0.42, 2.9), 0.35)
		_bell.rotation.z = sin(t * 7.0) * 0.4 * maxf(0.25, 1.0 - won_t * 0.2)


func finish() -> void:
	Snd.play("bong", 0.8)
	Snd.play("sparkle")
