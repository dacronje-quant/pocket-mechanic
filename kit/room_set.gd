class_name RoomSet
extends Node3D
## A room of the doll's house: a wall, a workbench, a window and one big thing that says
## where we are. All of it is quiet and plain, so that the machine on the board, Kip and the
## buttons are what one sees. The board to build on is at z = 0.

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
var _spin: Array = []       # [node, speed] slow things in the background
var _veil: MeshInstance3D
var dim := 0.0:
	set(v):
		dim = v
		if _veil:
			_veil.visible = v > 0.01
			(_veil.material_override as StandardMaterial3D).albedo_color.a = v * 0.62


func _init(paint: String, mirror := false, _tint := Color.WHITE, board := true) -> void:
	look = LOOKS.get(paint, LOOKS.clock)
	var shell := Kit.once("room" + paint, _shell.bind(look), false)
	shell.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(shell)
	var decor := Node3D.new()
	decor.scale.x = -1.0 if mirror else 1.0
	add_child(decor)
	decor.add_child(Kit.once("window" + paint, _window.bind(paint, look), false))
	decor.add_child(Kit.once("decor" + paint, _decor.bind(paint, look), false))
	_moving(paint, decor)
	if board:
		add_child(Kit.once("board" + paint, _board.bind(look), false))
	_veil = MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(WIDE, HIGH)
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


static func _shell(k: Kit, c: Array) -> void:
	var w := WIDE * 0.5
	var fy := -2.62
	k.mat(shade(c[0], 0.0)).box(Vector3(0, 1.5, BACK - 0.1), Vector3(WIDE, 8.6, 0.2), 0.0)
	# boards up to the height of a hand, with a rail on top
	k.mat(shade(c[1], 0.0)).box(Vector3(0, -1.55, BACK + 0.05), Vector3(WIDE, 2.2, 0.12), 0.0)
	k.mat(shade(c[1], -0.16))
	for i in 24:
		k.box(Vector3(-w + (i + 0.5) * WIDE / 24.0, -1.55, BACK + 0.112), Vector3(0.05, 2.1, 0.01), 0.0)
	k.mat(shade(c[2], -0.3)).box(Vector3(0, -0.42, BACK + 0.12), Vector3(WIDE, 0.12, 0.2), 0.03)
	# sides and ceiling
	k.mat(shade(c[1], -0.18))
	for s: float in [-1.0, 1.0]:
		k.box(Vector3(s * (w - 0.1), 0.5, -0.6), Vector3(0.2, 9.0, 5.2), 0.0)
	k.box(Vector3(0, 5.0, -0.6), Vector3(WIDE, 0.2, 5.2), 0.0)
	# the workbench
	k.mat(shade(c[3], 0.02)).box(Vector3(0, fy - 0.1, (BACK + 2.0) * 0.5), Vector3(WIDE, 0.2, 2.0 - BACK), 0.05)
	k.mat(shade(c[3], -0.10))
	for i in 3:
		k.box(Vector3(0, fy + 0.002, -1.6 + i * 1.25), Vector3(WIDE, 0.004, 0.03), 0.0)
	k.mat(shade(c[3], -0.32)).box(Vector3(0, fy - 1.05, 0.9), Vector3(WIDE, 1.72, 1.8), 0.0)
	for i in 6:
		var x := (i - 2.5) * WIDE / 6.0
		k.mat(shade(c[3], -0.16)).box(Vector3(x, fy - 0.86, 1.82), Vector3(WIDE / 6.0 - 0.3, 1.05, 0.08), 0.03)
		k.mat(shade(c[2], -0.12)).ball(Vector3(x, fy - 0.86, 1.92), 0.1, Vector3(1.6, 0.6, 0.8), 6, 12)


static func _board(k: Kit, c: Array) -> void:
	var w := 11.9
	var h := 5.7
	var at := Vector2(0, 0.95)
	k.mat("plain:" + str(c[4])).prism(_round(at, w, h, 0.45), WALL - 0.05, WALL + 0.09, 0.03)
	k.mat(shade(c[2], -0.05))
	var line := PackedVector3Array()
	for q in _round(at, w, h, 0.45):
		line.append(Vector3(q.x, q.y, WALL + 0.09))
	k.tube(line, 0.1, 8, true)
	k.mat(shade(c[2], -0.3))
	for x: float in [-3.6, 3.6]:
		k.box(Vector3(x, -2.27, WALL - 0.05), Vector3(0.24, 0.8, 0.2), 0.04)
		k.box(Vector3(x, -2.55, WALL - 0.05), Vector3(0.8, 0.14, 0.7), 0.04)


