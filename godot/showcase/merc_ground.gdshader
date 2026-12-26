// Pavement laid in rings round the carousel, a spiral on the square, mint grass between, and two brooks of joy beside the road.
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
uniform vec2 middle = vec2(0.0, -178.0);
uniform vec2 square = vec2(0.0, -66.0);
varying vec3 w;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { w = VERTEX; }
void fragment() {
	float far = length(VERTEX), near = smoothstep(90.0, 40.0, far); vec2 m = w.xz - middle, s = w.xz - square; float r = length(m), q = length(s), a = atan(m.x, m.y);
	float n = n2(w.xz * 0.10) * 0.6 + n2(w.xz * 0.6) * 0.4; vec3 c = mix(vec3(0.46, 0.82, 0.70), vec3(0.56, 0.89, 0.76), step(0.5, n)); c = mix(c, vec3(0.96, 0.62, 0.82), step(0.78, n2(w.xz * 0.9)) * step(0.52, n) * near); c = mix(c, vec3(0.98, 0.95, 1.0), step(0.83, n2(w.xz * 1.1 + 9.0)) * near);
	bool road = abs(w.x) < 7.0 && w.z > -40.0, plaza = q < 38.0, foot = r < 88.0; float lane = abs(mod(r - 173.0 + 31.0, 62.0) - 31.0); bool street = lane < 5.5 && r > 150.0 && r < 330.0, court = r < 102.0 || abs(w.x) < 9.0 && w.z < -90.0 && w.z > middle.y;
	float brook = abs(abs(w.x) - 10.6); bool wet = brook < 2.6 && w.z > -26.0 && !street;
	vec2 tile = vec2(a * 40.0, r * 0.5); if (road) tile = w.xz * 0.5; if (plaza) tile = vec2(atan(s.x, s.y) * 9.0, q * 0.4);
	vec2 u = tile; u.x += 0.5 * mod(floor(u.y), 2.0); vec2 f = fract(u); float gap = min(min(f.x, 1.0 - f.x), min(f.y, 1.0 - f.y)); vec3 pave = mix(vec3(0.95, 0.88, 0.98), vec3(0.88, 0.80, 0.97), step(0.5, h(floor(u))));
	if (plaza) { float arm = fract((atan(s.x, s.y) + 2.6 * log(q + 4.0)) / TAU * 5.0); pave = mix(vec3(0.97, 0.72, 0.86), vec3(0.98, 0.94, 1.0), step(0.33, arm)); pave = mix(pave, vec3(0.66, 0.76, 0.98), step(0.66, arm)); pave = mix(pave, vec3(0.95, 0.78, 0.44), step(abs(q - 36.6), 0.5)); }
	else if (road) { float wave = fract((w.z + 1.4 * sin(w.x * 0.9)) / 9.0); pave = mix(pave, vec3(0.97, 0.76, 0.88), step(wave, 0.33)); }
	pave = mix(pave, pave * vec3(0.80, 0.74, 0.90), smoothstep(0.07, 0.04, gap) * near * 0.8);
	bool stone = road || street || plaza || court; if (stone) c = pave; vec3 glow = vec3(0.0);
	if (wet && !plaza) { float t = n2(vec2(w.x * 1.2, w.z * 0.22 + TIME * 0.8)); c = mix(vec3(0.96, 0.56, 0.84), vec3(0.68, 0.62, 1.0), step(0.40, t)); c = mix(c, vec3(0.52, 0.92, 0.94), step(0.55, t)); c = mix(c, vec3(1.0), step(0.70, t)); glow = c * 0.45; }
	if (brook > 2.6 && brook < 3.1 && w.z > -26.0 && !plaza && !street) c = vec3(0.98, 0.94, 1.0);
	ALBEDO = c; EMISSION = c * vec3(0.66, 0.60, 0.84) + glow;
}
void light() {
	if (LIGHT_IS_DIRECTIONAL) DIFFUSE_LIGHT += vec3(0.36, 0.38, 0.26) * smoothstep(0.35, 0.65, ATTENUATION) * LIGHT_COLOR / PI;
	else DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI * 0.8;
}
