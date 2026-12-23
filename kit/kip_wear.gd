class_name KipWear
extends RefCounted
## What Kip and Tess can put on: hats from grateful customers, and winding keys.


static func key(kind: String) -> MeshInstance3D:
	return Kit.once("key" + kind, _key.bind(kind))


static func _key(k: Kit, kind: String) -> void:
	k.mat("brass")
	k.disc(0.055, -0.12, 0.3, 0.02, 14)
	k.put(Vector3(0, 0, -0.12))
	k.put(Vector3(0, 0, -0.22))
	k.disc(0.05, -0.05, 0.1, 0.02, 14)
	k.put(Vector3(0, 0, -0.26))
	match kind:
		"heart":
			k.mat("#cf4f52")
			_loop(k, _heart(0.24), 0.05)
		"star":
			k.mat("gold")
			var st := PackedVector2Array()
			for i in 10:
				st.append(Vector2.from_angle(TAU * i / 10 + PI / 2) * (0.27 if i % 2 == 0 else 0.13))
			k.prism(st, -0.04, 0.04, 0.02)
		"whisk":
			k.mat("steel")
			for i in 5:
				var l := PackedVector3Array()
				for j in 15:
					var a := PI * j / 14.0
					l.append(Vector3(sin(a) * 0.17 * cos(PI * i / 5.0), -cos(a) * 0.22 + 0.22, sin(a) * 0.17 * sin(PI * i / 5.0)))
				k.tube(l, 0.014, 6)
		"anchor":
			k.mat("teal")
			k.tube([Vector3(0, -0.24, 0), Vector3(0, 0.2, 0)], 0.035)
			k.tube([Vector3(-0.13, 0.12, 0), Vector3(0.13, 0.12, 0)], 0.03)
			var arc := PackedVector3Array()
			for i in 13:
				var a := PI + PI * i / 12.0
				arc.append(Vector3(cos(a) * 0.2, sin(a) * 0.17 - 0.06, 0))
			k.tube(arc, 0.036)
			k.torus(Vector3(0, 0.25, 0), 0.06, 0.02)
		"note":
			k.mat("gold")
			k.ball(Vector3(-0.1, -0.16, 0), 0.085, Vector3(1.2, 0.9, 0.5))
			k.ball(Vector3(0.14, -0.1, 0), 0.085, Vector3(1.2, 0.9, 0.5))
			k.tube([Vector3(-0.02, -0.15, 0), Vector3(-0.02, 0.18, 0), Vector3(0.22, 0.24, 0), Vector3(0.22, -0.09, 0)], 0.028)
		_:
			k.torus(Vector3(0, 0.155, 0), 0.115, 0.045, Vector3.BACK, 24, 10)
			k.torus(Vector3(0, -0.155, 0), 0.115, 0.045, Vector3.BACK, 24, 10)


