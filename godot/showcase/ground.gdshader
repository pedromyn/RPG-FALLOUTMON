shader_type spatial;
render_mode cull_back, ambient_light_disabled, specular_disabled;
#include "res://showcase/shade.gdshaderinc"
uniform float path = 0.0;         // half width of the trodden path, 0 for none
uniform vec4 side_a = vec4(0.0);   // narrower paths, from x, z to x, z
uniform vec4 side_b = vec4(0.0);
uniform vec4 plaza = vec4(0.0);    // paved with slabs: low x, low z, high x, high z
uniform vec4 hall = vec4(0.0);     // swept earth with old slabs in it
varying float up;
varying vec3 root;
varying float kind;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
float seg(vec2 p, vec4 s) { vec2 a = s.xy, b = s.zw - s.xy; vec2 q = p - a; return length(q - b * clamp(dot(q, b) / max(dot(b, b), 0.001), 0.0, 1.0)); }
void vertex() { root = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; up = 0.0; kind = 0.0; }
void fragment() {
	float n = n2(root.xz * 0.55) * 0.7 + n2(root.xz * 2.2) * 0.3;
	vec3 a = mix(vec3(0.10, 0.27, 0.09), vec3(0.16, 0.33, 0.08), n), b = mix(vec3(0.30, 0.55, 0.13), vec3(0.62, 0.70, 0.20), smoothstep(0.35, 0.7, n));
	vec3 c = mix(a, b, 0.32);
	if (kind > 0.985) { c = mix(c, vec3(1.0, 0.86, 0.62), step(0.86, up)); }
	if (path > 0.0) {
		float d = abs(root.x - 2.2 * sin(root.z * 0.16 + 0.6));
		if (side_a != side_b) { d = min(d, min(seg(root.xz, side_a), seg(root.xz, side_b)) + 0.25); }
		d += (n2(root.xz * 1.7) - 0.5) * 0.9;
		vec3 soil = mix(vec3(0.62, 0.50, 0.34), vec3(0.72, 0.60, 0.42), step(0.5, n2(root.xz * 3.1)));
		c = mix(soil, c, smoothstep(path - 0.05, path + 0.05, d));
		if (plaza.z > plaza.x) {
			vec2 in_it = min(root.xz - plaza.xy, plaza.zw - root.xz);
			vec2 id = floor(root.xz / 1.6), f = fract(root.xz / 1.6);
			float gap = min(min(f.x, 1.0 - f.x), min(f.y, 1.0 - f.y)) + (n2(root.xz * 5.0) - 0.5) * 0.05;
			float worn = step(0.20, h(id + 3.0)) * step(0.0, min(in_it.x, in_it.y) + (n2(root.xz * 0.9) - 0.6) * 2.6) * step(0.045, gap);
			vec3 slab = mix(vec3(0.60, 0.55, 0.50), vec3(0.72, 0.67, 0.58), h(id)) * mix(0.92, 1.0, step(0.5, n2(root.xz * 2.6)));
			c = mix(c, slab, worn);
		}
	}
	if (hall.z > hall.x) {
		vec2 in_it = min(root.xz - hall.xy, hall.zw - root.xz);
		float inside = smoothstep(-0.05, 0.05, min(in_it.x, in_it.y) + (n2(root.xz * 0.8) - 0.75) * 1.6);
		vec2 id = floor(root.xz / 1.9), f = fract(root.xz / 1.9);
		float gap = min(min(f.x, 1.0 - f.x), min(f.y, 1.0 - f.y)) + (n2(root.xz * 5.0) - 0.5) * 0.06;
		vec3 earth = mix(vec3(0.70, 0.56, 0.40), vec3(0.78, 0.65, 0.47), step(0.5, n2(root.xz * 1.3)));
		vec3 slab = mix(vec3(0.66, 0.60, 0.53), vec3(0.76, 0.70, 0.60), h(id)) * mix(0.93, 1.0, step(0.5, n2(root.xz * 2.6)));
		c = mix(c, mix(earth, slab, step(0.42, h(id + 7.0)) * step(0.05, gap)), inside);
	}
	ALBEDO = c; EMISSION = c * vec3(0.42, 0.50, 0.66) * shadow_tone(OUTPUT_IS_SRGB);
}
void light() {
	if (LIGHT_IS_DIRECTIONAL) { DIFFUSE_LIGHT += vec3(0.60, 0.52, 0.36) * smoothstep(0.35, 0.65, ATTENUATION) * clouds(root) * LIGHT_COLOR / PI; }
	else { DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI * 0.7; }
}
