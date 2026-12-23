class_name Place
extends Node3D
## The stages of the story: pictures from tools/scenes set up one behind the other like the
## scenery of a toy theatre, with a ledge in front for Kip. People stand behind the ledge,
## their feet at FEET. Clouds, water, lamps, rain and the big wheel are moved here.

const FEET := -4.3
const LEDGE := -2.62
const W := 30.0

## sky above, sky below, sun colour, sun, air, clouds
const TIMES := {
	"day": ["#3f9fe6", "#d6f1fb", Color(1.0, 0.94, 0.82), 1.0, 0.66, "#ffffff"],
	"dusk": ["#5a57a8", "#ffc39c", Color(1.0, 0.80, 0.64), 1.0, 0.66, "#ffc9b4"],
	"night": ["#0f1c50", "#3a559f", Color(0.80, 0.86, 1.0), 0.85, 0.62, "#5a70b8"],
	"storm": ["#4a5f78", "#98adbb", Color(0.88, 0.93, 1.0), 0.85, 0.66, "#8d9cac"],
	"room": ["#7fc0dc", "#f6e8c8", Color(1.0, 0.92, 0.78), 1.05, 0.7, "#ffffff"],
}

var kind := ""
var time := "day"
var spots: Dictionary[String, Vector3] = {}
var sun: DirectionalLight3D
var env: Environment
var _moves: Array = []      # [node, what, a, b]
var _t := 0.0


func _init(what: String, when := "day", feast := false) -> void:
	kind = what
	time = when
	var c: Array = TIMES[when]
	sun = DirectionalLight3D.new()
	sun.rotation = Vector3(-0.8, -0.5, 0)
	sun.light_color = c[2]
	sun.light_energy = c[3]
	sun.shadow_enabled = true
	sun.shadow_blur = 1.6
	sun.shadow_opacity = 0.7
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 40.0
	add_child(sun)
	var we := WorldEnvironment.new()
	env = RoomSet.air()
	env.ambient_light_energy = c[4]
	we.environment = env
	add_child(we)
	match kind:
		"shop": _indoors("shop-" + ("day" if time == "room" else time))
		"attic": _indoors("room-attic")
		"street": _outdoors("street", c, feast)
		"party": _outdoors("street", c, true)
		_: _outdoors(kind, c, feast)
	match kind:
		"shop":
			_bell(Vector3(8.3, 4.55, -2.0), 1.0)
			spots["door"] = Vector3(8.3, FEET, -1.9)
			for x: float in [-4.75, 6.35]: _light(Vector3(x, 3.7, -2.2), 2.6, 0.34)
			_dust(16)
			if time == "storm": _rain(0.0)
		"attic":
			_light(Vector3(2.4, 3.75, -0.2), 2.6, 0.4)
			_dust(22)
		"nest": _bell(Vector3(5.8, 4.7, -1.6), 3.6)
		"harbour":
			var beam := MeshInstance3D.new()
			beam.mesh = _ray(34.0, 0.2, 4.4)
			beam.material_override = _add()
			beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(beam)
			beam.position = Vector3(-11, 6.8, -25.0)
			_moves.append([beam, "beam", 0.0, 0.0])
			_light(Vector3(-11, 6.8, -24.0), 7.0, 0.8)
			_light(Vector3(-7.8, 1.0, -1.5), 3.0, 0.5)
			_rain(1.0)
		"fair": _wheel()
		"hill": _light(Vector3(8.6, -0.6, -3.0), 3.2, 0.5)
	spots["sign"] = Vector3(-8.6, FEET + 5.4, -6.2)


func add(key: String, make: Callable, shadow := true, ink := false) -> MeshInstance3D:
	var m := Kit.once(key, make, ink)
	if not shadow: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	return m


const FRONT := [-W, LEDGE - 30.0, W, LEDGE, 2.05]
const TOP := [-W, W, -0.85, 2.05, LEDGE]

func _indoors(pic: String) -> void:
	add_child(Plate.new(pic, [[-W, -9.0, W, 34.0, -3.2]], [], -4))
	add_child(Plate.new(pic, [FRONT], [TOP], -3))


