extends Puzzle
## Turn the odd things in the lamplight until their shadow fills the pale shape on the wall.
## lv.things: [{pic, parts: [names], start: [yaw, pitch], at: [x, y]}], lv.pale: [x, y] the shape,
## lv.size: its size. Yaw only when pitch starts at 0 and lv.flat is set.

const GROW := 1.0
const NEAR := 0.16

## Flat pieces; r: a round one [x, y, r], p: corners.
const PICS := {
	"cup": [["p", -0.9, 0.7, 0.6, 0.7, 0.4, -0.8, -0.7, -0.8], ["ring", 0.72, 0.05, 0.42, 0.24], ["p", -1.1, -0.95, 0.85, -0.95, 0.85, -0.8, -1.1, -0.8], ["p", -0.45, 0.85, -0.3, 0.85, -0.2, 1.35, -0.4, 1.35], ["p", 0.0, 0.85, 0.15, 0.85, 0.3, 1.3, 0.1, 1.3]],
	"bird": [["p", -0.9, 0.0, -0.4, -0.55, 0.5, -0.5, 0.95, 0.15, 0.4, 0.5, -0.4, 0.4], ["r", 0.95, 0.55, 0.4], ["p", 1.25, 0.7, 1.75, 0.5, 1.25, 0.38], ["p", -1.7, 0.5, -0.8, 0.25, -0.7, -0.2, -1.55, -0.1], ["p", -0.1, -0.5, 0.05, -0.5, 0.05, -1.2, -0.1, -1.2], ["p", 0.35, -0.5, 0.5, -0.5, 0.5, -1.2, 0.35, -1.2], ["p", -0.5, 0.4, 0.4, 0.45, -0.3, 1.3]],
	"fish": [["p", -0.9, 0.0, -0.3, 0.6, 0.5, 0.65, 1.2, 0.05, 0.5, -0.6, -0.3, -0.55], ["p", -0.75, 0.0, -1.6, 0.75, -1.35, 0.0, -1.6, -0.75], ["p", -0.2, 0.6, 0.5, 0.65, 0.0, 1.15], ["p", 0.1, -0.6, 0.5, -0.6, 0.1, -1.05], ["r", 1.35, 0.95, 0.17], ["r", 1.6, 1.4, 0.12]],
	"house": [["p", -0.8, -1.0, 0.8, -1.0, 0.8, 0.2, -0.8, 0.2], ["p", -1.15, 0.2, 1.15, 0.2, 0.0, 1.2], ["p", 0.45, 0.75, 0.75, 0.55, 0.75, 1.4, 0.45, 1.4], ["r", 0.85, 1.65, 0.2], ["r", 1.2, 1.85, 0.14]],
	"key": [["ring", 0.0, 0.85, 0.62, 0.32], ["p", -0.14, 0.35, 0.14, 0.35, 0.14, -1.4, -0.14, -1.4], ["p", 0.1, -0.8, 0.6, -0.8, 0.6, -1.0, 0.1, -1.0], ["p", 0.1, -1.2, 0.75, -1.2, 0.75, -1.4, 0.1, -1.4]],
	"rabbit": [["r", 0.3, -0.55, 0.7], ["r", -0.6, 0.25, 0.46], ["p", -0.75, 0.6, -0.5, 0.6, -0.35, 1.6, -0.6, 1.65], ["p", -0.48, 0.55, -0.25, 0.45, 0.2, 1.4, 0.0, 1.55], ["r", 1.08, -0.6, 0.24], ["p", -0.6, -1.25, 0.6, -1.25, 0.5, -1.05, -0.5, -1.0], ["p", -0.35, 0.0, 0.1, 0.0, -0.05, -0.7, -0.4, -0.6]],
	"hull": [["p", -1.5, -0.45, 1.5, -0.45, 1.05, -1.1, -1.05, -1.1], ["p", -0.06, -0.45, 0.08, -0.45, 0.08, 0.0, -0.06, 0.0], ["r", -1.0, -0.3, 0.17]],
	"sails": [["p", 0.1, 0.0, 1.2, 0.0, 0.1, 1.5], ["p", -0.08, 0.05, -0.9, 0.1, -0.08, 1.2], ["p", -0.05, 1.45, -0.05, 1.8, -0.5, 1.62]],
	"crescent": [["p", -1.81, 0.42, -1.88, 0.01, -1.86, -0.39, -1.76, -0.79, -1.59, -1.16, -1.34, -1.49, -1.03, -1.75, -0.68, -1.95, -0.29, -2.08, 0.12, -2.12, 0.53, -2.08, 0.92, -1.95, 1.27, -1.75, 1.58, -1.49, 1.83, -1.16, 2.0, -0.79, 2.1, -0.39, 2.12, 0.01, 2.05, 0.42, 1.98, 0.12, 1.86, -0.16, 1.7, -0.42, 1.5, -0.66, 1.27, -0.86, 1.01, -1.02, 0.72, -1.13, 0.43, -1.21, 0.12, -1.23, -0.19, -1.21, -0.48, -1.13, -0.77, -1.02, -1.03, -0.86, -1.26, -0.66, -1.46, -0.42, -1.62, -0.16, -1.74, 0.12], ["r", 1.75, 1.35, 0.13], ["r", -1.7, 1.0, 0.1]],
	"twinkle": [["p", -0.93, 1.75, -1.24, 1.86, -1.35, 2.17, -1.46, 1.86, -1.77, 1.75, -1.46, 1.64, -1.35, 1.33, -1.24, 1.64], ["p", 1.54, 1.0, 1.29, 1.09, 1.2, 1.34, 1.11, 1.09, 0.86, 1.0, 1.11, 0.91, 1.2, 0.66, 1.29, 0.91], ["p", 0.81, 1.75, 0.62, 1.82, 0.55, 2.01, 0.48, 1.82, 0.29, 1.75, 0.48, 1.68, 0.55, 1.49, 0.62, 1.68]],
	"reef": [["p", -2.1, -1.6, 2.1, -1.6, 1.7, -1.25, 0.6, -1.38, -0.6, -1.25, -1.8, -1.35], ["p", -2.0, -1.35, -1.75, -1.35, -1.72, -0.4, -1.95, 0.35, -2.15, -0.4], ["p", 1.65, -1.3, 1.95, -1.3, 2.15, -0.2, 1.95, 0.75, 1.6, -0.1], ["p", 1.35, -1.3, 1.6, -1.3, 1.5, -0.45, 1.3, -0.7], ["r", -0.75, -1.2, 0.22]],
	"nest": [["p", -1.35, -1.12, 1.7, -1.12, 1.2, -1.8, -0.85, -1.8], ["p", -1.75, -1.0, -1.2, -1.35, -1.1, -1.2, -1.65, -0.85], ["p", 1.4, -1.35, 2.0, -0.95, 1.9, -0.8, 1.4, -1.12], ["r", -0.62, -0.98, 0.2], ["r", 1.02, -0.98, 0.2]],
	"bough": [["p", -2.2, -2.1, -0.6, -1.95, 1.0, -1.98, 2.2, -1.7, 2.2, -1.5, 1.0, -1.75, -0.6, -1.72, -2.2, -1.8], ["p", -2.05, -1.8, -1.95, -1.2, -2.35, -0.75, -2.5, -1.4], ["p", 1.95, -1.5, 2.55, -1.2, 2.6, -0.6, 2.1, -0.85], ["r", -1.25, -2.1, 0.17]],
	"tower": [["p", -0.5, -1.2, 0.5, -1.2, 0.42, 0.4, -0.42, 0.4], ["p", -0.62, 0.4, 0.62, 0.4, 0.62, 0.6, -0.62, 0.6], ["p", -0.36, 0.6, 0.36, 0.6, 0.36, 0.95, -0.36, 0.95]],
	"spire": [["p", -0.55, 0.95, 0.55, 0.95, 0.0, 1.9], ["r", 1.1, 1.5, 0.3], ["p", -1.5, -1.2, -0.65, -1.2, -0.65, -0.7, -1.5, -0.7], ["p", -1.6, -0.7, -0.6, -0.7, -1.1, -0.25]],
	"rocket": [["p", -0.4, -0.7, 0.4, -0.7, 0.45, 0.4, 0.0, 1.5, -0.45, 0.4], ["p", -0.4, -0.1, -0.95, -0.95, -0.4, -0.7], ["p", 0.4, -0.1, 0.95, -0.95, 0.4, -0.7], ["p", -0.22, -0.75, 0.22, -0.75, 0.0, -1.5]],
	"stars": [["r", -1.25, 1.0, 0.36], ["r", 1.3, 0.3, 0.16], ["r", 1.0, 1.25, 0.12], ["r", -1.4, -0.3, 0.14]],
	"cat": [["r", 0.0, 0.5, 0.52], ["p", -0.5, 0.7, -0.12, 0.98, -0.45, 1.4], ["p", 0.5, 0.7, 0.12, 0.98, 0.45, 1.4], ["p", -0.35, 0.1, 0.35, 0.1, 0.72, -1.2, -0.72, -1.2], ["p", 0.6, -1.2, 1.35, -0.9, 1.5, -0.1, 1.28, -0.1, 1.15, -0.75, 0.55, -0.95]],
}
const PAINT := ["#e8604c", "gold", "#4fb3c9", "#8bbf4d", "#b07ad0", "copper", "#f0913c"]

