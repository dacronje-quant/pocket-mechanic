class_name Place
extends Node3D
## The stages of the story, built from plain painted wood: a sky, a few big shapes and a ledge in
## front for Kip. People stand behind the ledge, their feet at FEET. Nothing in the back is
## small, sharp or bright, so that whoever speaks is what one sees.

const FEET := -4.3
const LEDGE := -2.62
const W := 30.0

## sky above, sky below, far, near, sun colour, sun, air
const TIMES := {
	"day": ["#7fc0dc", "#f6e8c8", "#8fb8a6", "#6d9f8c", Color(1.0, 0.94, 0.82), 0.95, 0.62],
	"dusk": ["#3f4a80", "#f0a071", "#6a6490", "#4d4a72", Color(1.0, 0.78, 0.6), 1.0, 0.66],
	"night": ["#121a3c", "#34467e", "#26315c", "#1c2547", Color(0.72, 0.8, 1.0), 0.75, 0.55],
	"storm": ["#39455c", "#74869a", "#4b5b70", "#3a485b", Color(0.8, 0.88, 1.0), 0.75, 0.6],
	"room": ["#7fc0dc", "#f6e8c8", "#8fb8a6", "#6d9f8c", Color(1.0, 0.92, 0.78), 1.0, 0.68],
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
	sun.light_color = c[4]
	sun.light_energy = c[5]
	sun.shadow_enabled = true
	sun.shadow_blur = 1.6
	sun.shadow_opacity = 0.7
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 40.0
	add_child(sun)
	var we := WorldEnvironment.new()
	env = RoomSet.air()
	env.ambient_light_energy = c[6]
	we.environment = env
	add_child(we)
	if kind != "shop":
		_sky(c)
	match kind:
		"shop": _shop()
		"street": _street(c, feast)
		"harbour": _harbour(c)
		"fair": _fair(c)
		"hill": _hill(c)
		"nest": _nest(c)
		"party": _street(c, true)


static func p(c: String, by := 0.0) -> String:
	return RoomSet.shade(c, by)


func add(key: String, make: Callable, shadow := true, ink := false) -> MeshInstance3D:
	var m := Kit.once(key + time, make, ink)
	if not shadow: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	return m


func _sky(c: Array) -> void:
	var g := Gradient.new()
	g.set_color(0, Color(c[0]))
	g.set_color(1, Color(c[1]))
	g.set_offset(0, 0.12)
	g.set_offset(1, 0.72)
	var tx := GradientTexture2D.new()
	tx.gradient = g
	tx.fill_from = Vector2(0, 0)
	tx.fill_to = Vector2(0, 1)
	tx.width = 8
	tx.height = 256
	var q := QuadMesh.new()
	q.size = Vector2(90, 34)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_texture = tx
	var n := MeshInstance3D.new()
	n.mesh = q
	n.material_override = m
	n.position = Vector3(0, 3, -36)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)
	if time in ["night", "dusk"]:
		add("stars", func(k: Kit) -> void:
			var r := RandomNumberGenerator.new()
			r.seed = 11
			k.mat("flat:#fff0c0")
			for i in (150 if time == "night" else 40):
				k.put(Vector3(r.randf_range(-32, 32), r.randf_range(0 if time == "night" else 7, 17), -35.5)).disc(r.randf_range(0.04, 0.13), 0, 0.02, 0.0, 6), false)
	if time in ["day", "dusk", "storm"]:
		for i in 4:
			var cl := add("cloud%d" % (i % 2), func(k: Kit) -> void:
				k.mat("flat:" + {"day": "#fbf4e2", "dusk": "#e8a98f", "storm": "#5d6c80"}[time])
				for o: Array in [[-1.6, 0.0, 0.9], [-0.4, 0.45, 1.3], [1.1, 0.15, 1.05], [2.2, -0.1, 0.7]]:
					k.put(Vector3(o[0], o[1], 0)).disc(o[2], 0, 0.05 + 0.02 * o[2], 0.0, 26), false)
			cl.position = Vector3(-21 + i * 14.0, 9.0 + (i * 7 % 3) * 1.6, -33)
			cl.scale = Vector3.ONE * (1.0 + 0.25 * (i % 3))
			_moves.append([cl, "drift", 0.25 + 0.1 * i, 0.0])


