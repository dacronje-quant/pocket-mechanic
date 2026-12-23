extends Node
## A small child at the glass: random pokes and drags, sometimes with two fingers, on every
## puzzle. Afterwards the lamp must still lead to the end from wherever that left it.
## godot --headless --fixed-fps 60 -s tests/run.gd -- mess [room ...]
var args: PackedStringArray
var g: Game
var bad := 0
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	Save.frozen = true
	for s: String in Tale.STEPS + ["mr", "mn"]: Save.mark(s)
	for r: Dictionary in Rooms.ALL:
		for q: Dictionary in r.rooms: Save.win(q.id, 0)
	g = Game.new()
	add_child(g)
	g.quick = true
	rng.seed = 7
	var n := 0
	for r: Dictionary in Rooms.ALL:
		if not args.is_empty() and not Array(args).any(func(a: String) -> bool: return a.begins_with(str(r.id).substr(1))): continue
		await g.go("house:" + str(r.id))
		await _f(4)
		for i in r.rooms.size():
			if not args.is_empty() and not (r.rooms[i].id in args or str(r.id).substr(1) in args): continue
			for size in 3:
				Save.me.turns["%s/%d" % [r.rooms[i].id, size]] = size + i
				await _play(r.rooms[i], i, size)
				n += 1
			(g.screen as House).leave()
			await _f(20)
	print("mess: %d, bad: %d" % [n, bad])
	get_tree().quit(1 if bad else 0)

func _f(n: int) -> void:
	for i in n: await get_tree().process_frame

func _touch(id: int, p: Vector2, on: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = id
	e.position = p
	e.pressed = on
	g.screen._input(e)

## Not on the buttons at the edges, but anywhere on the board and the bench.
func _where(h: House, i: int) -> Vector2:
	var p := h.play
	if not p.pieces.is_empty() and rng.randf() < 0.6:
		return h.cam.unproject_position(h.sets[i].to_global(p.pieces[rng.randi() % p.pieces.size()].position))
	return h.cam.unproject_position(h.sets[i].to_global(Vector3(rng.randf_range(-5.3, 5.3), rng.randf_range(-2.7, 3.2), 0.5)))

func _play(q: Dictionary, i: int, size: int) -> void:
	var h := g.screen as House
	h._busy = false
	h.enter(i, size)
	await _f(80)
	var p := h.play
	for k in 25:
		if p.done: break
		var two := rng.randf() < 0.25
		var a := [_where(h, i), _where(h, i)]
		var b := [_where(h, i), _where(h, i)]
		_touch(0, a[0], true)
		if two: _touch(1, a[1], true)
		await _f(1)
		if rng.randf() < 0.7:
			for u in 4:
				for id in (2 if two else 1):
					var e := InputEventScreenDrag.new()
					e.index = id
					e.position = (a[id] as Vector2).lerp(b[id], (u + 1) / 4.0)
					e.relative = (b[id] - a[id]) / 4.0
					h._input(e)
				await _f(1)
			a = b
		_touch(0, a[0], false)
		if two: _touch(1, a[1], false)
		await _f(rng.randi_range(1, 14))
		if rng.randf() < 0.1: h._undo()
	await _f(60)
	var steps := 0
	while not p.done and steps < 400:
		var t := p.hint()
		if not t.is_empty(): (t.run as Callable).call()
		steps += 1
		await _f(1 if not t.is_empty() else 10)
	if not p.done:
		bad += 1
		print("BAD %s size %d %s: no way out of the mess: %s" % [q.id, size, q.kind, p.save_state()])
	await _f(10)
