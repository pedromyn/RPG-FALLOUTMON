// What a heavy blow leaves on the screen for a moment: thin streaks at its rim that point at the blow. The middle stays free.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_test_disabled, depth_draw_never;
uniform vec3 tint : source_color = vec3(1.0, 0.95, 0.86);
uniform float strength = 0.42;
uniform float show = 0.0;
uniform float seed = 0.0;
uniform vec2 at = vec2(0.5);     // where the blow lands on the screen
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
void vertex() { POSITION = vec4(VERTEX.xy, 0.5, 1.0); }
void fragment() {
	vec2 p = (SCREEN_UV - at) * vec2(VIEWPORT_SIZE.x / VIEWPORT_SIZE.y, 1.0);
	vec2 rim = abs(SCREEN_UV - 0.5) * 2.0;
	float out_ = max(rim.x, rim.y);                                         // 0 in the middle of the screen, 1 at its rim
	float a = atan(p.y, p.x) * 26.0;
	float cell = floor(a);
	float begin = 0.66 + 0.22 * h(vec2(cell, seed + 7.0));                  // each one reaches in a little differently
	float far = smoothstep(begin, 1.0, out_);
	float line = step(0.72, h(vec2(cell, seed))) * (1.0 - smoothstep(0.10, 0.24, abs(fract(a) - 0.5) / max(far, 0.01)));
	ALBEDO = tint;
	ALPHA = line * far * strength * show;
}
