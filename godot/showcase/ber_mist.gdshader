// The sea of storm clouds that the small town of the judge hangs over: flat bands that drift, the red evening on their backs.
shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;
varying vec3 w;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float far = length(w.xz); vec2 p = w.xz * 0.011 + vec2(TIME * 0.02, 0.0); float n = n2(p) * 0.55 + n2(p * 2.3 + 7.0) * 0.30 + n2(p * 5.1) * 0.15;
	vec3 c = mix(vec3(0.17, 0.15, 0.30), vec3(0.24, 0.21, 0.38), step(0.36, n)); c = mix(c, vec3(0.35, 0.28, 0.46), step(0.48, n)); c = mix(c, vec3(0.62, 0.38, 0.46), step(0.60, n)); c = mix(c, vec3(0.97, 0.60, 0.42), step(0.69, n));
	ALBEDO = mix(c, vec3(0.46, 0.36, 0.44), smoothstep(300.0, 1100.0, far));
}
