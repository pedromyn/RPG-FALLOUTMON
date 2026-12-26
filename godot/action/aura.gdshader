shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Drawn flames that climb around the hero in aura mode.
uniform vec3 low : source_color = vec3(0.71, 0.42, 1.0);
uniform vec3 high : source_color = vec3(1.0, 0.83, 0.35);
void fragment() {
	float up = 1.0 - UV.y * 2.0;             // the side of a cylinder uses the upper half of the picture
	float a = UV.x * 6.28318;
	float tongue = 0.5 + 0.22 * sin(a * 5.0 + TIME * 5.0) + 0.16 * sin(a * 9.0 - TIME * 8.0) + 0.10 * sin(a * 14.0 + TIME * 13.0);
	float stripe = 0.72 + 0.28 * sin(a * 11.0 + sin(up * 7.0 - TIME * 9.0) * 1.2);
	float body = 1.0 - smoothstep(tongue - 0.05, tongue + 0.05, up);
	float rim = smoothstep(tongue - 0.20, tongue - 0.10, up);      // a hot edge, as drawn flames have
	ALBEDO = mix(mix(low, high, smoothstep(0.0, 0.55, up)), vec3(1.0, 0.96, 0.78), rim) * 1.25;
	ALPHA = body * stripe * mix(0.42, 0.85, rim) * smoothstep(0.0, 0.08, up);
}
