// A living root that turns to stone along its way. Before `turn` it is green bark, behind it masonry; between them the bark goes grey in patches.
// UV: metres round it (0 on top) and metres along it. A road runs on top where `road` is its half width.
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_disabled;
#include "res://showcase/shade.gdshaderinc"
uniform float turn = 10.0;       // z at which it turns to stone
uniform float road = 0.0;
uniform float hue = 0.0;         // makes one root a little different from the next
varying vec3 w;
varying vec3 wn;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
vec3 stones(vec2 p) {                                   // distance to the edge of a stone, and two numbers of its own
	vec2 i = floor(p), f = fract(p); float a = 8.0, b = 8.0; vec2 id = vec2(0.0);
	for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) {
		vec2 g = vec2(float(x), float(y)), o = vec2(h(i + g), h(i + g + 17.3)) * 0.7 + 0.15; float d = length(g + o - f);
		if (d < a) { b = a; a = d; id = i + g; } else if (d < b) { b = d; }
	}
	return vec3(b - a, h(id + 3.1), h(id + 9.7));
}
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(MODEL_NORMAL_MATRIX * NORMAL); }
void fragment() {
	if (!FRONT_FACING) { NORMAL = -NORMAL; }
	vec2 u = UV; float age = (turn - w.z) / 60.0 + (n2(w.xz * 0.16 + w.y * 0.13) - 0.5) * 1.1 + (n2(w.xz * 0.9 + w.y * 0.7) - 0.5) * 0.35;      // below 0 alive, above 0.5 stone
	float grain = n2(vec2(u.x * 1.1 + 0.8 * sin(u.y * 0.12), u.y * 0.10)), fine = n2(vec2(u.x * 3.6 + sin(u.y * 0.3), u.y * 0.35));
	vec3 bark = mix(vec3(0.20, 0.34, 0.20), vec3(0.32, 0.47, 0.22), step(0.45, grain)); bark = mix(bark, vec3(0.47, 0.58, 0.27), step(0.68, grain)); bark *= mix(0.82, 1.06, step(0.40, fine)); bark = mix(bark, bark.grb * vec3(1.25, 0.75, 0.8), hue);
	vec3 dead = mix(vec3(0.44, 0.40, 0.42), vec3(0.60, 0.54, 0.50), step(0.5, grain)) * mix(0.84, 1.05, step(0.42, fine));
	vec2 g = u / vec2(2.6, 1.25); g = g.yx / vec2(1.6, 0.62); g.x += 0.5 * mod(floor(g.y), 2.0); vec2 id = floor(g), f = fract(g); float gap = min(min(f.x, 1.0 - f.x) * 2.0, min(f.y, 1.0 - f.y) * 1.5);
	vec3 wall = mix(vec3(0.62, 0.53, 0.48), vec3(0.80, 0.70, 0.58), h(id)) * mix(0.92, 1.03, step(0.5, n2(w.xy + w.zz))); wall = mix(vec3(0.42, 0.35, 0.40), wall, step(0.07, gap));
	wall = mix(wall, vec3(0.42, 0.54, 0.24), step(0.70, n2(w.xy * 0.22 + w.zz * 0.2)) * step(0.4, n2(w.xz * 2.0 + w.y)));
	vec3 c = mix(bark, dead, step(0.0, age)); c = mix(c, wall, step(0.5, age)); c = mix(c, vec3(0.93, 0.80, 0.52), step(abs(age), 0.012) + step(abs(age - 0.5), 0.010));
	if (road > 0.0) {
		float inn = road - abs(u.x) + (n2(w.xz * 0.8) - 0.5) * 1.3; float on = step(0.0, inn) * step(0.6, wn.y);
		vec3 earth = mix(vec3(0.72, 0.50, 0.36), vec3(0.82, 0.61, 0.43), step(0.5, n2(w.xz * 0.9))); earth = mix(earth, vec3(0.62, 0.42, 0.33), step(0.72, n2(w.xz * 2.6)));
		vec2 l = floor(w.xz * 3.2), lf = fract(w.xz * 3.2) - 0.5; float leaf = step(length(lf * vec2(1.0, 1.6)), 0.34) * step(0.90, h(l + 0.7)); earth = mix(earth, mix(vec3(0.98, 0.46, 0.60), vec3(1.0, 0.97, 0.92), step(0.4, h(l + 5.0))), leaf);
		vec3 s = stones(w.xz * 1.5); vec3 cob = mix(vec3(0.60, 0.52, 0.52), vec3(0.84, 0.74, 0.64), s.y); cob = mix(vec3(0.40, 0.33, 0.37), cob, step(0.09, s.x));
		vec3 way = mix(earth, cob, step(0.15, age)); c = mix(c, mix(vec3(0.34, 0.26, 0.26), vec3(0.50, 0.42, 0.42), step(0.15, age)), step(-0.28, inn) * step(0.6, wn.y)); c = mix(c, way, on);
		c = mix(c, vec3(0.44, 0.60, 0.24), on * step(0.74, n2(w.xz * 0.5 + 9.0)) * step(0.40, n2(w.xz * 4.0)));
	}
	ALBEDO = c; float up = smoothstep(-0.4, 0.5, wn.y); EMISSION = c * mix(vec3(0.34, 0.34, 0.54), vec3(0.50, 0.50, 0.68), up) * shadow_tone(OUTPUT_IS_SRGB); ROUGHNESS = 1.0;
}
void light() {
	if (LIGHT_IS_DIRECTIONAL) { float nl = dot(NORMAL, LIGHT); DIFFUSE_LIGHT += vec3(0.58, 0.52, 0.36) * smoothstep(0.35, 0.65, ATTENUATION) * smoothstep(-0.05, 0.08, nl) * mix(0.82, 1.1, step(0.5, nl)) * LIGHT_COLOR / PI; }
	else { DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI * 0.7; }
}
