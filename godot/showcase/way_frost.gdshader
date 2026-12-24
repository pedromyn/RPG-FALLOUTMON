// Metal and cloth in the grip of the violet ice: it has climbed to the height `up`, and snow lies on what faces the sky.
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_disabled;
#include "res://showcase/shade.gdshaderinc"
uniform vec3 tint : source_color = vec3(0.4);
uniform vec3 gloom : source_color = vec3(0.68, 0.63, 0.80);
uniform float up = 0.0;
uniform float snow = 0.0;
uniform float gloss = 0.0;
varying vec3 w;
varying vec3 wn;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(MODEL_NORMAL_MATRIX * NORMAL); }
void fragment() {
	if (!FRONT_FACING) { NORMAL = -NORMAL; }
	vec2 a = vec2(w.x + w.z * 0.8, w.y); float n = n2(a * vec2(0.55, 0.09)) * 14.0 + n2(a * vec2(1.7, 0.25)) * 5.0, edge = up + n - 10.0 - w.y; vec3 c = tint;
	vec3 ice = mix(vec3(0.42, 0.24, 0.78), vec3(0.66, 0.50, 0.98), smoothstep(0.0, up + 4.0, w.y)); ice = mix(ice, vec3(0.86, 0.78, 1.0), step(0.66, n2(a * vec2(0.9, 0.16) + 5.0)));
	c = mix(c, ice, step(0.0, edge)); c = mix(c, vec3(0.95, 0.88, 1.0), step(0.0, edge) * step(edge, 0.7));
	c = mix(c, vec3(0.90, 0.95, 1.0), step(1.0 - 0.45 * snow, wn.y + 0.2 * (n2(w.xz * 0.6) - 0.5)) * step(0.01, snow));
	ALBEDO = c; EMISSION = c * gloom * shadow_tone(OUTPUT_IS_SRGB); ROUGHNESS = 1.0;
	float shine = gloss * step(0.93, dot(normalize(NORMAL), normalize(VIEW + vec3(0.25, 0.7, 0.2)))); EMISSION += vec3(shine * 0.35);
}
void light() {
	if (LIGHT_IS_DIRECTIONAL) { DIFFUSE_LIGHT += (vec3(1.0) - gloom) * smoothstep(0.35, 0.65, ATTENUATION) * smoothstep(-0.05, 0.10, dot(NORMAL, LIGHT)) * LIGHT_COLOR / PI; }
	else { DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI * 0.7; }
}
