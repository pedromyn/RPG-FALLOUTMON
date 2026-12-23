// A low wall of light and dust that runs over the ground.
shader_type spatial;
render_mode unshaded, shadows_disabled, depth_draw_never, cull_disabled;
uniform vec3 tint : source_color = vec3(1.0, 0.85, 0.6);
void fragment() {
	float teeth = 0.72 + 0.28 * sin(UV.x * 380.0 + TIME * 9.0) * sin(UV.x * 151.0 - TIME * 5.0);
	ALBEDO = mix(vec3(1.0, 0.97, 0.88), tint, smoothstep(0.0, 0.5, UV.y));
	ALPHA = 0.9 * smoothstep(teeth, teeth * 0.25, UV.y);
}
