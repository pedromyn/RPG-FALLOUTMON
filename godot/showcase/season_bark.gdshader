// The bark of the tree of seasons: moss below, warm wood in its middle, violet and under snow at its top. UV in metres: round it, and along it.
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_disabled;
#include "res://showcase/shade.gdshaderinc"
uniform float cold0 = 74.0;      // between these heights autumn turns into winter
uniform float cold1 = 92.0;
varying vec3 w;
varying vec3 wn;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(MODEL_NORMAL_MATRIX * NORMAL); }
void fragment() {
	if (!FRONT_FACING) { NORMAL = -NORMAL; }
	float patchy = n2(w.xz * 0.12 + w.y * 0.05), y = w.y + (patchy - 0.5) * 26.0, cold = smoothstep(cold0, cold1, y), warm = smoothstep(20.0, 60.0, y);
	vec3 c = mix(mix(vec3(0.38, 0.17, 0.11), vec3(0.42, 0.16, 0.07), warm), vec3(0.22, 0.17, 0.42), cold);
	float s = n2(vec2(UV.x * 0.55 + 1.4 * n2(UV * 0.07), UV.y * 0.05)), t = n2(vec2(UV.x * 1.5, UV.y * 0.11 + 7.0));
	c *= mix(0.62, 1.0, step(0.36, s)) * mix(1.0, 1.28, step(0.63, s)) * mix(1.0, 0.80, step(0.70, t));
	float ridge = abs(fract(UV.x * 0.42 + 1.1 * n2(vec2(UV.x * 0.2, UV.y * 0.09)) + 0.35 * n2(UV * vec2(0.8, 0.4))) - 0.5);
	c *= mix(0.55, 1.0, step(0.045, ridge)) * mix(1.14, 1.0, step(0.10, ridge));
	float up = wn.y + (n2(w.xz * 0.5 + w.y * 0.3) - 0.5) * 0.7;
	c = mix(c, vec3(0.24, 0.42, 0.12), step(0.42, up) * step(y, min(34.0, cold0)));
	c = mix(c, vec3(0.80, 0.86, 1.0), step(0.30, up) * step(cold0, y));
	vec3 gloom = mix(vec3(0.60, 0.50, 0.68), vec3(0.52, 0.55, 0.86), cold);
	ALBEDO = c; EMISSION = c * gloom * shadow_tone(OUTPUT_IS_SRGB); ROUGHNESS = 1.0;
}
void light() {
	if (LIGHT_IS_DIRECTIONAL) { DIFFUSE_LIGHT += vec3(0.42) * smoothstep(0.35, 0.65, ATTENUATION) * clouds(w) * smoothstep(-0.05, 0.10, dot(NORMAL, LIGHT)) * LIGHT_COLOR / PI; }
	else { DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI * 0.7; }
}
