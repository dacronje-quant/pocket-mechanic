class_name Kip
extends Node3D
## Kip, or Tess: a wind-up robot the size of a thumb. Its feet are at the origin
## and it looks towards the camera. Everything it does is worked out here.

const HAPPY := "happy"

var tess := false
var body_paint := "copper"
var hat := ""
var key_kind := ""

var mood := "calm"            # calm, happy, sad, wow, sleep, think
var look := Vector2.ZERO      # where the eyes go, -1..1
var face := 0.35              # which way it is turned, in radians
var speed := 5.0

var _rig: Node3D              # squashes and leans
var _shell: Node3D
var _eyes: Array[Node3D] = []
var _pupils: Array[Node3D] = []
var _lids: Array[Node3D] = []
var _hands: Array[Node3D] = []
var _feet: Array[Node3D] = []
var _arm: Array[Node3D] = []
var _leg: Array[Node3D] = []
var _key: Node3D
var _bulb: MeshInstance3D
var _halo: MeshInstance3D
var _mouths: Dictionary[String, Node3D] = {}
var _hat_at: Node3D

var _t := randf() * 10.0
var _blink := 2.0
var _shut := 0.0
var _goal: Vector3
var _walking := false
var _step := 0.0
var _act := ""
var _act_t := 0.0
var _act_len := 0.0
var _hop_from: Vector3
var _hop_to: Vector3
var _hop_h := 1.0
var _look_at: Variant = null
var _turned := 0.35
var _hand_goal: Variant = null
var _squash := 0.0
var _squash_v := 0.0

signal arrived


var stands := false           # a shadow under the feet
var _under: MeshInstance3D


func _init(is_tess := false) -> void:
	tess = is_tess
	if tess:
		body_paint = "#c9704f"


func _ready() -> void:
	_build()


func rebuild() -> void:
	for c in get_children():
		c.queue_free()
	_eyes.clear(); _pupils.clear(); _lids.clear(); _hands.clear(); _feet.clear(); _arm.clear(); _leg.clear(); _mouths.clear()
	_build()


func _child(parent: Node3D, pos := Vector3.ZERO) -> Node3D:
	var n := Node3D.new()
	n.position = pos
	parent.add_child(n)
	return n


const R := 0.5
const MID := 0.92   # height of the body's middle


