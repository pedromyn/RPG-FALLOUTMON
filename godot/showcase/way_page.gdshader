// Pages one can walk on: parchment full of invented writing that turns grey and empty between z0 and z1. UV: across from 0 to 1, along in metres.
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_disabled;
#include "res://showcase/shade.gdshaderinc"
uniform float z0 = 120.0;
uniform float z1 = -90.0;
uniform float wide = 14.0;
varying vec3 w;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
float seg(vec2 p, vec2 a, vec2 b) { vec2 d = b - a; return length(p - a - d * clamp(dot(p - a, d) / dot(d, d), 0.0, 1.0)); }
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	if (!FRONT_FACING) { NORMAL = -NORMAL; }
	float old = clamp((z0 - w.z) / (z0 - z1), 0.0, 1.0); vec3 paper = mix(vec3(0.92, 0.74, 0.50), vec3(0.74, 0.75, 0.78), smoothstep(0.1, 0.8, old)); vec2 p = vec2((UV.x - 0.5) * wide, -UV.y); vec3 c = paper * mix(0.94, 1.03, step(0.5, n2(p * 0.5)));
	float rim = wide * 0.5 - abs(p.x); vec3 ink = mix(vec3(0.20, 0.13, 0.26), paper * 0.80, smoothstep(0.45, 0.95, old));
	if (rim > 1.4) { vec2 q = p / vec2(0.62, 0.95), i = floor(q), f = fract(q) - 0.5; float d = 9.0; f.y *= 1.5;
		if (h(i + 3.0) > 0.16 + old * 0.95 && h(vec2(i.y, 7.0)) > 0.12) { vec2 a = vec2(h(i) - 0.5, h(i + 5.0) - 0.5) * 0.7, b = vec2(h(i + 9.0) - 0.5, h(i + 2.0) - 0.5) * 0.7, e = vec2(h(i + 4.0) - 0.5, h(i + 8.0) - 0.5) * 0.7; d = min(seg(f, a, b), min(seg(f, b, e), length(f - a) - 0.05)); }
		c = mix(c, h(i + 1.0) > 0.93 ? mix(vec3(1.0, 0.72, 0.24), ink, old) : ink, step(d, 0.075)); }
	c = mix(c, mix(vec3(0.94, 0.62, 0.22), vec3(0.62, 0.62, 0.66), old), step(abs(rim - 0.8), 0.09) + step(rim, 0.22));
	vec3 gloom = mix(vec3(0.62, 0.50, 0.62), vec3(0.62, 0.63, 0.68), old); ALBEDO = c; EMISSION = c * gloom * shadow_tone(OUTPUT_IS_SRGB); ROUGHNESS = 1.0;
}
void light() {
	if (LIGHT_IS_DIRECTIONAL) { DIFFUSE_LIGHT += vec3(0.38) * smoothstep(0.35, 0.65, ATTENUATION) * smoothstep(-0.05, 0.10, dot(NORMAL, LIGHT)) * LIGHT_COLOR / PI; }
	else { DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI * 0.7; }
}
