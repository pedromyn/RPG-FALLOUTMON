// Clear glass with an inked edge and one hard window-shaped highlight.
shader_type spatial;
render_mode unshaded, cull_back, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec4 tint : source_color = vec4(0.75, 0.95, 1.0, 0.16);
uniform float shine = 1.0;
uniform vec4 ink : source_color = vec4(0.16, 0.16, 0.28, 1.0);
void fragment() {
	float f = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	vec3 r = normalize(NORMAL);
	float glint = step(0.35, r.y) * step(r.y, 0.80) * step(-0.62, r.x) * step(r.x, -0.30) + 0.6 * step(0.0, r.y) * step(r.y, 0.24) * step(-0.62, r.x) * step(r.x, -0.44);
	float edge = smoothstep(0.80, 0.86, f);
	vec3 c = mix(tint.rgb, vec3(1.0), glint * shine);
	float a = mix(tint.a, 0.88, glint * shine) + 0.35 * smoothstep(0.45, 0.8, f);
	ALBEDO = mix(c, ink.rgb, edge);
	ALPHA = mix(min(a, 1.0), 0.92, edge);
}
