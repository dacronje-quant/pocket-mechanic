extends Node
## Pictures of screens: run.gd -- look folder "story:r1d 3.5" "house:r1 2" ... (seconds to wait)
## A third word is a list of things to have done, such as r1d,r1r
var args: PackedStringArray

func _ready() -> void:
	Save.frozen = true
	var g := Game.new()
	add_child(g)
	g.quick = false
	Snd.silent = true
	await get_tree().process_frame
	for n in range(1, args.size()):
		var a := args[n].split(" ")
		if a.size() > 2:
			Save.players[0] = null
			for w in a[2].split(","):
				if w.begins_with("+"):
					for r: Dictionary in Rooms.ALL:
						if r.id == w.substr(1, 2):
							for q: Dictionary in r.rooms.slice(0, int(w.substr(4)) if w.length() > 4 else 9): Save.me.gears[q.id] = 1
				elif w == "treasures": Save.me.treasures = ["recipe", "photo", "ticket", "medal", "spoon", "plans", "rocket", "screwdriver", "tooth", "locket"]
				elif w != "": Save.me.story.append(w)
		g._busy = false
		g.quick = true
		await g.go(a[0])
		if a[0] == "attic" and a.size() > 3: g.screen._look(int(a[3]))
		elif a.size() > 3 and a[3] == "run": g.screen.run.call_deferred()
		elif a.size() > 3:      # and into a room: "room,size,moves or solved"
			var q := a[3].split(",")
			g.screen.enter(int(q[0]), int(q[1]))
			await get_tree().create_timer(1.8).timeout
			var m := 300 if q[2] == "solved" else int(q[2])
			while m > 0 and not g.screen.play.done:
				(g.screen.play.hint().run as Callable).call()
				m -= 1
				await get_tree().process_frame
		g.quick = false
		var k := 0
		await get_tree().process_frame
		print("%s: %d draw calls, %d k triangles" % [args[n], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000])
		for s in a[1].split(","):
			await get_tree().create_timer(float(s)).timeout
			get_viewport().get_texture().get_image().save_png("%s/pm_shot_%02d%s.png" % [args[0], n, char(97 + k)])
			k += 1
	get_tree().quit()