## A window at the left. Outside: sky, hills and the clock tower, in four flat colours.
static func _window(k: Kit, paint: String, c: Array) -> void:
	var at := Vector3(-8.0, 1.75, BACK + 0.02)
	var night := paint in ["orrery", "radio"]
	var sky := ["plain:#2b3a6b", "plain:#20305a", "plain:#182548", "plain:#f4e3a0"] if night else ["plain:#a9d6e0", "plain:#7fb3a4", "plain:#5d9186", "plain:#fff3d6"]
	var r := 0.95
	k.put(at)
	k.mat(sky[0]).disc(r, 0.0, 0.02, 0.0, 40)
	k.mat(sky[3])
	if night:
		k.put(at + Vector3(0.3, 0.4, 0)).disc(0.2, 0.0, 0.03, 0.0, 20)
		for q: Array in [[-0.5, 0.5], [-0.2, 0.2], [0.55, -0.02], [-0.62, 0.05], [0.0, 0.7]]:
			k.put(at + Vector3(q[0], q[1], 0)).disc(0.03, 0.0, 0.03, 0.0, 6)
	else:
		for q: Array in [[-0.35, 0.42, 0.17], [-0.15, 0.48, 0.22], [0.08, 0.42, 0.15]]:
			k.put(at + Vector3(q[0], q[1], 0)).disc(q[2], 0.0, 0.03, 0.0, 16)
	k.put(at)
	for l: Array in [[sky[1], -0.12, 0.16, 1.2, 0.03], [sky[2], -0.42, 0.1, 3.0, 0.05]]:
		var p := PackedVector2Array()
		for i in 21:
			var x := lerpf(-1.0, 1.0, i / 20.0) * r * 0.985
			p.append(Vector2(x, clampf(float(l[1]) + sin(x * 2.6 + float(l[3])) * float(l[2]), -sqrt(maxf(0.0, r * r - x * x)) + 0.01, 2.0)))
		for i in range(19, 0, -1):
			var x := lerpf(-1.0, 1.0, i / 20.0) * r * 0.985
			p.append(Vector2(x, -sqrt(maxf(0.0, r * r - x * x))))
		k.mat(l[0]).prism(p, 0.0, l[4], 0.0)
	k.mat(sky[2]).prism([Vector2(0.42, -0.2), Vector2(0.62, -0.2), Vector2(0.62, 0.22), Vector2(0.52, 0.42), Vector2(0.42, 0.22)], 0.0, 0.045, 0.0)
	k.mat(sky[3]).put(at + Vector3(0.52, 0.12, 0.0)).disc(0.055, 0.0, 0.06, 0.0, 12)
	k.put(at).mat(shade(c[2], -0.1)).torus(Vector3(0, 0, 0.06), r + 0.06, 0.11, Vector3.BACK, 40)
	k.box(Vector3(0, 0, 0.08), Vector3(0.07, r * 2.0, 0.07), 0.01)
	k.box(Vector3(0, 0, 0.08), Vector3(r * 2.0, 0.07, 0.07), 0.01)
	k.put(Vector3.ZERO)


