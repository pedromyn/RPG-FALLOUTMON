shader_type spatial;
render_mode cull_back, ambient_light_disabled, specular_disabled;
uniform float path = 0.0;         // half width of the trodden path, 0 for none
varying float up;
varying vec3 root;
varying float kind;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { root = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; up = 0.0; kind = 0.0; }
void fragment() {
	float n = n2(root.xz * 0.55) * 0.7 + n2(root.xz * 2.2) * 0.3;
	vec3 a = mix(vec3(0.10, 0.27, 0.09), vec3(0.16, 0.33, 0.08), n), b = mix(vec3(0.30, 0.55, 0.13), vec3(0.62, 0.70, 0.20), smoothstep(0.35, 0.7, n));
	vec3 c = mix(a, b, 0.32);
	if (kind > 0.985) { c = mix(c, vec3(1.0, 0.86, 0.62), step(0.86, up)); }
	if (path > 0.0) {
		float d = abs(root.x - 2.2 * sin(root.z * 0.16 + 0.6)) + (n2(root.xz * 1.7) - 0.5) * 0.9;
		vec3 soil = mix(vec3(0.62, 0.50, 0.34), vec3(0.72, 0.60, 0.42), step(0.5, n2(root.xz * 3.1)));
		c = mix(soil, c, smoothstep(path - 0.05, path + 0.05, d));
	}
	ALBEDO = c; EMISSION = c * vec3(0.42, 0.50, 0.66);
}
void light() {
	if (LIGHT_IS_DIRECTIONAL) { DIFFUSE_LIGHT += vec3(0.60, 0.52, 0.36) * smoothstep(0.35, 0.65, ATTENUATION) * LIGHT_COLOR / PI; }
	else { DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI * 0.7; }
}
