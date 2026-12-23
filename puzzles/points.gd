extends Puzzle
## Trains set off one after another; the switches decide where each one ends up. A tap turns a
## switch. With lv.flip every switch turns by itself after a train has crossed it, so all must be
## set beforehand. lv: {nodes: [[x, y, left, right]] (a child < 0 is house -n-1), homes: [[x, y, colour]],
## trains: [colour], start: [0|1], flip, sol: [0|1] or, without flip, one per train}

const Z := 0.0
var set_to: Array[int] = []
var sent := 0                  # trains gone since the last try
var home: Dictionary[int, int] = {}      # train -> house it has come to
var _levers: Array[Node3D] = []
var _blades: Array[Node3D] = []
var _eng: Array[Node3D] = []
var _run: Array = []           # [train, line, how far, house]
var _bad := 0.0
var _doors: Array[Parts.Lamp] = []
var _go: Node3D
var _tried: Array[int] = []
const FROM := Vector2(-5.0, 1.0)


func build() -> void:
	set_to.assign(lv.start.map(func(v: float) -> int: return int(v)))
	add_child(Kit.once("rails%s" % JSON.stringify(lv.nodes), func(k: Kit) -> void:
		_track(k, FROM - Vector2(1.2, 0), _node(0))
		for i in lv.nodes.size():
			for j in 2:
				_track(k, _node(i), _end(int(lv.nodes[i][2 + j])))))
	for i in lv.nodes.size():
		var b := Kit.once("blade", func(k: Kit) -> void:
			k.mat("glow:#ffe07a").box(Vector3(0.36, 0, 0.12), Vector3(0.74, 0.14, 0.08), 0.03)
			k.prism([Vector2(0.62, -0.22), Vector2(0.62, 0.22), Vector2(0.98, 0)], 0.08, 0.16, 0.02))
		b.position = Vector3(_node(i).x, _node(i).y, Z)
		add_child(b)
		_blades.append(b)
		var l := Kit.once("points", func(k: Kit) -> void:
			k.mat("#e8503c").disc(0.36, -0.12, 0.1, 0.05)
			k.mat("cream").disc(0.24, 0.08, 0.13, 0.02)
			k.mat("#33261d").disc(0.1, 0.1, 0.17, 0.02))
		l.position = b.position
		add_child(l)
		_levers.append(l)
		if not lv.get("flip", false) or true:
			var g := Parts.ring(1.35, Color(1, 0.75, 0.4, 0.5))
			g.position = b.position + Vector3(0, 0, -0.1)
			add_child(g)
	for h: Array in lv.homes:
		var c := int(h[2])
		var n := Kit.once("home%d" % c, func(k: Kit) -> void:
			k.mat(Parts.SEVEN[c]).box(Vector3(0.12, -0.05, 0), Vector3(0.72, 0.52, 0.5), 0.04)
			k.mat("#4a3a34").prism([Vector2(-0.34, 0.18), Vector2(0.58, 0.18), Vector2(0.12, 0.58)], -0.3, 0.3, 0.03)
			k.mat("cream").put(Vector3(0.12, -0.04, 0.25))
			Parts.mark(k, c, 0.19, 0.0, 0.05)
			k.put(Vector3.ZERO))
		n.position = Vector3(float(h[0]) + 0.25, h[1], 0.05)
		add_child(n)
		var lamp := Parts.Lamp.new("#7dff8a", 0.12, 6.0)
		lamp.position = Vector3(float(h[0]) + 0.95, h[1], 0.1)
		add_child(lamp)
		_doors.append(lamp)
	for i in lv.trains.size():
		var c := int(lv.trains[i])
		var e := Kit.once("little%d" % c, func(k: Kit) -> void:
			k.mat(Parts.SEVEN[c]).box(Vector3(-0.16, 0.1, 0.1), Vector3(0.28, 0.42, 0.36), 0.04)
			k.put(Vector3(0.14, 0.02, 0.1), Basis(Vector3.BACK, -PI / 2)).post(0.16, 0.16, -0.24, 0.24, 0.04)
			k.put(Vector3.ZERO).mat("#2f3a4a").box(Vector3(-0.16, 0.33, 0.1), Vector3(0.36, 0.07, 0.42), 0.03)
			k.mat("gold").put(Vector3(0.24, 0.14, 0.1)).post(0.05, 0.09, 0.0, 0.18, 0.02)
			k.put(Vector3.ZERO).mat("cream").put(Vector3(-0.16, 0.1, 0.28))
			Parts.mark(k, c, 0.11, 0.0, 0.03)
			for x: float in [-0.2, 0.08, 0.28]:
				k.mat("iron").put(Vector3(x, -0.15, 0.24)).disc(0.1, 0, 0.07)
			k.put(Vector3.ZERO))
		add_child(e)
		e.scale = Vector3.ONE * 1.15
		_eng.append(e)
	_go = Kit.once("gobell", func(k: Kit) -> void:
		k.mat("darkwood").post(0.6, 0.55, -0.1, 0.12, 0.04)
		k.mat("gold").lathe([Vector2(0.52, 0.14), Vector2(0.5, 0.3), Vector2(0.34, 0.58), Vector2(0.0, 0.72)], 26, true)
		k.mat("#e8503c").ball(Vector3(0, 0.78, 0), 0.13))
	_go.position = Vector3(4.6, bench() + 0.1, 1.1)
	add_child(_go)
	var gg := Parts.ring(2.1)
	gg.position = _go.position + Vector3(0, 0.4, 0)
	add_child(gg)
	_go.set_meta("ring", gg)
	_line_up(true)


