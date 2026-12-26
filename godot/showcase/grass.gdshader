shader_type spatial;
render_mode cull_disabled, ambient_light_disabled, specular_disabled, depth_draw_always;
#include "res://showcase/shade.gdshaderinc"
uniform vec3 walker = vec3(1000.0);
varying float up;
varying vec3 root;
varying float kind;
varying float sunny;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() {
	sunny = clouds(MODEL_MATRIX[3].xyz);
	up = UV.y; root = MODEL_MATRIX[3].xyz; kind = INSTANCE_CUSTOM.x;
	float gust = n2(root.xz * 0.6 - vec2(TIME * 1.1, TIME * 0.4));
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	w.xz += vec2(0.8, 0.3) * up * up * (0.04 + 0.20 * gust) * VERTEX.y * 3.0;
	vec2 away = root.xz - walker.xz;
	float near = smoothstep(0.9, 0.1, length(away));
	w.xz += normalize(away + 1e-4) * near * up * 0.45;
	w.y *= 1.0 - 0.45 * near * up;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(w, 1.0)).xyz;
	NORMAL = normalize((inverse(MODEL_MATRIX) * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
}
void fragment() {
	float n = n2(root.xz * 0.55) * 0.7 + n2(root.xz * 2.2) * 0.3;
	vec3 a = mix(vec3(0.10, 0.27, 0.09), vec3(0.16, 0.33, 0.08), n), b = mix(vec3(0.30, 0.55, 0.13), vec3(0.62, 0.70, 0.20), smoothstep(0.35, 0.7, n));
	vec3 c = mix(a, b, smoothstep(0.0, 0.85, up));
	if (kind > 0.985) { c = mix(c, vec3(1.0, 0.86, 0.62), step(0.86, up)); }
	ALBEDO = c; EMISSION = c * vec3(0.42, 0.50, 0.66) * shadow_tone(OUTPUT_IS_SRGB);
	ALPHA = 1.0;      // drawn after the ink, which would outline every blade
}
void light() {
	if (LIGHT_IS_DIRECTIONAL) { DIFFUSE_LIGHT += vec3(0.60, 0.52, 0.36) * smoothstep(0.35, 0.65, ATTENUATION) * sunny * LIGHT_COLOR / PI; }
	else { DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI * 0.7; }
}
