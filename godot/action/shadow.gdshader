// A fighter as a flat figure of ink, over the paper of paper.gdshader. It is drawn after the figure's own materials, as one more pass.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_test_disabled, depth_draw_never;
uniform sampler2D tex : source_color, filter_linear_mipmap, hint_default_white;
uniform float cut = 0.0;
uniform float cloth = 0.0;
uniform vec4 tone : source_color = vec4(0.02, 0.015, 0.03, 1.0);
void vertex() {
	float d = cloth > 0.0 ? UV.y : 0.0;
	VERTEX.z += cloth * d * d * (0.5 + 0.5 * sin(TIME * 2.2 - d * 5.0 + UV.x * 9.0));
	VERTEX.x += cloth * d * d * 0.5 * sin(TIME * 1.7 - d * 4.0);
}
void fragment() {
	if (cut > 0.0 && texture(tex, UV).a < cut) { discard; }
	ALBEDO = tone.rgb;
	ALPHA = tone.a;
}
