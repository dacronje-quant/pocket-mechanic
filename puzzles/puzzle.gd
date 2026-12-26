class_name Puzzle
extends Node3D
## What all puzzles share: fingers, pieces, undo, hints. A puzzle builds itself from
## `lv`, says when it is `solved_now`, and knows a next good move from any state.
## Tests play every puzzle by following its own hints.

signal solved
signal changed

const HELD_Z := 1.3

var lv: Dictionary
var tier := 0
var room: RoomSet
var kip: Kip
var done := false
var pieces: Array[Piece] = []
var held: Dictionary[int, Piece] = {}
var history: Array = []
var t := 0.0
var thanks := ""       # a line of somebody's own to say when it is mended, in place of Nana's
var won_t := 0.0       # seconds since it was solved


## One finger: where it points, on any plane that faces us.
class Finger:
	var id := 0
	var from: Vector3
	var dir: Vector3
	var start: Vector3
	var moved := 0.0

	func on(z: float) -> Vector2:
		var k := (z - from.z) / dir.z
		return Vector2(from.x + dir.x * k, from.y + dir.y * k)


# ---- for each puzzle to fill in ----

func build() -> void: pass
func solved_now() -> bool: return false
func save_state() -> Variant: return null
func load_state(_s: Variant) -> void: pass
## {from: Vector3, to: Vector3 or absent for a tap, run: Callable}
func hint() -> Dictionary: return {}
func tap(_p: Vector2, _f: Finger) -> void: pass
func tick(_dt: float) -> void: pass
func finish() -> void: pass
## A piece was let go at p (on the plane of the board). True if it found a place.
func drop(_piece: Piece, _p: Vector2) -> bool: return false
func picked(_piece: Piece) -> void: pass
## Fingers on something that is not a piece. Return true to follow this finger.
func press(_f: Finger) -> bool: return false
func slide(_f: Finger) -> void: pass
func release(_f: Finger) -> void: pass


# ---- shared ----

func start(level: Dictionary, size: int, set_room: RoomSet, solve := false) -> void:
	lv = level
	tier = size
	room = set_room
	build()
	if solve:
		Snd.deaf = true
		solve_all()
		Snd.deaf = false


func solve_all() -> void:
	for i in 400:
		if solved_now():
			break
		var h := hint()
		if h.is_empty():
			break
		(h.run as Callable).call()
	done = true
	history.clear()
	for p in pieces:
		p.position = p.goal
		p.scale = Vector3.ONE * p.size
		if not p.spin_free:
			p.rotation.z = p.turn
	finish()


func bench() -> float:
	return room.floor_y if room else -2.7


## Lays pieces out along the bench.
func lay_out(list: Array[Piece], y_up := 0.62, z := 1.25, wide := 9.6) -> void:
	var total := 0.0
	for p in list:
		total += p.r * p.small * 2.0 + 0.24
	var fit := minf(1.0, wide / maxf(total, 0.1))
	var x := -total * fit * 0.5
	for p in list:
		p.small *= fit
		var w := p.r * p.small + 0.12 * fit
		x += w
		p.home = Vector3(x, bench() + maxf(y_up, p.r * p.small + 0.02), z)
		x += w
		p.rest(true)


func add_piece(what: Node3D, value: Variant, radius: float, small := 1.0) -> Piece:
	var p := Piece.new(what, value)
	p.r = radius
	p.small = small
	add_child(p)
	pieces.append(p)
	return p


func remember() -> void:
	history.append(save_state())
	if history.size() > 200:
		history.pop_front()


func undo() -> void:
	if done or history.is_empty():
		return
	load_state(history.pop_back())
	Snd.play("swish", 1.2, 0.6)
	changed.emit()


## Call after every change the player made.
func check() -> void:
	changed.emit()
	if not done and solved_now():
		done = true
		won_t = 0.0
		for id in held:
			held[id].held = false
		held.clear()
		finish()
		solved.emit()


func finger_down(f: Finger) -> void:
	if done:
		if not poke(f):
			press(f)
		return
	var best: Piece = null
	var near := 1e9
	for p in pieces:
		if p.stuck or p.held:
			continue
		var q := f.on(p.position.z)
		var reach := maxf(p.r * p.scale.x, 0.42) + 0.12
		var d := q.distance_to(Vector2(p.position.x, p.position.y)) / reach
		if d < 1.0 and d < near:
			near = d
			best = p
	if best:
		held[f.id] = best
		best.held = true
		f.start = best.position
		Snd.play("pickUp", randf_range(0.95, 1.05), 0.7)
	else:
		press(f)


## After it is mended the machine is a toy. True if something answered.
func poke(_f: Finger) -> bool:
	return false


func finger_move(f: Finger) -> void:
	if held.has(f.id):
		var p := held[f.id]
		if f.moved > 0.18:
			if p.goal.z != HELD_Z:
				picked(p)
			var q := f.on(HELD_Z)
			p.size = 1.0
			p.goal = Vector3(q.x, q.y, HELD_Z)
			hover(p, f.on(0.0))
	else:
		slide(f)


## A piece is being carried over the board.
func hover(_piece: Piece, _p: Vector2) -> void:
	pass


func finger_up(f: Finger) -> void:
	if not held.has(f.id):
		release(f)
		return
	var p := held[f.id]
	held.erase(f.id)
	p.held = false
	if f.moved <= 0.18:
		p.goal = f.start if p.slot != null else p.home
		p.size = 1.0 if p.slot != null else p.small
		tap_piece(p)
	elif not drop(p, f.on(0.0)):
		p.rest()
		p.wobble()
		Snd.play("boing", randf_range(0.9, 1.15), 0.5)


func tap_piece(p: Piece) -> void:
	p.wobble()
	Snd.play("pop", 1.0, 0.5)


func _process(dt: float) -> void:
	dt = minf(dt, 0.05)
	t += dt
	if done:
		won_t += dt
	Snd.deaf = room != null and not room.near      # behind its window a mended machine goes on without a sound
	for p in pieces:
		p.tick(dt)
	tick(dt)
	Snd.deaf = false


## Moves something towards a value at the same pace whatever the frame rate.
static func ease_to(a: float, b: float, dt: float, pace := 10.0) -> float:
	return lerpf(a, b, 1.0 - exp(-dt * pace))
