// What the white city walks over: dust in ochre and violet, cracked, with the lines of old streets.
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
varying vec3 w;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float far = length(VERTEX); vec2 p = w.xz; float n = n2(p * 0.018) * 0.6 + n2(p * 0.07) * 0.3 + n2(p * 0.3) * 0.1; vec3 c = mix(vec3(0.44, 0.33, 0.36), vec3(0.56, 0.43, 0.39), step(0.40, n)); c = mix(c, vec3(0.67, 0.53, 0.44), step(0.54, n)); c = mix(c, vec3(0.75, 0.61, 0.50), step(0.68, n));
	vec2 s = abs(fract(p / vec2(38.0, 40.0) + 0.5) - 0.5) * vec2(38.0, 40.0); float road = min(19.0 - s.x, 20.0 - s.y); c = mix(c, vec3(0.40, 0.34, 0.41), step(road, 3.6) * step(0.36, n2(p * 0.05 + 9.0)) * 0.8);
	float e = abs(n2(p * 0.12 + 3.0) - 0.5); c = mix(c, c * 0.72, step(e, 0.018) * smoothstep(320.0, 120.0, far));
	ALBEDO = c; EMISSION = c * vec3(0.46, 0.42, 0.56);
}
void light() { if (LIGHT_IS_DIRECTIONAL) DIFFUSE_LIGHT += vec3(0.56, 0.52, 0.42) * smoothstep(0.35, 0.65, ATTENUATION) * LIGHT_COLOR / PI; }
