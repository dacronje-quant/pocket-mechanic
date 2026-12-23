class_name House
extends Stage
## Inside a broken treasure. From afar it is a doll's house of rooms, dark where something is
## still broken; a touch on a room flies in, and there the puzzle is played. When every room
## runs, the great lever starts the whole machine.

var r: Dictionary
var sets: Array[RoomSet] = []
var puzzles: Array[Puzzle] = []
var spot: Array[Vector2] = []
var out: Outside
var kip: Kip
var tess: Kip
var hand: Hand
var now := -1                # the room we are in, or -1 from afar
var size := 0
var play: Puzzle
var _b: Dictionary[String, Btn] = {}
var _sizes: Array[Btn] = []
var _doors: Array[Btn] = []
var _idle := 0.0
var _far := Vector3.ZERO
var _hinted: Variant = null
var _busy := false
var _marks: Marks
var _running := false
var _t := 0.0


func begin() -> void:
	for q: Dictionary in Rooms.ALL:
		if q.id == arg: r = q
	RoomSet.lights(self)
	var count: int = r.rooms.size()
	spot = Outside.places(r.what, count)
	out = Outside.new(r.what, count)
	add_child(out)
	_ground()
	for i in count:
		var d := Rooms.find(r.rooms[i].id)
		var s := RoomSet.new(d.paint, d.mirror)
		s.position = Vector3(spot[i].x, spot[i].y, 0)
		add_child(s)
		sets.append(s)
		puzzles.append(null)
		if Save.gears(d.id) == 0: s.dim = 1.0
		else: _fill(i)
	hand = Hand.new()
	add_child(hand)
	kip = Wear.kip()
	kip.scale = Vector3.ONE * 1.2
	add_child(kip)
	if Save.did("tb"):
		tess = Wear.tess()
		tess.scale = Vector3.ONE * 1.2
		add_child(tess)
	_marks = Marks.new()
	_marks.house = self
	ui.add_child(_marks)
	ui.move_child(_marks, 0)
	_b.home = button("home", Vector2(0, 0), Vector2(70, 70), back)
	_b.undo = button("undo", Vector2(0, 0), Vector2(70, 190), _undo, 92.0)
	_b.bulb = button("bulb", Vector2(1, 1), Vector2(-78, -78), _help, 124.0)
	for i in 3:
		_sizes.append(button("gear%d" % (i + 1), Vector2(1, 0), Vector2(-66, 66 + i * 100), _resize.bind(i), 92.0))
	_b.next = button("next", Vector2(0.5, 1), Vector2(80, -84), _onward, 136.0)
	_b.more = button("gear2", Vector2(0.5, 1), Vector2(-80, -84), _bigger, 112.0)
	_b.lever = button("lever", Vector2(0.5, 1), Vector2(0, -92), run, 160.0)
	_b.lever.pulse = true
	for i in count: _doors.append(button("play", Vector2.ZERO, Vector2.ZERO, enter.bind(i), 84.0))
	Snd.music(r.what)
	_afar(true)


## A plain table top and a plain wall behind the whole machine.
func _ground() -> void:
	var dark := {"orrery": "#26305c", "radio": "#4a5668", "bertie": "#6a4a58", "tower": "#5b5f8a"}
	var wall: String = dark.get(r.what, "#4c6d6c")
	var m := Kit.once("houseground" + wall, func(k: Kit) -> void:
		k.mat(RoomSet.shade(wall, 0.0)).box(Vector3(0, 20, -16), Vector3(320, 160, 1), 0.0)
		k.mat(RoomSet.shade("#5a3a28", 0.0)).box(Vector3(0, -0.5, 10), Vector3(320, 1, 60), 0.0)
		k.mat(RoomSet.shade("#5a3a28", -0.12))
		for i in 6: k.box(Vector3(0, 0.01, -12 + i * 8), Vector3(320, 0.02, 0.3), 0.0), false)
	m.position.y = out.bottom
	add_child(m)
	var h := out.top - out.bottom + 5.0
	var w := 92.0 if r.what in ["tea", "bertie", "train", "musicbox"] else 72.0
	if r.what == "tower": w = 60.0
	_far = Vector3(0, (out.top + out.bottom) * 0.5 - 1.5, maxf(h / 9.0, w / 16.0) * 16.8)


func _fill(i: int) -> void:
	var d := Rooms.find(r.rooms[i].id)
	var best := 0
	for q in 3:
		if Save.gears(d.id) & (1 << q): best = q
	if puzzles[i]: puzzles[i].queue_free()
	puzzles[i] = _make(d, best, sets[i], true)


