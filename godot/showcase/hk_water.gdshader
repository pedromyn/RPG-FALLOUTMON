// The harbour: jade water in flat tones, warm glints towards the sun, and the dark square that the cube lays over it.
shader_type spatial;
render_mode unshaded, shadows_disabled;
uniform vec3 cube;                       // x and z of its middle, and half its width
varying vec3 w;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float far = length(VERTEX), n = n2(w.xz * 0.08 + TIME * 0.02) * 0.6 + n2(w.xz * 0.33 - TIME * 0.05) * 0.4; vec3 c = mix(vec3(0.07, 0.40, 0.42), vec3(0.11, 0.50, 0.49), step(0.44, n)); c = mix(c, vec3(0.20, 0.62, 0.56), step(0.60, n));
	vec2 v = abs(w.xz - cube.xy + vec2(8.0, -10.0)) - cube.z + 7.0 * (n - 0.5); float under = 1.0 - smoothstep(-0.6, 0.6, max(v.x, v.y)); c = mix(c, c * vec3(0.52, 0.55, 0.68), under);
	float line = n2(vec2(w.x * 0.32, w.z * 1.5 + TIME * 0.5)); c = mix(c, vec3(0.62, 0.86, 0.72), step(0.76, line) * smoothstep(6.0, 40.0, far) * (0.75 - 0.5 * under)); c = mix(c, vec3(1.0, 0.90, 0.62), step(0.84, line) * (1.0 - under));
	ALBEDO = mix(c, vec3(0.84, 0.90, 0.76), smoothstep(150.0, 700.0, far) * 0.8);
}
