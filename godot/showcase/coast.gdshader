// Ground that goes from meadow to mud to sand. COLOR.r: how green it is, COLOR.g: how trodden, COLOR.b: how sandy.
shader_type spatial;
render_mode cull_back, ambient_light_disabled, specular_disabled;
#include "res://showcase/shade.gdshaderinc"
uniform float sea = -0.35;
varying vec3 w;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float n = n2(w.xz * 0.55) * 0.7 + n2(w.xz * 2.2) * 0.3;
	vec3 grass = mix(mix(vec3(0.10, 0.27, 0.09), vec3(0.16, 0.33, 0.08), n), mix(vec3(0.30, 0.55, 0.13), vec3(0.62, 0.70, 0.20), smoothstep(0.35, 0.7, n)), 0.32);
	vec3 soil = mix(vec3(0.62, 0.50, 0.34), vec3(0.72, 0.60, 0.42), step(0.5, n2(w.xz * 3.1)));
	vec3 sand = mix(vec3(0.80, 0.66, 0.44), vec3(0.88, 0.75, 0.53), step(0.5, n2(w.xz * 0.5) * 0.6 + n2(w.xz * 1.9) * 0.4));
	sand *= mix(0.94, 1.0, step(-0.55, sin(w.z * 7.0 + sin(w.x * 1.3) * 1.6 + n2(w.xz * 1.2) * 5.0)));
	float rough = (n2(w.xz * 1.7) - 0.5) * 0.5;
	float beach = smoothstep(0.47, 0.53, COLOR.b + rough * 0.7);
	vec3 c = mix(mix(soil, sand, beach), grass, smoothstep(0.48, 0.52, COLOR.r + rough * 0.5) * (1.0 - smoothstep(0.48, 0.52, COLOR.g + rough)));
	vec3 mud = mix(vec3(0.40, 0.36, 0.26), vec3(0.34, 0.38, 0.27), step(0.5, n));
	vec3 wet = mix(mud, vec3(0.66, 0.52, 0.36), beach);
	c = mix(wet, c, smoothstep(sea + 0.08, sea + 0.11, w.y + (n - 0.5) * 0.10));
	ALBEDO = c; EMISSION = c * mix(vec3(0.42, 0.50, 0.66), vec3(0.52, 0.52, 0.68), beach) * shadow_tone(OUTPUT_IS_SRGB);
}
void light() {
	if (LIGHT_IS_DIRECTIONAL) { DIFFUSE_LIGHT += vec3(0.56, 0.50, 0.34) * smoothstep(0.35, 0.65, ATTENUATION) * clouds(w) * LIGHT_COLOR / PI; }
	else { DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI * 0.7; }
}
