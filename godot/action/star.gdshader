// The flash where a blow lands: a star with a bright middle that always faces the camera.
shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled, depth_draw_never, depth_test_disabled, cull_disabled, blend_add;
uniform vec3 tint : source_color = vec3(1.0, 0.95, 0.8);
uniform float fade = 1.0;
uniform float turn = 0.0;
void vertex() {
	float size = length(MODEL_MATRIX[0].xyz);
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * size, INV_VIEW_MATRIX[1] * size, INV_VIEW_MATRIX[2] * size, MODEL_MATRIX[3]);
}
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float a = atan(p.y, p.x) + turn;
	float ray = pow(abs(cos(a * 2.0)), 14.0) + 0.55 * pow(abs(cos(a * 3.0 + 1.3)), 22.0);
	float core = smoothstep(0.34, 0.0, r);
	float rays = ray * smoothstep(1.0, 0.1, r);
	float v = clamp(core + rays, 0.0, 1.0) * fade;
	ALBEDO = mix(tint, vec3(1.0), core * 0.8);
	ALPHA = v;
}
