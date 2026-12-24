// Wet cobbles, pavements along the blocks, the tram's rails, and the wide slabs of the court. Puddles hold the red of the evening.
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
uniform vec2 pits[4];
varying vec3 w;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { w = VERTEX; }
void fragment() {
	for (int i = 0; i < 4; i++) { vec2 q = abs(w.xz - pits[i]); if (max(q.x, q.y) < 17.0) discard; }
	float far = length(VERTEX), near = smoothstep(70.0, 30.0, far), n = n2(w.xz * 0.22) * 0.7 + n2(w.xz * 1.3) * 0.3; bool court = w.z < -61.0 && abs(w.x) < 95.0;
	vec2 b = vec2(abs(abs(w.x) - 3.0 - 22.0 - 44.0 * floor((abs(w.x) - 3.0) / 44.0)), abs(fract((w.z - 2.0) / 44.0 + 0.5) - 0.5) * 44.0); float edge = max(b.x, b.y); float walk = court ? 0.0 : step(edge, 18.6);      // how far from the middle of a block
	vec2 p = w.xz * 1.5; p.x += 0.5 * mod(floor(p.y), 2.0) + 0.1 * sin(w.z); vec2 f = fract(p); float gap = min(min(f.x, 1.0 - f.x), min(f.y, 1.0 - f.y)); vec3 c = mix(vec3(0.33, 0.33, 0.44), vec3(0.42, 0.40, 0.50), h(floor(p))); c = mix(c, vec3(0.22, 0.21, 0.32), smoothstep(0.12, 0.07, gap) * near);
	vec2 s = fract(w.xz / (court ? 6.0 : 2.0)); float line = min(min(s.x, 1.0 - s.x), min(s.y, 1.0 - s.y)) * (court ? 6.0 : 2.0); vec3 slab = mix(vec3(0.55, 0.53, 0.60), vec3(0.62, 0.59, 0.64), h(floor(w.xz / (court ? 6.0 : 2.0)))); slab = mix(slab, vec3(0.36, 0.34, 0.45), smoothstep(0.10, 0.05, line) * smoothstep(160.0, 60.0, far)); c = mix(c, slab, court ? 1.0 : walk); c = mix(c, vec3(0.30, 0.29, 0.40), step(abs(edge - 18.6), 0.14) * (court ? 0.0 : 1.0));
	if (!court && abs(w.x) < 7.0) { float r = abs(abs(w.x) - 4.6); c = mix(c, vec3(0.20, 0.19, 0.29), step(abs(r - 0.72), 0.13)); c = mix(c, vec3(0.70, 0.62, 0.66), step(abs(r - 0.72), 0.05)); }
	float pool = smoothstep(0.60, 0.61, n) * (1.0 - walk * 0.7), glint = n2(vec2(w.x * 0.25, w.z * 1.4 + TIME * 0.1)); c = mix(c, mix(vec3(0.30, 0.27, 0.46), vec3(0.96, 0.52, 0.36), step(0.50, glint)), pool * 0.8);
	ALBEDO = c; EMISSION = c * mix(vec3(0.56, 0.54, 0.76), vec3(0.75), pool);
}
void light() {
	if (LIGHT_IS_DIRECTIONAL) DIFFUSE_LIGHT += vec3(0.46, 0.44, 0.34) * smoothstep(0.35, 0.65, ATTENUATION) * LIGHT_COLOR / PI;
	else DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI * 0.8;
}
