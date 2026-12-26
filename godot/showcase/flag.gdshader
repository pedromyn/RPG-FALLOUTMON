// The cloth of the three factions. It hangs, breathes in the wind, and carries the faction's sign: drawn here, so it stays sharp from near and far. UV runs from the upper left corner.
shader_type spatial;
render_mode cull_disabled, ambient_light_disabled, specular_disabled;
#include "res://showcase/shade.gdshaderinc"
uniform int who = 0;             // 0 Ascendants, 1 Restorers, 2 the Concord
uniform vec2 size = vec2(2.4, 4.6);      // metres
uniform float wind = 1.0;
varying vec3 world;
varying float bend;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n1(float x) { float i = floor(x), f = fract(x); return mix(h(vec2(i, 3.0)), h(vec2(i + 1.0, 3.0)), f * f * (3.0 - 2.0 * f)); }
float line(float d, float w) { float a = fwidth(d) + 1e-5; return smoothstep(w + a, w - a, d); }       // 1 where d is below w
float starof(vec2 p, float r) { p = abs(p); if (p.x > p.y) { p = p.yx; } vec2 a = vec2(0.0, r), b = vec2(r * 0.17); vec2 e = b - a, q = p - a; return (q.x * e.y - q.y * e.x) / length(e) * -1.0; }
float wave(vec2 u, float t) {
	float free = u.y * u.y * 0.75 + u.y * 0.25;
	return wind * free * (0.20 * sin(t * 1.5 - u.y * 5.0 + u.x * 1.6) + 0.07 * sin(t * 2.7 - u.y * 9.0 - u.x * 5.0) + 0.10) + 0.035 * sin(u.x * 17.0) * (0.4 + 0.6 * u.y);
}
void vertex() {
	float t = TIME + MODEL_MATRIX[3].x * 0.7 + MODEL_MATRIX[3].z * 0.4; vec2 e = vec2(0.02, 0.0); float z = wave(UV, t);
	float dx = (wave(UV + e, t) - z) / (0.02 * size.x), dy = (wave(UV + e.yx, t) - z) / (0.02 * size.y);
	VERTEX.z += z; VERTEX.x += wind * UV.y * UV.y * 0.06 * sin(t * 1.1 - UV.y * 3.0); NORMAL = normalize(vec3(-dx, dy, 1.0));
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; bend = dx * 0.5 + dy;
}
void fragment() {
	vec2 p = vec2((UV.x - 0.5) * size.x, UV.y * size.y); float w = size.x * 0.5, side = w - abs(p.x), low = size.y - p.y; vec3 c, glow = vec3(0.0); vec3 shade = vec3(0.62, 0.60, 0.74);
	if (who == 0) {              // grey cloth, torn and mended; three claw cuts through which something hot shows
		float rag = 0.55 * n1(p.x * 3.1) + 0.30 * n1(p.x * 9.0 + 4.0) + 0.75 * smoothstep(0.75, 0.95, n1(p.x * 2.3 + 9.0)); if (low < rag || side < 0.10 * n1(p.y * 5.0 + sign(p.x) * 7.0) * UV.y) { discard; }
		c = mix(vec3(0.155, 0.16, 0.195), vec3(0.205, 0.21, 0.25), step(0.5, fract((p.x + p.y) * 6.0)) * 0.35); c = mix(c, vec3(0.10, 0.10, 0.13), line(low - rag, 0.10));
		float z = abs(fract(p.x * 2.5) - 0.5) * 0.4; c = mix(c, vec3(0.60, 0.62, 0.67), line(abs(p.y - 0.34 - z), 0.035)); c = mix(c, vec3(0.60, 0.62, 0.67), line(abs(p.y - 0.18), 0.022)); c = mix(c, vec3(0.62, 0.12, 0.17), line(abs(p.y - 0.62 - z), 0.035));
		float zz = abs(fract(p.y * 2.0) - 0.5) * 0.24; c = mix(c, vec3(0.42, 0.44, 0.49), line(abs(side - 0.13 - zz), 0.020) * step(0.95, p.y));
		for (int i = -1; i < 2; i++) {
			float s = float(i); float v = (p.y - (1.08 + 0.10 * abs(s) + 0.10 * s)) / (2.35 - 0.35 * abs(s)); float mid = s * 0.50 + 0.34 * (0.5 - v) + 0.10 * sin(v * 2.6);
			float wide = 0.125 * pow(max(sin(3.1416 * clamp(v, 0.0, 1.0)), 0.0), 0.7) * (1.15 - 0.5 * v) + 0.02 * (n1(p.y * 14.0 + s * 5.0) - 0.5); float d = abs(p.x - mid) - wide; float on = step(0.0, v) * step(v, 1.0);
			c = mix(c, vec3(0.07, 0.065, 0.085), line(d, 0.055) * on); float hot = line(d, 0.0) * on; c = mix(c, vec3(0.80, 0.045, 0.10), hot); glow += hot * mix(vec3(0.20, 0.0, 0.01), vec3(0.45, 0.07, 0.07), smoothstep(0.0, -0.09, d));
		}
	} else if (who == 1) {       // white, without a crease; a doorway, and its light on the floor before it
		c = vec3(0.97, 0.965, 0.97); shade = vec3(0.74, 0.77, 0.90); vec3 blue = vec3(0.36, 0.55, 0.88), sky = vec3(0.50, 0.86, 1.0);
		c = mix(c, blue, line(abs(min(side, min(low, p.y)) - 0.15), 0.014)); c = mix(c, blue, line(low, 0.07));
		vec2 q = vec2(p.x, 2.62 - p.y); float r = 0.40; float d = q.y > 0.95 ? length(q - vec2(0.0, 0.95)) - r : abs(q.x) - r; float up = step(0.0, q.y);
		float ray = abs(q.x) - (r + max(-q.y, 0.0) * 0.40); float fall = (1.0 - up) * step(-1.22, q.y); float strip = step(0.34, fract(-q.y * 3.6 + 0.2)); c = mix(c, mix(sky, c, smoothstep(0.0, -1.22, q.y) * 0.75), line(ray, 0.0) * fall * strip);
		c = mix(c, blue, line(abs(d - 0.17), 0.055) * up); c = mix(c, blue, line(abs(d - 0.32), 0.012) * up); float in_ = line(d, 0.0) * up; c = mix(c, sky, in_); glow += in_ * mix(vec3(0.0, 0.10, 0.14), vec3(0.34, 0.16, 0.06), line(d, -0.18));
		c = mix(c, blue, line(abs(q.y), 0.02) * step(abs(q.x), 0.86));
	} else {                     // the night, hemmed in gold; the broken halo and the star in it
		float tail = 0.72 * (1.0 - abs(p.x) / w); if (low < tail) { discard; }
		float l = (low - tail) * 0.80; c = vec3(0.185, 0.165, 0.42); shade = vec3(0.60, 0.54, 0.84); vec3 gold = vec3(0.93, 0.72, 0.34), cream = vec3(0.97, 0.92, 0.80);
		c = mix(c, vec3(0.13, 0.115, 0.33), step(0.0, sin(p.x * 26.0 + sin(p.y * 6.0) * 0.8)) * 0.35); vec2 s = vec2(p.x, p.y - 1.62); float r = length(s), a = atan(s.x, -s.y);
		vec2 g = floor(p / 0.36), f = fract(p / 0.36) - 0.5 - (vec2(h(g), h(g + 7.0)) - 0.5) * 0.5; float few = step(0.62, h(g + 3.0)) * step(0.98, r); c = mix(c, gold, line(starof(f, 0.16 + 0.12 * h(g + 1.0)), 0.0) * few);
		float gap = step(0.10, abs(a - 0.42)) * step(0.13, abs(a + 0.95)) * step(0.16, abs(a - 2.25)) * step(0.05, abs(a - 0.80)); float ringd = min(abs(r - 0.76) - 0.045, abs(r - 0.62) + 0.036 - 0.05); c = mix(c, gold, line(ringd, 0.0) * gap);
		float st = starof(s, 0.60), st2 = starof(mat2(vec2(0.7071, 0.7071), vec2(-0.7071, 0.7071)) * s, 0.27); float in_ = max(line(st, 0.0), line(st2, 0.0)); c = mix(c, cream, in_); glow += in_ * vec3(0.22, 0.17, 0.05); c = mix(c, gold, line(length(s), 0.055));
		float hem = min(min(side, l), p.y); c = mix(c, cream, line(abs(hem - 0.13), 0.052)); c = mix(c, gold, line(hem, 0.055)); c = mix(c, gold, line(abs(hem - 0.215), 0.012));
	}
	if (!FRONT_FACING) { NORMAL = -NORMAL; c *= 0.86; }
	ALBEDO = c; EMISSION = c * shade * mix(0.74, 1.0, smoothstep(-0.10, 0.02, -bend)) + glow; ROUGHNESS = 1.0;
}
void light() {
	float nl = dot(NORMAL, LIGHT);
	if (LIGHT_IS_DIRECTIONAL) { DIFFUSE_LIGHT += vec3(0.36) * smoothstep(0.35, 0.65, ATTENUATION) * clouds(world) * smoothstep(-0.05, 0.05, nl + 0.12) * LIGHT_COLOR / PI; }
	else { DIFFUSE_LIGHT += smoothstep(-0.1, 0.35, nl) * ATTENUATION * LIGHT_COLOR / PI; }
}
