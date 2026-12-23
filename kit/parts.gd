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
