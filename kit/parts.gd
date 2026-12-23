class_name Parts
extends RefCounted
## The parts every machine is made of.

const TOOTH := 0.06   # a gear's radius for each of its teeth


static func gear_r(teeth: int) -> float:
	return teeth * TOOTH


static func gear_outline(teeth: int, grow := 0.0) -> PackedVector2Array:
	var r := gear_r(teeth)
	var top := r + 0.085 + grow
	var low := r - 0.115 + grow
	var out := PackedVector2Array()
	for t in teeth:
		var a := TAU * t / teeth
		var w := TAU / teeth
		for k: Array in [[-0.30, low], [-0.235, lerpf(low, top, 0.45)], [-0.12, top], [0.12, top], [0.235, lerpf(low, top, 0.45)], [0.30, low]]:
			out.append(Vector2.from_angle(a + w * k[0]) * k[1])
	return out


## A gear facing us, its middle at the origin. Paint: a material name.
static func gear(teeth: int, paint := "brass", hub := "steel") -> MeshInstance3D:
	return Kit.once("gear%d%s%s" % [teeth, paint, hub], func(k: Kit) -> void:
		var r := gear_r(teeth)
		var root := r - 0.115
		var band := maxf(root - 0.2, root * 0.62)
		k.mat(paint)
		if teeth <= 9:
			k.prism(gear_outline(teeth), -0.13, 0.13, 0.035)
		else:
			k.rim(gear_outline(teeth), band, -0.13, 0.13, 0.035)
			var spokes := 4 if teeth < 16 else (5 if teeth < 22 else 6)
			var hr := maxf(0.2, r * 0.24)
			for s in spokes:
				var a := TAU * (s + 0.5) / spokes
				var d := Vector2.from_angle(a)
				var o := d.orthogonal()
				var w0 := 0.075 + r * 0.05
				var w1 := 0.06 + r * 0.03
				k.prism([d * hr * 0.7 - o * w0, d * (hr + band) * 0.5 - o * w1, d * (band + 0.04) - o * w0 * 1.15, d * (band + 0.04) + o * w0 * 1.15, d * (hr + band) * 0.5 + o * w1, d * hr * 0.7 + o * w0], -0.07, 0.07, 0.03)
			if band - hr > 0.5:
				k.disc((hr + band) * 0.5 + 0.05, -0.05, 0.05, 0.02, 40, (hr + band) * 0.5 - 0.05)
			k.disc(hr, -0.11, 0.11, 0.035)
			var bolts := teeth / 4
			for b in bolts:
				k.bolt(Vector3.ZERO + Vector3(cos(TAU * b / bolts), sin(TAU * b / bolts), 0) * (band + root) * 0.5 + Vector3(0, 0, 0.13), 0.035)
		k.mat(hub)
		k.disc(maxf(0.13, r * 0.13), -0.16, 0.18, 0.04)
		k.mat("iron")
		k.box(Vector3(0, 0, 0.185), Vector3(maxf(0.2, r * 0.2), 0.035, 0.02), 0.005))


## An axle sticking out of the wall, waiting for a gear.
static func peg() -> MeshInstance3D:
	return Kit.once("peg", func(k: Kit) -> void:
		k.mat("teal").disc(0.27, -0.62, -0.42, 0.05)
		k.mat("brass")
		for b in 4:
			k.bolt(Vector3(cos(TAU * b / 4 + 0.78) * 0.2, sin(TAU * b / 4 + 0.78) * 0.2, -0.42), 0.035)
		k.mat("steel").disc(0.1, -0.5, 0.14, 0.04)
		k.mat("glow:#ffb84d").ball(Vector3(0, 0, 0.14), 0.065))


## A plain round bar between two points.
static func bar(a: Vector3, b: Vector3, r: float, paint := "steel") -> MeshInstance3D:
	var k := Kit.new()
	k.mat(paint).tube([a, b], r, 10)
	return k.node()


## A soft round spot of light or shadow, always facing the camera.
static func glow(colour: Color, size: float) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(size, size)
	m.mesh = q
	var s := ShaderMaterial.new()
	s.shader = preload("res://kit/glow.gdshader")
	s.set_shader_parameter("colour", colour)
	m.material_override = s
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m


## A bar or rope one long, to be laid between two points with `span`.
static func rope(r := 0.03, paint := "#6b4a30") -> MeshInstance3D:
	return Kit.once("rope%s%s" % [r, paint], func(k: Kit) -> void:
		k.mat(paint).tube([Vector3.ZERO, Vector3.UP], r, 8))


