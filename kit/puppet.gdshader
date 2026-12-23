shader_type spatial;
render_mode unshaded, cull_disabled, depth_prepass_alpha, shadows_disabled;
// A painting that is alive: the chest breathes, the body sways like something standing on its
// feet, and the head leans and nods by itself. Feet never slide.

uniform sampler2D pic : source_color, filter_linear_mipmap;
uniform float high = 6.0;
uniform float neck = 0.74;      // where the head begins, as a part of the height
uniform float breath = 0.0;
uniform float sway = 0.0;       // sideways at the very top, as a part of the height
uniform float head = 0.0;       // the head leans, in radians
uniform float nod = 0.0;        // the head sinks, as a part of the height
uniform float lit = 1.0;

void vertex() {
	float y = VERTEX.y / high;
	float x = VERTEX.x / high;
	float chest = exp(-pow((y - 0.55) / 0.16, 2.0));
	x *= 1.0 + breath * chest;
	y += breath * 0.35 * smoothstep(0.35, 0.8, y);
	x += sway * y * y;
	float h = smoothstep(neck - 0.1, neck + 0.06, y);
	vec2 d = vec2(x - sway * neck * neck, y - neck);
	float a = head * h;
	d = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * d;
	x = d.x + sway * neck * neck;
	y = d.y + neck - nod * h;
	VERTEX.xy = vec2(x, y) * high;
}

void fragment() {
	vec4 c = texture(pic, UV);
	ALBEDO = c.rgb * lit;
	ALPHA = c.a;
}