var things: Array[Dictionary] = []
var _grab: Dictionary[int, int] = {}
var _last: Dictionary[int, Vector2] = {}


static func shape(k: Kit, pic: String, deep: bool, seed_n: int, paint := "") -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_n
	var parts: Array = PICS[pic]
	var i := 0
	for q: Array in parts:
		var z := 0.0
		if deep:
			z = lerpf(-1.15, 1.15, float((i * 3 + seed_n) % parts.size()) / maxf(parts.size() - 1, 1))
		k.mat(paint if paint != "" else PAINT[(i + seed_n) % PAINT.size()])
		var h := 0.09 if deep else 0.02
		if q[0] == "r":
			k.put(Vector3(q[1], q[2], z)).disc(q[3], -h, h, 0.03 if deep else 0.0, 26)
			k.put(Vector3.ZERO)
		elif q[0] == "ring":
			k.put(Vector3(q[1], q[2], z)).disc(q[3], -h, h, 0.03 if deep else 0.005, 26, q[4])
			k.put(Vector3.ZERO)
		else:
			var p := PackedVector2Array()
			for j in range(1, q.size(), 2):
				p.append(Vector2(q[j], q[j + 1]))
			k.prism(p, z - h, z + h, 0.035 if deep else 0.005)
		i += 1


