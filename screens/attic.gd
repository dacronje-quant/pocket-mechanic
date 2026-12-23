extends Stage
## Under the roof: every lost thing that Kip has found, each with somebody's memory.
## What is still missing is a dark shape; a touch shows which machine it is hiding in.

const THINGS := ["recipe", "photo", "ticket", "medal", "spoon", "plans", "rocket", "screwdriver",
	"apron-button", "ribbon", "tooth", "postcard", "hatpin", "pocketwatch", "flower", "locket"]
const WHO := ["albert", "rosa", "theo", "marigold", "pepperwhistle", "pockets", "juniper", "nana",
	"albert", "rosa", "ada", "marigold", "pepperwhistle", "pockets", "juniper", "nana"]
const AT := Vector3(-5.2, 0, 0)     # where they come to remember

var kip: Kip
var tess: Kip
var mag: Puppet
var guest: Puppet
var machine: MeshInstance3D
var _n: Array[MeshInstance3D] = []
var _home: Array[Vector3] = []
var _on := -1
var _go: Btn
var _t := 0.0


func begin() -> void:
	RoomSet.lights(self)
	add_child(Kit.once("attic", _build, false))
	var dark := StandardMaterial3D.new()
	dark.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dark.albedo_color = Color("#80606c")
	for i in 16:
		var n := Treasure.make(THINGS[i])
		var at := Vector3(-1.75 + (i % 8) * 1.17, 1.62 if i < 8 else -0.32, -1.9)
		n.position = at
		n.scale = Vector3.ONE * 0.86
		if not THINGS[i] in Save.me.treasures: n.material_override = dark
		add_child(n)
		_n.append(n)
		_home.append(at)
	kip = Wear.kip()
	kip.scale = Vector3.ONE * 0.9
	kip.position = Vector3(0.9, Place.LEDGE, 1.2)
	kip.face = 0.3
	add_child(kip)
	tess = Wear.tess()
	tess.scale = Vector3.ONE * 0.9
	tess.position = Vector3(2.1, Place.LEDGE, 1.2)
	add_child(tess)
	mag = Puppet.new("magnus", 2.5)
	mag.position = Vector3(6.2, Place.LEDGE, 0.6)
	add_child(mag)
	button("back", Vector2(0, 0), Vector2(66, 66), back, 88.0)
	_go = button("play", Vector2(0.5, 1), Vector2(-416, -80), func() -> void: Game.it.go("house:r%d" % (_on % 8 + 1)), 116.0)
	_go.pulse = true
	_go.shown = false
	Snd.music("attic")
	Save.mark("attic")
	await wait(0.8)
	if leaving: return
	kip.cheer()
	tess.do("wave")
	if Save.me.treasures.size() == 16:
		Bits.throw(self, Vector3(1, 3, 0.5), "stars", 24, 3.0)
		Snd.play("sparkle")


