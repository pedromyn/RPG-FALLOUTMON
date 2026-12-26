// The top of an island of the academy: grass, and paths of pale stone from its middle to its bridges. kind: 0 the court with the broken halo, 1 a paved circle, 2 only paths in the grass.
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
uniform vec4 middle = vec4(0.0, 0.0, 0.0, 46.0);     // where the island is, and its radius
uniform int kind = 1;
uniform float paved = 14.0;
uniform float ways[6];                               // the angles of its bridges; 9 is none
varying vec3 w;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float angle_gap(float a, float b) { return mod(a - b + 3.14159, 6.28318) - 3.14159; }
float star(vec2 p, float r) { vec2 q = abs(p); return pow(q.x, 0.55) + pow(q.y, 0.55) - pow(r, 0.55); }
void fragment() {
	vec2 p = w.xz - middle.xz; float far = length(VERTEX), near = smoothstep(90.0, 30.0, far), r = length(p), a = atan(p.x, p.y), way = 99.0;
	for (int i = 0; i < 6; i++) { if (ways[i] < 8.0) { vec2 u = vec2(sin(ways[i]), cos(ways[i])); if (dot(p, u) > 0.0) way = min(way, abs(p.x * u.y - p.y * u.x)); } }
	float n = n2(p * 0.16) * 0.6 + n2(p * 0.7) * 0.4; vec3 c = mix(vec3(0.42, 0.66, 0.50), vec3(0.53, 0.75, 0.52), step(0.42, n)); c = mix(c, vec3(0.66, 0.83, 0.56), step(0.66, n)); vec2 b = floor(p * 5.0); c = mix(c, vec3(0.36, 0.58, 0.48), step(0.90, h(b)) * near);
	float edge = 0.5 * (n2(p * 1.4) - 0.5); bool stone = r < paved || way < 2.9 + edge;
	if (stone) {
		vec2 g = r < paved ? vec2(a * max(floor(r / 1.6) * 1.6 + 1.0, 1.0) / 2.2, r / 1.6) : p / vec2(1.5, 1.1); g.x += 0.5 * mod(floor(g.y), 2.0); vec2 f = fract(g); c = mix(vec3(0.93, 0.88, 0.87), vec3(0.86, 0.80, 0.86), step(0.55, h(floor(g)))); c = mix(c, vec3(0.66, 0.58, 0.76), step(min(min(f.x, 1.0 - f.x) * 1.4, min(f.y, 1.0 - f.y)), 0.035) * near);
	}
	vec3 gold = vec3(0.93, 0.70, 0.32), blue = vec3(0.33, 0.29, 0.62); float hot = 0.0;
	if (kind == 0) {
		c = mix(c, blue, step(abs(r - 24.0), 3.0)); vec2 k = vec2(fract(a / 6.28318 * 24.0) - 0.5, 0.0) * 6.28318 / 24.0 * r; c = mix(c, vec3(1.0, 0.90, 0.62), step(star(vec2(k.x, r - 24.0), 2.0), 0.0) * step(20.0, r)); c = mix(c, gold, step(abs(abs(r - 24.0) - 3.1), 0.16) + step(abs(r - paved + 0.3), 0.2) * step(2.9, way));
		float gap = step(0.35, fract(a / 6.28318 * 1.0 + 0.04)) + step(fract(a / 6.28318 + 0.04), 0.27); float broken = step(0.5, gap) * step(0.05, abs(angle_gap(a, 2.2))); c = mix(c, blue, step(star(p, 17.0), 0.0)); c = mix(c, gold, step(abs(r - 12.0), 0.7) * broken); hot = step(abs(r - 10.6), 0.16) * broken; c = mix(c, vec3(1.0, 0.95, 0.82), step(star(p, 6.0), 0.0));
	} else if (r < paved) { c = mix(c, gold, step(abs(r - paved + 0.35), 0.18)); c = mix(c, blue, step(star(p, paved * 0.62), 0.0)); c = mix(c, gold, step(abs(r - paved * 0.5), 0.14)); }
	ALBEDO = c * (1.0 - hot); EMISSION = mix(c * vec3(0.52, 0.49, 0.70), vec3(1.2, 1.0, 0.6), hot);
}
void light() { if (LIGHT_IS_DIRECTIONAL) DIFFUSE_LIGHT += vec3(0.50, 0.46, 0.34) * smoothstep(0.35, 0.65, ATTENUATION) * step(0.05, dot(NORMAL, LIGHT)) * LIGHT_COLOR / PI; else DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI * 0.8; }
