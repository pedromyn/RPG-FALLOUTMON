// Sand that rose like the sea: raked lines run up its back and over its crest. UV.x: metres along it, UV.y: from its back (0) over the crest (0.45) to its foot in front (1).
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_disabled;
float h(float p) { return fract(sin(p * 127.1) * 43758.5); }
void fragment() {
	float x = UV.x + 1.1 * sin(UV.y * 7.0 + UV.x * 0.12), y = UV.y, near = smoothstep(150.0, 60.0, length(VERTEX)); float under = smoothstep(0.575, 0.585, y + 0.02 * sin(x * 2.2));
	vec3 c = mix(vec3(0.99, 0.94, 0.84), vec3(0.62, 0.66, 0.80), under); float k = floor(x / 2.4), f = abs(fract(x / 2.4) - 0.5) * 2.0; float reach = mix(0.30, 0.46, h(k));
	c = mix(c, mix(vec3(0.78, 0.76, 0.84), vec3(0.42, 0.48, 0.68), under), smoothstep(0.42, 0.36, f) * mix(smoothstep(reach + 0.02, reach, y) * smoothstep(0.02, 0.10, y), smoothstep(0.62, 0.68, y), under));
	float g = abs(fract(x / 0.6) - 0.5) * 2.0; c *= 1.0 - 0.10 * smoothstep(0.35, 0.2, g) * near; float edge = smoothstep(0.045, 0.040, abs(y - 0.565 + 0.012 * sin(x * 3.1))); c = mix(c, vec3(1.0, 0.99, 0.95), edge);
	ALBEDO = c; EMISSION = c * mix(vec3(0.74, 0.70, 0.82), vec3(0.78, 0.76, 0.90), under);
}
void light() { if (LIGHT_IS_DIRECTIONAL) DIFFUSE_LIGHT += vec3(0.30, 0.28, 0.20) * smoothstep(0.35, 0.65, ATTENUATION) * smoothstep(-0.03, 0.08, dot(NORMAL, LIGHT)) * LIGHT_COLOR / PI; else DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI * 0.5; }
