// The board that a machine is built on: soft light in the middle, the shadow of its brass frame at the edge.
shader_type spatial;
render_mode unshaded, shadows_disabled;

uniform vec3 colour : source_color = vec3(0.1);
uniform vec2 size = vec2(11.9, 5.7);

void fragment() {
	vec2 p = (UV - 0.5) * size;
	vec2 q = abs(p) - size * 0.5 + 0.45;
	float edge = -(length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0) - 0.45);   // how far from the frame
	if (edge < 0.0) discard;
	float mid = 1.0 - smoothstep(0.0, 1.0, length(p / size * vec2(1.7, 1.9) - vec2(0.0, -0.18)));
	vec3 c = colour * (0.92 + 0.62 * mid);
	c += vec3(0.012, 0.010, 0.008) * mid;
	c *= 0.45 + 0.55 * smoothstep(0.0, 0.55, edge);
	c *= 0.7 + 0.3 * smoothstep(0.0, 1.1, size.y * 0.5 + p.y);
	ALBEDO = c + (fract(sin(dot(FRAGCOORD.xy, vec2(12.9, 78.2))) * 43758.5) - 0.5) * 0.004;   // no bands
}