# ---- ledges: what the front of the stage is made of ----

static func _planks(k: Kit, colour: String, trim: String) -> void:
	k.mat(p(colour, 0.02)).box(Vector3(0, LEDGE - 0.12, 0.6), Vector3(W, 0.24, 2.9), 0.05)
	k.mat(p(colour, -0.1))
	for i in 2: k.box(Vector3(0, LEDGE + 0.003, 0.05 + i * 1.0), Vector3(W, 0.004, 0.03), 0.0)
	k.mat(p(colour, -0.34)).box(Vector3(0, LEDGE - 1.6, 1.0), Vector3(W, 2.8, 1.9), 0.0)
	k.mat(p(trim, -0.15)).box(Vector3(0, LEDGE - 0.3, 2.04), Vector3(W, 0.16, 0.08), 0.02)


static func _bunting(k: Kit, y: float, z: float, x0 := -15.0, x1 := 15.0, dip := 0.7) -> void:
	var n := int((x1 - x0) / 1.25)
	var line := PackedVector3Array()
	for i in n + 1:
		var u := float(i) / n
		var q := Vector3(lerpf(x0, x1, u), y - dip * absf(sin(u * PI * 3.0)), z)
		line.append(q)
		if i < n:
			k.mat(["plain:#e0a83c", "plain:#4f97a6", "plain:#d2574a"][i % 3])
			k.prism([Vector2(q.x + 0.15, q.y - 0.02), Vector2(q.x + 1.0, q.y - 0.02), Vector2(q.x + 0.58, q.y - 0.85)], z, z + 0.04, 0.0)
	k.mat("plain:#6b4a33").tube(line, 0.035, 6)


static func _home(k: Kit, x: float, z: float, w: float, h: float, wall: String, roof: String, glow: String) -> void:
	k.put(Vector3(x, FEET - 0.8, z))
	k.mat(p(wall)).box(Vector3(0, h * 0.5, 0), Vector3(w, h, 2.0), 0.0)
	k.mat(p(roof)).prism([Vector2(-w * 0.58, h - 0.1), Vector2(w * 0.58, h - 0.1), Vector2(0, h + w * 0.55)], -1.1, 1.15, 0.0)
	k.mat(p(wall, -0.22)).box(Vector3(0, h * 0.5, 1.0), Vector3(w, 0.14, 0.08), 0.0)
	for i in 2:
		for j in 2:
			var c := Vector3((i - 0.5) * w * 0.5, h * (0.3 + 0.46 * j), 1.02)
			k.mat(p(roof, -0.3)).box(c, Vector3(w * 0.27, h * 0.2 + 0.1, 0.06), 0.0)
			k.mat(glow).box(c + Vector3(0, 0, 0.03), Vector3(w * 0.21, h * 0.2, 0.06), 0.0)
	k.put(Vector3.ZERO)


static func _clocktower(k: Kit, x: float, z: float, s: float, stone: String, roof: String, hour := 12) -> void:
	k.put(Vector3(x, FEET - 1.0, z), Basis.from_scale(Vector3.ONE * s))
	k.mat(p(stone)).box(Vector3(0, 5.0, 0), Vector3(3.2, 10.0, 3.0), 0.0)
	k.mat(p(stone, 0.08)).box(Vector3(0, 10.6, 0), Vector3(3.9, 2.9, 3.6), 0.05)
	k.mat(p(stone, -0.2))
	for y: float in [3.0, 6.0]: k.box(Vector3(0, y, 1.45), Vector3(3.4, 0.2, 0.2), 0.0)
	k.mat(p(roof)).prism([Vector2(-2.3, 12.0), Vector2(2.3, 12.0), Vector2(0, 17.0)], -1.6, 1.9, 0.0)
	k.mat("plain:#e9b04e").box(Vector3(0, 17.4, 0), Vector3(0.14, 1.4, 0.14), 0.0)
	k.mat("flat:#ffe9b0").put(Vector3(x, FEET - 1.0 + 10.6 * s, z + 1.8 * s), Basis.from_scale(Vector3.ONE * s)).disc(1.15, 0, 0.05, 0.0, 32)
	k.mat("plain:#5a3a22").disc(1.32, -0.02, 0.12, 0.0, 32, 1.12)
	k.box(Vector3(0, 0.4, 0.1), Vector3(0.1, 0.9, 0.05), 0.0)
	var a := TAU * hour / 12.0
	k.prism([Vector2(-cos(a), sin(a)) * 0.09, Vector2(cos(a), -sin(a)) * 0.09, Vector2(sin(a), cos(a)) * 0.6 + Vector2(cos(a), -sin(a)) * 0.09, Vector2(sin(a), cos(a)) * 0.6 - Vector2(cos(a), -sin(a)) * 0.09], 0.12, 0.17, 0.0)
	k.put(Vector3.ZERO)


