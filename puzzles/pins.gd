extends Puzzle
## The song of a music box, unrolled: every column is a beat, every row a tooth of the comb.
## Some pins are gone or bent. Touch a column to put its pin where the tune wants it.
## lv: {rows, notes: [scale step per row, low to high], song: [row per beat, -1 rest],
##      start: [row, or -1 none, or same as song], ghost: beats whose place glows}

var pins: Array[int] = []
var rows := 4
var beats := 8
var cw := 1.0
var rh := 0.8
var _pin: Array[Node3D] = []
var _lamps: Array[Parts.Lamp] = []
var _head: Node3D
var _teeth: Array[Node3D] = []
var _flick: Array[float] = []
var _birds: Node3D
var _ghosts: Dictionary[int, Node3D] = {}
var _beat := -1.0
var _tune := false         # true: the bird sings it as it should be
var _drag: Dictionary[int, int] = {}
var _bird_y := 0.0
const MID := Vector2(0.55, 1.05)
const PACE := 2.7


func build() -> void:
	rows = int(lv.rows)
	beats = lv.song.size()
	cw = 8.6 / beats
	rh = minf(0.82, 4.1 / rows)
	pins.assign(lv.start.map(func(v: float) -> int: return int(v)))
	add_child(Kit.once("roll%d_%d" % [rows, beats], func(k: Kit) -> void:
		var w := beats * cw
		var h := rows * rh
		k.mat("plain:#f0dcae").box(Vector3(MID.x, MID.y, -0.32), Vector3(w + 0.1, h + 0.1, 0.16), 0.03)
		for r in rows:
			k.mat("plain:#d9bd84").box(Vector3(MID.x, _y(r), -0.235), Vector3(w, 0.05, 0.02), 0.004)
		for b in beats + 1:
			k.mat("plain:#d9bd84" if b % 4 else "plain:#a87f45").box(Vector3(MID.x - w * 0.5 + b * cw, MID.y, -0.235), Vector3(0.03 if b % 4 else 0.06, h, 0.02), 0.004)
		k.mat("gold")
		for sx: float in [-1.0, 1.0]:
			k.put(Vector3(MID.x + sx * (w * 0.5 + 0.12), MID.y, -0.2)).post(0.17, 0.17, -h * 0.5 - 0.2, h * 0.5 + 0.2, 0.05)
			k.put(Vector3.ZERO)))
	for r in rows:
		var tooth := Kit.once("tooth%d_%d_%d" % [rows, r, beats], func(k: Kit) -> void:
			var l := 0.9 + 0.12 * (rows - r)
			k.mat(Parts.SEVEN[_colour(r)]).box(Vector3(-l * 0.5, 0, 0), Vector3(l, rh * 0.62, 0.14), 0.04))
		tooth.position = Vector3(MID.x - beats * cw * 0.5 - 0.42, _y(r), -0.05)
		add_child(tooth)
		_teeth.append(tooth)
		_flick.append(0.0)
	for b in beats:
		_pin.append(null)
		var l := Parts.Lamp.new("#7dff8a", minf(0.13, cw * 0.2), 5.0)
		l.position = Vector3(_x(b), MID.y - rows * rh * 0.5 - 0.35, -0.1)
		add_child(l)
		_lamps.append(l)
	for g: float in lv.get("ghost", []):
		var ring := Parts.ring(0.95, Color(1, 0.55, 0.15, 1))
		ring.material_override = Mats.of("glow:#ff9d3c", false)
		ring.mesh = Kit.once("pinring", func(k: Kit) -> void: k.mat("glow:#ff9d3c").torus(Vector3.ZERO, 0.27, 0.04)).mesh
		ring.material_override = null
		ring.position = Vector3(_x(int(g)), _y(int(lv.song[int(g)])), -0.2)
		add_child(ring)
		_ghosts[int(g)] = ring
	_head = Node3D.new()
	_head.add_child(Kit.once("playhead%d" % rows, func(k: Kit) -> void:
		k.mat("glow:#ff8a4a").box(Vector3(0, MID.y, 0.1), Vector3(0.05, rows * rh + 0.3, 0.05), 0.01)
		k.prism([Vector2(-0.18, MID.y + rows * rh * 0.5 + 0.42), Vector2(0.18, MID.y + rows * rh * 0.5 + 0.42), Vector2(0, MID.y + rows * rh * 0.5 + 0.12)], 0.05, 0.15, 0.02)))
	add_child(_head)
	_bird()
	for b in beats:
		_show(b)
	_head.visible = false


func _colour(r: int) -> int:
	return [0, 5, 2, 3, 1, 4, 6][r % 7]


func _x(b: int) -> float:
	return MID.x + (b - (beats - 1) * 0.5) * cw


func _y(r: int) -> float:
	return MID.y + (r - (rows - 1) * 0.5) * rh


