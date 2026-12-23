extends Puzzle
## Cards tell Bertie what to do, one after the other. He must light every lamp on the floor.
## lv: {map: [rows: # none, . floor, o lamp], start: [x, y, dir], slots: n, cards: [kinds],
## loop: the cards go round and round, sol: [kinds]}   kinds: go left right stamp

const DIR := [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]
const COL := {"go": "#4fb3c9", "left": "#f0c03c", "right": "#f0913c", "stamp": "#e8503c"}

var prog: Array[String] = []
var s := 0.9
var mid := Vector2(0, 1.62)
var _cards: Array = []             # nodes in the slots
var _deck: Array[Node3D] = []
var _slot_at: Array[Vector3] = []
var _lamps: Dictionary[Vector2i, Parts.Lamp] = {}
var _bertie: Node3D
var _pos: Vector2i
var _dir := 1
var _show_dir := 0.0
var _run := -1                     # which step is being done
var _step_t := 0.0
var _steps := 0
var _go: Node3D
var _glow: MeshInstance3D
var _hop := 0.0


func build() -> void:
	var rows: Array = lv.map
	var h := rows.size()
	var w: int = (rows[0] as String).length()
	s = minf(3.7 / h, 7.6 / w)
	add_child(Kit.once("dancefloor%s" % JSON.stringify(rows).md5_text(), func(k: Kit) -> void:
		for y in h:
			for x in w:
				var c: String = (rows[y] as String)[x]
				if c == "#": continue
				k.mat("plain:#d8c6a0" if (x + y) % 2 else "plain:#c8b48c").box(_v(Vector2i(x, y), -0.32), Vector3(s - 0.05, s - 0.05, 0.3), 0.05)))
	for y in h:
		for x in w:
			if (rows[y] as String)[x] == "o":
				var l := Parts.Lamp.new("#ffcf4a", s * 0.26)
				l.position = _v(Vector2i(x, y), -0.16)
				add_child(l)
				_lamps[Vector2i(x, y)] = l
	_bertie = Node3D.new()
	_bertie.add_child(robot())
	_bertie.scale = Vector3.ONE * s
	add_child(_bertie)
	var n := int(lv.slots)
	var gap := minf(1.0, 8.6 / n)
	for i in n:
		_slot_at.append(Vector3((i - (n - 1) * 0.5) * gap - 0.7, -1.02, 0.0))
		_cards.append(null)
	add_child(Kit.once("cardrail%d%s" % [n, lv.loop], func(k: Kit) -> void:
		k.mat("darkwood").box(Vector3(-0.7, -1.02, -0.3), Vector3(n * gap + 0.3, 1.15, 0.2), 0.05)
		for p in _slot_at:
			k.mat("plain:#1f1a26").box(p + Vector3(0, 0, -0.19), Vector3(gap - 0.12, 0.96, 0.04), 0.02)
		if lv.loop:      # an arrow from the last back to the first
			k.mat("gold")
			var a := _slot_at[0].x
			var b := _slot_at[-1].x
			k.tube([Vector3(b, -1.6, -0.1), Vector3(b, -1.74, -0.1), Vector3(a, -1.74, -0.1), Vector3(a, -1.66, -0.1)], 0.05, 8)
			k.put(Vector3(a, -1.62, -0.1)).prism([Vector2(-0.17, -0.06), Vector2(0.17, -0.06), Vector2(0, 0.16)], -0.05, 0.05, 0.01)
			k.put(Vector3.ZERO)))
	var kinds: Array = lv.cards
	for i in kinds.size():
		var c := card(kinds[i])
		c.position = Vector3((i - (kinds.size() - 1) * 0.5) * 1.35 - 0.7, bench() + 0.62, 1.2)
		add_child(c)
		_deck.append(c)
	_go = Kit.once("gobutton", func(k: Kit) -> void:
		k.mat("brass").disc(0.72, -0.2, 0.0, 0.05, 34)
		k.mat("#4fae52").disc(0.58, -0.05, 0.16, 0.07, 34)
		k.mat("cream").prism([Vector2(-0.18, -0.28), Vector2(0.32, 0), Vector2(-0.18, 0.28)], 0.12, 0.22, 0.02))
	_go.position = Vector3(_slot_at[-1].x + 1.35, -1.02, 0.1)
	add_child(_go)
	_glow = Parts.glow(Color(1, 0.8, 0.4), 1.8)
	add_child(_glow)
	_home()