# ---- the places ----

func _shop() -> void:
	var sky: Array = {"night": ["flat:#1d2a55", "flat:#25356a", "flat:#1a2850", "flat:#f6e7b0"], "storm": ["flat:#5a6b80", "flat:#4a5c70", "flat:#3b4c60", "flat:#7d8da0"]}.get(time, ["plain:#a9d6e0", "plain:#7fb3a4", "plain:#5d9186", "plain:#fff3d6"])
	add("shopshell", func(k: Kit) -> void:
		k.mat(p("#4f7472")).box(Vector3(0, 1.5, -3.3), Vector3(W, 9.6, 0.2), 0.0)
		k.mat(p("#3b5a59")).box(Vector3(0, -2.4, -3.18), Vector3(W, 3.9, 0.12), 0.0)
		k.mat(p("#3b5a59", -0.15))
		for i in 34: k.box(Vector3(-W * 0.5 + i * 0.9, -2.4, -3.115), Vector3(0.05, 3.8, 0.01), 0.0)
		k.mat(p("#b98a4a", -0.3)).box(Vector3(0, -0.42, -3.1), Vector3(W, 0.13, 0.2), 0.03)
		k.mat(p("#5c3a26"))
		for x: float in [-11.0, 4.9, 11.0]: k.box(Vector3(x, 1.6, -3.0), Vector3(0.45, 9.6, 0.45), 0.04)
		k.box(Vector3(0, 4.75, -2.9), Vector3(W, 0.5, 0.6), 0.04)
		k.mat(p("#4a3020")).box(Vector3(0, FEET - 0.1, -1.0), Vector3(W, 0.2, 5.0), 0.0)
		# the door, with a pane, and its bell
		k.mat(p("#b98a4a", -0.32)).box(Vector3(8.0, 0.0, -3.1), Vector3(3.5, 8.4, 0.3), 0.05)
		k.mat(p("#a8483c")).box(Vector3(8.0, -0.2, -2.98), Vector3(2.9, 7.9, 0.2), 0.05)
		k.mat(sky[0]).prism(RoomSet._round(Vector2(8.0, 1.6), 2.0, 3.0, 0.9), -2.88, -2.85, 0.0)
		k.mat(p("#b98a4a", -0.1)).box(Vector3(8.0, 1.6, -2.84), Vector3(0.1, 3.0, 0.06), 0.0)
		k.box(Vector3(8.0, 1.6, -2.84), Vector3(2.0, 0.1, 0.06), 0.0)
		k.mat("brass").ball(Vector3(6.9, -0.8, -2.75), 0.14)
		# the window
		k.mat(sky[0]).put(Vector3(-8.2, 1.7, -3.16)).disc(1.7, 0, 0.02, 0.0, 44)
		k.mat(sky[3])
		for q: Array in [[-0.7, 0.8, 0.28], [-0.35, 0.95, 0.36], [0.05, 0.82, 0.26]]: k.put(Vector3(-8.2 + q[0], 1.7 + q[1], -3.16)).disc(q[2], 0, 0.03, 0.0, 18)
		k.put(Vector3(-8.2, 1.7, -3.16))
		for l: Array in [[sky[1], -0.2, 0.25, 0.03], [sky[2], -0.75, 0.15, 0.05]]:
			var pts := PackedVector2Array()
			for i in 21:
				var x := lerpf(-1.67, 1.67, i / 20.0)
				pts.append(Vector2(x, maxf(float(l[1]) + sin(x * 1.6 + float(l[3]) * 60.0) * float(l[2]), 0.01 - sqrt(maxf(0.0, 2.8 - x * x)))))
			for i in range(19, 0, -1):
				var x := lerpf(-1.67, 1.67, i / 20.0)
				pts.append(Vector2(x, -sqrt(maxf(0.0, 2.8 - x * x))))
			k.mat(l[0]).prism(pts, 0.0, l[3], 0.0)
		k.mat("plain:#8f8a9c").box(Vector3(0.75, 0.05, 0.05), Vector3(0.42, 1.2, 0.03), 0.0)
		k.mat("plain:#4d8f8a").prism([Vector2(0.47, 0.6), Vector2(1.03, 0.6), Vector2(0.75, 1.25)], 0.03, 0.07, 0.0)
		k.mat("plain:#fff3d6").put(Vector3(-7.45, 2.05, -3.1)).disc(0.14, 0, 0.03, 0.0, 14)
		k.put(Vector3(-8.2, 1.7, -3.16)).mat(p("#b98a4a", -0.12)).torus(Vector3(0, 0, 0.1), 1.8, 0.17, Vector3.BACK, 48)
		k.box(Vector3(0, 0, 0.1), Vector3(0.1, 3.5, 0.08), 0.0)
		k.box(Vector3(0, 0, 0.1), Vector3(3.5, 0.1, 0.08), 0.0)
		k.put(Vector3.ZERO), false)
	add("shopledge", _planks.bind("#7a4c30", "#d9a95c"))
	var bell := add("doorbell", func(k: Kit) -> void:
		k.mat("gold").lathe([Vector2(0, 0), Vector2(0.09, -0.02), Vector2(0.2, -0.16), Vector2(0.24, -0.34), Vector2(0.33, -0.44), Vector2(0.28, -0.44), Vector2(0, -0.3)], 20, true)
		k.ball(Vector3(0, -0.46, 0), 0.08), true, true)
	bell.position = Vector3(8.0, 4.35, -2.4)
	spots["bell"] = bell.position
	_moves.append([bell, "swing", 0.0, 0.0])
	for x: float in [-3.4, 3.4]:
		add("lampcord", func(k: Kit) -> void:
			k.mat("plain:#3a2a20").tube([Vector3(0, 5.5, 0), Vector3(0, 4.45, 0)], 0.03, 6)
			k.mat("teal").lathe([Vector2(0.08, 4.5), Vector2(0.2, 4.4), Vector2(0.62, 4.05), Vector2(0.6, 4.02), Vector2(0.1, 4.3)], 24, true)
			k.mat("glow:#ffe2a0").ball(Vector3(0, 4.1, 0), 0.17)).position = Vector3(x, 0.15, -1.6)
	spots["door"] = Vector3(8.0, FEET, -1.9)


