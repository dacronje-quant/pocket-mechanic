shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled;

uniform vec4 colour : source_color = vec4(1.0, 0.8, 0.4, 1.0);
uniform float ring = 0.0;   // 0: a soft ball of light, 1: a ring
uniform float amount = 1.0;

void vertex() {
	mat4 mv = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	mv[0] *= length(MODEL_MATRIX[0].xyz);
	mv[1] *= length(MODEL_MATRIX[1].xyz);
	MODELVIEW_MATRIX = mv;
}

void fragment() {
	float d = length(UV - 0.5) * 2.0;
	float soft = pow(max(1.0 - d, 0.0), 2.2);
	float hoop = smoothstep(0.22, 0.0, abs(d - 0.74));
	ALBEDO = colour.rgb;
	ALPHA = colour.a * amount * mix(soft, hoop * hoop, ring);
}
