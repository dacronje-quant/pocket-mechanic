extends Puzzle
## Every button turns its own lamp and the lamps beside it. Light them all.
## lv: {w, h, on: [lamps lit], sol: [buttons to press]}

var on: Array[bool] = []
var todo: Dictionary[int, bool] = {}      # pressing these once each would solve it
var s := 1.2
var mid := Vector2(0, 0.95)
var _lit: Array[Node3D] = []
var _dark: Array[Node3D] = []
var _base: Array[Node3D] = []
var _halo: Array[MeshInstance3D] = []
var _push: Array[float] = []


func build() -> void:
	var w := int(lv.w)
	var h := int(lv.h)
	s = minf(4.7 / h, 9.0 / w)
	for v: float in lv.sol: todo[int(v)] = true
	add_child(Kit.once("buttonboard%d_%d" % [w, h], func(k: Kit) -> void:
		k.mat("teal").box(Vector3(mid.x, mid.y, -0.45), Vector3(w * s + 0.4, h * s + 0.4, 0.2), 0.08)
		k.mat("plain:#e8d6a8")
		for i in w * h:
			var a := _v(i, -0.33)
			if i % w < w - 1: k.box(a + Vector3(s * 0.5, 0, 0), Vector3(s, 0.08, 0.03), 0.0)
			if i / w < h - 1: k.box(a - Vector3(0, s * 0.5, 0), Vector3(0.08, s, 0.03), 0.0)))
	for i in w * h:
		on.append(float(i) in lv.on)
		_push.append(0.0)
		var n := Node3D.new()
		n.position = _v(i)
		n.scale = Vector3.ONE * s
		n.add_child(Kit.once("bezel", func(k: Kit) -> void: k.mat("brass").disc(0.4, -0.3, -0.1, 0.05, 30)))
		var top := func(k: Kit, paint: String) -> void:
			k.mat(paint).disc(0.32, -0.15, 0.08, 0.07, 30)
		var a := Kit.once("btnlit", top.bind("glow:#ffc93c"))
		var b := Kit.once("btndark", top.bind("#4a4560"))
		n.add_child(a)
		n.add_child(b)
		add_child(n)
		_base.append(n)
		_lit.append(a)
		_dark.append(b)
		var g := Parts.glow(Color(1, 0.75, 0.3), s * 1.9)
		g.position = _v(i, 0.15)
		add_child(g)
		_halo.append(g)
	_paint()


func _v(i: int, z := 0.0) -> Vector3:
	var w := int(lv.w)
	return Vector3(mid.x + (i % w - (w - 1) * 0.5) * s, mid.y - (i / w - (int(lv.h) - 1) * 0.5) * s, z)


func _paint() -> void:
	for i in on.size():
		_lit[i].visible = on[i]
		_dark[i].visible = not on[i]


func _hit(i: int) -> void:
	var w := int(lv.w)
	on[i] = not on[i]
	if i % w > 0: on[i - 1] = not on[i - 1]
	if i % w < w - 1: on[i + 1] = not on[i + 1]
	if i >= w: on[i - w] = not on[i - w]
	if i + w < on.size(): on[i + w] = not on[i + w]
	if todo.has(i): todo.erase(i)
	else: todo[i] = true
	_push[i] = 1.0
	_paint()


func press(f: Finger) -> bool:
	var q := f.on(0.0)
	var w := int(lv.w)
	var x := floori((q.x - mid.x) / s + w * 0.5)
	var y := floori((mid.y - q.y) / s + int(lv.h) * 0.5)
	if x < 0 or y < 0 or x >= w or y >= int(lv.h):
		return false
	var i := y * w + x
	if done:
		_push[i] = 1.0
		Snd.note(i % 8 + 5, "box")
		return true
	remember()
	_hit(i)
	Snd.play("toggleOn" if on[i] else "toggleOff", 1.0 + i * 0.02)
	check()
	return true


func solved_now() -> bool:
	return on.all(func(b: bool) -> bool: return b)


func save_state() -> Variant:
	return [on.duplicate(), todo.duplicate()]


func load_state(v: Variant) -> void:
	on = v[0]
	todo = v[1]
	_paint()


func hint() -> Dictionary:
	if todo.is_empty():
		return {}
	var i: int = todo.keys()[0]
	return {from = _v(i, 0.1), run = func() -> void:
		remember()
		_hit(i)
		check()}


func tick(dt: float) -> void:
	for i in on.size():
		_push[i] = move_toward(_push[i], 0.0, dt * 4.0)
		var top := _lit[i] if on[i] else _dark[i]
		top.position.z = -0.12 * sin(_push[i] * PI)
		var wave := maxf(0.0, sin(t * 5.0 - i * 0.6)) if done else 0.0
		Parts.shine(_halo[i], (0.32 + 0.5 * wave) if on[i] else 0.0)


func finish() -> void:
	Snd.play("sparkle")