func _street(c: Array, feast: bool) -> void:
	var dark := time != "day"
	var glow := "flat:#ffcf73" if dark else "plain:#cfe6ea"
	add("hills", func(k: Kit) -> void:
		k.mat("plain:" + str(c[2]))
		for q: Array in [[-16, 8], [0, 10], [15, 8.5]]: k.ball(Vector3(q[0], -9, -30), q[1], Vector3(1.5, 1, 0.2), 10, 32), false)
	add("tower", _clocktower.bind(3.2, -24.0, 0.86, "#a9a2b4" if not dark else "#6d6a92", "#3f7f80", {"day": 12, "dusk": 7, "night": 9}.get(time, 4)), false)
	add("ground", func(k: Kit) -> void: k.mat(p("#b9a184" if not dark else "#57526e")).box(Vector3(0, FEET - 0.9, -14), Vector3(70, 0.2, 34), 0.0), false)
	add("row%s" % dark, func(k: Kit) -> void:
		var cols := [["#d9b48a", "#9c5444"], ["#a9bfae", "#5a6f86"], ["#e0c9a0", "#7b5a7a"], ["#c99c8a", "#54706c"], ["#b7b4cc", "#8c5a48"], ["#dcc08f", "#4f7388"]]
		if dark: cols = [["#6b5c80", "#463a5e"], ["#59648a", "#3b4266"], ["#6f6286", "#4a3c62"], ["#5e5a82", "#3a4468"], ["#6b688f", "#4b3d5c"], ["#66608a", "#3c4668"]]
		var x := -21.0
		for i in 8:
			var w := 4.4 + (i * 5 % 3) * 0.5
			if absf(x + w * 0.5 - 2.6) > 3.6:
				_home(k, x + w * 0.5, -15.5 - (i % 2) * 1.2, w, 5.6 + (i * 7 % 4) * 0.7, cols[i % 6][0], cols[i % 6][1], glow)
			x += w + 0.5, false)
	# the Tick and Tinker
	add("front%s" % dark, func(k: Kit) -> void:
		k.put(Vector3(-8.6, FEET - 0.8, -7.5))
		k.mat(p("#5b8482" if not dark else "#46607c")).box(Vector3(0, 4.6, 0), Vector3(8.6, 9.2, 2.0), 0.0)
		k.mat(p("#8c4a3c" if not dark else "#5d3b52")).prism([Vector2(-5.0, 9.1), Vector2(5.0, 9.1), Vector2(0, 13.2)], -1.2, 1.3, 0.0)
		k.mat(p("#6b4229"))
		k.box(Vector3(0, 6.2, 1.05), Vector3(8.8, 1.3, 0.3), 0.05)
		for x: float in [-4.1, 4.1]: k.box(Vector3(x, 3.0, 1.0), Vector3(0.4, 6.2, 0.4), 0.04)
		k.mat("flat:#ffd98a" if dark else "plain:#d6ebee").box(Vector3(-1.5, 3.4, 1.0), Vector3(4.2, 3.2, 0.1), 0.0)
		k.mat(p("#c99b58"))
		for q: Array in [[-1.5, 5.05, 4.5, 0.2], [-1.5, 1.75, 4.5, 0.2], [-1.5, 3.4, 4.2, 0.1]]: k.box(Vector3(q[0], q[1], 1.1), Vector3(q[2], q[3], 0.16), 0.0)
		for x: float in [-3.65, -1.5, 0.65]: k.box(Vector3(x, 3.4, 1.1), Vector3(0.16, 3.3, 0.16), 0.0)
		k.mat(p("#a8483c")).box(Vector3(2.5, 2.7, 1.0), Vector3(1.9, 5.0, 0.16), 0.0)
		k.mat("flat:#ffd98a" if dark else "plain:#d6ebee").put(Vector3(-6.1, FEET + 3.1, -6.4)).disc(0.55, 0, 0.05, 0.0, 24)
		k.put(Vector3(-8.6, FEET + 5.4, -6.28)).mat("gold")
		for g: Array in [[-3.0, 9], [3.0, 9]]:
			k.put(Vector3(-8.6 + g[0], FEET + 5.4, -6.28)).prism(Parts.gear_outline(g[1]), 0.0, 0.1, 0.02)
		k.put(Vector3.ZERO), false)
	add("wall", _planks.bind("#a58f7c" if not dark else "#6d6685", "#cdb79b" if not dark else "#8d84a6"))
	if feast:
		add("feast", func(k: Kit) -> void:
			_bunting(k, 4.9, -4.0)
			_bunting(k, 6.6, -10.0, -20.0, 20.0, 1.0), false)
	spots["sign"] = Vector3(-8.6, FEET + 5.4, -6.2)


