extends Stage
## The Tick and Tinker: the way to everything. On the counter stands what is broken now; on the
## shelf stands what has been mended; the mirror is for dressing up.

const ORDER := ["r1", "r2", "r3", "r4", "r5", "r6", "r7", "r8"]
var place: Place
var nana: Puppet
var kip: Kip
var tess: Kip
var cat: Puppet
var mouse: Puppet
var mag: Puppet
var job := ""                 # the repair on the counter
var thing: MeshInstance3D
var _shelf: Array = []        # [repair, picture]
var _marks: Tally
var _t := 0.0
var _next := ""


func begin() -> void:
	var feast := Save.did("ep")
	place = Place.new("shop", "room")
	add_child(place)
	add_child(Kit.once("shelf", func(k: Kit) -> void:
		k.mat(RoomSet.shade("#6b4229", 0.0)).box(Vector3(1.0, 2.55, -2.95), Vector3(7.5, 4.0, 0.1), 0.0)
		k.mat(RoomSet.shade("#8a5a38", 0.0))
		for y: float in [0.6, 2.55, 4.5]: k.box(Vector3(1.0, y, -2.5), Vector3(7.9, 0.16, 1.0), 0.03)
		for i in 5: k.box(Vector3(1.0 + (i - 2) * 1.9, 2.55, -2.5), Vector3(0.14, 4.0, 1.0), 0.03), false))
	for i in 8:
		var id: String = ORDER[i]
		if not Save.did("@" + id): continue
		var n := Puppet.picture("res://art/things/%s.webp" % Rooms.ALL[i].what, 1.6)
		n.position = Vector3(1.0 + (i % 4 - 1.5) * 1.9, 2.66 if i < 4 else 0.7, -2.2)
		if (n.mesh as QuadMesh).size.x > 1.65: n.scale = Vector3.ONE * 1.65 / (n.mesh as QuadMesh).size.x
		add_child(n)
		_shelf.append([id, n])
	nana = Puppet.new("nana")
	nana.position = Vector3(-4.7, Place.FEET, -1.35)
	add_child(nana)
	_next = Tale.next()
	if _next != "":
		var at := Tale.STEPS.find(_next)
		for i in range(at, Tale.STEPS.size()):
			if (Tale.STEPS[i] as String).begins_with("@"):
				job = (Tale.STEPS[i] as String).substr(1)
				break
	kip = Wear.kip()
	kip.scale = Vector3.ONE * 1.3
	kip.position = Vector3(-1.9, Place.LEDGE, 1.2)
	add_child(kip)
	if Save.did("tb"):
		tess = Wear.tess()
		tess.scale = Vector3.ONE * 1.3
		tess.position = Vector3(-3.4, Place.LEDGE, 1.25)
		add_child(tess)
	cat = Puppet.new("pudding")
	cat.position = Vector3(6.3, Place.LEDGE, 0.5)
	add_child(cat)
	if Save.did("@r2"):
		mouse = Puppet.new("whisker")
		mouse.position = Vector3(4.7, Place.LEDGE, 1.2)
		add_child(mouse)
	if feast:
		mag = Puppet.new("magnus", 1.9)
		mag.position = Vector3(-8.0, 0.4, -2.85)
		add_child(mag)
	# what is on the counter: only once somebody has brought it
	if job != "" and Save.did(job + "d") and _next == "@" + job:
		var what: String = Rooms.ALL[ORDER.find(job)].what
		thing = Puppet.picture("res://art/things/%s.webp" % what, 3.0)
		thing.position = Vector3(1.6, Place.LEDGE, 0.6)
		add_child(thing)
	_marks = Tally.new()
	_marks.shop = self
	ui.add_child(_marks)
	ui.move_child(_marks, 0)
	button("back", Vector2(0, 0), Vector2(66, 66), back, 88.0)
	button("cog", Vector2(1, 0), Vector2(-66, 66), func() -> void: Game.it.go("settings"), 88.0)
	button("hat", Vector2(0, 1), Vector2(80, -80), func() -> void: Game.it.go("wardrobe"), 116.0)
	if _next != "":
		var b := button("play", Vector2(0.5, 1), Vector2(0, -78), _go, 140.0)
		b.pulse = true
	if Save.did("ep"):
		var a := button("attic", Vector2(0, 1), Vector2(216, -80), func() -> void: Game.it.go("attic"), 116.0)
		if _next == "" and not Save.did("attic"):      # the new key: go and look
			a.corner = Vector2(0.5, 1)
			a.off = Vector2(0, -78)
			a.big = 140.0
			a.pulse = true
	Snd.music("shop")
	Snd.say("shop.hello" if _next != "" and thing == null else "shop.done" if Lines.has("shop.done") and _next == "" else "shop.hello")
	if _next != "" and thing == null and _next.ends_with("d"):
		place.ring_bell()
		Snd.play("dingDong")