func _node(i: int) -> Vector2:
	return Vector2(lv.nodes[i][0], lv.nodes[i][1])


func _end(c: int) -> Vector2:
	if c >= 0:
		return _node(c)
	var h: Array = lv.homes[-c - 1]
	return Vector2(h[0], h[1])


## An easy bend from a to b, leaving and coming in flat.
static func _curve(a: Vector2, b: Vector2) -> PackedVector2Array:
	var out := PackedVector2Array()
	var d := (b.x - a.x) * 0.5
	for i in 17:
		out.append(a.bezier_interpolate(a + Vector2(d, 0), b - Vector2(d, 0), b, i / 16.0))
	return out


static func _track(k: Kit, a: Vector2, b: Vector2) -> void:
	var c := _curve(a, b)
	var l := 0.0
	for i in c.size() - 1:
		var d := c[i + 1] - c[i]
		l += d.length()
		if l > 0.3:
			l = 0.0
			k.mat("wood").put(Vector3(c[i].x, c[i].y, -0.3), Basis(Vector3.BACK, d.angle())).box(Vector3.ZERO, Vector3(0.13, 0.56, 0.06), 0.01)
	k.put(Vector3.ZERO).mat("steel")
	for s: float in [-0.16, 0.16]:
		var p := PackedVector3Array()
		for i in c.size():
			var d := (c[mini(i + 1, c.size() - 1)] - c[maxi(i - 1, 0)]).normalized().orthogonal() * s
			p.append(Vector3(c[i].x + d.x, c[i].y + d.y, -0.24))
		k.tube(p, 0.035, 6)


func _line_up(now := false) -> void:
	var n := 0
	for i in _eng.size():
		if home.has(i) or _run.any(func(r: Array) -> bool: return r[0] == i):
			continue
		var p := Vector3(1.6 - n * 1.12, bench() + 0.36, 1.2) if i >= sent else _eng[i].position
		p.x += 0.6
		_eng[i].set_meta("goal", p)
		if now: _eng[i].position = p
		n += 1


## Where a train sent off now would end; turns the switches it crosses if they flip.
var ahead: Array[int] = []

func _follow() -> Array:
	var line := _curve(FROM - Vector2(1.2, 0), _node(0))
	var i := 0
	while i >= 0:
		var c := int(lv.nodes[i][2 + ahead[i]])
		line.append_array(_curve(_node(i), _end(c)))
		if lv.get("flip", false):
			ahead[i] = 1 - ahead[i]
		i = c
	return [line, -i - 1]


func _send(now := false) -> void:
	if sent >= _eng.size() or _bad > 0.0:
		return
	if sent == 0:
		_tried = set_to.duplicate()
	# where the switches will stand once the trains before this one have passed
	if sent == 0 or not lv.get("flip", false): ahead = set_to.duplicate()
	var r := _follow()
	if now: set_to = ahead.duplicate()      # otherwise they turn when the train is there
	if now:
		home[sent] = r[1]
	else:
		_run.append([sent, r[0], 0.0, r[1], 0])
		Snd.play("chug", 1.2)
	sent += 1
	_line_up()
	if now: _arrived(sent - 1)


func _good(i: int) -> bool:
	return home.has(i) and int(lv.homes[home[i]][2]) == int(lv.trains[i])


func _arrived(i: int) -> void:
	if _good(i):
		Snd.note(7 + i * 2, "bell")
		if i == _eng.size() - 1:
			check()
		return
	_bad = 1.3
	Snd.play("nuhUh")
	if kip: kip.do("shake")


func _again() -> void:
	home.clear()
	_run.clear()
	sent = 0
	if lv.get("flip", false) and not _tried.is_empty():
		set_to = _tried.duplicate()
	_line_up()


func press(f: Finger) -> bool:
	var g := f.on(1.1)
	if g.distance_to(Vector2(_go.position.x, _go.position.y + 0.35)) < 1.0 or (g.y < bench() + 1.0 and g.x > -6.0 and g.x < 2.9):
		if done:
			Snd.play("ding")
		else:
			Snd.play("ding")
			_go.set_meta("ding", 1.0)
			_send()
		return true
	var q := f.on(0.0)
	for i in _levers.size():
		if q.distance_to(_node(i)) < 0.85:
			if done:
				_flip(i)
			elif lv.get("flip", false) and sent > 0:
				Snd.play("nuhUh", 1.2, 0.5)   # too late: the trains are under way
			else:
				remember()
				_flip(i)
			return true
	return false