func _harbour(c: Array) -> void:
	add("sea", func(k: Kit) -> void:
		var s := ["#4d8797", "#3f7486", "#336275"] if time != "storm" else ["#4a6377", "#3d5468", "#31475a"]
		if time == "night": s = ["#2f4a7a", "#263d68", "#1e3258"]
		for i in 3:
			var pts := PackedVector2Array()
			for j in 81: pts.append(Vector2(-34 + j * 0.85, 0.32 * absf(sin(j * 0.55 + i * 2.0)) - 1.2 - i * 0.95))
			pts.append(Vector2(34, -12)); pts.append(Vector2(-34, -12))
			k.mat("plain:" + s[i]).prism(pts, -26.0 + i * 6.0, -25.8 + i * 6.0, 0.0), false)
	add("lighthouse", func(k: Kit) -> void:
		k.mat(p("#6f7f78")).ball(Vector3(-11, -4.6, -21), 4.2, Vector3(1.4, 0.7, 0.4), 8, 24)
		k.put(Vector3(-11, -2.0, -21))
		for i in 4:
			k.mat(p("#efe2c8") if i % 2 == 0 else p("#c4574a")).post(1.35 - i * 0.14, 1.21 - i * 0.14, i * 1.9, i * 1.9 + 1.9, 0.0, 24)
		k.mat(p("#4a4458")).post(1.15, 1.15, 7.6, 7.85, 0.0, 24)
		k.mat("flat:#ffe9a8").post(0.6, 0.6, 7.85, 9.0, 0.0, 20)
		k.mat(p("#c4574a")).lathe([Vector2(0.95, 9.0), Vector2(0, 10.0)], 20, true)
		k.put(Vector3.ZERO), false)
	var beam := add("beam", func(k: Kit) -> void:
		k.mat("light:#4d4526").prism([Vector2(0, 0.1), Vector2(26, 3.2), Vector2(26, -3.2), Vector2(0, -0.1)], 0, 0.02, 0.0), false)
	beam.position = Vector3(-11, 6.4, -20.5)
	_moves.append([beam, "beam", 0.0, 0.0])
	for i in 3:
		var b := add("boat%d" % i, func(k: Kit) -> void:
			k.mat(p(["#c4574a", "#3f7f80", "#d9a441"][i])).prism([Vector2(-1.7, 0.6), Vector2(-1.2, -0.5), Vector2(1.2, -0.5), Vector2(1.9, 0.7)], -0.4, 0.4, 0.0)
			k.mat(p("#5c3a26")).box(Vector3(0, 1.9, 0), Vector3(0.12, 3.0, 0.1), 0.0)
			k.mat(p("#f2e6cc")).prism([Vector2(0.1, 0.9), Vector2(1.5, 1.0), Vector2(0.1, 3.3)], 0, 0.05, 0.0)
			k.mat("flat:#ffd98a").ball(Vector3(-0.8, 0.95, 0.2), 0.2), false)
		b.position = Vector3(1.0 + i * 5.2, -2.2 - i * 0.5, -18.0 + i * 2.6)
		_moves.append([b, "bob", i * 1.3, b.position.y])
	add("jetty", func(k: Kit) -> void:
		_planks(k, "#8a6a4c", "#c9ae84")
		k.mat(p("#5c4430"))
		for x: float in [-12.6, -7.4, 7.4, 12.6]:
			k.put(Vector3(x, 0, -1.4)).post(0.34, 0.34, -7.0, -1.3, 0.06, 14)
		k.put(Vector3.ZERO))


