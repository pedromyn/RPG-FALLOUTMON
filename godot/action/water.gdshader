shader_type spatial;
render_mode unshaded, shadows_disabled;
varying vec3 w;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p) + (n2(w.xz * 1.6) - 0.5) * 0.25;
	if (r > 0.92) { discard; }
	float n = n2(w.xz * 2.2 + vec2(TIME * 0.35, 0.0)) * 0.6 + n2(w.xz * 4.6 - vec2(0.0, TIME * 0.5)) * 0.4;
	vec3 c = mix(vec3(0.16, 0.50, 0.58), vec3(0.30, 0.68, 0.72), step(0.5, n));
	c = mix(c, vec3(0.92, 1.0, 0.98), step(0.68, n));
	ALBEDO = mix(c, vec3(0.86, 0.95, 0.88), step(0.86, r));
}
