extends Node
## Solves every puzzle the way a child does: with a finger on the glass. Each hint is played as
## a touch, a drag and a letting go at the places where the glove points.
## godot --headless --fixed-fps 60 -s tests/run.gd -- fingers [room ...]
var args: PackedStringArray
var g: Game
var bad := 0

func _ready() -> void:
	Save.frozen = true
	for s: String in Tale.STEPS + ["mr", "mn"]: Save.mark(s)
	for r: Dictionary in Rooms.ALL:
		for q: Dictionary in r.rooms: Save.win(q.id, 0)
	g = Game.new()
	add_child(g)
	g.quick = true
	var n := 0
	for r: Dictionary in Rooms.ALL:
		if not args.is_empty() and not Array(args).any(func(a: String) -> bool: return a.begins_with(str(r.id).substr(1))): continue
		await g.go("house:" + str(r.id))
		await _f(4)
		for i in r.rooms.size():
			if not args.is_empty() and not (r.rooms[i].id in args or str(r.id).substr(1) in args): continue
			for size in 3:
				for turn in Rooms.levels(r.rooms[i].id)[size].size():
					Save.me.turns["%s/%d" % [r.rooms[i].id, size]] = turn
					await _play(r.rooms[i], i, size)
					n += 1
			if g.screen is House and (g.screen as House).now >= 0:
				(g.screen as House).leave()
				await _f(30)
	print("fingers: %d, bad: %d" % [n, bad])
	get_tree().quit(1 if bad else 0)

func _f(n: int) -> void:
	for i in n: await get_tree().process_frame

func _touch(p: Vector2, on: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.position = p
	e.pressed = on
	g.screen._input(e)

func _play(q: Dictionary, i: int, size: int) -> void:
	var h := g.screen as House
	h._busy = false
	h.enter(i, size)
	await _f(100)
	var p := h.play
	var same := 0
	var steps := 0
	while not p.done and steps < 300 and same < 4:
		var hint := p.hint()
		if hint.is_empty():      # something is on its way
			await _f(30)
			same += 1 if randi() % 8 == 0 else 0
			continue
		var was := str(p.save_state())
		var way: Array = hint.line if hint.has("line") else [hint.from, hint.to] if hint.has("to") else [hint.from]
		var at: Array[Vector2] = []
		for w: Vector3 in way: at.append(h.cam.unproject_position(h.sets[i].to_global(w)))
		_touch(at[0], true)
		await _f(2)
		var last := at[0]
		for k in range(1, at.size()):
			for u in 8:
				var e := InputEventScreenDrag.new()
				e.position = at[k - 1].lerp(at[k], (u + 1) / 8.0)
				e.relative = e.position - last
				last = e.position
				h._input(e)
				await _f(1)
		await _f(3)
		_touch(last, false)
		await _f(45)
		steps += 1
		var tries := 0
		while str(p.save_state()) == was and not p.done and tries < (12 if q.kind != "cards" else 80):   # some things take their time
			await _f(30)
			tries += 1
		same = same + 1 if str(p.save_state()) == was and q.kind != "echo" else 0
	if not p.done:
		bad += 1
		print("BAD %s size %d %s: stuck after %d touches; hint %s" % [q.id, size, q.kind, steps, p.hint()])
	await _f(20)