func _fair(c: Array) -> void:
	add("hills", func(k: Kit) -> void:
		k.mat("plain:" + str(c[2])).ball(Vector3(-8, -11, -31), 11, Vector3(1.7, 1, 0.2), 10, 32)
		k.mat(p("#8aa66f" if time == "day" else "#4b5a74")).box(Vector3(0, FEET - 0.9, -14), Vector3(70, 0.2, 34), 0.0), false)
	var wheel := add("wheel", func(k: Kit) -> void:
		k.mat(p("#c9a25c")).torus(Vector3.ZERO, 5.6, 0.16, Vector3.BACK, 48, 6)
		k.torus(Vector3.ZERO, 4.6, 0.1, Vector3.BACK, 48, 6)
		for i in 8:
			var a := TAU * i / 8
			k.tube([Vector3.ZERO, Vector3(cos(a), sin(a), 0) * 5.6], 0.09, 6)
			k.mat(p(["#c4574a", "#4f97a6", "#d9a441", "#8f6aa6"][i % 4])).ball(Vector3(cos(a), sin(a), 0.05) * 5.7, 0.75, Vector3(1, 0.85, 0.5), 8, 16)
			k.mat(p("#c9a25c")), false)
	wheel.position = Vector3(7.5, 3.0, -23)
	_moves.append([wheel, "turn", 0.12, 0.0])
	add("tents", func(k: Kit) -> void:
		k.mat(p("#8a6a4c")).tube([Vector3(4.4, -6, -23.4), Vector3(7.5, 3, -23.4), Vector3(10.6, -6, -23.4)], 0.2, 6)
		for t: Array in [[-9.5, -13.0, 7.6, 5.0, "#c4574a"], [0.2, -17.0, 6.0, 4.4, "#4f8f9c"], [14.5, -14.0, 6.6, 4.6, "#c9913c"]]:
			var w: float = t[2]
			var h: float = t[3]
			k.put(Vector3(t[0], FEET - 0.8, t[1]))
			for i in 6:
				var x0 := -w * 0.5 + w * i / 6.0
				var x1 := x0 + w / 6.0
				k.mat(p("#eedfc0") if i % 2 else p(t[4]))
				k.prism([Vector2(x0, 0), Vector2(x1, 0), Vector2(x1, h), Vector2(x0, h)], 0, 0.1, 0.0)
				k.prism([Vector2(x0 * 1.12, h), Vector2(x1 * 1.12, h), Vector2(0, h + w * 0.5)], 0.05, 0.2, 0.0)
			k.mat(p("#3a2c3a")).prism([Vector2(-w * 0.13, 0), Vector2(w * 0.13, 0), Vector2(0, h * 0.8)], 0.1, 0.14, 0.0)
			k.mat(p("#d9a441")).prism([Vector2(0, h + w * 0.5), Vector2(1.2, h + w * 0.5 + 0.4), Vector2(0, h + w * 0.5 + 0.8)], 0.1, 0.15, 0.0)
		k.put(Vector3.ZERO)
		_bunting(k, 5.2, -5.0), false)
	add("fairstage", func(k: Kit) -> void:
		_planks(k, "#8d5a3c", "#e0b765")
		for i in 24:
			k.mat(p("#c4574a", -0.12) if i % 2 else p("#e6d3aa", -0.12)).box(Vector3(-W * 0.5 + (i + 0.5) * W / 24.0, LEDGE - 1.4, 1.98), Vector3(W / 24.0, 1.9, 0.04), 0.0))


