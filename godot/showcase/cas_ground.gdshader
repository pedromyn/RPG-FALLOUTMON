// The ground of the village under the castle: cobbles, slabs round the square, earth, and fields outside. The castle's shadow lies over the village; the only sun in it falls through the window in the castle's rock.
// COLOR says how far inside each kind a place is: r cobbles, g slabs, b fields, a bare earth. 0.5 is the edge, and 0.1 is a metre.
// Two suns shine on it: the warm one counts outside the shadow, the pale one inside it.
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
#include "res://showcase/shade.gdshaderinc"
uniform vec4 spot = vec4(0.0, 3.0, 15.0, 15.0);      // the patch of sun: x, z, and its half axes
uniform vec4 gloom = vec4(0.0, -8.0, 90.0, 84.0);    // the castle's shadow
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
float sunny(vec2 p) {      // 1 where the sun reaches
	float s = smoothstep(1.0, 0.985, length((p - spot.xy) / spot.zw)), a = atan(p.x - gloom.x, p.y - gloom.y);
	float towers = 0.05 * sin(a * 3.0) + 0.035 * sin(a * 7.0 + 1.0) + 0.02 * sin(a * 16.0);
	return max(s, smoothstep(1.0, 1.012, length((p - gloom.xy) / gloom.zw) - towers));
}
void vertex() { w = VERTEX; wn = NORMAL; }
void fragment() {
	float n = n2(w.xz * 0.45) * 0.65 + n2(w.xz * 1.9) * 0.35, rag = (n2(w.xz * 1.1) - 0.5) * 0.10, far = smoothstep(60.0, 160.0, length(VERTEX));
	vec3 c = mix(vec3(0.40, 0.60, 0.24), vec3(0.52, 0.70, 0.28), step(0.48, n)); c = mix(c, vec3(0.64, 0.76, 0.34), step(0.68, n2(w.xz * 0.7 + 8.0))); c = mix(c, vec3(0.50, 0.68, 0.28), far * 0.7);
	vec2 plot = floor(w.xz / vec2(34.0, 27.0)), in_plot = fract(w.xz / vec2(34.0, 27.0)); float kind = h(plot + 4.0), rows = kind < 0.5 ? w.x : w.z; vec3 crop = kind > 0.66 ? vec3(0.96, 0.78, 0.32) : vec3(0.70, 0.74, 0.30); if (kind < 0.3) { crop = vec3(0.78, 0.56, 0.36); }
	crop *= mix(0.84, 1.04, mix(step(0.45, fract(rows * 0.55 + 0.1 * n)), 0.55, far)); float hedge = step(min(min(in_plot.x, 1.0 - in_plot.x) * 34.0, min(in_plot.y, 1.0 - in_plot.y) * 27.0), 1.6 + rag * 6.0); c = mix(c, mix(crop, vec3(0.34, 0.54, 0.22), hedge), step(0.5, COLOR.b + rag));
	vec3 soil = mix(vec3(0.64, 0.47, 0.34), vec3(0.74, 0.57, 0.40), step(0.5, n2(w.xz * 1.3))); c = mix(c, soil, step(0.5, COLOR.a + rag));
	vec3 s = stones(w.xz * 2.2); float cob = step(0.5, COLOR.r + rag); vec3 stone = mix(vec3(0.60, 0.55, 0.58), vec3(0.78, 0.71, 0.66), s.y); stone = mix(stone, vec3(0.82, 0.66, 0.54), step(0.86, s.z)); vec3 seam = mix(vec3(0.46, 0.41, 0.46), vec3(0.42, 0.52, 0.28), step(0.58, n2(w.xz * 0.6 + 2.0))); c = mix(c, mix(mix(seam, stone, step(0.09, s.x)), vec3(0.68, 0.62, 0.61), far), cob);
	vec2 mid = w.xz - spot.xy; float r = length(mid), ring = floor(r / 1.5), turn = atan(mid.x, mid.y) / 6.28318 * floor(6.0 + ring * 6.0) + 0.5 * mod(ring, 2.0), gap = min(min(fract(r / 1.5), 1.0 - fract(r / 1.5)) * 1.5, min(fract(turn), 1.0 - fract(turn)) * 1.4); vec3 slab = mix(vec3(0.74, 0.66, 0.60), vec3(0.88, 0.80, 0.68), h(vec2(ring, floor(turn)))); slab = mix(slab, vec3(0.62, 0.44, 0.42), step(0.5, fract(ring / 4.0)) * step(fract(ring / 4.0), 0.6)); c = mix(c, mix(vec3(0.50, 0.44, 0.46), slab, step(0.045, gap)), step(0.5, COLOR.g));
	float steep = step(normalize(wn).y, 0.62); c = mix(c, mix(vec3(0.52, 0.42, 0.42), vec3(0.66, 0.54, 0.48), step(0.5, n2(vec2(w.x + w.z, w.y * 2.0)))), steep);
	ALBEDO = c; EMISSION = c * mix(vec3(0.50, 0.50, 0.78), vec3(0.50, 0.52, 0.66), sunny(w.xz)) * shadow_tone(OUTPUT_IS_SRGB) * 1.12;
}
void light() {
	if (LIGHT_IS_DIRECTIONAL) {
		float warm = step(LIGHT_COLOR.b, LIGHT_COLOR.r), s = sunny(w.xz); float on = smoothstep(0.35, 0.65, ATTENUATION);
		DIFFUSE_LIGHT += mix((1.0 - s) * on * vec3(0.26, 0.26, 0.24), s * clouds(w) * vec3(0.62, 0.54, 0.36), warm) * smoothstep(-0.05, 0.10, dot(NORMAL, LIGHT)) * LIGHT_COLOR / PI;
	} else { DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI * 0.6; }
}
