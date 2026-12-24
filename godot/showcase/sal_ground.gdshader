// The ground of Salvador: round cobbles on the slopes, waves of black and white stone in the square, slabs on the quay, a wet green floor elsewhere and red earth where it is steep.
// COLOR says how far inside each kind of paving a place is: r cobbles, g waves, b slabs, a how trampled it is. 0.5 is the edge, and 0.1 is a metre.
shader_type spatial;
render_mode cull_back, ambient_light_disabled, specular_disabled;
#include "res://showcase/shade.gdshaderinc"
uniform vec3 rock_dark = vec3(0.60, 0.36, 0.30);
uniform vec3 rock_light = vec3(0.80, 0.54, 0.40);
uniform vec3 green = vec3(1.0);      // what the grass is multiplied by
uniform float ember = 0.0;      // how brightly the layers of a torn cliff glow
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
void vertex() { w = VERTEX; wn = NORMAL; }
void fragment() {
	float n = n2(w.xz * 0.45) * 0.65 + n2(w.xz * 1.9) * 0.35, rag = (n2(w.xz * 1.1) - 0.5) * 0.09;
	vec3 c = mix(vec3(0.30, 0.52, 0.22), vec3(0.42, 0.64, 0.26), step(0.48, n)); c = mix(c, vec3(0.56, 0.72, 0.30), step(0.68, n2(w.xz * 0.7 + 8.0)));
	c *= green;
	vec3 soil = mix(vec3(0.66, 0.42, 0.30), vec3(0.76, 0.51, 0.36), step(0.5, n2(w.xz * 1.3))); c = mix(c, soil, step(0.5, COLOR.a + rag));
	vec2 l = floor(w.xz * 5.0), lf = fract(w.xz * 5.0) - 0.5; float leaf = step(length(lf * vec2(1.0, 1.6)), 0.30) * step(0.93, h(l + 0.7));      // fallen petals
	vec3 s = stones(w.xz * 2.6); float shown = step(0.5, COLOR.r + rag);
	vec3 cob = mix(vec3(0.52, 0.47, 0.56), vec3(0.74, 0.67, 0.67), s.y); cob = mix(cob, vec3(0.80, 0.62, 0.52), step(0.86, s.z)); vec3 seam = mix(vec3(0.42, 0.36, 0.42), vec3(0.36, 0.50, 0.24), step(0.55, n2(w.xz * 0.6 + 2.0)));
	c = mix(c, mix(seam, cob, step(0.09, s.x)), shown);
	vec2 g = w.xz / vec2(2.2, 1.4); g.x += 0.5 * mod(floor(g.y), 2.0); vec2 id = floor(g), f = fract(g); float gap = min(min(f.x, 1.0 - f.x) * 1.6, min(f.y, 1.0 - f.y)) + (n2(w.xz * 4.0) - 0.5) * 0.04;
	vec3 slab = mix(vec3(0.72, 0.65, 0.62), vec3(0.84, 0.77, 0.69), h(id)) * mix(0.94, 1.0, step(0.5, n2(w.xz * 2.2))); c = mix(c, mix(vec3(0.50, 0.44, 0.48), slab, step(0.035, gap)), step(0.5, COLOR.b + rag * 0.4));
	float wave = fract(w.z * 0.36 + 0.24 * sin(w.x * 1.15)), small = 0.92 + 0.08 * step(0.5, h(floor(w.xz * 9.0))); vec3 mos = mix(vec3(0.96, 0.92, 0.84), vec3(0.26, 0.26, 0.36), step(0.55, wave)) * small;
	mos = mix(mos, vec3(0.60, 0.54, 0.56), step(COLOR.g, 0.58)); c = mix(c, mos, step(0.5, COLOR.g));
	float paved = max(shown, max(step(0.5, COLOR.b), step(0.5, COLOR.g)));
	c = mix(c, vec3(0.38, 0.56, 0.22), paved * step(0.80, n2(w.xz * 0.55 + 31.0)) * step(0.35, n2(w.xz * 5.0))); c = mix(c, mix(vec3(0.98, 0.46, 0.60), vec3(1.0, 0.80, 0.34), step(0.6, h(l + 5.0))), leaf);
	float steep = smoothstep(0.60, 0.54, normalize(wn).y + (n - 0.5) * 0.16 + 0.22 * smoothstep(20.0, 30.0, w.y) + 0.10 * step(0.55, n2(w.xz * 0.12))), y = w.y + n2(w.xz * 0.07) * 6.0 + n2(w.xz * 0.4) * 0.8, bed = floor(y / 1.9), in_bed = fract(y / 1.9);
	vec3 rock = mix(rock_dark, rock_light, 0.2 + 0.8 * h(vec2(bed, 3.0))); rock = mix(rock, vec3(0.44, 0.27, 0.30), step(in_bed, 0.08)); rock = mix(rock, vec3(0.34, 0.54, 0.22) * green, step(ember, 0.0) * step(0.60, n2(vec2(w.x * 0.5 + w.z * 0.5, w.y * 0.45)))); c = mix(c, rock, steep);
	ALBEDO = c; EMISSION = c * vec3(0.46, 0.50, 0.70) * shadow_tone(OUTPUT_IS_SRGB) + vec3(0.30, 0.75, 1.0) * ember * steep * step(in_bed, 0.10) * step(0.45, n2(vec2(w.x + w.z, w.y) * 0.3)) * smoothstep(0.0, -30.0, w.y);
}
void light() {
	if (LIGHT_IS_DIRECTIONAL) { DIFFUSE_LIGHT += vec3(0.54, 0.48, 0.32) * smoothstep(0.35, 0.65, ATTENUATION) * clouds(w) * smoothstep(-0.05, 0.10, dot(NORMAL, LIGHT)) * LIGHT_COLOR / PI; }
	else { DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI * 0.7; }
}