func _make(d: Dictionary, which: int, s: RoomSet, solve: bool) -> Puzzle:
	var p: Puzzle = (load("res://puzzles/%s.gd" % d.kind) as GDScript).new()
	s.add_child(p)
	p.kip = kip
	p.start((d.levels[which] as Dictionary).duplicate(true), which, s, solve)
	return p


func mended(i: int) -> bool:
	return Save.gears(r.rooms[i].id) > 0


## Magnus's nest opens only when he has been found.
func locked(i: int) -> bool:
	return r.rooms[i].id == "8-6" and not Save.did("mn")


func all_mended() -> bool:
	for i in sets.size():
		if not mended(i): return false
	return true


func next_room() -> int:
	for i in sets.size():
		if not mended(i) and not locked(i): return i
	return -1


# ---- from afar ----

func _afar(at_once := false) -> void:
	now = -1
	play = null
	hand.stop()
	Snd.quiet_loops()
	for s in sets: s.visible = true
	for i in puzzles.size():
		if puzzles[i]: puzzles[i].visible = true
	eye = _far
	pace = 3.2
	if at_once: cam.position = eye
	var n := next_room()
	kip.position = _stand(maxi(n, 0)) + Vector3(0, 0, 1.7)
	kip.mood = "calm"
	if tess: tess.position = kip.position + Vector3(1.6, 0, 0.1)
	_buttons()
	if n < 0 and all_mended() and not _running:
		out.going = 0.25
		if not at_once: Snd.say("reveal.go")


func _stand(i: int) -> Vector3:
	return Vector3(spot[i].x - 6.45, spot[i].y - 2.62, 1.2)


func _buttons() -> void:
	var far := now < 0
	var won := play != null and play.done
	_b.undo.shown = not far and not won
	_b.bulb.shown = not far and not won
	_b.home.icon = "home" if far else "house"
	_b.next.shown = not far and won
	_b.next.pulse = won and size_won_first
	_b.more.shown = not far and won and size < 2
	if size < 2: _b.more.icon = "gear%d_now" % (size + 2)
	_b.more.pulse = won and not size_won_first
	_b.more.corner = Vector2(0.5, 1)
	_b.lever.shown = far and all_mended() and not _running
	_b.home.shown = not _running
	for i in 3:
		_sizes[i].shown = not far and not won
		if now >= 0:
			var g := Save.gears(r.rooms[now].id)
			_sizes[i].icon = "gear%d%s" % [i + 1, "_now" if i == size else ("_won" if g & (1 << i) else "")]
			_sizes[i].badge = "gold" if g & (1 << i) else ""
	for i in _doors.size():
		_doors[i].shown = far and not mended(i) and not locked(i) and not _running
		_doors[i].pulse = i == next_room()
		_doors[i].icon = "play" if i == next_room() else "play_soft"
		_doors[i].big = 112.0 if i == next_room() else 78.0


func back() -> void:
	if _running: return
	if now < 0: Game.it.go("shop")
	else: leave()


func down(f: Puzzle.Finger, p: Vector2) -> void:
	_idle = 0.0
	hand.stop()
	if now < 0:
		if _running: return
		for i in spot.size():
			var a := cam.unproject_position(Vector3(spot[i].x - 9, spot[i].y + 4.8, 2.0))
			var b := cam.unproject_position(Vector3(spot[i].x + 9, spot[i].y - 4.4, 2.0))
			if Rect2(a, b - a).has_point(p):
				if locked(i): Snd.play("nuhUh")
				else: enter(i)
		return
	if play:
		var q := f.on(kip.position.z)
		if q.distance_to(Vector2(kip.position.x, kip.position.y + 1.1)) < 1.0:
			_talk()
			return
		_mine.erase(f.id)
		play.finger_down(_local(f))


func drag(f: Puzzle.Finger, _p: Vector2) -> void:
	if play and now >= 0: play.finger_move(_local(f))


func up(f: Puzzle.Finger, _p: Vector2) -> void:
	if play and now >= 0: play.finger_up(_local(f))


## Puzzles count from the middle of their own room.
var _mine: Dictionary[int, Puzzle.Finger] = {}
func _local(f: Puzzle.Finger) -> Puzzle.Finger:
	var g: Puzzle.Finger = _mine.get(f.id)
	if g == null:
		g = Puzzle.Finger.new()
		g.id = f.id
		_mine[f.id] = g
	g.from = f.from - sets[now].position
	g.dir = f.dir
	g.moved = f.moved
	return g


# ---- a room ----

var size_won_first := false

