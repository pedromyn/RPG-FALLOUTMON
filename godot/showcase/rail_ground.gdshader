// The mountain: grass gone gold, trodden earth, paving, fallen leaves, and bare rock wherever it is steep.
shader_type spatial;
render_mode cull_back, ambient_light_disabled, specular_disabled;
uniform vec4 paved[12];           // low x, low z, high x, high z
uniform int count = 0;
#include "res://showcase/shade.gdshaderinc"
varying vec3 w;
varying vec3 wn;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { w = VERTEX; wn = NORMAL; }
void fragment() {
	float n = n2(w.xz * 0.45) * 0.65 + n2(w.xz * 1.9) * 0.35;
	vec3 c = mix(vec3(0.60, 0.56, 0.26), vec3(0.76, 0.66, 0.32), step(0.5, n)); c = mix(c, vec3(0.44, 0.50, 0.26), step(0.66, n2(w.xz * 0.3 + 8.0)));
	c = mix(c, mix(vec3(0.72, 0.46, 0.24), vec3(0.84, 0.60, 0.28), step(0.5, n)), step(0.58, n2(w.xz * 0.09 + 3.0)) * smoothstep(0.93, 0.85, normalize(wn).y));      // rusty undergrowth on the slopes
	float in_it = -9.0;
	for (int i = 0; i < count; i++) { vec2 m = min(w.xz - paved[i].xy, paved[i].zw - w.xz); in_it = max(in_it, min(m.x, m.y)); }
	in_it += (n2(w.xz * 0.8) - 0.5) * 1.6;
	vec3 soil = mix(vec3(0.70, 0.57, 0.44), vec3(0.78, 0.65, 0.50), step(0.5, n2(w.xz * 1.3))); c = mix(c, soil, step(-1.1, in_it));
	vec2 g = w.xz / vec2(1.5, 1.0); g.x += 0.5 * mod(floor(g.y), 2.0); vec2 id = floor(g), f = fract(g);
	float gap = min(min(f.x, 1.0 - f.x) * 1.5, min(f.y, 1.0 - f.y)) + (n2(w.xz * 5.0) - 0.5) * 0.05;
	vec3 slab = mix(vec3(0.70, 0.64, 0.60), vec3(0.80, 0.74, 0.67), h(id)) * mix(0.93, 1.0, step(0.5, n2(w.xz * 2.6))); c = mix(c, mix(soil * 0.80, slab, step(0.05, gap)), step(0.0, in_it) * step(0.10, h(id + 3.0)));
	vec2 l = floor(w.xz * 6.5), lf = fract(w.xz * 6.5) - 0.5; float k = h(l + 0.7), many = smoothstep(0.42, 0.75, n2(w.xz * 0.35 + 2.0));       // leaves on the ground
	float leaf = step(length(lf + (vec2(h(l + 2.0), h(l + 4.0)) - 0.5) * 0.4), 0.30) * step(1.0 - 0.42 * many - 0.03, k);
	c = mix(c, mix(vec3(0.86, 0.26, 0.14), mix(vec3(0.95, 0.52, 0.14), vec3(0.98, 0.78, 0.28), step(0.6, h(l + 9.0))), step(0.35, h(l + 9.0))), leaf);
	float steep = smoothstep(0.55, 0.49, normalize(wn).y + (n - 0.5) * 0.16 + (n2(w.xz * 0.11) - 0.5) * 0.22);          // rock where it is steep, in thick uneven beds
	float y = w.y + n2(w.xz * 0.07) * 7.0 + n2(w.xz * 0.4) * 0.8, bed = floor(y / 2.3), in_bed = fract(y / 2.3), along = w.x * 0.8 + w.z * 0.6;
	vec3 rock = mix(vec3(0.53, 0.48, 0.52), vec3(0.67, 0.60, 0.59), 0.25 + 0.75 * h(vec2(bed, 3.0))); rock *= mix(1.0, 0.90, step(0.60, n2(vec2(along * 1.1 + bed * 7.0, w.y * 0.35))));
	rock = mix(rock, vec3(0.42, 0.38, 0.46), step(in_bed, 0.07) * step(0.42, n2(vec2(along * 0.35, bed * 3.0)))); c = mix(c, rock, steep);
	ALBEDO = c; EMISSION = c * vec3(0.52, 0.50, 0.68) * shadow_tone(OUTPUT_IS_SRGB);
}
void light() {
	if (LIGHT_IS_DIRECTIONAL) { DIFFUSE_LIGHT += vec3(0.48, 0.46, 0.32) * smoothstep(0.35, 0.65, ATTENUATION) * clouds(w) * smoothstep(-0.05, 0.10, dot(NORMAL, LIGHT)) * LIGHT_COLOR / PI; }
	else { DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI * 0.7; }
}