func _flip(i: int) -> void:
	set_to[i] = 1 - set_to[i]
	Snd.play("toggleOn" if set_to[i] else "toggleOff")


func solved_now() -> bool:
	return range(_eng.size()).all(_good)


func save_state() -> Variant:
	return set_to.duplicate()


func load_state(v: Variant) -> void:
	set_to.assign(v)
	if lv.get("flip", false):
		_tried = set_to.duplicate()
		_again()


func hint() -> Dictionary:
	if sent > 0 and (lv.get("flip", false) or range(sent).any(func(i: int) -> bool: return home.has(i) and not _good(i))) and _run.is_empty():
		if range(sent).any(func(i: int) -> bool: return not _good(i)):
			return {from = _go.position, run = _again}
	var want: Array = lv.sol if lv.get("flip", false) else lv.sol[mini(sent, lv.sol.size() - 1)]
	if sent == 0 or not lv.get("flip", false):
		for i in set_to.size():
			if int(want[i]) >= 0 and set_to[i] != int(want[i]):
				return {from = Vector3(_node(i).x, _node(i).y, 0.2), run = func() -> void:
					remember()
					_flip(i)}
	return {from = _go.position + Vector3(0, 0.5, 0), run = func() -> void:
		_send(true)
		while lv.get("flip", false) and sent < _eng.size() and _bad <= 0.0: _send(true)}


func tick(dt: float) -> void:
	var flips: bool = lv.get("flip", false)
	for i in _blades.size():
		var c := _curve(_node(i), _end(int(lv.nodes[i][2 + set_to[i]])))
		var a := (c[5] - c[0]).angle()
		_blades[i].rotation.z = lerp_angle(_blades[i].rotation.z, a, 1.0 - exp(-dt * 14.0))
		_levers[i].rotation.z = _blades[i].rotation.z
	for r: Array in _run.duplicate():
		var line: PackedVector2Array = r[1]
		r[2] += dt * 4.4
		var left: float = r[2]
		var k := 0
		while k < line.size() - 1 and left > line[k].distance_to(line[k + 1]):
			left -= line[k].distance_to(line[k + 1])
			k += 1
		var e := _eng[r[0]]
		if k >= line.size() - 1:
			_run.erase(r)
			home[r[0]] = r[3]
			e.position = Vector3(line[-1].x, line[-1].y, 0.1)
			_arrived(r[0])
			continue
		var d := line[k + 1] - line[k]
		var p := line[k] + d.normalized() * left
		e.position = Vector3(p.x, p.y, 0.1)
		e.rotation.z = lerp_angle(e.rotation.z, d.angle(), 0.3)
		# crossing a switch turns it
		if flips:
			for i in _levers.size():
				if i >= r[4] and p.distance_to(_node(i)) > 0.4 and p.x > _node(i).x and p.distance_to(_node(i)) < 1.0:
					r[4] = i + 1
					_flip(i)
	for i in _eng.size():
		var e := _eng[i]
		if home.has(i):
			var h: Array = lv.homes[home[i]]
			var before := range(i).filter(func(j: int) -> bool: return home.get(j, -1) == home[i]).size()
			e.position = e.position.lerp(Vector3(float(h[0]) - 0.62 * before, float(h[1]), 0.1 + before * 0.05), 1.0 - exp(-dt * 8.0))
			e.rotation.z = 0.0
		elif not _run.any(func(r: Array) -> bool: return r[0] == i):
			e.position = e.position.lerp(e.get_meta("goal"), 1.0 - exp(-dt * 7.0))
			e.rotation.z = lerp_angle(e.rotation.z, 0.0, 0.2)
	if _bad > 0.0:
		_bad -= dt
		if _bad <= 0.0:
			_again()
	elif flips and sent > 0 and sent < _eng.size() and (_run.is_empty() or _run[-1][2] > 3.4) and not done and _run.size() < 2 and home.size() + _run.size() == sent:
		_send()      # the next one follows on its own
	for i in _doors.size():
		_doors[i].on = done or home.keys().any(func(j: int) -> bool: return home[j] == i and _good(j))
	var ding := move_toward(float(_go.get_meta("ding", 0.0)), 0.0, dt * 2.0)
	_go.set_meta("ding", ding)
	_go.rotation.z = sin(ding * 25.0) * ding * 0.2
	var ring := _go.get_meta("ring") as MeshInstance3D
	ring.visible = not done and _run.is_empty()
	Parts.shine(ring, 0.6 + 0.3 * sin(t * 3.0))


func finish() -> void:
	for i in _eng.size():
		if not home.has(i): home[i] = range(lv.homes.size()).filter(func(h: int) -> bool: return int(lv.homes[h][2]) == int(lv.trains[i]))[0]
	Snd.play("cheer")