func build() -> void:
	var pale := Vector3(lv.pale[0], lv.pale[1], RoomSet.WALL + 0.1)
	var big: float = lv.get("size", 1.5)
	var warm := Parts.glow(Color(1, 0.86, 0.6, 0.35), 9.0)
	warm.position = pale + Vector3(0, 0, 0.02)
	add_child(warm)
	var i := 0
	for d: Dictionary in lv.things:
		var seed_n := int(d.seed)
		var body := Kit.once("shadow%s%d" % [d.pic, seed_n], shape.bind(d.pic, true, seed_n))
		var hold := Node3D.new()
		hold.position = Vector3(d.at[0], d.at[1], 0.9)
		hold.scale = Vector3.ONE * float(d.get("size", 0.95))
		hold.add_child(body)
		add_child(hold)
		var stand := Kit.once("shadowstand", func(k: Kit) -> void:
			k.mat("brass").tube([Vector3(0, -1.2, 0), Vector3(0, 1.2, 0)], 0.03, 8)
			k.disc(0.1, -0.05, 0.05))
		hold.add_child(stand)
		stand.visible = false
		# the pale shape to fill, and the shadow: both are the thing itself pressed flat
		var flat_a := Node3D.new()
		flat_a.position = pale
		flat_a.scale = Vector3(big, big, 0.001)
		add_child(flat_a)
		var want := Kit.once("pale%s" % d.pic, shape.bind(d.pic, false, 0, "plain:#ffe9b0"), false)
		want.material_override = _flat(Color(1.0, 0.92, 0.70))
		want.scale = Vector3(1.03, 1.03, 1)
		flat_a.add_child(want)
		var flat_b := Node3D.new()
		flat_b.position = pale + Vector3(0, 0, 0.05 + i * 0.01)
		flat_b.scale = Vector3(big, big, 0.001)
		add_child(flat_b)
		var sh := Kit.once("shade%s%d" % [d.pic, seed_n], shape.bind(d.pic, true, seed_n), false)
		sh.material_override = _flat(Color(0.12, 0.09, 0.16))
		for m: MeshInstance3D in [want, sh]:
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		flat_b.add_child(sh)
		var ring := Parts.ring(4.3 * hold.scale.x, Color(1, 0.8, 0.4, 0.7))
		ring.position = hold.position + Vector3(0, 0, -1.0)
		add_child(ring)
		things.append({hold = hold, body = body, shade = sh, want = want, yaw = float(d.start[0]), pitch = float(d.start[1]), y = float(d.start[0]), p = float(d.start[1]), ok = false, ring = ring, spin = 0.0})
		i += 1