func _hill(c: Array) -> void:
	add("hills", func(k: Kit) -> void:
		k.mat("plain:" + str(c[2]))
		for q: Array in [[-17, 9], [4, 7.5], [18, 9.5]]: k.ball(Vector3(q[0], -10, -30), q[1], Vector3(1.6, 1, 0.2), 10, 32)
		k.mat("plain:" + str(c[3])).ball(Vector3(-3, -14, -18), 11, Vector3(2.2, 1, 0.3), 10, 40), false)
	add("tower", _clocktower.bind(12.0, -26.0, 0.6, "#4a4f80", "#333f6c", {"day": 12, "dusk": 7, "night": 9}.get(time, 4)), false)
	add("shapes", func(k: Kit) -> void:
		var pts := [Vector2(-13, 11), Vector2(-10, 12.5), Vector2(-7.6, 11.4), Vector2(-5.2, 12.6), Vector2(-2.0, 11.0), Vector2(-3.0, 8.6), Vector2(3, 13), Vector2(6, 11.8), Vector2(8.5, 13.2), Vector2(7.6, 9.8), Vector2(4.2, 9.2)]
		k.mat("flat:#fff6d8")
		for q: Vector2 in pts: k.put(Vector3(q.x, q.y - 1.0, -34)).disc(0.24, 0, 0.05, 0.0, 12)
		k.put(Vector3.ZERO).mat("flat:#8fa2e0")
		for e: Array in [[0, 1], [1, 2], [2, 3], [3, 4], [4, 5], [5, 2], [6, 7], [7, 8], [8, 9], [9, 10], [10, 7]]:
			k.tube([Vector3(pts[e[0]].x, pts[e[0]].y - 1.0, -34.1), Vector3(pts[e[1]].x, pts[e[1]].y - 1.0, -34.1)], 0.045, 5)
		k.mat("flat:#fff0c0").put(Vector3(-15.5, 8.5, -34)).disc(1.5, 0, 0.05, 0.0, 32), false)
	add("wall", _planks.bind("#5b5f86", "#8b8fb8"))


