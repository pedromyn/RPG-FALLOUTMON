// The skin of the great koi: scales, and patches of one or two colours that are different on each fish.
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_disabled;
#include "res://showcase/shade.gdshaderinc"
uniform vec3 base : source_color = vec3(0.97, 0.94, 0.90);
uniform vec3 patch1 : source_color = vec3(0.92, 0.30, 0.16);
uniform vec3 patch2 : source_color = vec3(0.16, 0.14, 0.24);
uniform vec3 gloom = vec3(0.56, 0.58, 0.80);
uniform float seed = 0.0;
uniform float fin = 0.0;
varying vec3 p;
varying vec3 wn;
float h(vec2 q) { return fract(sin(dot(q, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 q) { vec2 i = floor(q), f = fract(q); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { p = VERTEX; wn = normalize(MODEL_NORMAL_MATRIX * NORMAL); }
void fragment() {
	if (!FRONT_FACING) { NORMAL = -NORMAL; }
	vec2 q = vec2(p.x + p.y * 0.9 * sign(p.x), p.z); float n = n2(q * 0.055 + seed * 7.3), m = n2(q * 0.075 + seed * 3.1 + 20.0); vec3 c = base; c = mix(c, patch1, step(0.52, n)); c = mix(c, patch2, step(0.68, m));
	vec2 s = q / 3.2; float best = 0.0; for (int k = 1; k >= -1; k--) { float row = floor(s.y * 1.6) + float(k); vec2 d = vec2(fract(s.x + 0.5 * mod(row, 2.0)) - 0.5, s.y - row / 1.6); float r = length(d * vec2(1.0, 0.85)); if (r < 0.62 && d.y > -0.05) { best = step(0.52, r); } }
	if (fin < 0.5) { c *= 1.0 - 0.20 * best * step(-30.0, p.z); } else { c = mix(base, patch1, step(0.45, n)) * mix(0.84, 1.05, step(0.5, fract(atan(p.x, p.z + 40.0) * 14.0))); }
	ALBEDO = c; EMISSION = c * gloom * shadow_tone(OUTPUT_IS_SRGB); ROUGHNESS = 1.0;
}
void light() {
	if (LIGHT_IS_DIRECTIONAL) { DIFFUSE_LIGHT += (vec3(1.0) - gloom) * smoothstep(0.35, 0.65, ATTENUATION) * smoothstep(-0.05, 0.10, dot(NORMAL, LIGHT)) * LIGHT_COLOR / PI; }
	else { DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI * 0.7; }
}
