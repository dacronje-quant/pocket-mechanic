// A painted room folded onto real walls and a real bench, as if thrown there by a
// projector standing where the camera rests. So light and shadow fall on the painting.
shader_type spatial;
render_mode specular_disabled, ambient_light_disabled;

uniform sampler2D paint : source_color, filter_linear_mipmap;
uniform vec3 middle = vec3(0.0);
uniform float dist = 16.8;
uniform vec2 size = vec2(16.0, 9.0);
uniform float ambient = 0.56;
uniform vec3 tint : source_color = vec3(1.0);
uniform float mirror = 1.0;
uniform float soft = 3.3;       // how blurred: scenery must never compete with the puzzle
uniform float quiet = 0.52;     // how far it steps back: darker and greyer
uniform float dim = 0.0;       // 1: a room nobody has mended yet

varying vec3 wp;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 p = wp - middle;
	vec2 s = p.xy * dist / (dist - p.z);
	vec2 uv = vec2(0.5 + mirror * s.x / size.x, 0.5 - s.y / size.y);
	vec2 px = exp2(soft) / vec2(textureSize(paint, 0));
	vec3 c = vec3(0.0);
	for (int i = 0; i < 5; i++) {
		vec2 o = i == 0 ? vec2(0.0) : vec2(cos(float(i) * 1.5708 + 0.785), sin(float(i) * 1.5708 + 0.785)) * 0.75;
		c += textureLod(paint, uv + o * px, soft).rgb;
	}
	c *= tint / 5.0;
	c = mix(c, vec3(dot(c, vec3(0.3, 0.55, 0.15))) * vec3(1.02, 0.98, 0.95), quiet * 0.6) * (1.0 - quiet);
	float grey = dot(c, vec3(0.3, 0.55, 0.15));
	c = mix(c, vec3(0.30, 0.34, 0.46) * grey, dim * 0.8);
	ALBEDO = c;
	ROUGHNESS = 1.0;
	EMISSION = c * ambient * (1.0 - 0.45 * dim);
}

void light() {
	DIFFUSE_LIGHT += LIGHT_COLOR * ATTENUATION * max(dot(NORMAL, LIGHT), 0.0) * 0.19;
}
