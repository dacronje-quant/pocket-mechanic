// The dark pencil line round every solid thing: its back faces, blown up a little.
shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled;

uniform float width = 0.018;
uniform vec3 ink : source_color = vec3(0.13, 0.075, 0.045);

void vertex() {
	VERTEX += normalize(CUSTOM0.xyz) * width;
}

void fragment() {
	ALBEDO = ink;
}
