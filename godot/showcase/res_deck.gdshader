// The ground on the plates of the white city. kind: 0 the square with the doorway, 1 the avenue with its rails, 2 the garden, 3 the ring of villas, 4 plain white stone.
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
uniform vec4 middle = vec4(0.0, 0.0, 0.0, 50.0);     // where the plate is, and its radius
uniform int kind = 4;
varying vec3 w;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float gate(vec2 p, float r) { return p.y > 0.0 ? length(p) - r : max(abs(p.x) - r, -1.35 * r - p.y); }
void fragment() {
	vec2 p = w.xz - middle.xz; float far = length(VERTEX), near = smoothstep(110.0, 40.0, far), r = length(p), a = atan(p.x, p.y);
	vec3 stone = vec3(0.90, 0.885, 0.89), joint = vec3(0.70, 0.70, 0.80), lawn = mix(vec3(0.50, 0.72, 0.47), vec3(0.58, 0.79, 0.52), step(0.5, fract((kind == 1 ? p.x : r) / 3.2))), blue = vec3(0.34, 0.52, 0.84);
	vec2 g = p / vec2(1.6, 0.8); g.x += 0.5 * mod(floor(g.y), 2.0); vec2 f = fract(g); float seam = step(min(min(f.x, 1.0 - f.x) * 1.6, min(f.y, 1.0 - f.y) * 0.8), 0.022); vec3 c = mix(stone, stone * 0.95, step(0.6, h(floor(g)))); c = mix(c, joint, seam * near); float hot = 0.0;
	if (kind == 0) {
		vec2 s = p - vec2(0.0, 20.0); float q = length(s), t = atan(s.x, s.y); c = mix(c, vec3(0.80, 0.83, 0.93), step(q, 28.0) * step(0.5, fract(t * 12.0 / 6.28318)) * step(12.5, q)); c = mix(c, blue, step(abs(q - 28.2), 0.35) + step(abs(q - 12.2), 0.25));
		float d = gate(vec2(s.x, -s.y - 1.0), 5.2); c = mix(c, vec3(1.0), step(d, 1.3)); c = mix(c, blue, step(abs(d - 0.65), 0.65)); hot = step(d, 0.0) * 0.0 + step(abs(d + 0.5), 0.16);
		if (q > 36.5 && r < 63.5 && abs(p.x) > 6.0 && p.y < 18.0 && r > 40.0 && r < 49.0) c = lawn;
	} else if (kind == 1) {
		float x = abs(p.x), rail = min(abs(abs(x - 2.2) - 0.72), 9.0); c = mix(c, vec3(0.80, 0.81, 0.90), step(x, 5.0)); c = mix(c, vec3(0.45, 0.50, 0.66), step(rail, 0.07)); c = mix(c, vec3(1.0), step(abs(x - 5.1), 0.18)); if (x > 5.3 && x < 9.0 && abs(fract(p.y / 17.2) - 0.5) < 0.40 && x > 6.4 && x < 8.0) c = lawn; if (x > 36.0) c = lawn; c = mix(c, vec3(1.0), step(abs(x - 36.0), 0.18));
	} else if (kind == 2) {
		float t = abs(mod(a + 0.4 + 0.785398, 1.570796) - 0.785398) * r; if (t > 2.6 && r > 11.0 && r < 41.0 && !(r > 17.0 && r < 22.0)) c = lawn; c = mix(c, vec3(1.0), step(abs(t - 2.6), 0.16) * step(11.0, r) * step(r, 41.0) + step(abs(r - 17.0), 0.16) + step(abs(r - 22.0), 0.16));
	} else if (kind == 3) {
		c = mix(c, vec3(0.80, 0.81, 0.90), step(abs(r - 22.2), 2.2)); c = mix(c, vec3(1.0), step(abs(abs(r - 22.2) - 2.3), 0.16)); if (r > 26.0 && r < 44.5 || r < 19.0) c = lawn;
	} else { c = mix(c, blue, step(abs(r - middle.w * 0.62), 0.22)); if (r > middle.w * 0.80) c = lawn; }
	ALBEDO = c * (1.0 - hot); EMISSION = mix(c * vec3(0.52, 0.53, 0.70), vec3(0.45, 0.90, 1.15), hot);
}
void light() { if (LIGHT_IS_DIRECTIONAL) DIFFUSE_LIGHT += vec3(0.47, 0.46, 0.38) * smoothstep(0.35, 0.65, ATTENUATION) * step(0.05, dot(NORMAL, LIGHT)) * LIGHT_COLOR / PI; else DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI * 0.8; }
