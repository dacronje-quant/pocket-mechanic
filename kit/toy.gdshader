// Everything solid in the game: hand-painted metal, wood and enamel.
// The noises are read in the thing's own space, so the paint turns with a gear.
shader_type spatial;
render_mode diffuse_lambert_wrap, specular_schlick_ggx;

uniform vec3 base : source_color = vec3(0.8, 0.6, 0.3);
uniform vec3 worn : source_color = vec3(0.4, 0.25, 0.12);
uniform float metal = 1.0;
uniform float rough = 0.35;
uniform float wear = 0.3;      // how much of the worn colour shows
uniform float grime = 0.45;    // how dark the blotches are
uniform float stretch = 1.0;   // more than 1: grain runs along x, as in wood
uniform float scale = 0.35;
uniform vec3 glow : source_color = vec3(0.0);
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;

varying vec3 op;
varying vec3 on;

void vertex() {
	op = VERTEX;
	on = NORMAL;
}

void fragment() {
	vec3 w = abs(normalize(on));
	w = pow(w, vec3(4.0));
	w /= w.x + w.y + w.z;
	vec3 q = op * scale * vec3(1.0 / stretch, 1.0, 1.0);
	vec4 n = texture(noise, q.xy) * w.z + texture(noise, q.zy + 0.37) * w.x + texture(noise, q.xz + 0.71) * w.y;
	vec4 fine = texture(noise, q.xy * 3.1 + 0.2) * w.z + texture(noise, q.zy * 3.1) * w.x + texture(noise, q.xz * 3.1) * w.y;
	vec3 c = base * mix(1.0 - grime, 1.16, smoothstep(0.1, 0.85, n.r * 0.65 + fine.r * 0.35));
	c *= 0.93 + 0.14 * fine.g;
	c *= 1.0 - 0.22 * smoothstep(0.62, 0.95, n.a) * grime;
	float m = smoothstep(1.0 - wear - 0.05, 1.0 - wear + 0.05, n.b * 0.7 + fine.b * 0.3);
	c = mix(c, worn * (0.7 + 0.6 * fine.g), m);
	ALBEDO = c;
	METALLIC = metal * (1.0 - 0.6 * m);
	ROUGHNESS = clamp(rough + 0.25 * (n.g - 0.5) + 0.3 * m, 0.08, 1.0);
	SPECULAR = 0.45;
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.5);
	EMISSION = glow + c * rim * 0.12;
}
