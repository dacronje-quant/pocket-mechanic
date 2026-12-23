// A picture made with the model shop, laid over the real shapes of the scene from the point where it was taken:
// seen from there it is exact, and when the eye moves near and far slide past each other.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_always, shadows_disabled;

uniform sampler2D pic : source_color, filter_linear_mipmap, repeat_disable;
uniform vec3 eye = vec3(0.0, 0.0, 16.8);
uniform vec4 frame = vec4(0.0, 0.0, 24.0, 11.0);      // middle and size of the picture, at z = 0
uniform vec4 only = vec4(-999.0, -999.0, 999.0, 999.0);   // what lies outside this is not drawn
uniform vec4 tint : source_color = vec4(1.0);
uniform float fade = 1.0;
uniform float flip = 1.0;
uniform vec4 crop = vec4(-999.0, -999.0, 999.0, 999.0);   // the same, but for the shapes and not the picture
uniform vec2 pivot = vec2(0.0);
uniform vec2 shift = vec2(0.0);
uniform float spin = 0.0;
uniform vec2 grow = vec2(1.0);
uniform float glow = 0.0;

varying vec3 q;

void vertex() { q = VERTEX; }

void fragment() {
	vec2 p = eye.xy + (q.xy - eye.xy) * eye.z / (eye.z - q.z);
	if (q.x < crop.x || q.y < crop.y || q.x > crop.z || q.y > crop.w) discard;
	p -= pivot + shift;
	float c = cos(-spin), s = sin(-spin);
	p = vec2(c * p.x - s * p.y, s * p.x + c * p.y) / grow + pivot;
	if (p.x < only.x || p.y < only.y || p.x > only.z || p.y > only.w) discard;
	vec2 uv = vec2((p.x * flip - frame.x) / frame.z + 0.5, 0.5 - (p.y - frame.y) / frame.w);
	vec4 t = texture(pic, uv);
	if (t.a < 0.02) discard;      // so that nothing behind the empty places is hidden
	ALBEDO = t.rgb * tint.rgb * (1.0 + glow);
	ALPHA = t.a * fade * tint.a;
}
