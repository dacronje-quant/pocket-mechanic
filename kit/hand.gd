class_name Hand
extends Node3D
## The white glove that shows a move without a word: it comes in, takes, carries, lets go.

var way: Array[Vector3] = []
var on := false
var _t := 0.0
var _g: Node3D
var _ring: MeshInstance3D
var rounds := 0


func _init() -> void:
	_g = Kit.once("glove", func(k: Kit) -> void:
		k.mat("#fffaf0")
		k.at = Transform3D(Basis(Vector3.BACK, 0.35), Vector3(0.36, -0.62, 0))
		k.ball(Vector3(0, 0, 0), 0.34, Vector3(0.95, 1.0, 0.5), 10, 20)
		k.tube([Vector3(-0.14, 0.12, 0.02), Vector3(-0.17, 0.4, 0.02), Vector3(-0.19, 0.66, 0.0)], 0.105, 10, false, true)
		k.ball(Vector3(-0.19, 0.67, 0.0), 0.107, Vector3.ONE, 8, 12)
		for i in 3: k.ball(Vector3(0.02 + i * 0.13, 0.25 - i * 0.05, 0.08), 0.115, Vector3(0.85, 1.2, 1.0), 8, 12)
		k.ball(Vector3(-0.34, 0.03, 0.1), 0.11, Vector3(1.4, 0.85, 1), 8, 12)
		k.mat("#d84f45").tube([Vector3(0, -0.3, 0), Vector3(0, -0.52, 0)], 0.27, 16)
		k.mat("gold").ball(Vector3(0, -0.41, 0.27), 0.055), true, true)
	add_child(_g)
	_ring = Parts.ring(1.2, Color(1, 0.95, 0.6))
	add_child(_ring)
	visible = false


func show_move(h: Dictionary) -> void:
	way.clear()
	if h.has("line"):
		for q: Vector3 in h.line: way.append(q)
	else:
		way.append(h.from)
		if h.has("to"): way.append(h.to)
	on = true
	visible = true
	_t = 0.0
	rounds = 0


func stop() -> void:
	on = false
	visible = false


func _along(u: float) -> Vector3:
	if way.size() == 1: return way[0]
	var f := clampf(u, 0, 1) * (way.size() - 1)
	var i := mini(int(f), way.size() - 2)
	return way[i].lerp(way[i + 1], f - i)


func _process(dt: float) -> void:
	if not on: return
	_t += dt
	var go := 0.5 + 0.28 * way.size() if way.size() > 2 else (1.1 if way.size() == 2 else 0.35)
	var u := _t - 0.55
	var p := _along(smoothstep(0.0, 1.0, u / go))
	var press := smoothstep(0.35, 0.55, _t) - smoothstep(go + 0.6, go + 0.8, _t)
	position = p + Vector3(0, 0, 1.3)
	_g.position = Vector3(0.25, -0.25, 0.5) * (1.0 - press)
	_g.scale = Vector3.ONE * (1.35 - 0.16 * press)
	_ring.position.z = -0.9
	_ring.scale = Vector3.ONE * (0.6 + 0.5 * fmod(_t * 1.6, 1.0))
	Parts.shine(_ring, press * (1.0 - fmod(_t * 1.6, 1.0)))
	if _t > go + 1.15:
		_t = 0.0
		rounds += 1
		if rounds >= 3: stop()
