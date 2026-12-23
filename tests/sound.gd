extends Node
## Listens to every room: a mended puzzle may cheer but not go on for ever, and once the child
## has left it nothing of it may be heard any more. sound [rooms or machines]
var args: PackedStringArray
var bad := 0

func _ready() -> void:
	Save.frozen = true
	var g := Game.new()
	add_child(g)
	g.quick = true
	var n := 0
	for r: Dictionary in Rooms.ALL:
		var wanted := range(r.rooms.size()).filter(func(q: int) -> bool:
			var id: String = r.rooms[q].id
			return args.is_empty() or id in args or id.get_slice("-", 0) in args)
		if wanted.is_empty(): continue
		Save.players[0] = null
		for s: String in ["mn", "mr"]: Save.mark(s)
		for q: Dictionary in r.rooms: Save.me.gears[q.id] = 1
		Snd.asked.clear()
		await g.go("house:" + str(r.id))
		await _wait(20.0)
		_none(str(r.id) + " from afar", ["reveal.go"])
		var h := g.screen as House
		for i: int in wanted:
			n += 1
			var id: String = r.rooms[i].id
			h.enter(i, 0)
			await _wait(1.6)
			for k in 400:
				if h.play.done: break
				var m := h.play.hint()
				if not m.is_empty(): (m.run as Callable).call()
				await _wait(0.05 if not m.is_empty() else 0.2)
			if not h.play.done: _say(id + " not solved")
			await _wait(8.0)
			Snd.asked.clear()
			await _wait(12.0)
			for s: String in Snd.asked:
				# the music box plays its tune now and then
				if Snd.asked[s] > (12 if s.begins_with("note_") else 4): _say("%s: %s heard %d times after it was mended" % [id, s, Snd.asked[s]])
			# now for real: something long is ringing when the child goes on
			Snd.silent = false
			Snd.play("obj_bertie")
			await _wait(0.4)
			Snd.silent = true
			Snd.asked.clear()
			h._onward()
			await _wait(1.0)
			if h == g.screen:
				for p in Snd._players:
					if p.playing and p.stream.get_length() > 2.0: _say(id + ": a sound rings on after leaving")
				await _wait(19.0)
				_none(id + " after leaving", ["whoosh", "reveal.go"])
			else: _say(id + " led to another screen")
	print("sound: %d, bad: %d" % [n, bad])
	get_tree().quit(1 if bad else 0)

func _none(where: String, fine: Array) -> void:
	for s: String in Snd.asked:
		if not s in fine: _say("%s: %s is heard %d times" % [where, s, Snd.asked[s]])

func _say(what: String) -> void:
	bad += 1
	print("BAD ", what)

func _wait(s: float) -> void:
	for i in ceili(s * 60.0): await get_tree().process_frame
