extends Node
## Every puzzle, every size: not solved at the start, solved by following its own hints,
## and an undo in the middle brings back what was there. run.gd -- solve [room ...]
var args: PackedStringArray
var bad := 0

func _ready() -> void:
	Engine.max_fps = 0
	var n := 0
	for r: Dictionary in Rooms.ALL:
		for q: Dictionary in r.rooms:
			if not args.is_empty() and not (q.id in args or str(r.id).substr(1) in args): continue
			var lv := Rooms.levels(q.id)
			if lv.size() != 3: _no(q.id, 0, "has %d sizes" % lv.size())
			for i in lv.size():
				if lv[i].is_empty(): _no(q.id, i, "nothing there")
				for l: Dictionary in lv[i]:
					await _try(q, l, i)
					n += 1
	print("puzzles: %d, bad: %d" % [n, bad])
	get_tree().quit(1 if bad else 0)

func _no(id: String, i: int, why: String) -> void:
	bad += 1
	print("BAD %s size %d: %s" % [id, i, why])

func _try(q: Dictionary, lv: Dictionary, i: int) -> void:
	var set_room := RoomSet.new("clock")
	add_child(set_room)
	var p: Puzzle = (load("res://puzzles/%s.gd" % lv.get("kind", q.kind)) as GDScript).new()
	set_room.add_child(p)
	p.start(lv.duplicate(true), i, set_room)
	var won := [0]
	p.solved.connect(func() -> void: won[0] += 1)
	if p.solved_now(): _no(q.id, i, "solved before it began")
	await get_tree().process_frame
	var steps := 0
	var t0 := Time.get_ticks_msec()
	var slow := 0
	while not p.done and steps < 300:
		var t1 := Time.get_ticks_usec()
		var h := p.hint()
		slow = maxi(slow, Time.get_ticks_usec() - t1)
		if h.is_empty():
			_no(q.id, i, "no hint after %d steps" % steps)
			break
		if not h.has("from") or not h.has("run"): _no(q.id, i, "hint lacks from or run")
		var before: Variant = p.save_state()
		var had := p.history.size()
		(h.run as Callable).call()
		if steps == 1 and before != null and p.history.size() == had + 1 and not p.done:
			p.undo()
			if str(p.save_state()) != str(before): _no(q.id, i, "undo went wrong: %s -> %s" % [before, p.save_state()])
		steps += 1
		await get_tree().process_frame
	if not p.done: _no(q.id, i, "not solved in %d steps" % steps)
	elif won[0] != 1: _no(q.id, i, "said solved %d times" % won[0])
	print("%s %d %-9s %3d steps  slowest hint %d ms" % [q.id, i, lv.get("kind", q.kind), steps, slow / 1000])
	set_room.queue_free()
	await get_tree().process_frame
