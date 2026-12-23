extends Puzzle
## Steam valves push pistons up and let others sink. Bring every piston to its golden line.
## The plate above a valve shows what it does to each piston, from left to right.
## lv: {top, start: [height], goal: [height], valves: [[change per piston]]}

const LOW := 0.62          # where a piston's lid stands at height 0
const Y_VALVE := -1.0

var at: Array[int] = []
var _show: Array[float] = []
var _x: Array[float] = []
var _rod: Array[Node3D] = []
var _lamp: Array[Parts.Lamp] = []
var _wheel: Array[Node3D] = []
var _arrows: Array = []          # for each valve the arrows on its plate
var _spin: Array[float] = []
var _puff: Array[MeshInstance3D] = []
var _flash := 0.0
var _last := -1
var _u := 0.6                    # one step up


func build() -> void:
	at.assign(lv.start.map(func(v: float) -> int: return int(v)))
	var n := at.size()
	_u = 2.12 / float(lv.top)
	var gap := minf(2.6, 9.8 / n)
	add_child(Kit.once("steamchest%d" % n, func(k: Kit) -> void:
		k.mat("copper").tube([Vector3(-gap * n * 0.5 - 0.1, 0.02, -0.15), Vector3(gap * n * 0.5 + 0.1, 0.02, -0.15)], 0.17, 14)
		k.mat("brass")
		for s: float in [-1.0, 1.0]: k.ball(Vector3(s * (gap * n * 0.5 + 0.1), 0.02, -0.15), 0.25)))
	for i in n:
		var x := (i - (n - 1) * 0.5) * gap
		_x.append(x)
		_show.append(at[i])
		var goal := int(lv.goal[i])
		var high := float(lv.top) * _u
		var tube := Kit.once("pistontube%s_%d_%s" % [_u, goal, lv.top], func(k: Kit) -> void:
			k.mat("brass").post(0.6, 0.64, 0.1, 0.3, 0.04, 28)
			k.torus(Vector3(0, LOW + high + 0.42, 0), 0.58, 0.05, Vector3.UP, 30)
			k.mat("glass:#d9f3ff2c").lathe([Vector2(0.56, 0.28), Vector2(0.56, LOW + high + 0.42)], 28, true)
			k.mat("cream")
			for m in int(lv.top) + 1: k.box(Vector3(-0.35, LOW + m * _u, 0.45), Vector3(0.16, 0.035, 0.02), 0.0)
			k.mat("glow:#ffc93c").torus(Vector3(0, LOW + goal * _u, 0), 0.6, 0.05, Vector3.UP, 32)
			for s: float in [-1.0, 1.0]:
				k.put(Vector3(s * 0.74, LOW + goal * _u, 0.1)).prism([Vector2(s * 0.24, -0.16), Vector2(s * 0.24, 0.16), Vector2(-s * 0.06, 0)], -0.05, 0.05, 0.02)
			k.put(Vector3.ZERO))
		tube.position = Vector3(x, 0, 0)
		add_child(tube)
		var rod := Node3D.new()
		rod.add_child(Kit.once("pistonhead%d" % i, func(k: Kit) -> void:
			k.mat(Parts.SEVEN[i]).post(0.5, 0.5, -0.24, 0.0, 0.05, 28)
			k.mat("cream")
			k.put(Vector3(0, -0.12, 0.5))
			Parts.mark(k, i, 0.12, 0.0, 0.03)
			k.put(Vector3.ZERO)))
		rod.add_child(Kit.once("pistonrod", func(k: Kit) -> void: k.mat("steel").post(0.13, 0.13, -1.0, 0.0, 0.0, 16), false))
		(rod.get_child(1) as Node3D).position.y = -0.2
		rod.position = Vector3(x, LOW, 0)
		add_child(rod)
		_rod.append(rod)
		var l := Parts.Lamp.new("#7dff8a", 0.13, 6.0)
		l.position = Vector3(x, LOW + high + 0.78, 0.2)
		add_child(l)
		_lamp.append(l)
		var g := Parts.glow(Color(1, 1, 1), 1.5)
		g.position = Vector3(x, 0.4, 0.7)
		add_child(g)
		Parts.shine(g, 0.0)
		_puff.append(g)
	for i in lv.valves.size():
		_valve(i, gap)
	_lamps(true)


