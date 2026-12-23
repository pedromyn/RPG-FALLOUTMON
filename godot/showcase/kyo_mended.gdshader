// Something that broke and was mended with gold: the seams between its pieces shine.
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_disabled;
uniform vec3 tint : source_color = vec3(1.0);
uniform vec3 shade = vec3(0.7, 0.6, 0.75);
uniform float cell = 10.0;
uniform float wide = 0.3;       // metres
varying vec3 w;
vec3 h3(vec3 p) { return fract(sin(vec3(dot(p, vec3(127.1, 311.7, 74.7)), dot(p, vec3(269.5, 183.3, 246.1)), dot(p, vec3(113.5, 271.9, 124.6)))) * 43758.5); }
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec3 p = w / cell, i = floor(p), f = fract(p); float a = 9.0, b = 9.0;
	for (int x = -1; x <= 1; x++) for (int y = -1; y <= 1; y++) for (int z = -1; z <= 1; z++) { vec3 g = vec3(float(x), float(y), float(z)); float d = length(g + h3(i + g) - f); if (d < a) { b = a; a = d; } else if (d < b) { b = d; } }
	float seam = smoothstep(wide / cell * 1.25, wide / cell, b - a); vec3 c = mix(tint, vec3(1.0, 0.60, 0.10), seam);
	ALBEDO = c; EMISSION = c * mix(shade * mix(0.80, 1.0, smoothstep(-0.3, 0.3, (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y)), vec3(0.80), seam);
}
void light() {
	if (LIGHT_IS_DIRECTIONAL) DIFFUSE_LIGHT += (vec3(1.0) - shade) * smoothstep(0.35, 0.65, ATTENUATION) * smoothstep(-0.05, 0.05, dot(NORMAL, LIGHT)) * LIGHT_COLOR / PI;
	else DIFFUSE_LIGHT += ATTENUATION * smoothstep(-0.1, 0.35, dot(NORMAL, LIGHT)) * LIGHT_COLOR / PI;
}
