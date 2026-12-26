class_name Btn
extends Control
## A big round button with one sign on it. It keeps to its corner of the screen.

signal pressed
var icon := "play"
var big := 104.0
var corner := Vector2.ZERO        # 0..1 of the screen
var off := Vector2.ZERO           # from there, in pixels
var pulse := false
var held := false
var shown := true
var badge := ""                   # a small sign on its shoulder
var dots := Vector2i.ZERO         # so many done of so many: a row of dots along its edge
var dots_at := PI                 # on which side: PI is the left, -PI / 2 the top
var _s := 0.0
var _t := randf() * 5.0
static var _tex: Dictionary[String, Texture2D] = {}


static func art(n: String) -> Texture2D:
	if not _tex.has(n): _tex[n] = load("res://art/ui/%s.svg" % n)
	return _tex[n]


func _init(sign_: String, where: Vector2, from: Vector2, width := 104.0) -> void:
	icon = sign_
	corner = where
	off = from
	big = width
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func place() -> Vector2:
	var v := get_viewport_rect().size
	return v * corner + off + _clear_of_notch(v)


## Out from under cameras and round corners of the glass: [left, top, right, bottom] in pixels.
func _clear_of_notch(v: Vector2) -> Vector2:
	if not OS.has_feature("mobile"): return Vector2.ZERO
	var w := Vector2(DisplayServer.window_get_size())
	var s := Rect2(DisplayServer.get_display_safe_area())
	if w.x <= 0.0 or s.size.x <= 0.0: return Vector2.ZERO
	var k := v / w
	var by := Vector2.ZERO
	if corner.x == 0.0: by.x = s.position.x * k.x
	elif corner.x == 1.0: by.x = -maxf(0.0, w.x - s.end.x) * k.x
	if corner.y == 0.0: by.y = s.position.y * k.y
	elif corner.y == 1.0: by.y = -maxf(0.0, w.y - s.end.y) * k.y
	return by


func hit(p: Vector2) -> bool:
	return shown and _s > 0.5 and p.distance_to(place()) < maxf(big * 0.56, 44.0)


func _process(dt: float) -> void:
	_t += dt
	_s = move_toward(_s, 1.0 if shown else 0.0, dt * 5.0)
	visible = _s > 0.0
	queue_redraw()


func _draw() -> void:
	var u := _s * (1.0 + 0.35 * sin(_s * PI))
	if pulse and shown: u *= 1.0 + 0.07 * sin(_t * 5.0)
	if held: u *= 0.9
	var w := big * u
	var p := place()
	if pulse and shown:
		var k := fmod(_t * 0.8, 1.0)
		draw_arc(p, w * (0.5 + 0.28 * k), 0, TAU, 48, Color(1, 0.95, 0.7, 0.8 * (1.0 - k)), 7.0, true)
	draw_texture_rect(art(icon), Rect2(p - Vector2(w, w) * 0.5, Vector2(w, w)), false)
	for i in dots.y:
		var a := dots_at + (i - (dots.y - 1) * 0.5) * 0.44 * (-1.0 if dots_at > PI * 0.5 else 1.0)
		var q := p + Vector2.from_angle(a) * (w * 0.5 + 9.0 * u)
		draw_circle(q, 10.0 * u, Color("#2b1a12"), true, -1.0, true)
		draw_circle(q, 6.5 * u, Color("#ffcf4a") if i < dots.x else Color("#8b8590"), true, -1.0, true)
	if badge != "":
		var b := w * 0.46
		draw_texture_rect(art(badge), Rect2(p + Vector2(w * 0.2, -w * 0.58), Vector2(b, b)), false)