func _outdoors(where: String, c: Array, feast: bool) -> void:
	_sky(c)
	var near := "%s-%s" % [where, "feast" if feast else time]
	var far := "%s-%s" % [{"hill": "street", "fair": "street"}.get(where, where), time]
	add_child(Plate.new(far + "_far", [[-60, -14, 60, 24, -34.0]], [], -7))
	add_child(Plate.new(near + "_near", [[-W, -9.0, W, 14.0, -6.0]], [], -4))
	add_child(Plate.new(near + "_near", [FRONT], [TOP], -3))
	if where == "harbour":      # the lamp lights the quay
		for p in get_children():
			if p is Plate: (p as Plate).put("glow", 0.28)
	if time == "day": _birds()


func _sky(c: Array) -> void:
	var g := Gradient.new()
	g.set_color(0, Color(c[0]))
	g.set_color(1, Color(c[1]))
	g.set_offset(0, 0.367)
	g.set_offset(1, 0.54)
	var tx := GradientTexture2D.new()
	tx.gradient = g
	tx.fill_from = Vector2(0, 0)
	tx.fill_to = Vector2(0, 1)
	tx.width = 8
	tx.height = 768
	var q := QuadMesh.new()
	q.size = Vector2(150, 138)      # tall enough for a telephone held upright
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_texture = tx
	var n := MeshInstance3D.new()
	n.mesh = q
	n.material_override = m
	n.position = Vector3(0, 3, -50)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)
	if time in ["night", "dusk"]:
		var stars := add("stars" + time, func(k: Kit) -> void:
			var r := RandomNumberGenerator.new()
			r.seed = 11
			k.mat("flat:#fff3cc")
			for i in (190 if time == "night" else 46):
				k.put(Vector3(r.randf_range(-44, 44), r.randf_range(2 if time == "night" else 9, 24), -49.5)).disc(r.randf_range(0.05, 0.17), 0, 0.02, 0.0, 6), false)
		_moves.append([stars, "twinkle", 0.0, 0.0])
	if time == "night" or kind == "hill":
		add("moon", func(k: Kit) -> void:
			k.mat("flat:#fff4cf").put(Vector3(-17.0, 13.5, -49)).disc(2.5, 0, 0.05, 0.0, 44)
			k.mat("flat:#f3e2ad")
			for q2: Array in [[-0.7, 0.6, 0.55], [0.8, -0.3, 0.4], [-0.2, -1.1, 0.35]]: k.put(Vector3(-17.0 + q2[0], 13.5 + q2[1], -48.95)).disc(q2[2], 0, 0.06, 0.0, 20)
			k.put(Vector3.ZERO), false)
		_light(Vector3(-17.0, 13.5, -48.8), 12.0, 0.4)
	if kind == "hill": _constellations()
	for i in (2 if kind == "hill" else 5):
		var cl := Plate.new("cloud-%d" % (i % 3 + 1), [[-12, -5.5, 12, 5.5, 0.0]], [], -8)
		cl.put("tint", Color(c[5]))
		cl.position = Vector3(-40 + i * 20.0, 13.0 + (i * 7 % 3) * 2.6, -46 + i * 0.3)
		cl.scale = Vector3.ONE * (0.72 + 0.16 * (i % 3))
		if kind == "hill":      # the moon and the stars are what matters here
			cl.position = Vector3(-34 + i * 44.0, 5.0 + i * 1.5, -46)
			cl.scale *= 0.7
		add_child(cl)
		_moves.append([cl, "drift", 0.35 + 0.12 * (i % 3), 0.0])