static func card(kind: String) -> Node3D:
	return Kit.once("card" + kind, func(k: Kit) -> void:
		k.mat("cream").box(Vector3.ZERO, Vector3(0.82, 0.9, 0.09), 0.04)
		k.mat(COL[kind]).box(Vector3(0, 0, 0.04), Vector3(0.7, 0.78, 0.04), 0.02)
		k.mat("cream")
		if kind == "go":
			k.prism([Vector2(-0.09, -0.27), Vector2(0.09, -0.27), Vector2(0.09, 0.02), Vector2(0.24, 0.02), Vector2(0, 0.29), Vector2(-0.24, 0.02), Vector2(-0.09, 0.02)], 0.05, 0.1, 0.01)
		elif kind == "stamp":
			k.put(Vector3(0, 0, 0.05)).disc(0.15, 0, 0.05, 0.01, 20)
			for i in 8:
				k.put(Vector3(0, 0, 0.075), Basis(Vector3.BACK, TAU * i / 8)).box(Vector3(0.26, 0, 0), Vector3(0.12, 0.05, 0.04), 0.01)
			k.put(Vector3.ZERO)
		else:
			var d := -1.0 if kind == "left" else 1.0
			var p := PackedVector3Array()
			for i in 11:
				var a := lerpf(-0.6, 3.5, i / 10.0)
				p.append(Vector3(-cos(a) * 0.2 * d * -1.0 * -1.0, sin(a) * 0.2 - 0.02, 0.09))
			k.tube(p, 0.05, 8)
			var e := p[10]
			k.put(e, Basis(Vector3.BACK, PI + (0.25 if d > 0 else -0.25))).prism([Vector2(-0.16, -0.02), Vector2(0.16, -0.02), Vector2(0, 0.2)], -0.04, 0.03, 0.01)
			k.put(Vector3.ZERO))


## Big Bertie from above and a little in front, looking up the board.
static func robot() -> Node3D:
	return Kit.once("bertietop", func(k: Kit) -> void:
		k.mat("#c8503c").box(Vector3(0, -0.02, 0.1), Vector3(0.62, 0.42, 0.4), 0.1)
		k.mat("#4d6a8a").box(Vector3(0, 0.05, 0.42), Vector3(0.44, 0.36, 0.3), 0.08)
		k.mat("glow:#ffe27a")
		for x: float in [-0.11, 0.11]: k.ball(Vector3(x, 0.24, 0.46), 0.07)
		k.mat("gold")
		for x: float in [-1.0, 1.0]:
			k.ball(Vector3(x * 0.38, 0.08, 0.1), 0.13)
			k.ball(Vector3(x * 0.16, 0.26, -0.06), 0.11)
		k.mat("cream").put(Vector3(0, 0.02, 0.57)).prism([Vector2(-0.12, -0.08), Vector2(0.12, -0.08), Vector2(0, 0.14)], 0.0, 0.05, 0.01)
		k.put(Vector3.ZERO))


func _v(c: Vector2i, z := 0.0) -> Vector3:
	var rows: Array = lv.map
	return Vector3(mid.x + (c.x - ((rows[0] as String).length() - 1) * 0.5) * s, mid.y - (c.y - (rows.size() - 1) * 0.5) * s, z)


func _home() -> void:
	_pos = Vector2i(int(lv.start[0]), int(lv.start[1]))
	_dir = int(lv.start[2])
	_run = -1
	_steps = 0
	for c in _lamps: _lamps[c].on = false


func _floor(c: Vector2i) -> bool:
	var rows: Array = lv.map
	return c.y >= 0 and c.y < rows.size() and c.x >= 0 and c.x < (rows[0] as String).length() and (rows[c.y] as String)[c.x] != "#"


func _act(kind: String) -> void:
	match kind:
		"go":
			if _floor(_pos + (DIR[_dir] as Vector2i)): _pos += DIR[_dir]
			else: Snd.play("boing", 1.2, 0.5)
		"left": _dir = posmod(_dir - 1, 4)
		"right": _dir = posmod(_dir + 1, 4)
		"stamp":
			_hop = 1.0
			if _lamps.has(_pos): _lamps[_pos].on = not _lamps[_pos].on
			Snd.play("ding" if _lamps.has(_pos) else "bong", 1.2, 0.7)


func _all_lit() -> bool:
	for c in _lamps:
		if not _lamps[c].on: return false
	return true