static func span(n: Node3D, a: Vector3, b: Vector3) -> void:
	var d := b - a
	var l := maxf(d.length(), 0.001)
	var y := d / l
	var x := y.cross(Vector3.BACK if absf(y.z) < 0.9 else Vector3.RIGHT).normalized()
	n.transform = Transform3D(Basis(x, y * l, x.cross(y)), a)


## A lamp that can be on or off; `amount` eases by itself.
class Lamp:
	extends Node3D
	var on := false
	var amount := 0.0
	var _lit: MeshInstance3D
	var _dark: MeshInstance3D
	var _halo: MeshInstance3D

	func _init(colour: String, r := 0.2, halo := 3.6) -> void:
		var shape := func(k: Kit, paint: String) -> void:
			k.mat("brass").disc(r * 1.25, -0.1, 0.02, 0.03, 20)
			k.mat(paint).ball(Vector3(0, 0, 0.03), r, Vector3(1, 1, 0.8), 8, 16)
		_dark = Kit.once("lampoff%s%s" % [colour, r], shape.bind(Color(colour).darkened(0.62).to_html(false).insert(0, "#")))
		_lit = Kit.once("lampon%s%s" % [colour, r], shape.bind("glow:" + colour))
		add_child(_dark)
		add_child(_lit)
		_halo = Parts.glow(Color(colour), r * halo)
		_halo.position.z = r + 0.05
		add_child(_halo)
		_show()

	func _show() -> void:
		_lit.visible = amount > 0.5
		_dark.visible = not _lit.visible
		_halo.visible = amount > 0.02
		(_halo.material_override as ShaderMaterial).set_shader_parameter("amount", amount * 0.8)

	func now(v: bool) -> void:
		on = v
		amount = 1.0 if v else 0.0
		_show()

	func _process(dt: float) -> void:
		var goal := 1.0 if on else 0.0
		if amount != goal:
			amount = move_toward(amount, goal, dt * 6.0)
			_show()


## A ring of light round something that wants a finger or a part.
static func ring(size := 1.5, colour := Color(1, 0.8, 0.35, 0.9)) -> MeshInstance3D:
	var g := glow(colour, size)
	(g.material_override as ShaderMaterial).set_shader_parameter("ring", 1.0)
	return g


static func shine(g: MeshInstance3D, amount: float) -> void:
	(g.material_override as ShaderMaterial).set_shader_parameter("amount", amount)


## A round glass marble or bead of one colour, with a shape on it for those who see colours alike.
const MARKS := ["dot", "star", "square", "moon", "heart", "plus", "tri"]
const SEVEN := ["#e8503c", "#3fa7e0", "#f7c233", "#58b04a", "#a765d8", "#f08a32", "#ee7fb0"]


static func mark(k: Kit, i: int, r: float, z: float, depth := 0.05) -> void:
	var p := PackedVector2Array()
	match MARKS[i % 7]:
		"dot":
			k.disc(r * 0.72, z, z + depth, 0.015, 18)
			return
		"star":
			for j in 10: p.append(Vector2.from_angle(TAU * j / 10 + PI / 2) * r * (1.05 if j % 2 == 0 else 0.48))
		"square":
			p = [Vector2(-r, -r) * 0.68, Vector2(r, -r) * 0.68, Vector2(r, r) * 0.68, Vector2(-r, r) * 0.68]
		"moon":
			for j in 13: p.append(Vector2.from_angle(PI * (0.3 + 1.4 * j / 12.0)) * r)
			for j in range(1, 8): p.append(Vector2.from_angle(PI * (1.62 - 1.24 * j / 8.0)) * r * 0.72 + Vector2(r * 0.34, 0))
		"heart":
			for j in 20:
				var a := TAU * j / 20
				p.append(Vector2(16 * pow(sin(a), 3), 13 * cos(a) - 5 * cos(2 * a) - 2 * cos(3 * a) - cos(4 * a)) * r / 17.0)
		"plus":
			for q: Array in [[-.3, -.95], [.3, -.95], [.3, -.3], [.95, -.3], [.95, .3], [.3, .3], [.3, .95], [-.3, .95], [-.3, .3], [-.95, .3], [-.95, -.3], [-.3, -.3]]:
				p.append(Vector2(q[0], q[1]) * r * 0.95)
		"tri":
			for j in 3: p.append(Vector2.from_angle(TAU * j / 3 + PI / 2) * r * 1.05)
	k.prism(p, z, z + depth, 0.012)


static func marble(i: int, r := 0.27) -> MeshInstance3D:
	return Kit.once("marble%d_%s" % [i, r], func(k: Kit) -> void:
		k.mat(SEVEN[i]).ball(Vector3.ZERO, r, Vector3.ONE, 12, 20)
		k.mat("cream")
		mark(k, i, r * 0.5, r * 0.86, r * 0.16))