## The pictures in the stars that the music box and the orrery are about.
func _constellations() -> void:
	add("shapes", func(k: Kit) -> void:
		var pts := [Vector2(-13, 11), Vector2(-10, 12.5), Vector2(-7.6, 11.4), Vector2(-5.2, 12.6), Vector2(-2.0, 11.0), Vector2(-3.0, 8.6), Vector2(3, 13), Vector2(6, 11.8), Vector2(8.5, 13.2), Vector2(7.6, 9.8), Vector2(4.2, 9.2)]
		for i in pts.size(): pts[i] = pts[i] * Vector2(1.32, 1.05) + Vector2(3.4, 1.2)
		k.mat("flat:#fffbe6")
		for q: Vector2 in pts: k.put(Vector3(q.x, q.y, -48)).disc(0.34, 0, 0.05, 0.0, 12)
		k.put(Vector3.ZERO).mat("flat:#b9c6ff")
		for e: Array in [[0, 1], [1, 2], [2, 3], [3, 4], [4, 5], [5, 2], [6, 7], [7, 8], [8, 9], [9, 10], [10, 7]]:
			k.tube([Vector3(pts[e[0]].x, pts[e[0]].y, -48.1), Vector3(pts[e[1]].x, pts[e[1]].y, -48.1)], 0.07, 5), false)


## The big wheel turns, and its cabins stay upright.
func _wheel() -> void:
	var z := -18.0
	var mid := Vector2(8.2, 4.2) * 16.8 / (16.8 + 25.0)
	var r := 7.3 * 16.8 / 41.8
	var w := Plate.new("fair-day_wheel", [[-W, -16, W * 1.4, 26, z]], [], -6)
	w.put("pivot", mid)
	add_child(w)
	_moves.append([w, "wheel", 0.0, 0.0])
	for i in 12:
		var a := TAU * i / 12
		var at := mid + Vector2.from_angle(a) * r
		var g := Plate.new("fair-day_cabins", [[-W, -16, W * 1.4, 26, z + 0.1]], [], -5)
		g.put("only", Vector4(at.x - 0.62, at.y - 0.56, at.x + 0.62, at.y + 0.66))
		add_child(g)
		_moves.append([g, "cabin", a, r])


func _birds() -> void:
	for i in 3:
		var b := add("gull", func(k: Kit) -> void:
			k.mat("flat:#ffffff").prism([Vector2(0, 0), Vector2(0.5, 0.24), Vector2(1.1, 0.12), Vector2(0.5, 0.36), Vector2(0, 0.14), Vector2(-0.5, 0.36), Vector2(-1.1, 0.12), Vector2(-0.5, 0.24)], 0, 0.02, 0.0), false)
		_moves.append([b, "gull", i * 9.0, 0.0])


## A ray of light that grows wider and fainter.
static func _ray(long: float, thin: float, wide: float) -> ArrayMesh:
	var v := PackedVector3Array()
	var c := PackedColorArray()
	var n := 14
	for i in n + 1:
		var u := float(i) / n
		var l := Color(1.0, 0.92, 0.62) * (0.62 * pow(1.0 - u, 1.5))
		var h := lerpf(thin, wide, u)
		v.append_array([Vector3(u * long, h, 0), Vector3(u * long, 0, 0), Vector3(u * long, -h, 0)])
		c.append_array([Color.BLACK, l, Color.BLACK])
	var f := PackedInt32Array()
	for i in n:
		for q in 2:
			var a := i * 3 + q
			f.append_array([a, a + 3, a + 1, a + 1, a + 3, a + 4])
	var m := []
	m.resize(Mesh.ARRAY_MAX)
	m[Mesh.ARRAY_VERTEX] = v
	m[Mesh.ARRAY_COLOR] = c
	m[Mesh.ARRAY_INDEX] = f
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, m)
	return out


static func _add() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.vertex_color_use_as_albedo = true
	m.render_priority = -5
	return m


func _light(at: Vector3, size: float, much: float) -> void:
	var g := Parts.glow(Color(1, 0.84, 0.5), size)
	g.position = at
	Parts.shine(g, much)
	add_child(g)
	_moves.append([g, "lamp", much, randf() * 9.0])


func _dust(many: int) -> void:
	for i in many:
		var g := Parts.glow(Color(1, 0.93, 0.72), randf_range(0.09, 0.2))
		Parts.shine(g, 0.6)
		add_child(g)
		_moves.append([g, "dust", randf() * 40.0, randf()])


func _rain(near: float) -> void:
	for i in 26:
		var d := add("drop", func(k: Kit) -> void: k.mat("flat:#cfe2f04d").box(Vector3.ZERO, Vector3(0.035, 1.1, 0.01), 0.0), false)
		d.rotation.z = -0.16
		if near > 0.0: _moves.append([d, "rain", randf() * 9.0, randf()])
		else: d.queue_free()


