class_name Plate
extends MeshInstance3D
## One picture from tools/scenes, lying on simple shapes. The corners are given in the space of
## the parent, which is also where the picture was taken (see plate.gdshader).

var m := ShaderMaterial.new()


## `at`: walls [x0, y0, x1, y1, z] and floors [x0, x1, z0, z1, y], told apart by `floors`.
func _init(pic: String, walls: Array, floors: Array = [], order := 0) -> void:
	var v := PackedVector3Array()
	for w: Array in walls:
		v.append_array([Vector3(w[0], w[1], w[4]), Vector3(w[0], w[3], w[4]), Vector3(w[2], w[3], w[4]), Vector3(w[0], w[1], w[4]), Vector3(w[2], w[3], w[4]), Vector3(w[2], w[1], w[4])])
	for f: Array in floors:
		v.append_array([Vector3(f[0], f[4], f[3]), Vector3(f[0], f[4], f[2]), Vector3(f[1], f[4], f[2]), Vector3(f[0], f[4], f[3]), Vector3(f[1], f[4], f[2]), Vector3(f[1], f[4], f[3])])
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	var q := ArrayMesh.new()
	q.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	mesh = q
	m.shader = preload("res://kit/plate.gdshader")
	m.render_priority = order
	put("pic", load("res://art/scenes/%s.webp" % pic))
	material_override = m
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func put(what: String, v: Variant) -> Plate:
	m.set_shader_parameter(what, v)
	return self


func get_(what: String) -> Variant: return m.get_shader_parameter(what)


## A soft dark pool under a thing that stands on something.
static func pool(wide: float, deep: float, dark := 0.5) -> MeshInstance3D:
	var g := Gradient.new()
	g.set_color(0, Color(0.1, 0.03, 0.05, dark))
	g.set_color(1, Color(0.1, 0.03, 0.05, 0.0))
	g.add_point(0.45, Color(0.1, 0.03, 0.05, dark * 0.62))
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	var s := StandardMaterial3D.new()
	s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	s.albedo_texture = t
	s.render_priority = 2
	var q := QuadMesh.new()
	q.size = Vector2(wide, deep)
	var n := MeshInstance3D.new()
	n.mesh = q
	n.material_override = s
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n


## The same, lying flat under the feet of `who`.
static func under(who: Node3D, wide: float, dark := 0.62) -> MeshInstance3D:
	var n := pool(wide, wide * 0.72, dark)
	n.rotation.x = -PI / 2
	n.position.y = 0.012
	who.add_child(n)
	return n
