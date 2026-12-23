extends Puzzle
## Fuses of a few colours: each colour once in every row, every column and every box.
## Pick a colour below, then touch the empty holders, or pull a fuse over.
## lv: {n, bw, bh, given: [colour or -1 per cell], sol: [colour per cell]}

var at: Array[int] = []
var hand := 0             # the colour in use
var n := 4
var s := 1.0
var mid := Vector2(0, 0.95)
var _fuse: Array[Node3D] = []
var _bins: Array[Node3D] = []
var _ring: MeshInstance3D
var _ghost: Node3D
var _drag := -1
var _bad: Array[MeshInstance3D] = []


func build() -> void:
	n = int(lv.n)
	s = 5.0 / n
	at.assign(lv.given.map(func(v: float) -> int: return int(v)))
	var bw := int(lv.bw)
	var bh := int(lv.bh)
	add_child(Kit.once("fusebox%d" % n, func(k: Kit) -> void:
		k.mat("plain:#3b332c").box(Vector3(mid.x, mid.y, -0.44), Vector3(n * s + 0.3, n * s + 0.3, 0.14), 0.05)
		for i in n * n:
			var box := (i % n) / bw + (i / n) / bh
			k.mat("plain:#8d7c67" if box % 2 else "plain:#675a4b").box(_v(i, -0.33), Vector3(s - 0.06, s - 0.06, 0.08), 0.02)
			k.mat("plain:#2a231d").box(_v(i, -0.285), Vector3(s * 0.5, s * 0.62, 0.02), 0.0)
		k.mat("gold")
		for x in range(0, n / bw + 1):
			k.box(Vector3(mid.x + (x * bw - n * 0.5) * s, mid.y, -0.26), Vector3(0.07, n * s + 0.1, 0.1), 0.02)
		for y in range(0, n / bh + 1):
			k.box(Vector3(mid.x, mid.y + (y * bh - n * 0.5) * s, -0.26), Vector3(n * s + 0.1, 0.07, 0.1), 0.02)))
	for i in n * n:
		_fuse.append(null)
		var b := Parts.glow(Color(1, 0.25, 0.15), s * 1.7)
		b.position = _v(i, 0.2)
		b.visible = false
		add_child(b)
		_bad.append(b)
		_show(i)
	for c in n:
		var f := fuse(c, false)
		f.position = Vector3((c - (n - 1) * 0.5) * 1.35, bench() + 0.62, 1.2)
		add_child(f)
		_bins.append(f)
	_ring = Parts.ring(1.7)
	add_child(_ring)


static func fuse(c: int, fixed: bool) -> MeshInstance3D:
	return Kit.once("fuse%d%s" % [c, fixed], func(k: Kit) -> void:
		k.mat("iron" if fixed else "brass").post(0.26, 0.26, -0.5, -0.32, 0.03, 18)
		k.post(0.26, 0.26, 0.32, 0.5, 0.03, 18)
		k.mat(Parts.SEVEN[c]).post(0.23, 0.23, -0.34, 0.34, 0.02, 18)
		k.mat("cream")
		Parts.mark(k, c, 0.17, 0.2, 0.07))


func _v(i: int, z := 0.0) -> Vector3:
	return Vector3(mid.x + (i % n - (n - 1) * 0.5) * s, mid.y - (i / n - (n - 1) * 0.5) * s, z)


func _show(i: int) -> void:
	if _fuse[i]:
		_fuse[i].queue_free()
		_fuse[i] = null
	if at[i] >= 0:
		var f := fuse(at[i], int(lv.given[i]) >= 0)
		f.scale = Vector3.ONE * s * 0.86
		f.position = _v(i, -0.05)
		add_child(f)
		_fuse[i] = f


