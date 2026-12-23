class_name RoomSet
extends Node3D
## A painted room with a real wall, bench and light. 16 wide and 9 high as the
## resting camera sees it; the board to build on is at z = 0.

const DIST := 16.8
const FOV := 30.0

## How far down the picture the bench begins and ends, for each painting.
const BENCH := {
	"clock": [0.795, 0.855], "music": [0.80, 0.87], "train": [0.79, 0.86], "radio": [0.80, 0.905],
	"tea": [0.775, 0.85], "bertie": [0.835, 0.905], "orrery": [0.80, 0.90], "tower": [0.79, 0.85],
}
const WALL := -0.62
## The plain board each machine is mounted on: one quiet dark colour, so parts shine.
const BOARD := {
	"clock": "#2f4b4d", "music": "#50303f", "train": "#33506b", "radio": "#3d3429",
	"tea": "#35503f", "bertie": "#3a4560", "orrery": "#262f55", "tower": "#3f3b57",
}

var floor_y := -2.7
var front_z := 2.0
var sheet: ShaderMaterial


func _init(paint: String, mirror := false, tint := Color.WHITE) -> void:
	sheet = ShaderMaterial.new()
	sheet.shader = preload("res://kit/set.gdshader")
	sheet.set_shader_parameter("paint", load("res://art/rooms/%s.webp" % paint))
	sheet.set_shader_parameter("mirror", -1.0 if mirror else 1.0)
	sheet.set_shader_parameter("tint", tint)
	var b: Array = BENCH.get(paint, [0.8, 0.86])
	var y0 := 4.5 - 9.0 * float(b[0])
	var y1 := 4.5 - 9.0 * float(b[1])
	floor_y = y0 * (DIST - WALL) / DIST
	front_z = DIST - floor_y * DIST / y1
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var wide := 11.0
	_quad(st, Vector3(-wide, floor_y, WALL), Vector3(wide, floor_y, WALL), Vector3(wide, 7, WALL), Vector3(-wide, 7, WALL), Vector3.BACK)
	_quad(st, Vector3(-wide, floor_y, front_z), Vector3(wide, floor_y, front_z), Vector3(wide, floor_y, WALL), Vector3(-wide, floor_y, WALL), Vector3.UP)
	_quad(st, Vector3(-wide, -7, front_z), Vector3(wide, -7, front_z), Vector3(wide, floor_y, front_z), Vector3(-wide, floor_y, front_z), Vector3.BACK)
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	m.material_override = sheet
	add_child(m)
	var w := 11.9
	var h := 5.7
	var at := Vector2(0, 0.95)
	add_child(Kit.once("board" + paint, func(k: Kit) -> void:
		k.mat("plain:" + str(BOARD.get(paint, "#2f4b4d")))
		k.prism(_round(at, w, h, 0.45), WALL - 0.05, WALL + 0.09, 0.03)
		k.mat("darkwood")
		var line := PackedVector3Array()
		for q in _round(at, w, h, 0.45):
			line.append(Vector3(q.x, q.y, WALL + 0.09))
		k.tube(line, 0.1, 8, true)
		k.mat("brass")
		for x: float in [-1.0, 1.0]:
			for y: float in [-1.0, 1.0]:
				k.bolt(Vector3(at.x + x * (w * 0.5 - 0.35), at.y + y * (h * 0.5 - 0.35), WALL + 0.09), 0.1)))


static func _round(at: Vector2, w: float, h: float, r: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for c: Array in [[1, 1, 0.0], [-1, 1, 0.5], [-1, -1, 1.0], [1, -1, 1.5]]:
		for i in 7:
			var a := PI * (float(c[2]) + 0.5 * i / 6.0)
			out.append(at + Vector2(c[0] * (w * 0.5 - r), c[1] * (h * 0.5 - r)) + Vector2.from_angle(a) * r)
	return out


func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3) -> void:
	for p: Vector3 in [a, c, b, a, d, c]:
		st.set_normal(n)
		st.add_vertex(p)


func _process(_dt: float) -> void:
	sheet.set_shader_parameter("middle", global_position)


static func lights(parent: Node3D) -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.85, -0.55, 0)
	sun.light_color = Color(1.0, 0.92, 0.78)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	sun.shadow_blur = 1.6
	sun.shadow_opacity = 0.85
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 34.0
	parent.add_child(sun)
	var we := WorldEnvironment.new()
	we.environment = air()
	parent.add_child(we)


static func air() -> Environment:
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.10, 0.07, 0.06)
	var sky := Sky.new()
	var pano := PanoramaSkyMaterial.new()
	pano.panorama = _workshop()
	sky.sky_material = pano
	sky.radiance_size = Sky.RADIANCE_SIZE_128
	e.sky = sky
	e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	e.ambient_light_energy = 0.75
	e.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	e.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	return e


## What polished metal sees around it: a warm workshop with a window and lamps.
static func _workshop() -> ImageTexture:
	var img := Image.create(256, 128, false, Image.FORMAT_RGBF)
	for y in 128:
		for x in 256:
			var v := y / 127.0
			var u := x / 255.0
			var c := Color(0.62, 0.50, 0.38).lerp(Color(0.95, 0.86, 0.72), smoothstep(0.55, 0.0, v))
			c = c.lerp(Color(0.50, 0.33, 0.21), smoothstep(0.48, 0.62, v))
			for l: Array in [[0.12, 0.25, 0.07, 0.12, Color(2.6, 2.7, 3.0)], [0.42, 0.2, 0.05, 0.07, Color(3.4, 2.4, 1.4)], [0.63, 0.3, 0.04, 0.16, Color(2.0, 1.7, 1.3)], [0.86, 0.22, 0.09, 0.08, Color(2.8, 2.2, 1.5)]]:
				var dx := absf(u - l[0])
				dx = minf(dx, 1.0 - dx)
				var dy := absf(v - l[1])
				var k := smoothstep(1.15, 0.85, dx / l[2]) * smoothstep(1.15, 0.85, dy / l[3])
				c = c.lerp(l[4], k)
			img.set_pixel(x, y, c)
	return ImageTexture.create_from_image(img)