## The one big thing, at the right, and a little along the top.
static func _decor(k: Kit, paint: String, c: Array) -> void:
	var b := BACK
	var hi := shade(c[0], 0.16)
	var lo := shade(c[0], -0.2)
	var trim := shade(c[2], -0.18)
	match paint:
		"clock":
			k.mat(lo)
			for q: Array in [[-3.2, 4.4, 1.1], [3.4, 4.6, 1.3], [0.2, 4.9, 0.9]]:
				k.put(Vector3(q[0], q[1], b + 0.03)).rim(Parts.gear_outline(int(q[2] / Parts.TOOTH)), q[2] * 0.62, 0.0, 0.06, 0.0)
			k.put(Vector3.ZERO)
		"music":
			k.mat("plain:#6b3046")
			for i in 5:
				k.put(Vector3(8.9 - i * 0.4, 0, b + 0.35 + 0.12 * (i % 2))).post(0.27, 0.27, -2.6, 5.0, 0.04, 12)
			k.put(Vector3.ZERO).mat("plain:#5c2a3f")
			for i in 9:
				k.ball(Vector3(-7.2 + i * 1.8, 5.0, b + 0.5), 1.0, Vector3(1, 0.75, 0.3), 8, 16)
		"train":
			k.mat("plain:#7fb77e").ball(Vector3(7.0, -2.6, b + 0.3), 2.0, Vector3(1.3, 1.1, 0.3), 10, 24)
			k.mat("plain:#6aa56c").ball(Vector3(9.2, -2.7, b + 0.7), 1.8, Vector3(1.1, 1.2, 0.3), 10, 24)
			k.mat("plain:#f3e4c4").box(Vector3(7.7, 0.0, b + 0.5), Vector3(0.7, 0.8, 0.5), 0.03)
			k.mat("plain:#c65b4a").prism([Vector2(7.2, 0.4), Vector2(8.2, 0.4), Vector2(7.7, 1.0)], b + 0.2, b + 0.8, 0.02)
			k.mat("plain:#e6f1f3")
			for q: Array in [[-5.0, 4.6], [1.0, 4.75], [6.6, 3.9]]:
				for o: Array in [[-0.45, 0.0, 0.32], [0.0, 0.12, 0.44], [0.45, 0.0, 0.3]]:
					k.ball(Vector3(q[0] + o[0], q[1] + o[1], b + 0.4), o[2], Vector3(1, 0.8, 0.4), 8, 16)
		"radio":
			for i in 3:
				var x := 7.15 + i * 0.78
				k.mat(trim).put(Vector3(x, 0, b + 0.6)).post(0.3, 0.3, -0.36 + i * 0.12, 0.05 + i * 0.12, 0.05)
				k.mat("glow:#d98a45").post(0.1, 0.06, 0.1 + i * 0.12, 1.0 + i * 0.12, 0.02, 10)
				k.mat("glass:#ffd9a838").lathe([Vector2(0.27, 0.05 + i * 0.12), Vector2(0.29, 0.9 + i * 0.12), Vector2(0.2, 1.25 + i * 0.12), Vector2(0.0, 1.36 + i * 0.12)], 18, true)
			k.put(Vector3.ZERO).mat(shade("#b06a42", -0.15))
			k.spring(Vector3(-6.0, 4.75, b + 0.4), Vector3(6.4, 4.75, b + 0.4), 0.24, 0.05, 34, 10)
		"tea":
			k.mat(shade("#94583c", -0.2))
			k.put(Vector3(8.1, 0, b + 0.9)).post(0.85, 0.85, -2.6, 1.3, 0.1, 28)
			k.ball(Vector3(0, 1.25, 0), 0.85, Vector3(1, 0.6, 1), 10, 28)
			k.mat(trim)
			for y: float in [-1.6, 0.0, 1.1]:
				k.torus(Vector3(0, y, 0), 0.87, 0.06, Vector3.UP, 28)
			k.put(Vector3.ZERO)
			k.tube([Vector3(8.1, 1.7, b + 0.9), Vector3(8.1, 4.3, b + 0.9), Vector3(7.8, 4.62, b + 0.9), Vector3(-9, 4.62, b + 0.9)], 0.13, 10)
			k.mat("cream").disc(0.0001, 0, 0.001)
			k.put(Vector3(8.1, 0.6, b + 1.75)).disc(0.3, 0, 0.06, 0.02)
			k.mat("plain:#c0442f").box(Vector3(0.06, 0.08, 0.08), Vector3(0.05, 0.3, 0.02), 0.0)
			k.put(Vector3.ZERO)
		"bertie":
			k.mat(shade("#e6cfa0", -0.06))
			for i in 9:
				if i % 2 == 0:
					k.box(Vector3((i - 4) * WIDE / 9.0, 2.3, b + 0.02), Vector3(WIDE / 9.0, 5.4, 0.06), 0.0)
			for i in 14:
				var x := -8.6 + i * 1.32
				k.mat(["plain:#d9a441", "plain:#4d8a96", "plain:#c4574a"][i % 3])
				k.prism([Vector2(x - 0.4, 4.62), Vector2(x + 0.4, 4.62), Vector2(x, 3.95)], b + 0.3, b + 0.34, 0.0)
			k.mat(trim).tube([Vector3(-9, 4.65, b + 0.3), Vector3(9, 4.65, b + 0.3)], 0.04)
			k.mat("plain:#4a5578").put(Vector3(8.0, -2.62, b + 0.9)).post(0.85, 0.65, 0.0, 0.9, 0.05)
			k.mat("plain:#e6cfa0").post(0.6, 0.6, 0.86, 0.96, 0.02)
			k.put(Vector3.ZERO)
		"orrery":
			k.mat("plain:#f6e7a8")
			var r := RandomNumberGenerator.new()
			r.seed = 4
			for i in 46:
				k.put(Vector3(r.randf_range(-9, 9), r.randf_range(-0.2, 4.8), b + 0.02)).disc(r.randf_range(0.025, 0.06), 0, 0.02, 0.0, 6)
			k.put(Vector3.ZERO)
		"tower":
			k.mat(lo)
			for y in 7:
				k.box(Vector3(0, -0.2 + y * 0.8, b + 0.005), Vector3(WIDE, 0.05, 0.02), 0.0)
				for x in 9:
					k.box(Vector3(-8.2 + x * 2.05 + (y % 2) * 1.0, 0.2 + y * 0.8, b + 0.005), Vector3(0.05, 0.8, 0.02), 0.0)
			k.mat(trim).put(Vector3(8.0, 1.2, b + 0.9))
			k.lathe([Vector2(0, 1.25), Vector2(0.18, 1.22), Vector2(0.42, 0.95), Vector2(0.5, 0.35), Vector2(0.72, 0.0), Vector2(0.78, -0.1), Vector2(0.7, -0.1), Vector2(0.0, 0.1)], 28, true)
			k.ball(Vector3(0, -0.16, 0), 0.15)
			k.tube([Vector3(0, 1.2, 0), Vector3(0, 3.6, 0)], 0.05)
			k.put(Vector3.ZERO)