static func _flat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = c
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


func press(f: Finger) -> bool:
	var q := f.on(0.9)
	var best := 0
	var near := 1e9
	for i in things.size():
		var h: Node3D = things[i].hold
		var d := q.distance_to(Vector2(h.position.x, h.position.y))
		if d < near:
			near = d
			best = i
	if done:
		things[best].spin = TAU
		Snd.play("whoosh")
		return true
	if things[best].ok:
		return false
	remember()
	_grab[f.id] = best
	_last[f.id] = q
	Snd.play("click")
	return true


func slide(f: Finger) -> void:
	if not _grab.has(f.id):
		return
	var th := things[_grab[f.id]]
	var q := f.on(0.9)
	var d := q - _last[f.id]
	_last[f.id] = q
	th.yaw = wrapf(th.yaw + d.x * 0.62, -PI, PI)
	if not lv.get("flat", false):
		th.pitch = clampf(th.pitch - d.y * 0.62, -1.4, 1.4)


func release(f: Finger) -> void:
	if not _grab.has(f.id):
		return
	var th := things[_grab[f.id]]
	_grab.erase(f.id)
	if absf(th.yaw) < NEAR and absf(th.pitch) < NEAR:
		_fit(th)
	check()


func _fit(th: Dictionary) -> void:
	if not th.ok:
		th.ok = true
		Snd.play("sparkle")
	th.yaw = 0.0
	th.pitch = 0.0


func solved_now() -> bool:
	return things.all(func(th: Dictionary) -> bool: return th.ok)


func save_state() -> Variant:
	return things.map(func(th: Dictionary) -> Array: return [th.yaw, th.pitch, th.ok])


func load_state(v: Variant) -> void:
	for i in things.size():
		things[i].yaw = v[i][0]
		things[i].pitch = v[i][1]
		things[i].ok = v[i][2]


func hint() -> Dictionary:
	for th in things:
		if th.ok:
			continue
		var h: Vector3 = (th.hold as Node3D).position
		var by := Vector3(-th.yaw / 0.62, 0, 0)
		if absf(th.yaw) < NEAR:
			by = Vector3(0, th.pitch / 0.62, 0)
			return {from = h, to = h + by.limit_length(2.4), run = func() -> void:
				remember()
				th.pitch = 0.0
				_fit(th)
				check()}
		return {from = h, to = h + by.limit_length(2.4), run = func() -> void:
			remember()
			th.yaw = 0.0
			if absf(th.pitch) < NEAR: _fit(th)
			check()}
	return {}


func tick(dt: float) -> void:
	for th in things:
		if not done and not th.ok and absf(th.yaw) < NEAR * 0.8 and absf(th.pitch) < NEAR * 0.8 and not _grab.is_empty():
			_fit(th)
			_grab.clear()
			check.call_deferred()
		th.spin = move_toward(th.spin, 0.0, dt * 5.0)
		th.y = lerp_angle(th.y, th.yaw, 1.0 - exp(-dt * 14.0))
		th.p = lerpf(th.p, th.pitch, 1.0 - exp(-dt * 14.0))
		var b := Basis(Vector3.RIGHT, th.p) * Basis(Vector3.UP, th.y + th.spin)
		(th.body as Node3D).basis = b
		(th.shade as Node3D).basis = b
		(th.ring as Node3D).visible = not th.ok and not done
		Parts.shine(th.ring, 0.28 + 0.12 * sin(t * 3.0))
