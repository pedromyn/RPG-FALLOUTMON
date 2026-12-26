shader_type spatial;
render_mode unshaded, shadows_disabled, cull_disabled, blend_mix, depth_draw_never;
// The circle of petals on the ground: a flower of ten leaves.
uniform vec3 tint : source_color = vec3(1.0, 0.83, 0.35);
uniform float fade = 1.0;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float a = atan(p.y, p.x);
	float leaf = 0.62 + 0.34 * abs(cos(a * 5.0));
	float edge = smoothstep(0.035, 0.0, abs(r - leaf));
	float inner = smoothstep(0.03, 0.0, abs(r - leaf * 0.55));
	float rim = smoothstep(0.02, 0.0, abs(r - 0.975));
	ALBEDO = mix(tint, vec3(1.0, 0.98, 0.9), edge * 0.5);
	ALPHA = clamp(max(max(edge, inner * 0.7), rim) * 0.85 + step(r, leaf) * 0.16, 0.0, 1.0) * fade * step(r, 1.0);
}
