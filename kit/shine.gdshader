// Laid over a thing: `lift` when a finger is on it, `power` when golden power runs through it.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled;

uniform vec3 colour : source_color = vec3(1.0, 0.75, 0.35);
uniform float flat_part = 0.12;
uniform float amount = 1.0;

void fragment() {
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.0);
	ALBEDO = colour * amount * (flat_part + rim * 0.75);
}