func enter(i: int, which := -1) -> void:
	if _busy or _running: return
	_busy = true
	var d := Rooms.find(r.rooms[i].id)
	var g := Save.gears(d.id)
	size = which
	if size < 0:
		size = 0
		while size < 2 and g & (1 << size): size += 1
	Snd.play("whoosh", 1.0, 0.7)
	now = i
	fingers.clear()
	if puzzles[i]: puzzles[i].queue_free()
	puzzles[i] = _make(d, size, sets[i], false)
	play = puzzles[i]
	play.solved.connect(_won)
	play.changed.connect(func() -> void:
		_idle = 0.0
		_hinted = null
		hand.stop())
	var s := sets[i]
	create_tween().tween_property(s, "dim", 0.0, 0.8)
	eye = Vector3(spot[i].x, spot[i].y, RoomSet.DIST)
	pace = 4.2
	kip.position = _stand(i) + Vector3(-1.5, 2.6, 0.5)
	kip.hop_to(_stand(i), 1.0, 0.7)
	kip.face = 0.4
	kip.mood = "calm"
	kip.watch(null)
	if tess: tess.position = Vector3(spot[i].x + 6.7, spot[i].y - 2.62, 1.2)
	if tess: tess.face = -0.4
	_buttons()
	await wait(0.9)
	_busy = false
	if leaving or now != i: return
	for q in sets.size():
		sets[q].visible = q == i
		if puzzles[q] and q != i: puzzles[q].visible = false
	_talk()
	if g == 0 and size == 0:
		await wait(0.5)
		if now == i and not play.done and play.history.is_empty(): _show()


func _talk() -> void:
	kip.boing(1.5)
	Snd.play("robot_bubbly", 1.0, 0.4)
	var id := "in." + str(r.rooms[now].id)
	if Lines.has(id): Snd.say(id)


func leave() -> void:
	if _busy: return
	Snd.hush()
	Snd.play("whoosh", 0.8, 0.6)
	var i := now
	if mended(i): _fill(i)
	else:
		if puzzles[i]: puzzles[i].queue_free()
		puzzles[i] = null
		create_tween().tween_property(sets[i], "dim", 1.0, 0.5)
	_afar()


func _resize(i: int) -> void:
	if i != size and not _busy:
		var n := now
		Snd.hush()
		play = null
		enter(n, i)


func _undo() -> void:
	if play:
		play.undo()
		hand.stop()


func _show() -> void:
	var h := play.hint()
	if h.is_empty(): return
	hand.position = Vector3.ZERO
	hand.reparent(sets[now], false)
	hand.show_move(h)
	_hinted = str(play.save_state())
	kip.do("think")


## The lamp: first the glove shows the next move; pressed again, it makes it.
func _help() -> void:
	if play == null or play.done or _busy: return
	_idle = 0.0
	Snd.play("ding", 1.2, 0.6)
	if _hinted != null and _hinted == str(play.save_state()):
		hand.stop()
		_hinted = null
		var h := play.hint()
		if not h.is_empty(): (h.run as Callable).call()
		return
	var id := "tip." + str(r.rooms[now].id)
	if Lines.has(id) and Snd.speaking == "": Snd.say(id)
	_show()


func _won() -> void:
	var id: String = r.rooms[now].id
	hand.stop()
	fingers.clear()
	var fresh := Save.win(id, size)
	size_won_first = Save.gears(id) & 1 == 1 and next_room() >= 0
	Snd.hush()
	Snd.play("bigFanfare" if size == 2 else "fanfare")
	kip.watch(null)
	kip.cheer()
	if tess: tess.cheer()
	var i := now
	Bits.throw(sets[i], Vector3(0, 0.5, 1.5), "confetti", 70, 1.6)
	_b.undo.shown = false
	_b.bulb.shown = false
	if fresh: _coin(_sizes[size].place())
	await wait(1.0)
	if now != i or leaving: return
	Snd.say("room.gold" if fresh and size > 0 else "room.fixed")
	await wait(1.1)
	if now != i or leaving: return
	_buttons()


