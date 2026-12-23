// Falling water in long flat streaks, white at the foot. UV.y runs down.
shader_type spatial;
render_mode unshaded, shadows_disabled, cull_disabled;
varying vec2 at;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { at = VERTEX.xy; }
void fragment() {
	float s = n2(vec2(at.x * 2.4, at.y * 0.16 + TIME * 1.5)), t = n2(vec2(at.x * 5.5 + 3.0, at.y * 0.30 + TIME * 2.4));
	vec3 c = mix(vec3(0.45, 0.72, 0.80), vec3(0.72, 0.88, 0.90), step(0.45, s)); c = mix(c, vec3(0.98, 1.0, 0.98), step(0.62, s * 0.6 + t * 0.4));
	c = mix(c, vec3(0.99, 0.97, 0.94), smoothstep(0.72, 0.98, UV.y + (t - 0.5) * 0.2));
	if (abs(UV.x - 0.5) * 2.0 > 0.86 + 0.14 * n2(vec2(at.x * 3.0, at.y * 0.5 + TIME * 1.8))) { discard; }
	ALBEDO = c;
}