func _clash(i: int) -> bool:
	if at[i] < 0:
		return false
	var bw := int(lv.bw)
	var bh := int(lv.bh)
	for j in n * n:
		if j != i and at[j] == at[i] and (j % n == i % n or j / n == i / n or ((j % n) / bw == (i % n) / bw and (j / n) / bh == (i / n) / bh)):
			return true
	return false


func press(f: Finger) -> bool:
	var q := f.on(1.2)
	for c in _bins.size():
		if q.distance_to(Vector2(_bins[c].position.x, _bins[c].position.y)) < 0.66 and not done:
			hand = c
			_drag = f.id
			Snd.play("pickUp", 0.9 + c * 0.1)
			return true
	q = f.on(0.0)
	var x := floori((q.x - mid.x) / s + n * 0.5)
	var y := floori((mid.y - q.y) / s + n * 0.5)
	if x < 0 or y < 0 or x >= n or y >= n:
		return false
	var i := y * n + x
	if done:
		if _fuse[i]: _fuse[i].scale = Vector3.ONE * s
		Snd.note(at[i] + 5, "bug", 0.5)
		return true
	if int(lv.given[i]) >= 0:
		Snd.play("click", 0.7)
		hand = at[i]
		return true
	_fill(i, -1 if at[i] == hand else hand)
	return true


func slide(f: Finger) -> void:
	if f.id != _drag or f.moved < 0.3:
		return
	if _ghost == null:
		_ghost = fuse(hand, false)
		add_child(_ghost)
	var q := f.on(HELD_Z)
	_ghost.position = Vector3(q.x, q.y + 0.2, HELD_Z)


func release(f: Finger) -> void:
	if f.id != _drag:
		return
	_drag = -1
	if _ghost:
		_ghost.queue_free()
		_ghost = null
		var q := f.on(0.0)
		var x := floori((q.x - mid.x) / s + n * 0.5)
		var y := floori((mid.y - q.y) / s + n * 0.5)
		if x >= 0 and y >= 0 and x < n and y < n and int(lv.given[y * n + x]) < 0:
			_fill(y * n + x, hand)


func _fill(i: int, c: int) -> void:
	remember()
	at[i] = c
	_show(i)
	Snd.play("clunk" if c >= 0 else "pop", 1.2)
	if _clash(i):
		Snd.play("crackle", 1.0, 0.7)
	check()


func solved_now() -> bool:
	for i in n * n:
		if at[i] != int(lv.sol[i]):
			return false
	return true


func save_state() -> Variant:
	return at.duplicate()


func load_state(v: Variant) -> void:
	at.assign(v)
	for i in n * n: _show(i)


func hint() -> Dictionary:
	# the empty place with the least choice comes first
	var best := -1
	var few := 99
	for i in n * n:
		if at[i] >= 0 and at[i] != int(lv.sol[i]):
			best = i
			break
		if at[i] < 0:
			var c := 0
			for v in n:
				at[i] = v
				if not _clash(i): c += 1
			at[i] = -1
			if c < few:
				few = c
				best = i
	if best < 0:
		return {}
	var c := int(lv.sol[best])
	return {from = _bins[c].position, to = _v(best), run = func() -> void:
		hand = c
		_fill(best, c)}


func tick(_dt: float) -> void:
	_ring.position = _bins[hand].position + Vector3(0, 0, -0.1)
	_ring.visible = not done
	Parts.shine(_ring, 0.9)
	for c in _bins.size():
		_bins[c].scale = _bins[c].scale.lerp(Vector3.ONE * (1.15 if c == hand and not done else 0.95), 0.2)
	for i in n * n:
		_bad[i].visible = _clash(i)
		if _bad[i].visible:
			Parts.shine(_bad[i], 0.5 + 0.3 * sin(t * 8.0))
		if done and _fuse[i]:
			_fuse[i].scale = Vector3.ONE * s * (0.86 + 0.06 * maxf(0.0, sin(t * 4.0 - (i % n + i / n) * 0.7)))


func finish() -> void:
	Snd.play("zap")
