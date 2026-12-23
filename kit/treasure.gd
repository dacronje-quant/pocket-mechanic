class_name Treasure
extends RefCounted
## Small lost things, found inside the machines and given back.

static func make(what: String) -> MeshInstance3D:
	var m := Kit.once("tr" + what, _make.bind(what))
	if what == "photo":       # Rosa, just as she looks in the story
		var t := StandardMaterial3D.new()
		t.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		t.albedo_texture = load("res://art/pics/locket1.webp")
		t.uv1_scale = Vector3(0.66, 0.98, 1)
		t.uv1_offset = Vector3(0.17, 0.0, 0)
		var q := QuadMesh.new()
		q.size = Vector2(0.7, 0.68)
		var n := MeshInstance3D.new()
		n.mesh = q
		n.material_override = t
		n.position = Vector3(0, 0.08, 0.045)
		m.add_child(n)
	return m


static func _card(k: Kit, w := 0.9, h := 0.66, c := "paper") -> void:
	k.mat(c).box(Vector3.ZERO, Vector3(w, h, 0.05), 0.02)


static func _make(k: Kit, what: String) -> void:
	match what:
		"attic-key":
			k.mat("gold").torus(Vector3(0, 0.42, 0), 0.26, 0.075)
			k.tube([Vector3(0, 0.18, 0), Vector3(0, -0.62, 0)], 0.075, 12, false, true)
			k.box(Vector3(0.17, -0.52, 0), Vector3(0.28, 0.12, 0.1), 0.02)
			k.box(Vector3(0.14, -0.32, 0), Vector3(0.22, 0.1, 0.1), 0.02)
			k.mat("#e0503f").put(Vector3(0, 0.42, 0)).disc(0.15, -0.04, 0.04, 0.02, 20)
		"recipe":
			_card(k, 0.76, 0.96)
			k.mat("#8a5a34")
			for i in 4: k.box(Vector3(-0.05 * (i % 2), 0.0 - i * 0.12, 0.03), Vector3(0.5 - 0.1 * (i % 2), 0.04, 0.02), 0.0)
			k.mat("#d9913f").put(Vector3(0, 0.26, 0.03)).disc(0.14, 0, 0.05, 0.02, 18)
		"apron-button":
			k.mat("#d8574a").disc(0.4, -0.06, 0.08, 0.04, 30)
			k.mat("#6a2420")
			for q: Vector2 in [Vector2(.12, .12), Vector2(-.12, .12), Vector2(.12, -.12), Vector2(-.12, -.12)]: k.put(Vector3(q.x, q.y, 0.07)).disc(0.055, 0, 0.03, 0.0, 10)
		"photo":
			_card(k, 0.86, 1.0, "cream")
		"ribbon":
			k.mat("#e2496a")
			for s: float in [-1.0, 1.0]:
				k.prism([Vector2(0, 0.08), Vector2(s * 0.5, 0.34), Vector2(s * 0.5, -0.2), Vector2(0, -0.06)], -0.06, 0.06, 0.03)
				k.prism([Vector2(0, 0), Vector2(s * 0.34, -0.5), Vector2(s * 0.16, -0.54)], -0.05, 0.03, 0.02)
			k.ball(Vector3.ZERO, 0.13)
		"tooth":
			k.mat("#fffdf4").prism([Vector2(-0.3, 0.3), Vector2(0, 0.22), Vector2(0.3, 0.3), Vector2(0.34, 0.0), Vector2(0.2, -0.42), Vector2(0.08, -0.1), Vector2(-0.08, -0.1), Vector2(-0.2, -0.42), Vector2(-0.34, 0.0)], -0.12, 0.12, 0.08)
		"ticket":
			_card(k, 1.1, 0.56, "gold")
			k.mat("#b8432f")
			Parts.mark(k, 1, 0.18, 0.03, 0.04)
		"medal":
			k.mat("#3b6fb5").prism([Vector2(-0.2, 0.62), Vector2(0.2, 0.62), Vector2(0.12, 0.1), Vector2(-0.12, 0.1)], -0.03, 0.03, 0.01)
			k.mat("gold").put(Vector3(0, -0.12, 0)).disc(0.32, -0.05, 0.05, 0.03, 28)
			k.mat("#fff3c8")
			Parts.mark(k, 1, 0.2, 0.05, 0.04)
		"postcard":
			_card(k, 1.1, 0.74)
			k.mat("#5fa9c4").box(Vector3(-0.2, 0, 0.03), Vector3(0.6, 0.6, 0.02), 0.0)
			k.mat("#f2e6cc").prism([Vector2(-0.2, -0.1), Vector2(0.02, -0.1), Vector2(-0.2, 0.22)], 0.04, 0.06, 0.0)
			k.mat("#d8574a").box(Vector3(0.36, 0.2, 0.03), Vector3(0.18, 0.2, 0.03), 0.0)
		"hatpin":
			k.mat("steel").tube([Vector3(-0.4, -0.5, 0), Vector3(0.2, 0.25, 0)], 0.035, 8)
			k.mat("#a765d8").ball(Vector3(0.26, 0.33, 0), 0.19)
		"spoon":
			k.mat("steel").tube([Vector3(0, -0.6, 0), Vector3(0, 0.15, 0)], 0.055, 8)
			k.ball(Vector3(0, 0.36, 0), 0.26, Vector3(0.8, 1.1, 0.3))
			k.mat("gold").ball(Vector3(0, -0.62, 0), 0.1)
		"plans", "map":
			_card(k, 1.15, 0.86, "#3f74a8" if what == "map" else "paper")
			k.mat("#eaf4ff" if what == "map" else "#6b4a36")
			if what == "map":
				k.box(Vector3(0, -0.06, 0.03), Vector3(0.2, 0.5, 0.02), 0.0)
				k.prism([Vector2(-0.16, 0.18), Vector2(0.16, 0.18), Vector2(0, 0.38)], 0.02, 0.05, 0.0)
				for x: float in [-0.36, 0.36]: k.box(Vector3(x, 0, 0.03), Vector3(0.18, 0.03, 0.02), 0.0)
			else:
				k.box(Vector3(0, 0.2, 0.03), Vector3(0.24, 0.2, 0.02), 0.0)
				k.box(Vector3(0, -0.1, 0.03), Vector3(0.36, 0.34, 0.02), 0.0)
				for x: float in [-0.28, 0.28]: k.box(Vector3(x, -0.08, 0.03), Vector3(0.08, 0.3, 0.02), 0.0)
		"pocketwatch":
			k.mat("gold").disc(0.4, -0.08, 0.06, 0.04, 32)
			k.torus(Vector3(0, 0.52, 0), 0.1, 0.03)
			k.mat("cream").disc(0.31, 0.05, 0.08, 0.01, 28)
			k.mat("#2b1a12").box(Vector3(0, 0.1, 0.09), Vector3(0.04, 0.2, 0.02), 0.0)
			k.box(Vector3(0.07, 0, 0.09), Vector3(0.16, 0.04, 0.02), 0.0)
		"rocket":
			_card(k, 0.9, 1.0)
			k.mat("#d8574a").prism([Vector2(-0.12, -0.2), Vector2(0.12, -0.2), Vector2(0.12, 0.15), Vector2(0, 0.38), Vector2(-0.12, 0.15)], 0.02, 0.06, 0.0)
			k.mat("#f7b233").prism([Vector2(-0.1, -0.22), Vector2(0.1, -0.22), Vector2(0, -0.42)], 0.02, 0.06, 0.0)
		"flower":
			k.mat("#58904a").tube([Vector3(0, -0.6, 0), Vector3(0.05, -0.2, 0), Vector3(0, 0.1, 0)], 0.04, 8)
			k.mat("#f4f0ff").put(Vector3(0, 0.2, 0))
			Parts.mark(k, 1, 0.38, -0.05, 0.1)
			k.mat("#ffcf4a").disc(0.13, 0.04, 0.1, 0.03, 16)
		"screwdriver":
			k.at = Transform3D(Basis(Vector3.BACK, -0.6), Vector3.ZERO)
			k.mat("#c8483c").post(0.13, 0.15, 0.05, 0.62, 0.05, 14)
			k.mat("steel").post(0.05, 0.05, -0.55, 0.05, 0.01, 10)
			k.box(Vector3(0, -0.58, 0), Vector3(0.15, 0.12, 0.05), 0.01)
		"locket":
			k.mat("gold").torus(Vector3(0, 0.35, 0), 0.3, 0.025)
			Parts.mark(k, 4, 0.42, -0.08, 0.16)
			k.mat("#e8503c")
			Parts.mark(k, 4, 0.2, 0.08, 0.05)
		"feather":
			k.at = Transform3D(Basis(Vector3.BACK, -0.9), Vector3.ZERO)
			k.mat("#23283a").prism([Vector2(0, -0.75), Vector2(0.14, -0.3), Vector2(0.2, 0.2), Vector2(0.05, 0.75), Vector2(-0.14, 0.3), Vector2(-0.13, -0.3)], -0.02, 0.02, 0.01)
			k.mat("#3b7fc9").prism([Vector2(0.02, -0.4), Vector2(0.12, -0.1), Vector2(0.14, 0.2), Vector2(0.04, 0.6)], 0.02, 0.04, 0.0)
			k.mat("cream").tube([Vector3(0, -1.0, 0.03), Vector3(0, 0.6, 0.03)], 0.018, 6)
	k.put(Vector3.ZERO)