func _moving(paint: String, parent: Node3D) -> void:
	match paint:
		"clock":
			for q: Array in [[8.0, 1.9, 18, 0.14, "#8a6d42"], [8.55, 0.42, 10, -0.252, "#6f5a3a"]]:
				var g := Kit.once("wallgear%d" % q[2], func(k: Kit) -> void:
					var r := Parts.gear_r(q[2])
					k.mat("plain:" + q[4]).rim(Parts.gear_outline(q[2]), r * 0.62, 0.0, 0.14, 0.02)
					for i in 3:
						k.put(Vector3(0, 0, 0.07), Basis(Vector3.BACK, PI * i / 3)).box(Vector3.ZERO, Vector3(r * 1.3, 0.14, 0.1), 0.02)
					k.put(Vector3.ZERO).disc(r * 0.24, 0, 0.2, 0.02), false)
				g.position = Vector3(q[0], q[1], BACK + 0.15)
				parent.add_child(g)
				_spin.append([g, q[3]])
		"orrery":
			for q: Array in [[7.4, 2.6, 0.55, "#c98a4a", 0.1], [8.5, 1.0, 0.36, "#6f9fc0", -0.15], [-4.6, 4.5, 0.32, "#b8607a", 0.2], [3.0, 4.6, 0.24, "#8fb06f", 0.2]]:
				var p := Kit.once("planet" + q[3], func(k: Kit) -> void:
					k.mat("plain:" + q[3]).ball(Vector3.ZERO, q[2], Vector3.ONE, 12, 22)
					if q[2] > 0.5:
						k.mat("plain:#d8c08a").put(Vector3.ZERO, Basis(Vector3(1, 0, 0.3).normalized(), 1.25)).disc(q[2] * 1.75, -0.02, 0.02, 0.0, 36, q[2] * 1.3)
					k.put(Vector3.ZERO).mat("plain:#8d8157").tube([Vector3(0, q[2], 0), Vector3(0, 5.0 - q[1], 0)], 0.02, 6), false)
				p.position = Vector3(q[0], q[1], BACK + 0.9)
				parent.add_child(p)
				_spin.append([p, 0.0, q[4]])


func _process(dt: float) -> void:
	for s in _spin:
		if s[1] != 0.0:
			(s[0] as Node3D).rotation.z += s[1] * dt
		elif s.size() > 2:
			(s[0] as Node3D).rotation.z = sin(Time.get_ticks_msec() * 0.0006 + s[2] * 30.0) * 0.03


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
