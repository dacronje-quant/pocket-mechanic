class_name Mats
extends RefCounted
## The paint box. `Mats.of("brass")`, or `Mats.of("#c84b3a")` for enamel of any colour,
## `Mats.of("glow:#ffcc66")` for something that shines, "glass:#aaddff" for glass.

## base, worn, metal, rough, wear, grime
const METALS := {
	"brass": ["#e3ac4c", "#7c5424", 0.86, 0.30, 0.16, 0.42],
	"gold": ["#ffcf5e", "#c98a2c", 0.9, 0.2, 0.03, 0.22],
	"copper": ["#dd8450", "#4f8f82", 0.7, 0.34, 0.24, 0.4],
	"face": ["#ffcb6e", "#d2964a", 0.4, 0.34, 0.05, 0.2],
	"steel": ["#b9c0c4", "#6e6a66", 0.85, 0.32, 0.14, 0.4],
	"iron": ["#6b6560", "#8a5736", 0.7, 0.5, 0.26, 0.45],
	"teal": ["#4f8f86", "#a8673c", 0.25, 0.42, 0.24, 0.36],
	"wood": ["#a56c3f", "#5c351d", 0.0, 0.68, 0.14, 0.5],
	"darkwood": ["#6e4327", "#3a2115", 0.0, 0.7, 0.16, 0.5],
	"cream": ["#f3e6c8", "#b08a5c", 0.0, 0.5, 0.1, 0.25],
	"paper": ["#f0dfb8", "#c7a873", 0.0, 0.95, 0.06, 0.22],
	"rubber": ["#3a332f", "#5a4c42", 0.0, 0.85, 0.1, 0.4],
	"rust": ["#a5552c", "#5f3018", 0.2, 0.9, 0.4, 0.5],
	"velvet": ["#9a3348", "#6d1f33", 0.0, 0.95, 0.12, 0.45],
}

static var _made: Dictionary[String, Material] = {}
static var _noise: Texture2D
static var _ink: ShaderMaterial
static var _bold: ShaderMaterial


## `bold` things (characters) wear a thicker line, so they stand clear of everything.
static func of(name: String, with_ink := true, bold := false) -> Material:
	var key := name + ("" if with_ink else "~") + ("+" if bold else "")
	if _made.has(key):
		return _made[key]
	var m := _make(name)
	if with_ink and m is ShaderMaterial:
		if _ink == null:
			_ink = ShaderMaterial.new()
			_ink.shader = preload("res://kit/ink.gdshader")
			_bold = _ink.duplicate()
			_bold.set_shader_parameter("width", 0.03)
		m.next_pass = _bold if bold else _ink
	_made[key] = m
	return m


static func _make(name: String) -> Material:
	if _noise == null:
		_noise = load("res://art/noise.png")
	var glow := name.begins_with("glow:")
	if name.begins_with("glass:"):
		var g := StandardMaterial3D.new()
		g.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		g.albedo_color = Color(name.substr(6))
		g.roughness = 0.06
		g.metallic_specular = 0.9
		g.rim_enabled = true
		g.rim = 0.6
		return g
	if name.begins_with("plain:"):
		var f := StandardMaterial3D.new()
		f.albedo_color = Color(name.substr(6)).darkened(0.17)
		f.roughness = 0.9
		f.metallic_specular = 0.2
		return f
	if name.begins_with("flat:"):
		# exactly this colour, whatever the light; with an alpha it is mist
		var u := StandardMaterial3D.new()
		u.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		u.albedo_color = Color(name.substr(5))
		if u.albedo_color.a < 1.0: u.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		return u
	if name.begins_with("light:"):
		# Pure light, added to whatever is behind.
		var l := StandardMaterial3D.new()
		l.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		l.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		l.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		l.albedo_color = Color(name.substr(6))
		return l
	# "clean:gold": the same without scratches and dirt, for things seen from far away
	var clean := name.begins_with("clean:")
	if clean: name = name.substr(6)
	var s := ShaderMaterial.new()
	s.shader = preload("res://kit/toy.gdshader")
	s.set_shader_parameter("noise", _noise)
	var d: Array = METALS.get(name, [])
	if d.is_empty():
		var c := Color(name.substr(5) if glow else name)
		d = [c.to_html(false), c.darkened(0.45).to_html(false), 0.12, 0.38, 0.0 if glow else 0.1, 0.12 if glow else 0.28]
		if glow:
			s.set_shader_parameter("glow", c)
	s.set_shader_parameter("base", Color(d[0] as String))
	s.set_shader_parameter("worn", Color(d[1] as String))
	for k: Array in [["metal", 2], ["rough", 3], ["wear", 4], ["grime", 5]]:
		s.set_shader_parameter(k[0], d[k[1]])
	if clean:
		s.set_shader_parameter("wear", 0.0)
		s.set_shader_parameter("grime", 0.06)
	if name.contains("wood"):
		s.set_shader_parameter("stretch", 7.0)
		s.set_shader_parameter("scale", 0.9)
	return s
