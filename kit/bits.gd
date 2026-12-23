class_name Bits
extends Node3D
## A handful of something in the air: confetti, hearts, puffs of steam, sparks. It clears itself.

static func throw(parent: Node3D, at: Vector3, what := "confetti", count := 40, wide := 1.0) -> void:
	var b := Bits.new()
	b.position = at
	parent.add_child(b)
	b._make(what, count, wide)

var _p: Array = []
var _kind := ""
var _t := 0.0

func _make(what: String, count: int, wide: float) -> void:
	_kind = what
	for i in count:
		var c := i % 5
		var m := Kit.once("bit%s%d" % [what, c], _bit.bind(what, c), false)
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(m)
		var v := Vector3(randf_range(-3.4, 3.4) * wide, randf_range(3.0, 8.5), randf_range(-0.5, 1.6))
		if what == "steam": v = Vector3(randf_range(-0.8, 0.8) * wide, randf_range(1.2, 3.0), 0.3)
		if what == "hearts": v = Vector3(randf_range(-1.3, 1.3) * wide, randf_range(1.2, 2.8), 0.4)
		_p.append([m, v, Vector3(randf(), randf(), randf()).normalized(), randf_range(3.0, 11.0), randf() * 0.25])

static func _bit(k: Kit, what: String, c: int) -> void:
	match what:
		"confetti": k.mat(["glow:#e8503c", "glow:#3fa7e0", "glow:#f7c233", "glow:#58b04a", "glow:#ee7fb0"][c]).box(Vector3.ZERO, Vector3(0.16, 0.24, 0.015), 0.0)
		"hearts":
			k.mat("glow:#ee6f8a")
			Parts.mark(k, 4, 0.2, 0, 0.05)
		"steam": k.mat("flat:#ffffff59").disc(0.26, 0, 0.01, 0.0, 18)
		"stars":
			k.mat("glow:#ffe07a")
			Parts.mark(k, 1, 0.17, 0, 0.05)
		"gears": k.mat("gold").prism(Parts.gear_outline(6), -0.05, 0.05, 0.01)


func _process(dt: float) -> void:
	dt = minf(dt, 0.05)
	_t += dt
	for q in _p:
		var m: MeshInstance3D = q[0]
		var u := _t - float(q[4])
		if u < 0.0:
			m.scale = Vector3.ONE * 0.001
			continue
		if _kind in ["confetti", "stars", "gears"]:
			q[1].y -= 9.0 * dt
			q[1] *= 1.0 - dt * 0.9
			m.rotate(q[2], float(q[3]) * dt)
		m.position += q[1] * dt
		m.scale = Vector3.ONE * maxf(0.001, minf(u * 8.0, 1.0) * clampf((2.4 - u) * 1.6, 0.0, 1.0)) * (1.0 + u if _kind == "steam" else 1.0)
	if _t > 2.8: queue_free()
