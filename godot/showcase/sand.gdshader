// Sand above and below the sea: warm and rippled when dry, darker where the waves reach.
shader_type spatial;
render_mode cull_back, ambient_light_disabled, specular_disabled;
#include "res://showcase/shade.gdshaderinc"
uniform float sea = -0.35;
varying vec3 w;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float n = n2(w.xz * 0.5) * 0.6 + n2(w.xz * 1.9) * 0.4;
	vec3 c = mix(vec3(0.80, 0.66, 0.44), vec3(0.88, 0.75, 0.53), step(0.5, n));
	float r = sin(w.z * 7.0 + sin(w.x * 1.3) * 1.6 + n2(w.xz * 1.2) * 5.0); c *= mix(0.94, 1.0, step(-0.55, r));
	c = mix(c, vec3(0.93, 0.82, 0.62), step(0.985, h(floor(w.xz * 16.0))) * 0.8);
	c = mix(vec3(0.66, 0.52, 0.36), c, smoothstep(sea + 0.10, sea + 0.13, w.y + (n - 0.5) * 0.12));
	float weed = step(0.66, n2(w.xz * 0.34 + 9.0) * 0.7 + n2(w.xz * 1.5) * 0.3) * step(w.y, sea - 0.35); c = mix(c, vec3(0.24, 0.42, 0.30), weed * 0.8);
	ALBEDO = c; EMISSION = c * vec3(0.52, 0.52, 0.68) * shadow_tone(OUTPUT_IS_SRGB);
}
void light() {
	if (LIGHT_IS_DIRECTIONAL) { DIFFUSE_LIGHT += vec3(0.48, 0.48, 0.32) * smoothstep(0.35, 0.65, ATTENUATION) * clouds(w) * LIGHT_COLOR / PI; }
	else { DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI * 0.7; }
}