func _show() -> void:
	for i in _cards.size():
		if _cards[i]:
			(_cards[i] as Node3D).queue_free()
			_cards[i] = null
		if i < prog.size():
			var c := card(prog[i])
			c.scale = Vector3.ONE * minf(1.0, 8.6 / int(lv.slots))
			c.position = _slot_at[i]
			add_child(c)
			_cards[i] = c


func press(f: Finger) -> bool:
	var q := f.on(1.2)
	for i in _deck.size():
		if q.distance_to(Vector2(_deck[i].position.x, _deck[i].position.y)) < 0.66 and not done:
			if _run >= 0: _home()
			if prog.size() < int(lv.slots):
				remember()
				_deck[i].scale = Vector3.ONE * 1.25
				prog.append(lv.cards[i])
				_show()
				Snd.play("punch", 1.0 + i * 0.1)
			else:
				Snd.play("nuhUh", 1.2, 0.5)
			return true
	q = f.on(0.0)
	if q.distance_to(Vector2(_go.position.x, _go.position.y)) < 0.95:
		_go.scale = Vector3.ONE * 0.88
		if _run >= 0:
			_home()
		elif not prog.is_empty():
			_home()
			_run = 0
			_step_t = -0.2
			Snd.play("whirr")
		return true
	for i in prog.size():
		if absf(q.x - _slot_at[i].x) < 0.5 and absf(q.y - _slot_at[i].y) < 0.6 and not done:
			if _run >= 0: _home()
			remember()
			prog.remove_at(i)
			_show()
			Snd.play("pop")
			return true
	if q.distance_to(Vector2(_bertie.position.x, _bertie.position.y)) < 0.7:
		_hop = 1.0
		Snd.play("obj_bertie", 1.4, 0.5)
		return true
	return false


func solved_now() -> bool:
	return _all_lit()


func save_state() -> Variant:
	return prog.duplicate()


func load_state(v: Variant) -> void:
	prog = v
	_home()
	_show()


func hint() -> Dictionary:
	var n := 0
	while n < prog.size() and n < lv.sol.size() and prog[n] == lv.sol[n]: n += 1
	if n < prog.size():
		return {from = _slot_at[n], run = func() -> void:
			remember()
			_home()
			prog.remove_at(n)
			_show()}
	if n < lv.sol.size():
		var i: int = (lv.cards as Array).find(lv.sol[n])
		return {from = _deck[i].position, to = _slot_at[n], run = func() -> void:
			remember()
			_home()
			prog.append(lv.sol[n])
			_show()}
	return {from = _go.position, run = func() -> void:
		_home()
		for r in (12 if lv.loop else 1):
			for c in prog:
				_act(c)
				if _all_lit():
					check()
					return}


func tick(dt: float) -> void:
	_glow.visible = false
	if _run >= 0:
		_step_t += dt * (2.6 if not lv.loop or _steps < prog.size() else 3.8)
		_glow.visible = true
		_glow.position = _slot_at[mini(_run, _slot_at.size() - 1)] + Vector3(0, 0, 0.2)
		if _step_t >= 1.0:
			_step_t = 0.0
			_act(prog[_run])
			_steps += 1
			_run += 1
			if _all_lit() and not done:
				_run = -1
				check()
			elif _run >= prog.size():
				if lv.loop and _steps < 60:
					_run = 0
				else:
					_run = -1
					if not done:
						Snd.play("nuhUh", 1.0, 0.6)
						_back.call_deferred()
	_hop = move_toward(_hop, 0.0, dt * 3.0)
	_show_dir = lerp_angle(_show_dir, -PI / 2 * _dir, 1.0 - exp(-dt * 12.0))
	_bertie.rotation.z = _show_dir + (sin(t * 6.0) * 0.4 if done else 0.0)
	_bertie.position = _bertie.position.lerp(_v(_pos, 0.0), 1.0 - exp(-dt * 11.0))
	_bertie.position.z = 0.05 + sin(_hop * PI) * 0.6 + (absf(sin(t * 6.0)) * 0.25 if done else 0.0)
	for c in _deck:
		c.scale = c.scale.lerp(Vector3.ONE, 0.2)
		c.visible = not done
	_go.scale = _go.scale.lerp(Vector3.ONE * (1.0 + (0.05 * sin(t * 5.0) if prog.size() > 0 and _run < 0 and not done else 0.0)), 0.3)


func _back() -> void:
	await get_tree().create_timer(0.7).timeout
	if _run < 0 and not done: _home()


func finish() -> void:
	Snd.play("obj_bertie", 1.0, 0.7)
