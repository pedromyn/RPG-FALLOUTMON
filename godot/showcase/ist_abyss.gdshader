// What lies under the torn city: no ground, but slow whirls of light with stars in them.
shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled;
uniform vec2 middle = vec2(0.0, -34.0);
varying vec3 w;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = w.xz - middle; float r = length(p), a = 2.2 * log(r + 6.0) - TIME * 0.05; mat2 m = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))); vec2 q = m * p; float n = n2(q * 0.07) * 0.6 + n2(q * 0.19 + 5.0) * 0.4;
	vec3 c = mix(vec3(0.06, 0.03, 0.20), vec3(0.20, 0.08, 0.46), step(0.42, n)); c = mix(c, vec3(0.10, 0.36, 0.72), step(0.54, n)); c = mix(c, vec3(0.30, 0.84, 0.92), step(0.64, n)); c = mix(c, vec3(1.0, 0.82, 0.50), smoothstep(26.0, 0.0, r + 12.0 * n));
	vec2 g = floor(w.xz * 0.8); c += vec3(1.0, 0.95, 0.85) * step(0.95, h(g)) * step(length(fract(w.xz * 0.8) - 0.5), 0.16 + 0.10 * sin(TIME * 2.0 + h(g + 2.0) * 20.0));
	ALBEDO = c;
}
