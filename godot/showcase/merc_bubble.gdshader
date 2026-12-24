// A bubble of joy: clear in the middle, rose and mint at its rim, with one bright mark.
shader_type spatial;
render_mode unshaded, shadows_disabled, blend_mix, depth_draw_never;
varying vec3 o;
void vertex() { o = VERTEX; }
void fragment() {
	float r = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0); vec3 c = mix(vec3(0.62, 0.96, 0.94), vec3(1.0, 0.66, 0.90), step(0.55, fract(r * 2.2 + o.y * 0.7 + 0.1 * sin(o.x * 7.0)))); float a = 0.10 + 0.32 * step(0.62, r) + 0.40 * step(0.86, r);
	vec3 n = NORMAL; float mark = step(length((n.xy - vec2(-0.46, 0.52)) * mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8)) * vec2(1.0, 2.4)), 0.22); c = mix(c, vec3(1.0), max(mark, step(0.93, r))); ALBEDO = c; ALPHA = max(a, mark * 0.9);
}