func _build() -> void:
	_under = Plate.under(self, 1.9) if stands else null
	_rig = _child(self)
	_shell = _child(_rig, Vector3(0, MID, 0))
	var paint := body_paint
	var other := "teal" if paint != "teal" else "copper"
	_shell.add_child(Kit.once("kipshell%s" % paint, func(k: Kit) -> void:
		k.mat(paint).ball(Vector3.ZERO, R, Vector3(1.04, 0.98, 0.98), 18, 32)
		# the golden face, a cap that sits a little proud of the shell
		k.mat("face")
		k.put(Vector3(0, -0.01, 0.045), Basis(Vector3.RIGHT, PI / 2))
		k.ball(Vector3.ZERO, R * 0.985, Vector3(0.93, 1.0, 0.93), 8, 32, 0.0, 1.12)
		k.mat(paint)
		k.put(Vector3.ZERO)
		k.torus(Vector3(0, -0.01, 0.255), 0.425, 0.03, Vector3.BACK, 40)
		k.mat(other)
		k.lathe([Vector2(0.21, 0.455), Vector2(0.235, 0.46), Vector2(0.2, 0.49), Vector2(0.1, 0.525), Vector2(0, 0.53)], 24, true)
		k.mat("brass")
		for b in 9:
			var a := PI * (b + 0.5) / 9.0
			k.ball(Vector3(cos(a) * 0.475, sin(a) * 0.475 - 0.01, 0.2), 0.022, Vector3.ONE, 5, 8)
		for s: float in [-1.0, 1.0]:
			k.put(Vector3(s * 0.5, -0.06, 0.02), Basis(Vector3.UP, s * PI / 2))
			k.disc(0.11, -0.03, 0.05, 0.03)
			k.put(Vector3(s * 0.2, -0.43, 0.0), Basis(Vector3.RIGHT, PI / 2))
			k.disc(0.1, -0.02, 0.07, 0.03), true, true))
	if tess:
		_shell.add_child(Kit.once("tessskirt", func(k: Kit) -> void:
			k.mat("gold")
			for b in 16:
				var a := TAU * b / 16
				k.put(Vector3(cos(a) * 0.4, -0.3, sin(a) * 0.4), Basis(Vector3.UP, -a + PI / 2) * Basis(Vector3.RIGHT, -0.45))
				k.prism([Vector2(-0.085, 0.06), Vector2(-0.085, -0.06), Vector2(-0.05, -0.11), Vector2(0, -0.13), Vector2(0.05, -0.11), Vector2(0.085, -0.06), Vector2(0.085, 0.06)], -0.012, 0.012, 0.008)))
	# eyes
	for s in 2:
		var sx := -1.0 if s == 0 else 1.0
		var e := _child(_shell, Vector3(sx * 0.185, 0.085, 0.475))
		e.rotation.y = sx * 0.22
		_eyes.append(e)
		e.add_child(Kit.once("kipeye", func(k: Kit) -> void:
			k.mat("brass").torus(Vector3(0, 0, 0.03), 0.178, 0.03, Vector3.BACK, 30)
			k.disc(0.185, -0.14, 0.03, 0.02, 30, 0.15)
			k.mat("#fffaf0").ball(Vector3(0, 0, 0.0), 0.172, Vector3(1, 1, 0.72), 12, 24)))
		var p := _child(e, Vector3(0, 0, 0.0))
		_pupils.append(p)
		p.add_child(Kit.once("kippupil", func(k: Kit) -> void:
			k.put(Vector3(0, 0, 0.068), Basis(Vector3.RIGHT, PI / 2))
			k.mat("#2f7f86").ball(Vector3.ZERO, 0.108, Vector3(1, 0.62, 1), 8, 20, 0, PI / 2)
			k.mat("#120d0c").ball(Vector3(0, 0.012, 0), 0.078, Vector3(1, 0.78, 1), 8, 20, 0, PI / 2)
			k.mat("glow:#ffffff").ball(Vector3(0.032, 0.058, -0.036), 0.027, Vector3(1, 0.5, 1), 6, 10)
			k.ball(Vector3(-0.03, 0.06, 0.028), 0.013, Vector3(1, 0.5, 1), 5, 8), false))
		var lid := _child(e)
		_lids.append(lid)
		lid.add_child(Kit.once("kiplid%s" % paint, func(k: Kit) -> void:
			k.put(Vector3.ZERO, Basis(Vector3.RIGHT, PI / 2))
			k.mat(paint).ball(Vector3.ZERO, 0.179, Vector3(1, 0.82, 1), 8, 20, 0.0, PI / 2)))
	# mouths
	for m: String in ["smile", "open", "sad", "o"]:
		var n := _child(_shell, Vector3(0, -0.185, 0.505))
		_mouths[m] = n
		n.rotation.x = 0.33
		n.add_child(Kit.once("kipmouth" + m, _mouth.bind(m), false))
	# arms and legs: springs between the body and what they carry
	for s in 2:
		var sx := -1.0 if s == 0 else 1.0
		var arm := _child(_rig)
		_arm.append(arm)
		arm.add_child(_spring_mesh(0.052, 6.0))
		var hand := _child(_rig)
		_hands.append(hand)
		hand.add_child(Kit.once("kiphand%d" % s, func(k: Kit) -> void:
			k.mat("brass").disc(0.07, -0.05, 0.02, 0.02, 16)
			k.mat("#cfc3ad")
			k.ball(Vector3(0, -0.05, 0.03), 0.1, Vector3(0.95, 1.05, 0.8), 10, 16)
			k.ball(Vector3(-sx * 0.085, -0.02, 0.05), 0.045, Vector3(0.9, 1.3, 0.9), 8, 12), true, true))
		var leg := _child(_rig)
		_leg.append(leg)
		leg.add_child(_spring_mesh(0.06, 5.0))
		var foot := _child(self)
		_feet.append(foot)
		var fp: String = paint if s == 0 else other
		foot.add_child(Kit.once("kipfoot" + fp, func(k: Kit) -> void:
			k.mat(fp)
			k.at = Transform3D(Basis.from_scale(Vector3(1, 1, 1.35)), Vector3(0, 0, 0.05))
			k.lathe([Vector2(0, 0.035), Vector2(0.155, 0.035), Vector2(0.165, 0.06), Vector2(0.155, 0.11), Vector2(0.12, 0.165), Vector2(0.07, 0.195), Vector2(0, 0.2)], 24, true)
			k.mat("rubber").post(0.17, 0.17, 0.0, 0.04, 0.012, 24), true, true))
	# the winding key
	_key = _child(_shell, Vector3(-0.32, 0.07, -0.46))
	_key.rotation.y = 0.62
	var kk := key_kind if key_kind != "" else ("heart" if tess else "eight")
	_key.add_child(KipWear.key(kk))
	# the antenna
	var ant := _child(_shell, Vector3(0.0, 0.5, 0.0))
	_hat_at = _child(_shell, Vector3(-0.02, 0.44, 0.0))
	if tess:
		ant.add_child(Kit.once("tessant", func(k: Kit) -> void:
			k.mat("copper").tube([Vector3(0.1, 0, 0), Vector3(0.12, 0.12, 0), Vector3(0.16, 0.22, 0.02), Vector3(0.24, 0.26, 0.06)], 0.035, 10)
			k.mat("teal")
			k.put(Vector3(0.27, 0.27, 0.08), Basis(Vector3.UP, 0.7))
			k.disc(0.085, -0.02, 0.09, 0.02)
			k.mat("#1b1512").ball(Vector3(0, 0, 0.08), 0.06, Vector3(1, 1, 0.5))))
	else:
		ant.add_child(Kit.once("kipant", func(k: Kit) -> void:
			k.mat("brass").tube([Vector3(0.1, 0, 0), Vector3(0.11, 0.08, 0), Vector3(0.16, 0.14, 0), Vector3(0.13, 0.2, 0), Vector3(0.18, 0.28, 0)], 0.022, 8)
			k.put(Vector3(0.18, 0.28, 0))
			k.post(0.05, 0.06, 0, 0.05, 0.01)))
		_bulb = Kit.once("kipbulb", func(k: Kit) -> void:
			k.mat("glow:#ffcf6b").ball(Vector3.ZERO, 0.075, Vector3(1, 1.15, 1)))
		_bulb.position = Vector3(0.18, 0.4, 0)
		ant.add_child(_bulb)
		_halo = Parts.glow(Color(1, 0.75, 0.35, 0.8), 0.7)
		_halo.position = _bulb.position + Vector3(0, 0, 0.1)
		ant.add_child(_halo)
	if hat != "":
		_hat_at.add_child(KipWear.hat(hat))
		ant.visible = hat in ["bow", "flowers"]
	_pose(0.0)