## Touch the little brass bird: it whistles the tune as it ought to go.
func _bird() -> void:
	_birds = Node3D.new()
	_birds.position = Vector3(-4.9, 2.95, 0.3)
	_birds.add_child(Kit.once("songbird", func(k: Kit) -> void:
		k.mat("#4fb3c9").ball(Vector3.ZERO, 0.36, Vector3(1.1, 1, 0.9))
		k.ball(Vector3(0.2, 0.36, 0.02), 0.25)
		k.mat("#ffe7b8").ball(Vector3(0.12, -0.08, 0.12), 0.27, Vector3(1, 1, 0.9))
		k.mat("gold").put(Vector3(0.44, 0.36, 0.06), Basis(Vector3.BACK, -PI / 2)).post(0.09, 0.01, 0.0, 0.24)
		k.put(Vector3.ZERO).tube([Vector3(0, -0.3, 0), Vector3(0, -0.62, 0)], 0.04)
		k.mat("#e8604c").prism([Vector2(-0.3, 0.05), Vector2(-0.8, 0.34), Vector2(-0.72, 0.05), Vector2(-0.85, -0.1)], -0.06, 0.06)
		k.mat("cream").ball(Vector3(0.29, 0.42, 0.2), 0.075)
		k.mat("#201a18").ball(Vector3(0.31, 0.42, 0.26), 0.035)))
	add_child(_birds)
	var g := Parts.ring(1.8)
	g.position = Vector3(0, 0.05, -0.2)
	_birds.add_child(g)
	g.name = "ring"


func _show(b: int) -> void:
	if _pin[b]:
		_pin[b].queue_free()
		_pin[b] = null
	if pins[b] >= 0:
		var p := Kit.once("pin%d_%s" % [_colour(pins[b]), cw], func(k: Kit) -> void:
			var r := minf(0.25, cw * 0.4)
			k.mat(Parts.SEVEN[_colour(pins[b])]).disc(r, -0.24, 0.06, 0.05, 20)
			k.mat("cream").disc(r * 0.4, 0.02, 0.09, 0.02, 14))
		p.position = Vector3(_x(b), _y(pins[b]), 0)
		add_child(p)
		_pin[b] = p
	_lamps[b].on = pins[b] == int(lv.song[b])
	if _ghosts.has(b):
		_ghosts[b].visible = pins[b] != int(lv.song[b])


func _free(b: int) -> bool:
	return int(lv.start[b]) != int(lv.song[b])


func press(f: Finger) -> bool:
	var q := f.on(0.0)
	if q.distance_to(Vector2(_birds.position.x, _birds.position.y)) < 0.95:
		_tune = true
		_beat = 0.0
		_bird_y = 1.0
		return true
	var b := floori((q.x - MID.x) / cw + beats * 0.5)
	if b < 0 or b >= beats or absf(q.y - MID.y) > rows * rh * 0.5 + 0.3:
		return false
	if done:
		if pins[b] >= 0: _ring(pins[b])
		return true
	if not _free(b):
		if pins[b] >= 0:
			_ring(pins[b])
		return true
	remember()
	_drag[f.id] = b
	slide(f)
	return true


func slide(f: Finger) -> void:
	if not _drag.has(f.id):
		return
	var b := _drag[f.id]
	var r := clampi(floori((f.on(0.0).y - MID.y) / rh + rows * 0.5), 0, rows - 1)
	if pins[b] != r:
		pins[b] = r
		_show(b)
		_ring(r)


func release(f: Finger) -> void:
	if _drag.has(f.id):
		_drag.erase(f.id)
		if not _tune and _beat < 0.0:
			_beat = 0.0
		check()


func _ring(r: int, bird := false) -> void:
	Snd.note(int(lv.notes[r]), "whistle" if bird else "box")
	if not bird:
		_flick[r] = 1.0


func solved_now() -> bool:
	for b in beats:
		if pins[b] != int(lv.song[b]):
			return false
	return _drag.is_empty()


func save_state() -> Variant:
	return pins.duplicate()


func load_state(v: Variant) -> void:
	pins.assign(v)
	for b in beats:
		_show(b)


func hint() -> Dictionary:
	for b in beats:
		if pins[b] != int(lv.song[b]):
			return {from = Vector3(_x(b), _y(int(lv.song[b])), 0), run = func() -> void:
				remember()
				pins[b] = int(lv.song[b])
				_show(b)
				_ring(pins[b])
				check()}
	return {}


func tick(dt: float) -> void:
	if done and _beat < 0.0:
		_beat = 0.0 if won_t < 0.5 or fmod(won_t, 12.0) < 0.05 else -1.0
	if _beat >= 0.0:
		var was := floori(_beat - 0.0001) if _beat > 0.0 else -1
		_beat += dt * PACE * float(lv.get("pace", 1.0))
		var now := floori(_beat)
		if now != was and now < beats:
			var r: int = int(lv.song[now]) if _tune else pins[now]
			if r >= 0:
				_ring(r, _tune)
				if _tune:
					_bird_y = 1.0
			if _pin[now] and not _tune:
				_pin[now].scale = Vector3.ONE * 1.5
		if now >= beats:
			_beat = -1.0
			_tune = false
	_head.visible = _beat >= 0.0
	_head.position.x = _x(0) + (_beat - 0.3) * cw
	_bird_y = ease_to(_bird_y, 0.0, dt, 7.0)
	_birds.position.y = 2.95 + _bird_y * 0.22
	_birds.scale = Vector3(1.0 - _bird_y * 0.12, 1.0 + _bird_y * 0.2, 1)
	var g := _birds.get_node("ring") as MeshInstance3D
	Parts.shine(g, 0.35 + 0.2 * sin(t * 2.5))
	g.visible = not done
	for r in rows:
		_flick[r] = move_toward(_flick[r], 0.0, dt * 3.0)
		_teeth[r].rotation.y = sin(_flick[r] * 22.0) * _flick[r] * 0.3
	for b in beats:
		if _pin[b]:
			_pin[b].scale = _pin[b].scale.lerp(Vector3.ONE, 1.0 - exp(-dt * 8.0))


func finish() -> void:
	_beat = 0.0
	_tune = false
