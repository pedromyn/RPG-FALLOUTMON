// The glass of the great hourglass: clear, with a blue rim and one long light.
shader_type spatial;
render_mode unshaded, shadows_disabled, blend_mix, depth_draw_never, cull_back;
void fragment() { float r = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0); float a = 0.10 + 0.22 * step(0.60, r) + 0.38 * step(0.82, r); float mark = step(abs(NORMAL.x + 0.52), 0.05) + step(abs(NORMAL.x + 0.38), 0.02); ALBEDO = mix(vec3(0.55, 0.78, 0.96), vec3(1.0, 0.96, 0.90), max(mark, step(0.93, r))); ALPHA = clamp(a + 0.5 * mark, 0.0, 0.85); }
