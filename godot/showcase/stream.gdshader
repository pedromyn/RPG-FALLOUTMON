// A shallow stream seen from above: flat bands that drift along it, and a pale edge where it touches the bank.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
varying vec3 root;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { root = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 q = vec2(root.x * 2.2, root.z * 0.55 - TIME * 0.9);
	float a = n2(q) * 0.65 + n2(q * 2.3 + 4.0) * 0.35;
	vec3 c = mix(vec3(0.16, 0.52, 0.66), vec3(0.30, 0.70, 0.80), step(0.45, a));
	ALBEDO = mix(c, vec3(0.86, 0.97, 1.0), step(0.70, a));
}
