// The well of Poco Fundo: cobbles in rings on the terraces, dry earth outside, and on its walls layers of clay with a painted line for every year the water sank.
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
uniform vec3 middle = vec3(0.0);
uniform float rim = 84.0;                       // radius of the mouth
uniform float water = -29.0;                    // height of the water; at night it lights what lies near
uniform float shine = 0.0;
uniform float dim = 1.0;                         // how light the dry earth is
uniform vec3 shade : source_color = vec3(0.60, 0.52, 0.66);
varying vec3 pos;
varying vec3 pos_n;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
vec2 crack(vec2 p) {                            // distance to the nearest border between plates, and a number of the plate
	vec2 i = floor(p), f = fract(p); float a = 9.0, b = 9.0, id = 0.0;
	for (int y = -1; y < 2; y++) for (int x = -1; x < 2; x++) { vec2 g = vec2(float(x), float(y)); vec2 o = g + 0.5 + 0.42 * (vec2(h(i + g), h(i + g + 17.0)) * 2.0 - 1.0) - f; float d = dot(o, o); if (d < a) { b = a; a = d; id = h(i + g + 5.0); } else if (d < b) b = d; }
	return vec2(sqrt(b) - sqrt(a), id);
}
void vertex() { pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; pos_n = normalize(MODEL_NORMAL_MATRIX * NORMAL); }
void fragment() {
	if (!FRONT_FACING) NORMAL = -NORMAL;
	vec2 s = pos.xz - middle.xz; float r = length(s), a = atan(s.x, s.y), far = length(VERTEX), near = smoothstep(130.0, 40.0, far); vec3 c;
	if (pos_n.y > 0.5) {
		if (r < rim + 5.0) {                      // rings of river stones
			float row = floor(r / 0.92); float n = max(6.0, floor(row * 0.92 * TAU / 1.25)); vec2 p = vec2((a / TAU + 0.5) * n + 0.5 * mod(row, 2.0), r / 0.92); vec2 f = abs(fract(p) - 0.5); float id = h(vec2(floor(p.x), row));
			c = mix(vec3(0.62, 0.60, 0.76), vec3(0.76, 0.74, 0.86), id); c = mix(c, vec3(0.42, 0.68, 0.72), step(0.90, id)); float gap = max(smoothstep(0.40, 0.44, f.x), smoothstep(0.38, 0.43, f.y)); c = mix(c, vec3(0.36, 0.33, 0.54), gap * near * 0.85 + (1.0 - near) * 0.20);
			c = mix(c, vec3(0.86, 0.80, 0.88), 0.45 * smoothstep(0.55, 0.62, n2(pos.xz * 0.33)));
		} else {
			vec2 k = crack(pos.xz / 5.5), l = crack(pos.xz / 1.5 + 7.0); c = mix(vec3(0.80, 0.77, 0.88), vec3(0.94, 0.90, 0.95), k.y); c = mix(c, vec3(0.40, 0.44, 0.68), smoothstep(0.10, 0.05, k.x) * mix(0.35, 1.0, near)); c = mix(c, vec3(0.64, 0.62, 0.80), smoothstep(0.08, 0.04, l.x) * near * 0.6);
			c = mix(c, vec3(0.88, 0.74, 0.82), 0.6 * smoothstep(0.50, 0.56, n2(pos.xz * 0.03))); c *= dim;
		}
	} else {                                    // the wall
		float y = pos.y + 0.9 * (n2(vec2(a * 9.0, 0.0)) - 0.5) + 0.25 * n2(vec2(a * 60.0, pos.y)); float b = floor(y / 1.7); c = mix(vec3(0.24, 0.36, 0.56), vec3(0.34, 0.54, 0.68), h(vec2(b, 3.0))); c = mix(c, vec3(0.40, 0.32, 0.58), step(0.80, h(vec2(b, 9.0))));
		c *= 0.90 + 0.14 * step(0.5, n2(vec2(a * 40.0, pos.y * 1.1)));
		if (r < rim + 4.0) {
			float q = pos.y / 1.6; float line = step(abs(fract(q) - 0.5) * 1.6, 0.07 + 0.03 * n2(vec2(a * 90.0, q))) * step(0.12, n2(vec2(a * 50.0, floor(q) * 3.0)));
			float t = a * r / 1.1; float tick = step(abs(fract(t) - 0.5), 0.07) * step(abs(fract(q) - 0.5) * 1.6, 0.26) * step(0.80, h(vec2(floor(t), floor(q))));
			c = mix(c, vec3(0.86, 0.97, 1.0), max(line, tick) * mix(0.35, 0.9, near));
		} else c = mix(c, vec3(0.72, 0.66, 0.84), 0.75) * dim;
	}
	float d = length(vec3(s.x, (pos.y - water) * 1.6, s.y)); float lit = shine * smoothstep(95.0, 12.0, d) * (0.55 + 0.45 * smoothstep(0.35, 0.65, n2(vec2(a * 18.0, pos.y * 0.35 - TIME * 0.5) + r * 0.2)));
	ALBEDO = c; EMISSION = c * shade * mix(0.72, 1.0, step(0.5, pos_n.y)) + (0.35 * c + vec3(0.02, 0.10, 0.12)) * vec3(0.30, 1.0, 1.15) * lit;
}
#include "res://showcase/shade.gdshaderinc"
void light() {
	if (LIGHT_IS_DIRECTIONAL) DIFFUSE_LIGHT += (vec3(1.0) - shade) * smoothstep(-0.05, 0.05, dot(NORMAL, LIGHT)) * smoothstep(0.35, 0.65, ATTENUATION) * clouds(pos) * LIGHT_COLOR / PI;
	else DIFFUSE_LIGHT += smoothstep(-0.1, 0.35, dot(NORMAL, LIGHT)) * ATTENUATION * LIGHT_COLOR / PI;
}