func _nest(c: Array) -> void:
	add("far", func(k: Kit) -> void:
		k.mat("plain:" + str(c[2]))
		for q: Array in [[-14, 7], [2, 6], [16, 7.5]]: k.ball(Vector3(q[0], -11, -30), q[1], Vector3(1.8, 1, 0.2), 10, 32), false)
	add("belfry", func(k: Kit) -> void:
		k.mat(p("#8a8499"))
		for x: float in [-13.2, -4.6, 4.6, 13.2]: k.box(Vector3(x, 1.0, -3.4), Vector3(1.3, 11.0, 1.2), 0.08)
		k.mat(p("#8a8499", -0.14))
		for x: float in [-8.9, 0.0, 8.9]:
			var a := PackedVector2Array([Vector2(x - 4.0, 6.5), Vector2(x - 4.0, 2.2)])
			for i in 13: a.append(Vector2(x - cos(PI * i / 12) * 3.7, 2.2 + sin(PI * i / 12) * 1.9))
			a.append(Vector2(x + 4.0, 2.2)); a.append(Vector2(x + 4.0, 6.5))
			k.prism(a, -3.9, -3.0, 0.0)
		k.mat(p("#8a8499", 0.1)).box(Vector3(0, -2.2, -3.4), Vector3(W, 0.4, 1.5), 0.06)
		k.mat(p("#8a8499", -0.25)).box(Vector3(0, -4.4, -3.4), Vector3(W, 4.2, 1.1), 0.0), false)
	var bell := add("bigbell", func(k: Kit) -> void:
		k.mat("gold").lathe([Vector2(0, 0), Vector2(0.5, -0.05), Vector2(1.0, -0.6), Vector2(1.2, -1.8), Vector2(1.7, -2.6), Vector2(1.85, -2.9), Vector2(1.6, -2.9), Vector2(0, -2.0)], 36, true)
		k.ball(Vector3(0, -2.95, 0), 0.36)
		k.mat("iron").tube([Vector3(0, 0, 0), Vector3(0, 2.0, 0)], 0.16), true, true)
	bell.position = Vector3(5.8, 4.6, -1.6)
	spots["bell"] = bell.position
	_moves.append([bell, "swing", 0.0, 0.0])
	add("parapet", _planks.bind("#7d7690", "#b3a9c4"))


## A nest of twigs; the shiny things in it are put there by the story.
static func nest_mesh() -> MeshInstance3D:
	return Kit.once("nesttwigs", func(k: Kit) -> void:
		var r := RandomNumberGenerator.new()
		r.seed = 5
		for i in 70:
			var a := r.randf() * TAU
			var q := r.randf_range(1.0, 1.35)
			var y := r.randf_range(0.05, 0.75)
			var b := a + r.randf_range(0.5, 0.9)
			k.mat(["#7d5534", "#95693f", "#684428"][i % 3])
			k.tube([Vector3(cos(a) * q, y, sin(a) * q * 0.7), Vector3(cos((a + b) * 0.5) * q * 1.1, y + 0.1, sin((a + b) * 0.5) * q * 0.77), Vector3(cos(b) * q, y + r.randf_range(-0.1, 0.2), sin(b) * q * 0.7)], 0.055, 5))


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
				if n.position.x > 30.0: n.position.x = -30.0
			"swing":
				m[2] = maxf(0.0, float(m[2]) - dt * 0.35)
				n.rotation.z = sin(_t * 9.0) * 0.55 * float(m[2])
			"bob":
				n.position.y = float(m[3]) + sin(_t * 1.3 + float(m[2])) * 0.18
				n.rotation.z = sin(_t * 1.1 + float(m[2])) * 0.06
			"beam": n.rotation.y = sin(_t * 0.5) * 0.9
			"turn":
				n.rotation.z += float(m[2]) * dt
