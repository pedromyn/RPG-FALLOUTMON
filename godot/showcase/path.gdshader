// Trodden earth and gravel, laid just above the ground: every run is a line from x, z to x, z with its half width in `wide`.
shader_type spatial;
render_mode cull_back, ambient_light_disabled, specular_disabled;
#include "res://showcase/shade.gdshaderinc"
uniform vec4 runs[24];
uniform float wide[24];
uniform int count = 0;
uniform vec4 gravel = vec4(0.0);      // a yard of gravel: low x, low z, high x, high z
varying vec3 root;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { root = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float d = 9.0;
	for (int i = 0; i < count; i++) {
		vec2 a = runs[i].xy, b = runs[i].zw - a, q = root.xz - a;
		d = min(d, length(q - b * clamp(dot(q, b) / max(dot(b, b), 0.001), 0.0, 1.0)) - wide[i]);
	}
	d += (n2(root.xz * 1.7) - 0.5) * 0.8;
	vec2 in_it = min(root.xz - gravel.xy, gravel.zw - root.xz);
	float yard = -min(in_it.x, in_it.y) + (n2(root.xz * 1.1) - 0.5) * 1.6;
	if (min(d, yard) > 0.0) { discard; }
	vec3 soil = mix(vec3(0.62, 0.50, 0.34), vec3(0.72, 0.60, 0.42), step(0.5, n2(root.xz * 3.1)));
	vec3 stones = mix(vec3(0.56, 0.52, 0.52), vec3(0.70, 0.66, 0.62), step(0.45, n2(root.xz * 6.0)));
	vec3 c = yard < 0.0 ? stones : soil;
	ALBEDO = c; EMISSION = c * vec3(0.42, 0.50, 0.66) * shadow_tone(OUTPUT_IS_SRGB);
}
void light() {
	if (LIGHT_IS_DIRECTIONAL) { DIFFUSE_LIGHT += vec3(0.60, 0.52, 0.36) * smoothstep(0.35, 0.65, ATTENUATION) * clouds(root) * LIGHT_COLOR / PI; }
	else { DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI * 0.7; }
}