## A golden gear flies to its place at the right.
func _coin(to: Vector2) -> void:
	var t := TextureRect.new()
	t.texture = Btn.art("gold")
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.size = Vector2(220, 220)
	t.pivot_offset = Vector2(110, 110)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(t)
	var mid := get_viewport().get_visible_rect().size * Vector2(0.5, 0.42)
	t.position = mid - Vector2(110, 110)
	t.scale = Vector2.ZERO
	var w := create_tween()
	w.tween_property(t, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	w.parallel().tween_property(t, "rotation", TAU * 0.5, 0.9)
	w.tween_property(t, "position", to - Vector2(110, 110), 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	w.parallel().tween_property(t, "scale", Vector2.ONE * 0.25, 0.5)
	w.tween_callback(func() -> void:
		t.queue_free()
		Snd.play("coin"))


func _bigger() -> void: _resize(size + 1)


## On from a mended room: a surprise, the doll's house, or thanks for all fifteen gears.
func _onward() -> void:
	var n := 0
	for i in sets.size(): n += int(mended(i))
	if arg == "r4" and n >= 3 and not Save.did("mr") and not Save.did("@r4"): Game.it.go("story:mr")
	elif arg == "r8" and n >= 5 and not Save.did("mn"): Game.it.go("story:mn")
	else:
		var all := true
		for i in sets.size(): all = all and Save.gears(r.rooms[i].id) == 7
		if all and Save.did("@" + arg) and not Save.did("g" + arg.substr(1)): Game.it.go("story:g" + arg.substr(1))
		else: leave()


# ---- the whole machine ----

func run() -> void:
	if _running: return
	_running = true
	_buttons()
	Snd.hush()
	Snd.play("clunk", 0.7)
	Snd.play("whirr")
	var pulse := Node3D.new()
	add_child(pulse)
	var g := Parts.glow(Color(1, 0.85, 0.45), 5.0)
	g.position.z = 0.4
	pulse.add_child(g)
	kip.cheer()
	await wait(0.6)
	for i in sets.size():
		pace = 5.0
		eye = Vector3(spot[i].x, spot[i].y + 0.3, 21.0)
		create_tween().tween_property(pulse, "position", Vector3(spot[i].x, spot[i].y + 1.0, 2.4), 0.6).set_trans(Tween.TRANS_SINE)
		await wait(0.55)
		Snd.note(i * 2, "bell")
		Snd.play("ratchet", 0.9 + i * 0.1)
		Bits.throw(sets[i], Vector3(0, 0.6, 1.8), "stars", 14, 1.4)
		kip.position = _stand(i)
		kip.cheer()
		if tess: tess.position = _stand(i) + Vector3(1.6, 0, 0.1)
		await wait(1.05)
		if leaving: return
	pulse.queue_free()
	eye = _far
	pace = 2.4
	Snd.play("bigFanfare")
	create_tween().tween_property(out, "going", 1.0, 0.8)
	await wait(1.0)
	Snd.play("obj_" + str(r.what))
	for x: float in [-1.0, 0.0, 1.0]:
		var b := Node3D.new()
		add_child(b)
		b.scale = Vector3.ONE * 4.0
		b.position = Vector3(x * 18.0, _far.y, 6.0)
		Bits.throw(b, Vector3.ZERO, "confetti", 45, 1.4)
	await wait(3.6)
	if leaving: return
	var first := not Save.did("@" + arg)
	Save.mark("@" + arg)
	if first:
		var n := Tale.next()
		Game.it.go(Tale.screen_of(n) if n != "" else "shop")
	else:
		_running = false
		_buttons()


func _process(dt: float) -> void:
	super(dt)
	_t += dt
	_idle += dt
	for i in _doors.size():
		_doors[i].off = cam.unproject_position(Vector3(spot[i].x, spot[i].y + 0.6, 2.0))
	_b.bulb.pulse = now >= 0 and play != null and not play.done and _idle > 22.0
	if now >= 0 and play and not play.done:
		_b.undo.shown = not play.history.is_empty()
		if _idle > 45.0 and not hand.on:
			_idle = 23.0
			_show()


## The golden gears of every room, seen from afar.
class Marks:
	extends Control
	var house: House

	func _init() -> void:
		set_anchors_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _process(_dt: float) -> void: queue_redraw()

	func _draw() -> void:
		if house.now >= 0 or house._running: return
		var k := house.cam.unproject_position(Vector3(1, 0, 2.0)).x - house.cam.unproject_position(Vector3(0, 0, 2.0)).x
		var w := maxf(k * 2.6, 26.0)
		for i in house.spot.size():
			if not house.mended(i): continue
			var g := Save.gears(house.r.rooms[i].id)
			var p := house.cam.unproject_position(Vector3(house.spot[i].x, house.spot[i].y - 3.5, 2.0))
			for q in 3:
				draw_texture_rect(Btn.art("gold" if g & (1 << q) else "gold_off"), Rect2(p + Vector2((q - 1) * w * 1.1 - w * 0.5, -w * 0.5), Vector2(w, w)), false)