func _bell(at: Vector3, size: float) -> void:
	var bell := add("doorbell", func(k: Kit) -> void:
		k.mat("clean:gold").lathe([Vector2(0, 0), Vector2(0.09, -0.02), Vector2(0.2, -0.16), Vector2(0.24, -0.34), Vector2(0.33, -0.44), Vector2(0.28, -0.44), Vector2(0, -0.3)], 32, true)
		k.ball(Vector3(0, -0.46, 0), 0.08)
		k.mat("clean:iron").tube([Vector3(0, -0.03, 0), Vector3(0, 0.6, 0)], 0.03))
	bell.position = at
	bell.scale = Vector3.ONE * size
	spots["bell"] = at
	_moves.append([bell, "swing", 0.0, 0.0])


## A nest of twigs; the shiny things in it are put there by the story.
static func nest_mesh() -> MeshInstance3D:
	return Kit.once("nesttwigs", func(k: Kit) -> void:
		var r := RandomNumberGenerator.new()
		r.seed = 5
		for i in 110:
			var a := r.randf() * TAU
			var q := r.randf_range(1.0, 1.35)
			var y := r.randf_range(0.05, 0.75)
			var b := a + r.randf_range(0.5, 0.9)
			k.mat(["#8d5f39", "#a87848", "#74492b"][i % 3])
			k.tube([Vector3(cos(a) * q, y, sin(a) * q * 0.7), Vector3(cos((a + b) * 0.5) * q * 1.1, y + 0.1, sin((a + b) * 0.5) * q * 0.77), Vector3(cos(b) * q, y + r.randf_range(-0.1, 0.2), sin(b) * q * 0.7)], 0.055, 6))


func ring_bell() -> void:
	for m in _moves:
		if m[1] == "swing": m[2] = 1.0


func _process(dt: float) -> void:
	_t += dt
	for m in _moves:
		var n: Node3D = m[0]
		match m[1]:
			"drift":
				n.position.x += float(m[2]) * dt
				if n.position.x > 52.0: n.position.x = -52.0
			"swing":
				m[2] = maxf(0.0, float(m[2]) - dt * 0.35)
				n.rotation.z = sin(_t * 9.0) * 0.55 * float(m[2])
			"beam": n.rotation.y = sin(_t * 0.5) * 0.9
			"lamp": Parts.shine(n, float(m[2]) * (1.0 + 0.09 * sin(_t * 2.1 + float(m[3])) + 0.05 * sin(_t * 7.3 + float(m[3]))))
			"dust":
				var u := _t * 0.16 + float(m[2])
				n.position = Vector3(sin(u * 0.7 + float(m[3]) * 40.0) * 8.5, -1.6 + fposmod(u * 0.35, 1.0) * 6.2, -2.0 + float(m[3]) * 1.4)
				Parts.shine(n, 0.6 * sin(fposmod(u * 0.35, 1.0) * PI))
			"wheel": (n as Plate).put("spin", _t * 0.14)
			"cabin":
				var a := float(m[2])
				var b := a + _t * 0.14
				(n as Plate).put("shift", (Vector2.from_angle(b) - Vector2.from_angle(a)) * float(m[3]))
			"gull":
				var g := _t * 1.5 + float(m[2])
				n.position = Vector3(fposmod(g, 60.0) - 30.0, 7.5 + sin(g * 0.5) * 1.4 + float(m[2]) * 0.12, -28.0)
				n.scale = Vector3(1.0, 0.5 + 0.8 * absf(sin(_t * 3.2 + float(m[2]))), 1.0)
			"rain":
				var f := fposmod(_t * 1.5 + float(m[2]), 1.0)
				n.position = Vector3(-13.0 + fposmod(float(m[3]) * 97.0 + floorf(_t * 1.5 + float(m[2])) * 7.3, 26.0) - f * 1.7, 6.5 - f * 12.0, -2.4 + float(m[3]) * 1.0)
			"twinkle": pass
