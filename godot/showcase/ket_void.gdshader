// What is inside the head: not a brain but a sky, which stands still however you look at it.
shader_type spatial;
render_mode unshaded, shadows_disabled;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void fragment() {
	vec3 d = normalize((INV_VIEW_MATRIX * vec4(VERTEX, 0.0)).xyz); vec2 p = vec2(atan(d.x, -d.z), d.y) * 9.0; float n = n2(p) * 0.6 + n2(p * 2.7 + 3.0) * 0.4; vec3 c = mix(vec3(0.06, 0.05, 0.20), vec3(0.16, 0.10, 0.38), step(0.44, n)); c = mix(c, vec3(0.40, 0.18, 0.56), step(0.57, n)); c = mix(c, vec3(0.16, 0.44, 0.66), step(0.68, n));
	vec2 s = p * 5.5, k = floor(s); float r = 0.08 + 0.16 * h(k + 3.0); vec2 q = abs(fract(s) - 0.5); c = mix(c, vec3(1.0, 0.94, 0.78) * 1.2, step(0.80, h(k)) * step(min(length(q), (q.x * q.y) * 40.0 + max(q.x, q.y) * 0.5), r)); ALBEDO = c;
}