static func _mouth(k: Kit, m: String) -> void:
	k.mat("#4a2413")
	var line := PackedVector3Array()
	match m:
		"smile", "sad":
			for i in 9:
				var x := (i - 4) / 4.0
				line.append(Vector3(x * 0.085, (x * x * 0.042) * (1.0 if m == "smile" else -1.0) - (0.02 if m == "smile" else -0.01), -absf(x) * 0.012))
			k.tube(line, 0.012, 6)
		"open":
			var pts := PackedVector2Array()
			for i in 13:
				var a := PI + PI * i / 12.0
				pts.append(Vector2(cos(a) * 0.105, sin(a) * 0.1 + 0.03))
			k.prism(pts, -0.03, 0.012, 0.006)
			k.mat("#d9605a").ball(Vector3(0, -0.035, 0.008), 0.05, Vector3(1, 0.5, 0.2), 6, 12)
		"o":
			k.ball(Vector3.ZERO, 0.045, Vector3(0.9, 1.1, 0.3), 8, 14)


func _spring_mesh(r: float, turns: float) -> MeshInstance3D:
	return Kit.once("kipspring%.2f" % r, func(k: Kit) -> void:
		k.mat("iron").spring(Vector3.ZERO, Vector3(0, 1, 0), r, 0.017, turns, 10), false)


func bulb_place() -> Vector3:
	return _bulb.global_position if _bulb and _bulb.is_visible_in_tree() else _shell.global_position + Vector3(0.1, 0.6, 0)


# ---- what it can be told ----

func walk_to(x: float, z := position.z) -> void:
	_goal = Vector3(x, position.y, z)
	_walking = true


func stop() -> void:
	_walking = false


func hop_to(p: Vector3, height := 1.0, time := 0.55) -> void:
	_walking = false
	_hop_from = position
	_hop_to = p
	_hop_h = height
	do("hop", time)
	if absf(p.x - position.x) > 0.1:
		face = 0.8 * signf(p.x - position.x)


