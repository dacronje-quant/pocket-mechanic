class_name Stage
extends Node3D
## What every screen has: a camera that always shows the whole stage, buttons, fingers, and
## words along the bottom when somebody speaks.

const NEED := 15.6                 # how much of the stage, in units across, must always be seen

var arg := ""
var leaving := false
var cam: Camera3D
var ui: CanvasLayer
var btns: Array[Btn] = []
var words: Words
var eye := Vector3(0, 0, 16.8)     # where the camera wants to be
var gaze := Vector3.ZERO           # what it looks at, straight on when x and y are the same
var pace := 4.0
var view_w := NEED
var view_h := 9.0
var _touch: Dictionary[int, Btn] = {}
var fingers: Dictionary[int, Puzzle.Finger] = {}


func _init() -> void:
	cam = Camera3D.new()
	cam.fov = RoomSet.FOV
	cam.far = 160.0
	cam.near = 0.5
	add_child(cam)
	ui = CanvasLayer.new()
	ui.layer = 10
	add_child(ui)


func _ready() -> void:
	words = Words.new()
	ui.add_child(words)
	begin()
	cam.position = eye
	fit()


func begin() -> void: pass
func back() -> void: Game.it.go("title")
func down(_f: Puzzle.Finger, _p: Vector2) -> void: pass
func drag(_f: Puzzle.Finger, _p: Vector2) -> void: pass
func up(_f: Puzzle.Finger, _p: Vector2) -> void: pass


func button(icon: String, corner: Vector2, off: Vector2, act: Callable, big := 104.0) -> Btn:
	var b := Btn.new(icon, corner, off, big)
	ui.add_child(b)
	btns.append(b)
	b.pressed.connect(act)
	return b


func drop_button(b: Btn) -> void:
	btns.erase(b)
	b.queue_free()


## On a narrow screen the picture is made smaller so that nothing at the sides is lost.
func fit() -> void:
	var s := get_viewport().get_visible_rect().size
	var tall := tan(deg_to_rad(RoomSet.FOV * 0.5))
	var k := maxf(1.0, (NEED / 9.0) / (s.x / s.y))
	cam.fov = rad_to_deg(atan(tall * k)) * 2.0


func _process(dt: float) -> void:
	fit()
	cam.position = cam.position.lerp(eye, 1.0 - exp(-dt * pace))


func _input(e: InputEvent) -> void:
	if leaving: return
	if e is InputEventScreenTouch:
		if e.pressed:
			for i in range(btns.size() - 1, -1, -1):
				if btns[i].hit(e.position):
					btns[i].held = true
					_touch[e.index] = btns[i]
					Snd.play("click")
					get_viewport().set_input_as_handled()
					return
			var f := _finger(e.index, e.position)
			f.moved = 0.0
			f.start = Vector3(e.position.x, e.position.y, 0)
			fingers[e.index] = f
			down(f, e.position)
		elif _touch.has(e.index):
			var b := _touch[e.index]
			_touch.erase(e.index)
			if is_instance_valid(b):
				b.held = false
				if b.hit(e.position): b.pressed.emit()
			get_viewport().set_input_as_handled()
		elif fingers.has(e.index):
			var f := _finger(e.index, e.position)
			fingers.erase(e.index)
			up(f, e.position)
	elif e is InputEventScreenDrag and fingers.has(e.index):
		drag(_finger(e.index, e.position, e.relative), e.position)
	elif e is InputEventKey and e.pressed and e.keycode == KEY_ESCAPE:
		back()


func _finger(id: int, p: Vector2, by := Vector2.ZERO) -> Puzzle.Finger:
	var f: Puzzle.Finger = fingers.get(id)
	if f == null:
		f = Puzzle.Finger.new()
		f.id = id
	f.from = cam.project_ray_origin(p)
	f.dir = cam.project_ray_normal(p)
	f.moved += by.length() / get_viewport().get_visible_rect().size.y * 9.0
	return f


static var _type: Dictionary[int, Font] = {}
static func lettering(weight: int) -> Font:
	if not _type.has(weight):
		var v := FontVariation.new()
		v.base_font = load("res://art/fredoka.woff2")
		v.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): weight}
		_type[weight] = v
	return _type[weight]


func wait(s: float) -> void:
	if Game.it.quick: await get_tree().process_frame
	else: await get_tree().create_timer(s).timeout


## Speech along the bottom of the screen. Hearing is enough; reading is for who likes it.
class Words:
	extends Control
	var text := ""
	var who := ""
	var _a := 0.0
	var _font: Font
	var _held := ""
	const NAMES := {"nana": "Nana", "albert": "Albert", "rosa": "Rosa", "theo": "Theo", "ada": "Ada", "marigold": "Captain Marigold", "pepperwhistle": "Mrs. Pepperwhistle", "pockets": "Professor Pockets", "juniper": "Miss Juniper", "magnus": "Magnus", "bertie": "Bertie", "fisher": "Fisher", "pudding": "Pudding", "whisker": "Whisker"}

	func _init() -> void:
		set_anchors_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		_font = Stage.lettering(560)

	func hold(id: String) -> void: _held = id

	func _process(dt: float) -> void:
		var id := Snd.speaking if _held == "" else _held
		if id != "":
			text = Lines.words(id)
			who = Lines.who(id)
		_a = move_toward(_a, 1.0 if id != "" and Save.settings.words else 0.0, dt * 6.0)
		queue_redraw()

	func _draw() -> void:
		if _a <= 0.0: return
		var s := get_viewport_rect().size
		var w := minf(s.x - 260.0, 900.0)
		var size_ := 29
		var box := _font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, w, size_)
		var h := box.y + 30.0
		var r := Rect2((s.x - minf(box.x, w)) * 0.5 - 30, s.y - h - 14, minf(box.x, w) + 60, h)
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.13, 0.08, 0.09, 0.93 * _a)
		sb.border_color = Color(1.0, 0.87, 0.6, _a)
		sb.set_border_width_all(3)
		sb.set_corner_radius_all(24)
		draw_style_box(sb, r)
		draw_multiline_string(_font, Vector2((s.x - w) * 0.5, r.position.y + 15 + _font.get_ascent(size_)), text, HORIZONTAL_ALIGNMENT_CENTER, w, size_, -1, Color(1, 0.96, 0.88, _a))
		var name_: String = NAMES.get(who, "")
		if name_ != "":
			var nw := _font.get_string_size(name_, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x + 34
			var nr := Rect2(r.position.x + 22, r.position.y - 22, nw, 34)
			sb.bg_color = Color(1.0, 0.85, 0.5, _a)
			sb.set_corner_radius_all(17)
			sb.set_border_width_all(0)
			draw_style_box(sb, nr)
			draw_string(_font, nr.position + Vector2(17, 25), name_, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(0.2, 0.11, 0.07, _a))
