extends Puzzle
## Slide each bob up or down its rope until it swings inside its hoop. Bobs of one colour
## share a rope over a pulley: pull one down and the other comes up.
## lv.n: how many places; lv.x: where each hangs; lv.start, lv.goal; lv.links: [[i, j], ...]

const STEP := 0.52
const TOP := 3.05

var at: Array[int] = []
var show_l: Array[float] = []      # rope length as shown
var phase: Array[float] = []       # own swing
var beat: Array[float] = []        # the hoop's swing
var _bobs: Array[Node3D] = []
var _hoops: Array[MeshInstance3D] = []
var _ropes: Array[Node3D] = []
var _lamps: Array[Parts.Lamp] = []
var _grab: Dictionary[int, Array] = {}
var _side: Array[float] = []
var _still := false


static func long(n: int) -> float:
	return 1.35 + n * STEP


func _colour(i: int) -> int:
	for k in lv.get("links", []).size():
		if i in [int(lv.links[k][0]), int(lv.links[k][1])]:
			return [1, 0, 3][k]
	return 2


func build() -> void:
	add_child(Kit.once("rail", func(k: Kit) -> void:
		k.mat("darkwood").box(Vector3(0, TOP + 0.3, -0.25), Vector3(11.0, 0.2, 0.5), 0.05)))
	for i in lv.x.size():
		var x: float = lv.x[i]
		at.append(int(lv.start[i]))
		show_l.append(long(at[i]))
		phase.append(i * 1.3)
		beat.append(i * 1.3)
		_side.append(0.0)
		var c := _colour(i)
		var w := Kit.once("pulley", func(k: Kit) -> void:
			k.mat("brass").disc(0.24, -0.08, 0.08, 0.03)
			k.mat("iron").disc(0.08, -0.1, 0.14, 0.03))
		w.position = Vector3(x, TOP, 0)
		add_child(w)
		var r := Parts.rope(0.035, Parts.SEVEN[c])
		add_child(r)
		_ropes.append(r)
		var bob := Kit.once("bob%d" % c, func(k: Kit) -> void:
			k.mat(Parts.SEVEN[c]).ball(Vector3.ZERO, 0.4, Vector3(1, 1, 0.8), 14, 24)
			k.mat("gold").torus(Vector3.ZERO, 0.4, 0.05, Vector3.UP, 26)
			k.disc(0.12, 0.25, 0.36, 0.03)
			k.post(0.1, 0.07, 0.38, 0.5))
		add_child(bob)
		_bobs.append(bob)
		var h := Kit.once("hoop", func(k: Kit) -> void:
			k.mat("glow:#ffe08a").torus(Vector3.ZERO, 0.62, 0.05, Vector3.BACK, 36))
		h.position.z = -0.2
		add_child(h)
		_hoops.append(h)
		var l := Parts.Lamp.new("#7dff8a", 0.12, 6.0)
		l.position = Vector3(x, TOP + 0.3, 0.05)
		add_child(l)
		_lamps.append(l)
	for k in lv.get("links", []).size():
		var a: float = lv.x[int(lv.links[k][0])]
		var b: float = lv.x[int(lv.links[k][1])]
		var r := Parts.rope(0.035, Parts.SEVEN[[1, 0, 3][k]])
		add_child(r)
		Parts.span(r, Vector3(a, TOP + 0.22, 0.02), Vector3(b, TOP + 0.22, 0.02))


func _can(i: int, by: int) -> bool:
	if at[i] + by < 0 or at[i] + by >= int(lv.n):
		return false
	for l: Array in lv.get("links", []):
		if i in [int(l[0]), int(l[1])]:
			var j := int(l[1]) if int(l[0]) == i else int(l[0])
			return at[j] - by >= 0 and at[j] - by < int(lv.n)
	return true


func _move(i: int, by: int) -> void:
	at[i] += by
	for l: Array in lv.get("links", []):
		if i in [int(l[0]), int(l[1])]:
			at[int(l[1]) if int(l[0]) == i else int(l[0])] -= by


func press(f: Finger) -> bool:
	var q := f.on(0.0)
	for i in at.size():
		var b := Vector2(_bobs[i].position.x, _bobs[i].position.y)
		if q.distance_to(b) < 0.85 or (absf(q.x - float(lv.x[i])) < 0.5 and q.y > b.y and q.y < TOP + 0.3):
			if done:
				phase[i] += PI
				Snd.note(9 - at[i], "bell")
				return true
			remember()
			_grab[f.id] = [i, q.y, at[i]]
			Snd.play("click")
			return true
	return false


func slide(f: Finger) -> void:
	if not _grab.has(f.id):
		return
	var g := _grab[f.id]
	var want := clampi(g[2] + roundi((g[1] - f.on(0.0).y) / STEP), 0, int(lv.n) - 1)
	while at[g[0]] != want:
		var by := signi(want - at[g[0]])
		if not _can(g[0], by):
			break
		_move(g[0], by)
		Snd.play("ratchet", 1.3 - at[g[0]] * 0.06, 0.8)


func release(f: Finger) -> void:
	if _grab.has(f.id):
		_grab.erase(f.id)
		check()


func solved_now() -> bool:
	for i in at.size():
		if at[i] != int(lv.goal[i]):
			return false
	return _grab.is_empty()


func save_state() -> Variant:
	return at.duplicate()


func load_state(v: Variant) -> void:
	at.assign(v)


func hint() -> Dictionary:
	for i in at.size():
		var by := int(lv.goal[i]) - at[i]
		if by == 0:
			continue
		var d := signi(by)
		var n := 0
		var keep := at.duplicate()
		while at[i] != int(lv.goal[i]) and _can(i, d):
			_move(i, d)
			n += d
		at = keep
		if n == 0:
			continue
		var p := _bobs[i].position
		return {from = p, to = p - Vector3(0, n * STEP, 0), run = func() -> void:
			remember()
			for k in absi(n): _move(i, d)
			check()}
	return {}


func tick(dt: float) -> void:
	for i in at.size():
		var goal := int(lv.goal[i])
		show_l[i] = ease_to(show_l[i], long(at[i]), dt, 14.0)
		var held_now := _grab.values().any(func(g: Array) -> bool: return g[0] == i)
		phase[i] += dt * 3.4 / sqrt(long(at[i]) / 2.0)
		beat[i] += dt * 3.4 / sqrt(long(goal) / 2.0)
		if at[i] == goal:
			var off := wrapf(beat[i] - phase[i], -PI, PI)
			phase[i] += off * (1.0 - exp(-dt * 5.0))
		_side[i] = ease_to(_side[i], 0.0 if held_now else 1.0, dt, 6.0)
		var a := cos(phase[i]) * 0.2 * _side[i]
		var top := Vector3(lv.x[i], TOP, 0)
		_bobs[i].position = top + Vector3(sin(a), -cos(a), 0) * show_l[i]
		_bobs[i].rotation.z = a
		Parts.span(_ropes[i], top + Vector3(0, 0, 0.02), _bobs[i].position + Vector3(0, 0.45, 0.02))
		var ha := cos(beat[i]) * 0.2
		_hoops[i].position = top + Vector3(sin(ha) * long(goal), -cos(ha) * long(goal), -0.25)
		_hoops[i].visible = not done
		_lamps[i].on = at[i] == goal


func finish() -> void:
	Snd.play("bong", 1.4)
