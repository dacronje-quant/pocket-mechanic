class_name Piece
extends Node3D
## Something a finger can pick up. It glides to `goal` by itself.

var kind: Variant = null       # what it is, for the puzzle to read
var slot: Variant = null       # where it sits, or null when it lies on the bench
var home := Vector3.ZERO       # its place on the bench
var goal := Vector3.ZERO
var small := 1.0               # its size on the bench
var size := 1.0                # and the size it is growing to
var r := 0.7                   # how near a finger must be
var stuck := false             # part of the machine
var held := false
var turn := 0.0                # radians it wants to be turned about z
var spin_free := false         # the puzzle turns it
var body: Node3D
var wob := 0.0


func _init(what: Node3D = null, value: Variant = null) -> void:
	kind = value
	if what:
		body = what
		add_child(what)


func place(p: Vector3, now := false) -> void:
	goal = p
	if now:
		position = p


func rest(now := false) -> void:
	slot = null
	size = small
	place(home, now)
	if now:
		scale = Vector3.ONE * small


func wobble() -> void:
	wob = 1.0


func tick(dt: float) -> void:
	position = position.lerp(goal, 1.0 - exp(-dt * (26.0 if held else 13.0)))
	var s := size * (1.08 if held else 1.0)
	scale = scale.lerp(Vector3.ONE * s, 1.0 - exp(-dt * 14.0))
	wob = move_toward(wob, 0.0, dt * 2.2)
	if not spin_free:
		rotation.z = lerp_angle(rotation.z, turn, 1.0 - exp(-dt * 16.0))
	if body:
		body.rotation.z = body.rotation.z if spin_free else sin(wob * 30.0) * wob * 0.22