func do(act: String, time := 1.2) -> void:
	if _act == "hop" and act != "hop":
		position = _hop_to
	_act = act
	_act_t = 0.0
	_act_len = time


func busy() -> bool:
	return _act != "" or _walking


func watch(p: Variant) -> void:
	_look_at = p


func reach(p: Variant) -> void:
	_hand_goal = p


func boing(v := 3.0) -> void:
	_squash_v -= v


func cheer() -> void:
	mood = HAPPY
	do("cheer", 1.6)


# ---- every picture ----

func _process(dt: float) -> void:
	dt = minf(dt, 0.05)
	_t += dt
	_pose(dt)


func _pose(dt: float) -> void:
	var lift := 0.0
	var lean := 0.0
	var spin := 0.0
	var arms := [Vector3(-0.64, -0.30, 0.12), Vector3(0.64, -0.30, 0.12)]
	var tilt := 0.0
	if _walking:
		var d := _goal - position
		d.y = 0
		var l := d.length()
		if l < speed * dt + 0.02:
			position = Vector3(_goal.x, position.y, _goal.z)
			_walking = false
			arrived.emit()
		else:
			position += d / l * speed * dt * (0.55 + 0.45 * clampf(l, 0, 1))
			_step += dt * 11.0
			face = clampf(d.x / l, -1, 1) * 1.0
			lift = absf(sin(_step)) * 0.09
			lean = 0.1
			tilt = sin(_step) * 0.07
			arms[0] += Vector3(0, 0, sin(_step) * 0.22)
			arms[1] += Vector3(0, 0, -sin(_step) * 0.22)
	else:
		_step = lerpf(_step, roundf(_step / PI) * PI, minf(1.0, dt * 12.0))
	if _act != "":
		_act_t += dt
		var u := clampf(_act_t / _act_len, 0, 1)
		match _act:
			"hop":
				position = _hop_from.lerp(_hop_to, u) + Vector3(0, sin(u * PI) * _hop_h, 0)
				if _under: _under.position.y = 0.012 - sin(u * PI) * _hop_h / scale.y
				arms = [Vector3(-0.6, 0.2 + 0.2 * sin(u * PI), 0.1), Vector3(0.6, 0.2 + 0.2 * sin(u * PI), 0.1)]
			"cheer":
				lift = absf(sin(u * PI * 3.0)) * 0.42
				spin = smoothstep(0.3, 0.75, u) * TAU
				var w := sin(u * 40.0) * 0.08
				arms = [Vector3(-0.62, 0.42 + w, 0.1), Vector3(0.62, 0.42 - w, 0.1)]
			"wave":
				arms[1] = Vector3(0.62 + sin(u * 26.0) * 0.12, 0.42, 0.15)
				tilt = -0.1
			"nod":
				lean = sin(u * PI * 4.0) * 0.16
			"shake":
				face += 0.0
				spin = sin(u * PI * 6.0) * 0.3 * (1.0 - u)
			"think":
				arms[1] = Vector3(0.28, -0.22, 0.52)
				tilt = 0.12
			"push":
				lean = 0.35
				arms = [Vector3(-0.3, -0.05, 0.65), Vector3(0.3, -0.05, 0.65)]
			"polish":
				arms[1] = Vector3(0.1 + sin(u * 30.0) * 0.12, -0.2, 0.55)
			"shiver":
				tilt = sin(_t * 60.0) * 0.035
				arms = [Vector3(-0.3, -0.15, 0.45), Vector3(0.3, -0.15, 0.45)]
		if u >= 1.0:
			if _act == "hop":
				position = _hop_to
				if _under: _under.position.y = 0.012
				_squash_v -= 3.2
				arrived.emit()
			_act = ""
	if mood == "sleep":
		arms = [Vector3(-0.55, -0.42, 0.1), Vector3(0.55, -0.42, 0.1)]
		lift = -0.1 + sin(_t * 1.6) * 0.02
	# a spring for landing and being poked
	_squash_v += (-_squash * 160.0 - _squash_v * 9.0) * dt
	_squash += _squash_v * dt
	var br := sin(_t * 2.3) * 0.012
	_rig.scale = Vector3(1.0 - (_squash + br) * 0.5, 1.0 + _squash + br, 1.0 - (_squash + br) * 0.5)
	_turned = lerp_angle(_turned, face, minf(1.0, dt * 9.0))
	_rig.rotation = Vector3(lean, _turned + spin, tilt)
	for f in _feet:
		f.rotation.y = _turned + spin
	var by := MID + lift
	_shell.position = Vector3(0, by, 0)
	# springs
	for s in 2:
		var sx := -1.0 if s == 0 else 1.0
		var goal: Vector3 = arms[s] + Vector3(0, by + sin(_t * 2.3 + s) * 0.015, 0)
		if _hand_goal != null and (s == 1) == (face >= 0.0):
			var g := _rig.global_transform.affine_inverse() * (_hand_goal as Vector3)
			var sh := Vector3(sx * 0.5, by - 0.06, 0.05)
			goal = sh + (g - sh).limit_length(0.62)
		_hands[s].position = _hands[s].position.lerp(goal, minf(1.0, dt * 14.0)) if dt > 0.0 else goal
		_string(_arm[s], Vector3(sx * 0.53, by - 0.06, 0.02), _hands[s].position)
		var out := (_hands[s].position - Vector3(sx * 0.5, by - 0.06, 0.0)).normalized()
		_hands[s].quaternion = Quaternion(Vector3.DOWN, out) if out.dot(Vector3.UP) < 0.99 else Quaternion(Vector3.RIGHT, PI)
		var ph := _step + (PI if s == 1 else 0.0)
		var up := maxf(0.0, sin(ph)) * 0.14 if _walking else 0.0
		if lift > 0.12 or _act == "hop":
			up = maxf(up, lift - 0.12 + (0.12 if _act == "hop" else 0.0) * sin(clampf(_act_t / _act_len, 0, 1) * PI))
		var foot := Vector3(sx * 0.21, up, cos(ph) * 0.13 if _walking else 0.02).rotated(Vector3.UP, _turned + spin)
		_feet[s].position = foot
		_feet[s].rotation.x = -up * 1.6 if _walking else 0.0
		_string(_leg[s], Vector3(sx * 0.2, by - 0.46, 0), _rig.transform.affine_inverse() * (foot + Vector3(0, 0.18, 0)))
	# eyes
	var want := look
	if _look_at != null:
		var to := _shell.global_transform.basis.inverse() * ((_look_at as Vector3) - _shell.global_position)
		want = Vector2(to.x, to.y).limit_length(2.0) / 2.0 * 1.3
	want = want.limit_length(1.0)
	for p in _pupils:
		var r := Vector3(-want.y * 0.42, want.x * 0.5, 0)
		p.rotation = p.rotation.lerp(r, minf(1.0, dt * 10.0)) if dt > 0 else r
		p.scale = Vector3.ONE * (1.12 if mood == "wow" else 1.0)
	_blink -= dt
	if _blink < 0.0:
		_blink = randf_range(1.6, 4.5)
		_shut = 1.0
	_shut = maxf(0.0, _shut - dt * 6.5)
	var shut := sin(minf(_shut, 1.0) * PI)
	var rest := 0.0
	match mood:
		"sleep": rest = 1.0
		"sad": rest = 0.38
		"think": rest = 0.25
	shut = maxf(shut, rest)
	for l in _lids:
		l.rotation.x = lerpf(-2.35, 0.0, shut)
		l.rotation.z = (0.25 if l == _lids[0] else -0.25) if mood == "sad" else 0.0
	var mouth := "smile"
	match mood:
		"happy": mouth = "open"
		"sad": mouth = "sad"
		"wow": mouth = "o"
		"sleep": mouth = "o"
	for m in _mouths:
		_mouths[m].visible = m == mouth
	_key.rotate_object_local(Vector3.BACK, dt * (0.6 if mood == "sleep" else (5.0 if _walking or mood == "happy" else 1.4)))
	if _bulb:
		var g2: float = {"sleep": 0.12, "sad": 0.35, "happy": 1.25}.get(mood, 0.8)
		(_halo.material_override as ShaderMaterial).set_shader_parameter("amount", g2 * (0.9 + 0.1 * sin(_t * 7.0)))


## Lays a one-high spring from a to b.
func _string(n: Node3D, a: Vector3, b: Vector3) -> void:
	var d := b - a
	var l := maxf(d.length(), 0.02)
	n.position = a
	var y := d / l
	var x := y.cross(Vector3.BACK)
	x = Vector3.RIGHT if x.length() < 0.05 else x.normalized()
	n.basis = Basis(x, y * l, x.cross(y))
