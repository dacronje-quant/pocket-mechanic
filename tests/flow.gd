extends Node
## Plays the whole game as a child would, by pressing the buttons that glow and following the
## lamp in every room: from the title to the end of the story, then all the golden gears.
var g: Game
var seen: PackedStringArray = []
var bad := 0

func _ready() -> void:
	Save.frozen = true
	g = Game.new()
	add_child(g)
	g.quick = true
	await g.go("title")
	await _press("play")
	var guard := 0
	while guard < 400 and not (Save.did("ct") and _kind() == "shop"):
		guard += 1
		await _step()
	_check(Save.did("ct"), "the story was not told to its end; next is " + Tale.next())
	for s: String in Tale.STEPS: _check(Save.did(s), "step missed: " + s)
	_check(Save.did("mr") and Save.did("mn"), "Magnus was not met")
	for q: String in ["hat:party", "hat:captain", "hat:feather", "hat:top", "hat:grad", "hat:crown", "key:whisk", "key:note"]: _check(q in Save.me.gifts, "present missing: " + q)
	print("story told in %d steps, %d golden gears" % [guard, Save.gear_count()])
	# every other size of every room, then the second lost things
	for r: Dictionary in Rooms.ALL:
		await g.go("house:" + str(r.id))
		await _settle()
		for i in r.rooms.size():
			var h := g.screen as House
			h.enter(i, 1)
			await _settle()
			for size in [1, 2]:
				await _solve()
				if size == 1: await _press("gear3_now")
				await _settle()
			await _press("next")
			await _settle()
			if not g.screen is House: break
		await _until("shop" if g.screen is House == false else "House")
	_check(Save.gear_count() == 123, "golden gears: %d of 123" % Save.gear_count())
	for i in 8: _check(Save.did("g%d" % (i + 1)), "no thanks for all the gears of r%d" % (i + 1))
	_check(Save.me.treasures.size() == 16, "treasures: %d of 16" % Save.me.treasures.size())
	# the puzzles behind the golden gears: from the window, and with the button after each puzzle
	await g.go("house:r3")
	await _settle()
	(g.screen as House)._doors[0].pressed.emit()
	await _settle()
	for size in 3:
		var n: int = Rooms.levels("3-1")[size].size()
		for turn in range(1, n):
			_check(str(g.screen.play.lv.sol) == str(Rooms.level("3-1", size, turn).sol), "not a new puzzle: size %d after %d" % [size, turn])
			await _solve()
			if turn + 1 < n: await _press("another")
		await _press("next")
		_check((g.screen as House)._doors[0].shown == (size < 2), "the window's button after size %d" % size)
		if size < 2:
			(g.screen as House)._doors[0].pressed.emit()
			await _settle()
	print("seen: ", " ".join(seen))
	await g.go("attic")
	for i in 16:
		(g.screen as Node).call("_look", i)
		await _settle()
		_check(g.screen.guest != null, "nobody remembers treasure %d" % i)
	for w: String in ["wardrobe", "settings", "title", "attic", "shop"]:
		await g.go(w)
		await _settle()
		if w != "title": g.screen.back()
		await _settle()
	print("flow bad: %d" % bad)
	get_tree().quit(1 if bad else 0)

func _check(ok: bool, why: String) -> void:
	if not ok:
		bad += 1
		print("BAD ", why)

func _kind() -> String:
	if g.screen == null: return ""
	return (g.screen.get_script() as Script).resource_path.get_file().get_basename()

func _settle() -> void:
	for i in 12: await get_tree().process_frame

func _until(k: String) -> void:
	for i in 300:
		await get_tree().process_frame
		if _kind() == k: return

func _button(icon: String) -> Btn:
	for b in g.screen.btns:
		if b.icon == icon and b.shown: return b
	return null

func _press(icon: String) -> bool:
	var b := _button(icon)
	if b == null:
		_check(false, "no button %s on %s:%s" % [icon, _kind(), g.screen.arg])
		return false
	b.pressed.emit()
	await _settle()
	return true

func _solve() -> void:
	var h := g.screen as House
	for i in 300:
		if h.play == null or h.play.done: break
		(h.play.hint().run as Callable).call()
		await get_tree().process_frame
	await _settle()

func _step() -> void:
	var k := _kind()
	var name_ := k + ":" + g.screen.arg
	if seen.is_empty() or seen[-1] != name_: seen.append(name_)
	match k:
		"shop": await _press("play")
		"house":
			var h := g.screen as House
			if h.now >= 0:
				await _solve()
				await _press("next")
			elif h._b.lever.shown: await _press("lever")
			elif h._running: await get_tree().process_frame
			else: await _press("play")
		_: await _settle()
