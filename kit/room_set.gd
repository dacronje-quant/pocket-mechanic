class_name RoomSet
extends Node3D
## A room inside a machine: its picture from tools/scenes (wall, workbench and what belongs to
## that machine) and in the quiet middle the board to build on, at z = 0.

const DIST := 16.8
const FOV := 30.0
const WIDE := 18.4          # from one room of the house to the next
const HIGH := 9.6
const WALL := -0.62         # where the board hangs
const BACK := -3.2          # and the wall behind it

## wall, panel below, trim, workbench, board
const LOOKS := {
	"clock": ["#47696a", "#34504f", "#b98a4a", "#503323", "#24383b"],
	"music": ["#7a4d60", "#5a3546", "#c79a5e", "#4a2d22", "#352230"],
	"train": ["#6d9cb8", "#4d7a96", "#d9b36a", "#64432c", "#27435a"],
	"radio": ["#5d5a6e", "#454254", "#c08a4c", "#4f3527", "#282633"],
	"tea": ["#6f8f74", "#506e58", "#c99b5b", "#5c3e2a", "#263b30"],
	"bertie": ["#a4645a", "#6d3f43", "#e0b765", "#5a3a2a", "#2a2f48"],
	"orrery": ["#38447c", "#2a3460", "#c4a25e", "#46332f", "#181e40"],
	"tower": ["#7d7990", "#5d5a70", "#c2a15f", "#4e3a30", "#2c2940"],
}

var floor_y := -2.62
var front_z := 2.0
var look: Array
var _wall: Plate
## seen from afar a room ends at its own walls; close by it may be wider than its place in the house
var near := true:
	set(v):
		near = v
		_wall.put("crop", Vector4(-99, -99, 99, 99) if v else Vector4(-WIDE * 0.5, -4.25, WIDE * 0.5, 5.25))
var _veil: MeshInstance3D
var dim := 0.0:
	set(v):
		dim = v
		if _veil:
			_veil.visible = v > 0.01
			(_veil.material_override as StandardMaterial3D).albedo_color.a = v * 0.62


func _init(paint: String, mirror := false, _tint := Color.WHITE, board := true) -> void:
	look = LOOKS.get(paint, LOOKS.clock)
	_wall = Plate.new("room-" + paint, [[-16.0, floor_y, 16.0, 34.0, BACK], [-16.0, floor_y - 30.0, 16.0, floor_y, 2.05]], [[-16.0, 16.0, BACK, 2.05, floor_y]], -4)
	_wall.put("flip", -1.0 if mirror else 1.0)
	add_child(_wall)
	if board:
		add_child(Kit.once("board" + paint, _board.bind(look), false))
		var face := MeshInstance3D.new()
		var fq := QuadMesh.new()
		fq.size = Vector2(11.9, 5.7)
		face.mesh = fq
		face.position = Vector3(0, 0.95, WALL + 0.095)
		face.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var fm := ShaderMaterial.new()
		fm.shader = preload("res://kit/board.gdshader")
		fm.set_shader_parameter("colour", Color(str(look[4])))
		face.material_override = fm
		add_child(face)
	_veil = MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(WIDE - 0.1, HIGH - 0.1)
	_veil.mesh = q
	_veil.position = Vector3(0, 0.3, front_z + 0.02)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(0.05, 0.06, 0.13, 0.0)
	_veil.material_override = m
	_veil.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_veil.visible = false
	add_child(_veil)


static func shade(c: String, by: float) -> String:
	var q := Color(c)
	return "plain:#" + (q.lightened(by) if by > 0.0 else q.darkened(-by)).to_html(false)


static func _board(k: Kit, c: Array) -> void:
	var w := 11.9
	var h := 5.7
	var at := Vector2(0, 0.95)
	k.mat("flat:" + str(c[4])).prism(_round(at, w, h, 0.45), WALL - 0.05, WALL + 0.09, 0.03)
	k.mat("clean:brass")
	var line := PackedVector3Array()
	for q in _round(at, w, h, 0.45):
		line.append(Vector3(q.x, q.y, WALL + 0.09))
	k.tube(line, 0.14, 12, true)
	k.mat("clean:brass")
	for x: float in [-3.6, 3.6]:
		k.box(Vector3(x, -2.27, WALL - 0.05), Vector3(0.24, 0.8, 0.2), 0.04)
		k.box(Vector3(x, -2.55, WALL - 0.05), Vector3(0.8, 0.14, 0.7), 0.04)


static func _round(at: Vector2, w: float, h: float, r: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for c: Array in [[1, 1, 0.0], [-1, 1, 0.5], [-1, -1, 1.0], [1, -1, 1.5]]:
		for i in 7:
			var a := PI * (float(c[2]) + 0.5 * i / 6.0)
			out.append(at + Vector2(c[0] * (w * 0.5 - r), c[1] * (h * 0.5 - r)) + Vector2.from_angle(a) * r)
	return out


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