static func _heart(s: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in 28:
		var t := TAU * i / 28.0
		out.append(Vector2(pow(sin(t), 3), (13 * cos(t) - 5 * cos(2 * t) - 2 * cos(3 * t) - cos(4 * t)) / 16.0) * s)
	return out


static func _loop(k: Kit, p: PackedVector2Array, r: float) -> void:
	var l := PackedVector3Array()
	for q in p:
		l.append(Vector3(q.x, q.y, 0))
	k.tube(l, r, 10, true)


static func hat(kind: String) -> MeshInstance3D:
	return Kit.once("hat" + kind, _hat.bind(kind))


static func _hat(k: Kit, kind: String) -> void:
	match kind:
		"party":
			k.mat("#d8413d").lathe([Vector2(0.27, 0), Vector2(0.18, 0.19)], 28, true)
			k.mat("#fff1d6").lathe([Vector2(0.18, 0.19), Vector2(0.12, 0.31)], 28, true)
			k.mat("#d8413d").lathe([Vector2(0.12, 0.31), Vector2(0.02, 0.52)], 28, true)
			k.mat("gold").torus(Vector3(0, 0.01, 0), 0.27, 0.03, Vector3.UP)
			k.mat("#3f8fc9")
			for i in 26:
				var y := 1 - 2 * (i + 0.5) / 26.0
				var a := i * 2.4
				k.ball(Vector3(cos(a) * sqrt(1 - y * y), y, sin(a) * sqrt(1 - y * y)) * 0.06 + Vector3(0, 0.55, 0), 0.04, Vector3.ONE, 5, 7)
		"chef":
			k.mat("cream").post(0.25, 0.27, 0, 0.2, 0.02, 28)
			k.mat("#d8413d").post(0.262, 0.266, 0.03, 0.09, 0.01, 28)
			k.mat("cream")
			for i in 7:
				var a := TAU * i / 7
				k.ball(Vector3(cos(a) * 0.17, 0.27, sin(a) * 0.17), 0.15, Vector3(1, 0.9, 1), 9, 14)
			k.ball(Vector3(0, 0.33, 0), 0.19, Vector3(1, 0.8, 1), 9, 16)
		"top":
			k.mat("#3b3036").post(0.42, 0.42, 0, 0.04, 0.015, 32)
			k.post(0.25, 0.3, 0.02, 0.45, 0.03, 32)
			k.mat("#b23a3f").post(0.262, 0.272, 0.05, 0.13, 0.01, 32)
			k.mat("#d9586a")
			for i in 5:
				k.ball(Vector3(0.2 + cos(TAU * i / 5) * 0.045, 0.13 + sin(TAU * i / 5) * 0.045, 0.2), 0.04, Vector3.ONE, 6, 8)
			k.mat("gold").ball(Vector3(0.2, 0.13, 0.225), 0.035)
		"captain":
			k.mat("#f6efdf").lathe([Vector2(0.27, 0.1), Vector2(0.38, 0.2), Vector2(0.36, 0.27), Vector2(0.2, 0.3), Vector2(0, 0.31)], 32, true)
			k.mat("#2c3e5e").post(0.27, 0.275, 0, 0.12, 0.01, 32)
			k.mat("gold").torus(Vector3(0, 0.115, 0), 0.275, 0.018, Vector3.UP)
			k.put(Vector3(0, 0.0, 0.2), Basis(Vector3.RIGHT, 0.35))
			k.mat("#1d1a1e").lathe([Vector2(0.27, 0), Vector2(0.27, 0.02), Vector2(0.1, 0.03)], 24, true, true, PI)
			k.put(Vector3(0, 0.14, 0.285))
			k.mat("gold").disc(0.05, 0, 0.03, 0.01)
		"feather":
			k.mat("#6d8f4a").post(0.4, 0.38, 0, 0.035, 0.012, 32)
			k.lathe([Vector2(0.27, 0.02), Vector2(0.25, 0.16), Vector2(0.18, 0.25), Vector2(0, 0.27)], 28, true)
			k.mat("#7d4a2b").post(0.275, 0.27, 0.03, 0.09, 0.01, 28)
			for f: Array in [["#4aa7b8", -0.25, 0.44], ["#f3e6c8", -0.6, 0.4], ["#c95fa0", 0.05, 0.36]]:
				k.mat(f[0])
				k.put(Vector3(-0.2, 0.08, 0.12), Basis(Vector3.BACK, -float(f[1]) + 0.2) * Basis(Vector3.UP, 0.3))
				var pf := PackedVector2Array()
				for i in 20:
					var a := TAU * i / 20
					pf.append(Vector2(cos(a) * 0.065 * (1.0 + 0.3 * sin(a)), (sin(a) * 0.5 + 0.5) * float(f[2])))
				k.prism(pf, -0.012, 0.012, 0.006)
		"bow":
			k.mat("#d9586a")
			for s: float in [-1.0, 1.0]:
				k.put(Vector3(s * 0.02, 0.1, 0.12), Basis(Vector3.BACK, s * 0.12))
				k.prism([Vector2(0, -0.03), Vector2(s * 0.12, -0.12), Vector2(s * 0.27, -0.13), Vector2(s * 0.3, 0.02), Vector2(s * 0.26, 0.15), Vector2(s * 0.12, 0.11), Vector2(0, 0.03)], -0.05, 0.05, 0.035)
			k.put(Vector3(0, 0.1, 0.12))
			k.ball(Vector3.ZERO, 0.075, Vector3(0.9, 1, 1))
		"flowers":
			k.mat("#6d8f4a").torus(Vector3(0, 0.02, 0), 0.29, 0.035, Vector3.UP)
			var cs := ["#a98ad8", "#f2a6b8", "#fff1d6", "#f0b13f"]
			for i in 12:
				var a := TAU * i / 12
				var c := Vector3(cos(a) * 0.3, 0.05 + 0.02 * (i % 2), sin(a) * 0.3)
				k.mat(cs[i % 4])
				for p in 5:
					k.ball(c + Vector3(-sin(a) * cos(TAU * p / 5), sin(TAU * p / 5), cos(a) * cos(TAU * p / 5)) * 0.045, 0.036, Vector3.ONE, 5, 7)
				k.mat("gold").ball(c + Vector3(cos(a), 0, sin(a)) * 0.025, 0.028, Vector3.ONE, 5, 7)
		"grad":
			k.mat("#3b3a55").post(0.27, 0.25, 0, 0.14, 0.02, 28)
			k.box(Vector3(0, 0.17, 0), Vector3(0.62, 0.035, 0.62), 0.012)
			k.mat("gold").ball(Vector3(0, 0.2, 0), 0.035)
			k.tube([Vector3(0, 0.2, 0), Vector3(0.2, 0.2, 0.2), Vector3(0.3, 0.19, 0.3), Vector3(0.31, 0.05, 0.31), Vector3(0.31, -0.03, 0.31)], 0.014, 6)
			k.lathe([Vector2(0, 0.0), Vector2(0.01, 0.0)], 6, true)
		"crown":
			k.mat("gold")
			var c := PackedVector2Array()
			for i in 7:
				var a := TAU * i / 7
				k.put(Vector3(cos(a) * 0.24, 0.02, sin(a) * 0.24), Basis(Vector3.UP, -a + PI / 2))
				k.prism([Vector2(-0.112, 0), Vector2(0.112, 0), Vector2(0.112, 0.12), Vector2(0, 0.27), Vector2(-0.112, 0.12)], -0.02, 0.02, 0.012)
			k.put(Vector3.ZERO)
			k.torus(Vector3(0, 0.03, 0), 0.25, 0.03, Vector3.UP)
			k.mat("#d8413d")
			for i in 7:
				var a := TAU * i / 7
				k.ball(Vector3(cos(a) * 0.265, 0.11, sin(a) * 0.265), 0.032)