func _go() -> void:
	if _next.begins_with("@") and thing:
		kip.hop_to(thing.position + Vector3(0, 1.2, 0.3), 1.8, 0.5)
		create_tween().tween_property(kip, "scale", Vector3.ONE * 0.15, 0.48)
		Snd.play("sproing")
		await wait(0.42)
	Game.it.go(Tale.screen_of(_next))


func _see(n: Node3D, up_: float, r: float, p: Vector2) -> bool:
	var q := cam.unproject_position(n.global_position + Vector3(0, up_, 0))
	var k := cam.unproject_position(n.global_position + Vector3(r, up_, 0)).x - q.x
	return p.distance_to(q) < maxf(k, 46.0)


func down(_f: Puzzle.Finger, p: Vector2) -> void:
	for s in _shelf:
		if _see(s[1], 0.8, 0.95, p):
			Snd.play("obj_" + str(Rooms.ALL[ORDER.find(s[0])].what), 1.0, 0.7)
			Game.it.go("house:" + str(s[0]))
			return
	if thing and _see(thing, 1.5, 1.7, p): _go()
	elif _see(kip, 1.1, 1.0, p):
		kip.cheer()
		Snd.play("robot_classic")
	elif tess and _see(tess, 1.1, 0.8, p):
		tess.cheer()
		Snd.play("robot_musicbox")
	elif _see(cat, 0.8, 1.3, p):
		cat.jump()
		Snd.play("purr")
		Bits.throw(self, cat.position + Vector3(0, 1.4, 0.6), "hearts", 5, 0.6)
	elif mouse and _see(mouse, 0.6, 0.7, p):
		mouse.jump()
		Snd.play("squeak")
		Snd.say("shop.whisker")
	elif mag and _see(mag, 1.0, 1.1, p):
		mag.jump()
		Snd.say("bench.magnus.2")
	elif _see(nana, 4.4, 2.0, p):
		nana.jump()
		Snd.say("shop.job" if _next != "" else "shop.shelf")


func _process(dt: float) -> void:
	super(dt)
	_t += dt
	nana.talking = Snd.speaking != "" and Lines.who(Snd.speaking) == "nana"
	if thing: thing.scale = Vector3.ONE * (1.0 + 0.025 * sin(_t * 4.0))


## How many golden gears each mended thing has, under it on the shelf.
class Tally:
	extends Control
	var shop: Node

	func _init() -> void:
		set_anchors_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _process(_dt: float) -> void: queue_redraw()

	func _draw() -> void:
		var f := Stage.lettering(650)
		for s: Array in shop._shelf:
			var got := 0
			var all := 0
			for q: Dictionary in Rooms.ALL[int(str(s[0]).substr(1)) - 1].rooms:
				var g := Save.gears(q.id)
				got += (g & 1) + (g >> 1 & 1) + (g >> 2 & 1)
				all += 3
			var p: Vector2 = shop.cam.unproject_position((s[1] as Node3D).global_position + Vector3(0, -0.02, 0.2))
			var r := Rect2(p + Vector2(-40, -13), Vector2(80, 27))
			var sb := StyleBoxFlat.new()
			sb.bg_color = Color(0.17, 0.1, 0.07, 0.95)
			sb.set_corner_radius_all(13)
			draw_style_box(sb, r)
			draw_texture_rect(Btn.art("gold" if got == all else "gold_off") if got == all else Btn.art("gold"), Rect2(r.position + Vector2(3, 2), Vector2(23, 23)), false)
			draw_string(f, r.position + Vector2(29, 20), "%d/%d" % [got, all], HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(1, 0.93, 0.78))