func _valve(i: int, gap: float) -> void:
	var n := at.size()
	var wide := minf(gap - 0.14, 0.5 * n + 0.2)
	var plate := Kit.once("valveplate%d_%s" % [n, wide], func(k: Kit) -> void:
		k.mat("cream").box(Vector3(0, -0.42, 0.42), Vector3(wide, 0.66, 0.06), 0.04)
		k.mat("copper").tube([Vector3(0, 0, -0.1), Vector3(0, Y_VALVE, -0.1)], 0.12, 12))
	plate.position = Vector3(_x[i], 0, 0)
	add_child(plate)
	var step := (wide - 0.16) / n
	var v: Array = lv.valves[i]
	var list := []
	for j in n:
		var d := int(v[j])
		var a := Kit.once("valvearrow%d_%d_%.2f" % [j, d, step], func(k: Kit) -> void:
			var r := minf(step * 0.46, 0.2)
			if d == 0:
				k.mat("plain:#b9ab90").disc(r * 0.35, 0.0, 0.03, 0.0, 12)
				return
			k.mat(Parts.SEVEN[j])
			var s := signf(d)
			for q in absi(d):
				var y := (q - (absi(d) - 1) * 0.5) * 0.21 * s
				k.prism([Vector2(-r, y - s * 0.09), Vector2(r, y - s * 0.09), Vector2(0, y + s * 0.13)] if s > 0 else [Vector2(r, y + 0.09), Vector2(-r, y + 0.09), Vector2(0, y - 0.13)], 0.0, 0.05, 0.01), true)
		a.position = Vector3(_x[i] + (j - (n - 1) * 0.5) * step, -0.42, 0.45)
		add_child(a)
		list.append(a)
	_arrows.append(list)
	var w := Kit.once("valvewheel", func(k: Kit) -> void:
		k.mat("#e8503c").torus(Vector3.ZERO, 0.42, 0.09, Vector3.BACK, 30, 10)
		for a in 3: k.tube([Vector3.ZERO, Vector3(cos(TAU * a / 3 + 0.5), sin(TAU * a / 3 + 0.5), 0) * 0.42], 0.06, 8)
		k.mat("brass").disc(0.14, -0.3, 0.12, 0.04))
	w.position = Vector3(_x[i], Y_VALVE - 0.22, 0.5)
	add_child(w)
	_wheel.append(w)
	_spin.append(0.0)


func _next(s: Array, i: int) -> Array:
	var out := []
	for j in s.size():
		var h: int = int(s[j]) + int(lv.valves[i][j])
		if h < 0 or h > int(lv.top): return []
		out.append(h)
	return out


func _lamps(first := false) -> void:
	for i in at.size():
		var ok := at[i] == int(lv.goal[i])
		if ok and not _lamp[i].on and not first: Snd.note(8 + i, "bell")
		_lamp[i].on = ok


func press(f: Finger) -> bool:
	var q := f.on(0.4)
	for i in _x.size():
		if absf(q.x - _x[i]) > (_x[1] - _x[0]) * 0.5: continue
		if done:
			_show[i] += 0.5
			Snd.note(6 + i * 2, "whistle")
			return true
		if q.y > 0.1: return false
		_open(i)
		return true
	return false


func _open(i: int) -> void:
	var s := _next(at, i)
	_last = i
	if s.is_empty():        # somebody can go no further: only a puff
		_spin[i] = -0.35
		Snd.play("pfft")
		for j in at.size():
			var h := at[j] + int(lv.valves[i][j])
			if h < 0 or h > int(lv.top): _show[j] += 0.22 * signf(h)
		return
	remember()
	at.assign(s)
	_spin[i] = 1.0
	_flash = 1.0
	Snd.play("hiss", 1.2, 0.6)
	Snd.play("ratchet", 1.0, 0.6)
	_lamps()
	check()


func solved_now() -> bool:
	for i in at.size():
		if at[i] != int(lv.goal[i]): return false
	return true


func save_state() -> Variant:
	return at.duplicate()


func load_state(v: Variant) -> void:
	at.assign(v)
	_lamps(true)


func hint() -> Dictionary:
	var way := Search.path(Array(at), func(s: Array) -> Array:
		var out := []
		for i in lv.valves.size():
			var u := _next(s, i)
			if not u.is_empty(): out.append([i, u])
		return out, func(s: Array) -> Variant: return str(s), func(s: Array) -> bool:
		for i in s.size():
			if int(s[i]) != int(lv.goal[i]): return false
		return true)
	if way.is_empty(): return {}
	var i: int = way[0]
	return {from = _wheel[i].position + Vector3(0, 0, 0.2), run = func() -> void: _open(i)}


func tick(dt: float) -> void:
	_flash = move_toward(_flash, 0.0, dt * 1.4)
	for i in at.size():
		var goal := float(at[i])
		if done: goal += maxf(0.0, sin(t * 6.0 - i * 1.1)) * 0.5
		_show[i] = ease_to(_show[i], goal, dt, 8.0)
		_rod[i].position.y = LOW + _show[i] * _u
		(_rod[i].get_child(1) as Node3D).scale.y = maxf(_rod[i].position.y - 0.2, 0.01)
		var up := _last >= 0 and int(lv.valves[_last][i]) > 0
		Parts.shine(_puff[i], _flash * 0.6 if up else 0.0)
		_puff[i].position.y = 0.4 + (1.0 - _flash) * 0.8
	for i in _wheel.size():
		_spin[i] = move_toward(_spin[i], 0.0, dt * 1.8)
		_wheel[i].rotation.z = -_spin[i] * _spin[i] * signf(_spin[i]) * TAU * 0.5


func finish() -> void:
	Snd.play("hiss", 0.9)
	Snd.play("sparkle")
