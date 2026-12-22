shader_type spatial;
// Billboarded health bar, always readable over scenery.
render_mode unshaded, depth_test_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec4 fill_color : source_color = vec4(0.42, 0.88, 0.36, 1.0);
uniform float fill : hint_range(0.0, 1.0) = 1.0;
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}
void fragment() {
	bool frame = UV.x < 0.03 || UV.x > 0.97 || UV.y < 0.2 || UV.y > 0.8;
	float along = (UV.x - 0.03) / 0.94;
	vec3 inside = along <= fill ? fill_color.rgb : vec3(0.20, 0.17, 0.15);
	ALBEDO = frame ? vec3(0.05, 0.04, 0.035) : inside;
}