func _build(k: Kit) -> void:
	# boards going up to the ridge, two rafters, a round window with the moon
	for i in 17:
		k.mat(RoomSet.shade("#6b4a52", [0.0, 0.05, -0.05][i % 3])).box(Vector3(-12.8 + i * 1.6, 1.0, -3.3), Vector3(1.56, 11.6, 0.2), 0.02)
	k.mat(RoomSet.shade("#3e2830", 0.0))
	for s: float in [-1.0, 1.0]:
		k.prism([Vector2(s * 14.0, -0.6), Vector2(s * 14.0, 7.0), Vector2(0, 9.6), Vector2(0, 5.4)] if s > 0 else [Vector2(0, 5.4), Vector2(0, 9.6), Vector2(-14.0, 7.0), Vector2(-14.0, -0.6)], -2.6, -2.2, 0.05)
	k.mat("flat:#25306a").put(Vector3(-5.2, 2.0, -3.15)).disc(1.55, 0, 0.02, 0.0, 40)
	k.mat("flat:#f8e9b4").put(Vector3(-4.8, 2.35, -3.1)).disc(0.55, 0, 0.02, 0.0, 30)
	k.mat("flat:#fff6d8")
	for q: Vector2 in [Vector2(-6.1, 2.6), Vector2(-5.9, 1.3), Vector2(-5.2, 3.1), Vector2(-4.4, 1.2)]: k.put(Vector3(q.x, q.y, -3.1)).disc(0.05, 0, 0.02, 0.0, 8)
	k.put(Vector3.ZERO)
	k.mat(RoomSet.shade("#b98a4a", 0.0)).torus(Vector3(-5.2, 2.0, -3.0), 1.6, 0.14)
	k.box(Vector3(-5.2, 2.0, -3.0), Vector3(0.1, 3.1, 0.1), 0.0)
	k.box(Vector3(-5.2, 2.0, -3.0), Vector3(3.1, 0.1, 0.1), 0.0)
	# two shelves, calm and dark behind so that the little things stand out
	k.mat(RoomSet.shade("#4a3038", 0.0)).box(Vector3(2.35, 0.95, -2.95), Vector3(9.7, 4.4, 0.1), 0.0)
	k.mat(RoomSet.shade("#8a5a38", 0.0))
	for y: float in [3.15, 0.85, -1.1]: k.box(Vector3(2.35, y, -2.3), Vector3(9.9, 0.18, 1.3), 0.03)
	for x: float in [-2.6, 7.3]: k.box(Vector3(x, 1.0, -2.3), Vector3(0.18, 4.5, 1.3), 0.03)
	# the floor they stand on
	k.mat(RoomSet.shade("#7a5238", 0.0)).box(Vector3(0, Place.LEDGE - 0.2, 0.2), Vector3(30, 0.4, 6.0), 0.05)
	k.mat(RoomSet.shade("#54362a", 0.0)).box(Vector3(0, Place.LEDGE - 2.6, 3.0), Vector3(30, 4.4, 0.3), 0.0)
	k.mat(RoomSet.shade("#54362a", -0.2))
	for i in 9: k.box(Vector3(-12 + i * 3.0, Place.LEDGE - 2.4, 3.2), Vector3(0.06, 4.0, 0.05), 0.0)


func back() -> void: Game.it.go("shop")


func down(_f: Puzzle.Finger, p: Vector2) -> void:
	for i in 16:
		var at := _n[i].position if i == _on else _home[i]
		if p.distance_to(cam.unproject_position(at)) < (90.0 if i == _on else 46.0):
			_look(i)
			return
	for k: Kip in [kip, tess]:
		if p.distance_to(cam.unproject_position(k.position + Vector3(0, 1.1, 0))) < 80.0:
			k.cheer()
			Snd.play("robot_" + ("classic" if k == kip else "musicbox"))
			return
	if p.distance_to(cam.unproject_position(mag.position + Vector3(0, 1.2, 0))) < 90.0:
		mag.jump()
		Snd.say("bench.magnus.%d" % randi_range(2, 3))


func _look(i: int) -> void:
	Snd.hush()
	for n: Node3D in [guest, machine]:
		if n: n.queue_free()
	guest = null
	machine = null
	_on = i
	var have: bool = THINGS[i] in Save.me.treasures
	_go.shown = not have
	if have:
		guest = Puppet.new(WHO[i])
		guest.position = Vector3(AT.x, Place.FEET, -0.9)
		add_child(guest)
		guest.jump()
		Snd.play("sparkle", 1.1, 0.8)
		Snd.say("treasure." + THINGS[i])
		Bits.throw(self, Vector3(AT.x + 1.6, 0.2, 0.8), "hearts", 6, 0.6)
		kip.watch(guest.mouth())
	else:
		machine = Puppet.picture("res://art/things/%s.webp" % Rooms.ALL[i % 8].what, 3.4)
		machine.position = Vector3(AT.x, Place.LEDGE, 0.2)
		add_child(machine)
		Snd.play("pop")
		kip.do("think")


func _process(dt: float) -> void:
	super(dt)
	_t += dt
	mag.talking = Snd.speaking != "" and Lines.who(Snd.speaking) == "magnus"
	if guest: guest.talking = Snd.speaking != "" and Snd.speaking.begins_with("treasure.")
	if machine: machine.scale = Vector3.ONE * (1.0 + 0.02 * sin(_t * 4.0))
	for i in 16:
		var to := _home[i]
		var big := 0.86
		if i == _on and guest:
			to = Vector3(-3.0, 1.5, 1.4)
			big = 1.5
		elif i == _on: big = 1.05
		_n[i].position = _n[i].position.lerp(to, 1.0 - exp(-dt * 8.0))
		_n[i].scale = _n[i].scale.lerp(Vector3.ONE * big, 1.0 - exp(-dt * 8.0))
		_n[i].rotation.y = sin(_t * 1.1 + i) * (0.45 if i == _on else 0.12)
