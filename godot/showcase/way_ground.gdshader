// The land along a way between two cities: the ground of the first turns into that of the second in ragged patches between z0 and z1.
// COLOR.r says how far inside the road a place is: 0.5 is its edge, and 0.1 is a metre.
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_disabled;
#include "res://showcase/shade.gdshaderinc"
uniform float z0 = 40.0;
uniform float z1 = -40.0;
uniform bool climbs = false;     // the change goes by height instead: z0 and z1 are heights
uniform vec3 a1 : source_color = vec3(0.4); uniform vec3 a2 : source_color = vec3(0.5); uniform vec3 a3 : source_color = vec3(0.6);         // three tones of the ground
uniform vec3 b1 : source_color = vec3(0.4); uniform vec3 b2 : source_color = vec3(0.5); uniform vec3 b3 : source_color = vec3(0.6);
uniform vec3 aroad : source_color = vec3(0.7, 0.5, 0.4); uniform vec3 broad : source_color = vec3(0.7); uniform vec3 arock : source_color = vec3(0.5); uniform vec3 brock : source_color = vec3(0.5);
uniform int akind = 0;           // the road: 0 earth, 1 round stones, 2 slabs, 3 raked sand
uniform int bkind = 1;
uniform vec3 gloom = vec3(0.46, 0.50, 0.70);
varying vec3 w;
varying vec3 wn;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
vec3 stones(vec2 p) {
	vec2 i = floor(p), f = fract(p); float a = 8.0, b = 8.0; vec2 id = vec2(0.0);
	for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) {
		vec2 g = vec2(float(x), float(y)), o = vec2(h(i + g), h(i + g + 17.3)) * 0.7 + 0.15; float d = length(g + o - f);
		if (d < a) { b = a; a = d; id = i + g; } else if (d < b) { b = d; }
	}
	return vec3(b - a, h(id + 3.1), h(id + 9.7));
}
vec3 paved(int kind, vec3 c, vec2 p) {
	if (kind == 1) { vec3 s = stones(p * 1.7); return mix(c * 0.62, c * mix(0.88, 1.10, s.y), step(0.09, s.x)); }
	if (kind == 2) { vec2 g = p / vec2(2.2, 1.4); g.x += 0.5 * mod(floor(g.y), 2.0); vec2 f = fract(g); return mix(c * 0.62, c * mix(0.90, 1.08, h(floor(g))), step(0.04, min(min(f.x, 1.0 - f.x) * 1.6, min(f.y, 1.0 - f.y)))); }
	if (kind == 3) { return c * mix(0.88, 1.05, step(0.35, fract(p.x * 1.6 + 0.35 * sin(p.y * 0.35)))); }
	c = mix(c, c * 1.12, step(0.5, n2(p * 0.9))); return mix(c, c * 0.84, step(0.72, n2(p * 2.6)));
}
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(MODEL_NORMAL_MATRIX * NORMAL); }
void fragment() {
	if (!FRONT_FACING) { NORMAL = -NORMAL; }
	float n = n2(w.xz * 0.35) * 0.65 + n2(w.xz * 1.7) * 0.35, m = n2(w.xz * 0.6 + 8.0), k = step(0.5, clamp((z0 - (climbs ? w.y : w.z)) / (z0 - z1), -0.3, 1.3) + (n2(w.xz * 0.10) - 0.5) * 0.7 + (n2(w.xz * 0.7) - 0.5) * 0.25);
	vec3 a = mix(mix(a1, a2, step(0.48, n)), a3, step(0.68, m)), b = mix(mix(b1, b2, step(0.48, n)), b3, step(0.68, m)); vec3 c = mix(a, b, k);
	float inn = (COLOR.r - 0.5) * 10.0 + (n2(w.xz * 0.9) - 0.5) * 1.2; vec3 road = k > 0.5 ? paved(bkind, broad, w.xz) : paved(akind, aroad, w.xz);
	c = mix(c, road * 0.62, step(-0.25, inn)); c = mix(c, road, step(0.0, inn));
	float y = w.y + n2(w.xz * 0.07) * 6.0 + n2(w.xz * 0.4) * 0.8, bed = floor(y / 1.9); vec3 rock = mix(arock, brock, k) * mix(0.82, 1.12, h(vec2(bed, 3.0))); rock *= mix(1.0, 0.68, step(fract(y / 1.9), 0.08));
	c = mix(c, rock, step(normalize(wn).y + (n - 0.5) * 0.16, 0.62));
	ALBEDO = c; EMISSION = c * gloom * shadow_tone(OUTPUT_IS_SRGB); ROUGHNESS = 1.0;
}
void light() {
	if (LIGHT_IS_DIRECTIONAL) { DIFFUSE_LIGHT += (vec3(1.0) - gloom) * smoothstep(0.35, 0.65, ATTENUATION) * clouds(w) * smoothstep(-0.05, 0.10, dot(NORMAL, LIGHT)) * LIGHT_COLOR / PI; }
	else { DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI * 0.7; }
}
