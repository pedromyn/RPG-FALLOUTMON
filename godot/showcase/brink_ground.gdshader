// The floor at the brink. Far away it goes over into the sky.
shader_type spatial;
render_mode cull_back, ambient_light_disabled, specular_disabled, fog_disabled;
#include "res://showcase/brink.gdshaderinc"
uniform vec3 middle = vec3(0.0);
uniform float burn = 0.0;         // how bright the cracks are
uniform vec3 glow : source_color = vec3(0.71, 0.48, 1.0);      // the magic that runs through the ground (10)
varying vec3 at;
void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	if (mood == 4) { float over = max(length(at.xz - middle.xz) - 39.0, 0.0); VERTEX.y -= over * over * 0.011; at.y = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y; }
}
void fragment() {
	vec2 p = at.xz - middle.xz; float r = length(p);
	vec3 e = normalize(at - CAMERA_POSITION_WORLD);
	float far = smoothstep(70.0, 620.0, length(at - CAMERA_POSITION_WORLD));
	vec3 c; vec3 lit = vec3(0.0);
	if (mood == 0) {                                 // a film of water, morning on one side and night on the other
		float edge = p.x + 1.4 * sin(p.y * 0.16) + (b_n(p * 0.7) - 0.5) * 1.2;
		float night = step(0.0, edge);
		float shine = step(0.60, b_n(vec2(p.x * 0.10, p.y * 0.55 + TIME * 0.12)) * 0.65 + b_n(vec2(p.x * 0.33, p.y * 1.3 - TIME * 0.2)) * 0.35);
		c = mix(mix(vec3(0.84, 0.66, 0.62), vec3(0.97, 0.82, 0.70), shine), mix(vec3(0.26, 0.21, 0.46), vec3(0.36, 0.30, 0.60), shine), night);
		float way = min(min(abs(r - 10.0), abs(r - 20.0)), abs(r - 30.0));                 // the ways of its planets
		vec3 gold = mix(vec3(1.0, 0.93, 0.72), vec3(0.96, 0.76, 0.44), night);
		c = mix(c, gold, step(way, 0.09) * 0.8); c = mix(c, vec3(0.98, 0.78, 0.36), step(abs(edge), 0.13));
	} else if (mood == 1) {                          // ash, with ink that has run together on it
		float n = b_f(p * 0.12);
		c = mix(vec3(0.36, 0.34, 0.38), vec3(0.47, 0.45, 0.48), step(0.48, n)); c = mix(c, vec3(0.55, 0.53, 0.55), step(0.60, n));
		vec2 q = p * mat2(vec2(0.88, 0.47), vec2(-0.47, 0.88)); q.x += (b_n(q * 0.4) - 0.5) * 1.6;
		float own = b_h(vec2(floor(q.x * 1.1), 3.0)); float len = b_n(vec2(floor(q.x * 1.1) * 7.3, q.y * 0.22));
		c = mix(c, vec3(0.20, 0.18, 0.23), step(abs(fract(q.x * 1.1) - 0.5), 0.09 * own) * step(0.52, len) * (1.0 - smoothstep(18.0, 60.0, r)));
		float ink = b_f(p * 0.055 + 20.0); c = mix(c, vec3(0.07, 0.06, 0.09), step(0.635, ink)); c = mix(c, vec3(0.30, 0.28, 0.36), step(0.635, ink) * step(0.62, b_n(vec2(p.x * 0.3, p.y * 1.1 + TIME * 0.1))) * 0.6);
	} else if (mood == 3) {                          // the boards of a floor; in places nobody remembers them
		float row = floor(p.x * 0.55); vec2 f = vec2(fract(p.x * 0.55), fract(p.y * 0.16 + b_h(vec2(row, 1.0))));
		c = mix(vec3(0.80, 0.77, 0.74), vec3(0.88, 0.85, 0.81), b_h(vec2(row, floor(p.y * 0.16 + b_h(vec2(row, 1.0))))));
		c = mix(c, vec3(0.56, 0.54, 0.60), max(step(f.x, 0.035), step(f.y, 0.012)));
		float gone = b_f(p * 0.075 + 3.0); c = mix(c, vec3(0.95, 0.945, 0.93), step(0.52, gone)); c = mix(c, vec3(0.70, 0.70, 0.76), step(abs(gone - 0.52), 0.004));
	} else if (mood == 4) {                          // dust, and the marks of someone who runs in circles
		float n = b_f(p * 0.10); c = mix(vec3(0.50, 0.48, 0.60), vec3(0.60, 0.57, 0.67), step(0.50, n)); c = mix(c, vec3(0.42, 0.40, 0.54), step(0.62, b_f(p * 0.2 + 9.0)));
		float way = abs(r - 27.0 - 2.0 * sin(atan(p.x, p.y) * 3.0)); c = mix(c, vec3(0.74, 0.70, 0.74), step(way, 1.5) * step(0.45, b_n(p * vec2(0.7, 0.7)))); 
		far = 0.0;
	} else if (mood == 5) {
		float n = b_f(p * 0.12); c = mix(vec3(0.50, 0.72, 0.46), vec3(0.62, 0.80, 0.50), step(0.5, n)); c = mix(c, vec3(0.42, 0.64, 0.44), step(0.62, b_f(p * 0.3 + 4.0)));
		vec2 g = p * 0.9; vec2 k = floor(g); float own = b_h(k); float l = length(fract(g) - 0.5 - 0.3 * (vec2(b_h(k + 3.0), b_h(k + 8.0)) - 0.5));
		vec3 bloom = own > 0.94 ? vec3(1.0, 0.98, 0.94) : (own > 0.88 ? vec3(1.0, 0.82, 0.46) : vec3(0.80, 0.70, 0.96)); c = mix(c, bloom, step(0.80, own) * step(l, 0.20));
		float path = min(abs(r - 24.0), min(abs(p.x), abs(p.y))); c = mix(c, mix(vec3(0.93, 0.90, 0.82), vec3(0.84, 0.80, 0.76), step(0.55, b_n(p * 1.6))), step(path, 1.3 + 0.3 * b_n(p)));
	} else if (mood == 6) {                          // squares in squares
		float m = max(abs(p.x), abs(p.y)); float ring = floor(m / 6.0);
		c = mix(vec3(0.66, 0.80, 0.80), vec3(0.76, 0.88, 0.86), step(0.5, fract(ring * 0.5 + 0.25 * step(0.5, fract((p.x + p.y) / 24.0))))); c = mix(c, vec3(0.52, 0.68, 0.72), step(0.60, b_f(p * 0.11)) * 0.5);
		float line_ = step(abs(fract(m / 6.0 + 0.5) - 0.5) * 6.0, 0.10); line_ = max(line_, step(abs(abs(p.x) - abs(p.y)), 0.12));
		c = mix(c, vec3(0.96, 1.0, 0.98), line_); lit = vec3(0.30, 0.90, 0.76) * line_ * 0.35;
	} else if (mood == 7) {                          // pages, one beside the other, and lines that nobody finished
		vec2 g = p * mat2(vec2(0.96, 0.28), vec2(-0.28, 0.96)) * vec2(0.115, 0.085); g.x += 0.5 * mod(floor(g.y), 2.0); vec2 k = floor(g); vec2 f = fract(g); float own = b_h(k);
		c = mix(vec3(0.97, 0.90, 0.80), vec3(0.93, 0.82, 0.74), own); float row = floor(f.y * 11.0);
		float text = step(abs(fract(f.y * 11.0) - 0.5), 0.13) * step(0.10, f.x) * step(f.x, 0.30 + 0.6 * b_h(k + row)) * step(0.10, f.y) * step(f.y, 0.92) * step(0.25, b_n(vec2(f.x * 26.0, row + own * 40.0))) * step(own, 0.72);
		c = mix(c, vec3(0.72, 0.42, 0.50), text * 0.8); float e = min(min(f.x, 1.0 - f.x) / 0.115, min(f.y, 1.0 - f.y) / 0.085); c = mix(c, vec3(0.62, 0.40, 0.54), step(e, 0.09));
	} else if (mood == 8) {                          // old meat gone dry, and splinters
		float n = b_f(p * 0.13); c = mix(vec3(0.46, 0.27, 0.32), vec3(0.56, 0.35, 0.37), step(0.49, n)); c = mix(c, vec3(0.36, 0.19, 0.26), step(0.61, b_f(p * 0.21 + 7.0)));
		vec3 v = b_cells(p * 0.30); vec2 q = p * 0.30 - v.yz; float t = b_h(v.yz + 2.0) * 6.28; q -= vec2(b_h(v.yz), b_h(v.yz + 17.0)) * 0.9; q = vec2(q.x * cos(t) + q.y * sin(t), q.y * cos(t) - q.x * sin(t));
		c = mix(c, vec3(0.90, 0.84, 0.75), step(0.45, b_h(v.yz + 6.0)) * step(abs(q.y), 0.035) * step(abs(q.x), 0.26));
	} else if (mood == 9) {
		float n = b_f(p * vec2(0.05, 0.22)); c = mix(vec3(0.24, 0.22, 0.37), vec3(0.31, 0.28, 0.45), step(0.5, n)); c = mix(c, vec3(0.44, 0.35, 0.50), step(0.63, n));
		c = mix(c, vec3(0.17, 0.15, 0.29), step(b_cells(p * 0.09).x, 0.018));
	} else if (mood == 10) {                         // facets, and what runs between them
		vec3 v = b_cells(p * 0.14); c = mix(vec3(0.33, 0.27, 0.54), vec3(0.47, 0.40, 0.70), b_h(v.yz + 3.0)); c = mix(c, vec3(0.60, 0.54, 0.84), step(0.86, b_h(v.yz + 9.0)));
		float gap = 1.0 - step(0.045, v.x); c = mix(c, glow, gap * 0.8); lit = glow * gap * (0.45 + 0.4 * burn);
	} else {                                         // plates of ash over embers
		vec2 g = p * 0.17; vec2 i = floor(g); float n1 = 9.0; float n2 = 9.0; vec2 cell = vec2(0.0);
		for (int u = -1; u <= 1; u++) { for (int v = -1; v <= 1; v++) { vec2 k = i + vec2(float(u), float(v)); float l = length(g - k - vec2(b_h(k), b_h(k + 17.0)) * 0.9); if (l < n1) { n2 = n1; n1 = l; cell = k; } else if (l < n2) { n2 = l; } } }
		c = mix(vec3(0.62, 0.55, 0.57), vec3(0.76, 0.69, 0.68), b_h(cell + 3.0)); c *= mix(0.93, 1.0, step(0.5, b_n(p * 1.1)));
		float gap = n2 - n1; float open = mix(0.022, 0.085, smoothstep(20.0, 60.0, r)) * (0.5 + b_n(p * 0.5));
		float crack = 1.0 - smoothstep(open, open + 0.012, gap); c = mix(c, vec3(0.16, 0.10, 0.17), crack);
		lit = vec3(1.0, 0.34, 0.16) * crack * step(gap, open * 0.55) * (0.55 + 0.6 * burn + 0.15 * sin(TIME * 1.3 + p.x * 0.2));
	}
	vec3 sky = b_sky(normalize(vec3(e.x, 0.0, e.z)), TIME);
	ALBEDO = c * (1.0 - far); EMISSION = mix(c * vec3(0.52, 0.52, 0.62) + lit, sky, far); ROUGHNESS = 1.0;
}
void light() {
	if (LIGHT_IS_DIRECTIONAL) { DIFFUSE_LIGHT += vec3(0.52, 0.50, 0.42) * smoothstep(0.35, 0.65, ATTENUATION) * LIGHT_COLOR / PI; }
	else { DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI * 0.7; }
}
