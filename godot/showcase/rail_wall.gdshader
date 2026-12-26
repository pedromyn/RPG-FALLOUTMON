// Walls of cut stone: the blocks are laid out by where they stand in the world, so walls of any size match.
shader_type spatial;
render_mode cull_back, ambient_light_disabled, specular_disabled;
#include "res://showcase/shade.gdshaderinc"
varying vec3 w;
varying vec3 wn;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz; }
void fragment() {
	vec3 a = abs(normalize(wn)); vec2 q = a.y > 0.6 ? w.xz : (a.x > 0.6 ? w.zy : w.xy);
	vec2 g = q / vec2(1.05, 0.52); g.x += 0.5 * mod(floor(g.y), 2.0) + 0.3 * h(vec2(floor(g.y), 1.0)); vec2 id = floor(g), f = fract(g);
	float gap = min(min(f.x, 1.0 - f.x) * 1.05, min(f.y, 1.0 - f.y) * 0.52) + (n2(q * 5.0) - 0.5) * 0.03;
	vec3 c = mix(vec3(0.58, 0.53, 0.54), vec3(0.74, 0.68, 0.64), h(id)) * mix(0.93, 1.0, step(0.5, n2(q * 2.4)));
	c = mix(vec3(0.42, 0.37, 0.43), c, a.y > 0.6 ? 1.0 : step(0.035, gap));
	c = mix(c, vec3(0.50, 0.54, 0.28), step(0.70, n2(q * 0.9 + 4.0) + (a.y > 0.6 ? 0.12 : 0.0)));
	ALBEDO = c; EMISSION = c * vec3(0.52, 0.50, 0.68) * shadow_tone(OUTPUT_IS_SRGB);
}
void light() {
	if (LIGHT_IS_DIRECTIONAL) { DIFFUSE_LIGHT += vec3(0.48, 0.46, 0.32) * smoothstep(0.35, 0.65, ATTENUATION) * clouds(w) * smoothstep(-0.05, 0.10, dot(NORMAL, LIGHT)) * LIGHT_COLOR / PI; }
	else { DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI * 0.7; }
}
