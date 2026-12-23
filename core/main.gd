class_name Game
extends Node
## Holds the screen that is on, and closes and opens the round curtain between two of them.

static var it: Game
var screen: Stage
var _curtain: ColorRect
var _r := 0.0
var _busy := false
var quick := false          # tests do not wait for curtains


func _ready() -> void:
	it = self
	quick = DisplayServer.get_name() == "headless"
	var l := CanvasLayer.new()
	l.layer = 50
	add_child(l)
	_curtain = ColorRect.new()
	_curtain.set_anchors_preset(Control.PRESET_FULL_RECT)
	_curtain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var s := Shader.new()
	s.code = "shader_type canvas_item; uniform float r; uniform vec2 px; void fragment(){ vec2 p=(UV-0.5)*px; float d=length(p)/length(px*0.5); COLOR=vec4(0.12,0.08,0.10, smoothstep(r-0.004,r+0.004,d)); }"
	var m := ShaderMaterial.new()
	m.shader = s
	_curtain.material = m
	l.add_child(_curtain)
	_shut(0.0)
	if get_parent() == get_tree().root: go("title")


func _shut(v: float) -> void:
	_r = v
	var m := _curtain.material as ShaderMaterial
	m.set_shader_parameter("r", v * 1.02)
	m.set_shader_parameter("px", _curtain.get_viewport_rect().size)
	_curtain.visible = v < 1.0


## Names: title, shop, story:<scene>, house:<repair>, wardrobe.
func go(where: String) -> void:
	if _busy: return
	_busy = true
	if screen:
		screen.leaving = true
		Snd.settle()
		if not quick:
			var t := create_tween()
			t.tween_method(_shut, 1.0, 0.0, 0.38).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
			await t.finished
		Snd.hush()
		Snd.quiet_loops()
		screen.queue_free()
		await get_tree().process_frame
	var part := where.split(":")
	screen = (load("res://screens/%s.gd" % part[0]) as GDScript).new()
	screen.arg = part[1] if part.size() > 1 else ""
	screen.name = "Screen"
	add_child(screen)
	_busy = false
	for i in 2: await get_tree().process_frame
	if quick: _shut(1.0)
	else:
		create_tween().tween_method(_shut, 0.0, 1.0, 0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and screen and not _busy:
		screen.back()
	elif what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		Save.write()
