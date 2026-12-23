class_name Puppet
extends Node3D
## One of the painted townsfolk, cut out of card and stood on a stage. It breathes, walks with
## a waddle, and nods along while it talks. Its feet are at the origin.

## who: how tall, and 1 when the picture looks to the right
const TALL := {"albert": 7.0, "rosa": 5.2, "theo": 5.2, "ada": 5.2, "marigold": 6.6, "pepperwhistle": 6.8, "pockets": 7.0, "juniper": 6.7,
	"ade": 6.8, "odum": 6.5, "lindqvist": 6.6, "busker": 6.8, "mateo": 5.3, "pip": 4.9, "girl": 5.4, "fisher": 7.0, "nana": 6.9,
	"magnus": 3.0, "coo": 1.7, "clementine": 2.4, "mice": 1.5, "humbug": 1.5, "steamington": 2.6, "bertie": 8.0, "luma": 1.6, "pigeon": 1.7, "whisker": 1.2, "pudding": 1.75, "bird": 1.5}

var who := ""
var tall := 6.0
var wide := 3.0
var talking := false
var lit := 1.0               # those who do not speak stand back a little
var flip := 1.0
var hop := 0.0
var _pic: MeshInstance3D
var _m: ShaderMaterial
var _shade := 1.0
var _head := 0.0
var _glance := 0.0
var _until := 0.0
var _t := randf() * 9.0
var _goal := Vector3.INF
var _pace := 6.0
var _talk := 0.0
var _side := 1.0
var _kick := 0.0
signal arrived


static func picture(path: String, high: float) -> MeshInstance3D:
	var tex: Texture2D = load(path)
	var q := QuadMesh.new()
	q.size = Vector2(high * tex.get_width() / tex.get_height(), high)
	q.center_offset = Vector3(0, high * 0.5, 0)
	var m := StandardMaterial3D.new()
	m.albedo_texture = tex
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var n := MeshInstance3D.new()
	n.mesh = q
	n.material_override = m
	return n


func _init(name_: String, height := 0.0) -> void:
	who = name_
	tall = height if height > 0.0 else float(TALL.get(who, 6.0))
	_pic = picture("res://art/cast/%s.webp" % who, tall)
	wide = (_pic.mesh as QuadMesh).size.x
	_m = ShaderMaterial.new()
	_m.shader = preload("res://kit/puppet.gdshader")
	_m.set_shader_parameter("pic", (_pic.material_override as StandardMaterial3D).albedo_texture)
	_m.set_shader_parameter("high", tall)
	_m.set_shader_parameter("neck", 0.62 if tall < 5.6 else 0.74)      # children have bigger heads
	(_pic.mesh as QuadMesh).subdivide_width = 10
	(_pic.mesh as QuadMesh).subdivide_depth = 26
	_pic.material_override = _m
	add_child(_pic)


func face_to(right: bool) -> void:
	_side = 1.0 if right else -1.0


func walk_to(p: Vector3, pace := 6.0) -> void:
	_goal = p
	_pace = pace


func walking() -> bool:
	return _goal != Vector3.INF


func jump() -> void:
	_kick = 1.0


func mouth() -> Vector3:
	return global_position + Vector3(0, tall * 0.8, 0.1)


func _process(dt: float) -> void:
	dt = minf(dt, 0.05)
	_t += dt
	var tilt := 0.0
	var up := 0.0
	if walking():
		var d := _goal - position
		if d.length() < _pace * dt:
			position = _goal
			_goal = Vector3.INF
			arrived.emit()
		else:
			position += d.normalized() * _pace * dt
			tilt = sin(_t * 11.0) * 0.06
			up = absf(sin(_t * 11.0)) * 0.22
	_talk = move_toward(_talk, 1.0 if talking else 0.0, dt * 5.0)
	_kick = maxf(0.0, _kick - dt * 1.7)
	up += sin(_kick * PI) * 0.9
	up += _talk * absf(sin(_t * 5.2)) * (0.1 if tall < 4.0 else 0.03)
	tilt += _talk * sin(_t * 3.7) * 0.022
	flip = move_toward(flip, _side, dt * 7.0)
	# now and then it looks another way
	if _t > _until:
		_until = _t + randf_range(1.6, 4.5)
		_glance = randf_range(-1.0, 1.0)
	var beast := tall < 4.0
	_head = lerpf(_head, _glance * 0.045 + _talk * sin(_t * 4.3) * 0.05, 1.0 - exp(-dt * 5.0))
	_m.set_shader_parameter("breath", (0.5 + 0.5 * sin(_t * 1.9)) * (0.03 if beast else 0.022))
	_m.set_shader_parameter("sway", sin(_t * 0.9) * 0.008 + _talk * sin(_t * 2.3) * 0.016 - (sin(_kick * PI * 2.0) * 0.03))
	_m.set_shader_parameter("head", 0.0 if beast else _head)
	_m.set_shader_parameter("nod", 0.0 if beast else _talk * (0.5 + 0.5 * sin(_t * 8.5)) * 0.012)
	_pic.position.y = up + hop
	_pic.rotation.z = tilt
	_pic.scale = Vector3(flip if absf(flip) > 0.05 else 0.05, 1.0 + _talk * 0.008 * sin(_t * 10.4), 1)
	_shade = lerpf(_shade, lit, minf(1.0, dt * 6.0))
	_m.set_shader_parameter("lit", _shade)
